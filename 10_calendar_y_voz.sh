#!/bin/bash
# =====================================================================
#  10 — GOOGLE CALENDAR · VOZ DE NAVEGACIÓN
#  1. Google Calendar en el calendario de Xiaomi (y en la tarjeta "Próximos
#     eventos" de la pantalla trasera). En la ROM china suele fallar la
#     primera sincronización: se le da prioridad, se muestran los calendarios
#     y puedes hacer visible cualquiera (ej: "Festivos en España").
#     El calendario lunar/festivos chinos se quitan a mano en Calendario > Ajustes.
#  2. Voz de navegación (Waze y similares). La ROM china NO trae motor de
#     texto a voz: Waze baja la música y no dice nada (Google Maps sí habla,
#     lleva su voz). Se instala y fija el motor de voz de Google.
# =====================================================================
# MENU: GOOGLE | Calendar y voz de navegación | Xiaomi · Waze
cd "$(dirname "$0")"; source lib/comun.sh
titulo 10 "Calendar y voz de navegación" "Eventos de Google en el calendario de Xiaomi y Waze hablando."; conectar

paso "Google Calendar en el calendario de Xiaomi"
C=com.google.android.calendar
if ! instalada $C; then linea "Google Calendar no está instalado: se omite."
elif pregunta "¿Revisar y sincronizar Google Calendar?"; then
  adb shell "cmd appops set $C 10008 allow; cmd appops set $C RUN_ANY_IN_BACKGROUND allow" 2>/dev/null
  linea "Calendarios (visible=1 → se ve en Xiaomi y en la pantalla trasera):"
  adb shell content query --uri content://com.android.calendar/calendars --projection _id:account_type:calendar_displayName:visible 2>/dev/null | sed 's/^Row: [0-9]* /      /'
  read -rp "    _id del calendario a hacer visible (Enter = ninguno): " id
  if [ -n "$id" ]; then
    adb shell content update --uri content://com.android.calendar/calendars --bind visible:i:1 --bind sync_events:i:1 --where "_id=$id"
    registrar "CALVISIBLE|$id"; linea "Calendario $id visible."
  fi
  adb shell am start -a android.settings.SYNC_SETTINGS >/dev/null
  a_mano "Cuentas (ya abierto) > Google > tu cuenta > Calendario > «Sincronizar ahora»"
fi

paso "Voz de navegación (motor de voz de Google)"
P=com.google.android.tts
linea "Ahora: $(adb shell settings get secure tts_default_synth | tr -d '\r')"
if pregunta "¿Configurar la voz de navegación?"; then
  if ! instalada $P; then
    linea "Falta el motor de voz de Google: abro su ficha en Play Store, pulsa INSTALAR."
    adb shell am start -a android.intent.action.VIEW -d "market://details?id=$P" -p com.android.vending >/dev/null
    read -rp "    Cuando termine de instalarse, pulsa Enter... " _
  fi
  if instalada $P; then
    en_movil "P=$P" << 'PHONE'
settings put secure tts_default_synth $P
settings put secure tts_default_locale "$P:spa-ESP"
cmd appops set $P 10008 allow; cmd appops set $P RUN_ANY_IN_BACKGROUND allow; cmd appops set $P RUN_IN_BACKGROUND allow
cmd deviceidle whitelist +$P >/dev/null
echo "    · Motor de voz: $(settings get secure tts_default_synth) ($(settings get secure tts_default_locale | cut -d: -f2))"
PHONE
    adb shell am start -S -n com.miui.securitycenter/com.miui.appmanager.ApplicationsDetailsActivity --es package_name $P --ei miui.intent.extra.USER_ID 0 >/dev/null 2>&1
    a_mano "Ahorro de batería (ya abierto): pulsa otra opción y luego «Sin restricciones», así Xiaomi lo guarda" "Waze: Ajustes > Voz y sonido > «Usar sonido desde el teléfono» DESACTIVADO"
  else err "Sigue sin estar instalado. Repite este paso."; fi
fi
fin "Calendar y voz revisados."
