#!/bin/bash
# =====================================================================
#  12 — GEMINI COMO ASISTENTE (mantener pulsado el botón de encendido)
#  PROBLEMA: en la ROM china, HyperOS vuelve a poner XiaoAI como asistente
#  en CADA arranque (voice_interaction_service y power_button_long_press).
#  SOLUCIÓN: 1) este script lo aplica ya (ajustes + rol de asistente);
#            2) el GUARDIAN (opción 17, GEMINI=1) lo vuelve a aplicar
#               tras cada reinicio. (Antes: macro de MacroDroid.)
#  NOTA: hay que abrir la app Google una vez antes, o HyperOS lo rechaza.
#  LIMITACIONES CONOCIDAS (ROM china, sin root):
#   - El botón de IA solo admite: nada / memoria IA / silencio. Gemini NO.
#   - "Hey Google" aparece como "no disponible en este dispositivo".
#   - El valor 'launch_gemini' existe pero no hace nada: usar el de abajo.
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar
G=com.google.android.googlequicksearchbox
adb shell pm list packages $G | grep -q "package:$G$" || { err "Falta la app de Google. Instálala desde Play Store (y Gemini)."; exit 1; }
VIS="$G/com.google.android.voiceinteraction.GsaVoiceInteractionService"
VRS="$G/com.google.android.voicesearch.serviceapi.GoogleRecognitionService"
info "Guardando valores actuales (para revertir)..."
for k in "secure voice_interaction_service" "secure voice_recognition_service" "secure assistant" "global power_button_long_press" "system long_press_power_key"; do
  registrar "ASISTENTE_ORIGINAL|$k|$(adb shell settings get $k)"
done
en_movil "VIS='$VIS' VRS='$VRS'" << 'PHONE'
settings put secure voice_interaction_service "$VIS"
settings put secure voice_recognition_service "$VRS"
settings put secure assistant "$VIS"
settings put global power_button_long_press 5
settings put system long_press_power_key launch_google_search
echo "  · Asistente: $(settings get secure voice_interaction_service)"
echo "  · Pulsación larga encendido: $(settings get global power_button_long_press) / $(settings get system long_press_power_key)"
cmd role add-role-holder android.app.role.ASSISTANT com.google.android.googlequicksearchbox 0 2>/dev/null
echo "  · Rol de asistente: $(cmd role get-role-holders android.app.role.ASSISTANT)"
PHONE
M=com.arlosoft.macrodroid   # compatibilidad: si aún usas MacroDroid, se le dan los permisos
if adb shell pm list packages $M | grep -q "package:$M$"; then
  adb shell pm grant $M android.permission.WRITE_SECURE_SETTINGS && ok "MacroDroid: permiso WRITE_SECURE_SETTINGS concedido"
  adb shell cmd appops set $M WRITE_SETTINGS allow; adb shell cmd appops set $M 10008 allow
fi
ok "Gemini activo: mantén pulsado el botón de encendido."
info "Para que sobreviva a los reinicios: instala el guardian (opción 17, guardian/GUIA_GUARDIAN.md)."
