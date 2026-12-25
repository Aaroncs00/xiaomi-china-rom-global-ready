#!/bin/bash
# =====================================================================
#  01 — DIAGNÓSTICO COMPLETO (solo LEE, no cambia nada)
#  Genera un informe del móvil: sistema, batería, red/VoLTE, banda 20,
#  NFC/Wallet, Google, RAM virtual, estado del arreglo de notificaciones.
#  El informe se guarda en dispositivos/<móvil>/informe_<fecha>.txt
# =====================================================================
# MENU: REVISAR | Diagnóstico completo | solo lee
cd "$(dirname "$0")"; source lib/comun.sh
titulo 1 "Diagnóstico completo" "Informe del móvil. No cambia nada."; conectar
R="$DEV_DIR/informe_$(date +%Y%m%d_%H%M).txt"
paso "Generando informe"
en_movil "" > "$R" 2>&1 << 'PHONE'
s(){ echo; echo "===== $1 ====="; }
s SISTEMA
for p in ro.product.marketname ro.product.mod_device ro.mi.os.version.incremental ro.build.version.release ro.build.version.security_patch ro.boot.verifiedbootstate ro.boot.flash.locked ro.miui.region persist.sys.locale; do echo "$p = $(getprop $p)"; done
s BATERIA; dumpsys battery | grep -E 'level|temperature|health|status|voltage'
dumpsys batterystats --charged 2>/dev/null | grep -m1 'Estimated battery capacity'
s MEMORIA; head -3 /proc/meminfo; grep -i SwapTotal /proc/meminfo; echo "RAM virtual (extm): $(getprop persist.sys.xring_extm.enable)"
s ALMACENAMIENTO; df -h /data | tail -1
s RED; echo "Operador: $(getprop gsm.operator.alpha) | SIM: $(getprop gsm.sim.operator.alpha) | Tipo: $(getprop gsm.network.type)"
dumpsys telephony.registry 2>/dev/null | grep -m1 -oE 'mChannelNumber=[0-9]+' 
echo "(EARFCN 6150-6449 = banda 20 / 0-599 = banda 1 / 1200-1949 = banda 3 / 2750-3449 = banda 7)"
s NFC_WALLET; dumpsys nfc 2>/dev/null | grep -m1 mState; echo "Pago por defecto: $(settings get secure nfc_payment_default_component)"
s GOOGLE; pm list packages | grep -cE 'com.google.android.gms$|com.android.vending$' | sed 's/^/Servicios Google + Play (2 = OK): /'
s PANTALLA; echo "Refresco máx: $(settings get system peak_refresh_rate) | Animaciones: $(settings get global window_animation_scale)"
s ARREGLO_NOTIFICACIONES
echo "WhatsApp en 'Bloquear apps': $(settings get system locked_apps | grep -c com.whatsapp) (1=sí)"
echo "WhatsApp en lista blanca:    $(settings get secure immobulus_mode_switch_restrict | grep -c com.whatsapp) (1=sí)"
echo "Rechazos del congelador a WhatsApp en el log: $(logcat -d 2>/dev/null | grep 'Greezer Denial' | grep -c whatsapp)"
s LLAMADAS
echo "Contactos con 'enviar al buzón de voz' (les sale 'no disponible'): $(content query --uri content://com.android.contacts/contacts --projection _id --where "send_to_voicemail=1" 2>/dev/null | grep -c Row)"
echo "Llamadas bloqueadas por el móvil (últimos 7 días): $(content query --uri content://call_log/calls --projection _id --where "type=6 AND date>$(( ($(date +%s)-604800)*1000 ))" 2>/dev/null | grep -c Row)"
s CALENDARIO
content query --uri content://com.android.calendar/calendars --projection account_type:calendar_displayName:visible 2>/dev/null
s APPS_INSTALADAS; pm list packages -3 | sed 's/package://' | sort
PHONE
linea "Guardado en ${R#$KIT_DIR/}"
pregunta "¿Abrirlo ahora?" && less "$R"
fin "Diagnóstico terminado."
