#!/bin/bash
# =====================================================================
#  10 — VOZ DE NAVEGACIÓN (Waze, etc.)  [añadido 6-dic-2026]
#  PROBLEMA: la ROM china NO trae motor de texto a voz. Waze (voces con
#  "nombres de calles") intenta hablar, baja la música y no dice nada.
#  Google Maps sí habla porque lleva su voz integrada.
#  SOLUCIÓN: instalar "Reconocimiento y síntesis de voz de Google"
#  (com.google.android.tts) desde Play Store y ponerlo por defecto.
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar
P=com.google.android.tts
if ! adb shell pm list packages $P | grep -q "package:$P$"; then
  warn "Falta el motor de voz de Google. Abro su ficha en Play Store: pulsa INSTALAR en el móvil."
  adb shell am start -a android.intent.action.VIEW -d "market://details?id=$P" -p com.android.vending >/dev/null
  read -rp "Cuando termine de instalarse, pulsa Enter..." _
fi
adb shell pm list packages $P | grep -q "package:$P$" || { err "Sigue sin estar instalado. Repite el paso."; exit 1; }
en_movil "P=$P" << 'PHONE'
settings put secure tts_default_synth $P
settings put secure tts_default_locale "$P:spa-ESP"
cmd appops set $P 10008 allow; cmd appops set $P RUN_ANY_IN_BACKGROUND allow; cmd appops set $P RUN_IN_BACKGROUND allow
cmd deviceidle whitelist +$P >/dev/null
echo "  · Motor de voz por defecto: $(settings get secure tts_default_synth) ($(settings get secure tts_default_locale))"
PHONE
ok "Motor de voz configurado."
info "ÚLTIMO PASO A MANO: Ajustes > Apps > 'Reconocimiento y síntesis de voz de Google' > Ahorro de batería >"
info "pulsa 'Ahorro de batería' y luego otra vez 'Sin restricciones' (así Xiaomi lo guarda de verdad)."
adb shell am start -S -n com.miui.securitycenter/com.miui.appmanager.ApplicationsDetailsActivity --es package_name $P --ei miui.intent.extra.USER_ID 0 >/dev/null 2>&1
info "En Waze: Ajustes > Voz y sonido > 'Usar sonido desde el teléfono' DESACTIVADO."
