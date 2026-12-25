#!/bin/bash
# =====================================================================
#  08 — ASISTENTES DE VOZ: GEMINI · META COMPATIBLE CON WHATSAPP
#
#  1. GEMINI con el botón de encendido (mantener pulsado)
#     Problema: HyperOS China vuelve a poner XiaoAI como asistente en cada
#     arranque. Se fija aquí (ajustes + rol de asistente) y el guardian
#     (opción 7, GEMINI=1) lo repite tras cada reinicio.
#     Antes: abre la app Google una vez, o HyperOS lo rechaza.
#     Límites sin root: el botón de IA no admite Gemini y "Hey Google"
#     sale como "no disponible" (la ROM china no trae los módulos).
#
#  2. META AI COMPATIBLE CON WHATSAPP (gafas Ray-Ban / Oakley Meta)
#     Síntoma: «Oye Meta, llama a X» llama por WhatsApp, pero nadie te oye
#     hasta que desbloqueas y abres WhatsApp. Las llamadas normales sí van.
#     Causa: Android no deja a WhatsApp abrir su pantalla de llamada en
#     segundo plano ("Background activity launch blocked") y le corta el micro.
#     Arreglo: exención de sistema para WhatsApp (y Meta AI) + permisos de
#     llamada y micrófono para Meta AI. Funciona con el móvil bloqueado.
#
#  Se guarda el valor original de todo: se deshace con la opción 99.
#  ✅ Probado (dic-2026) en Xiaomi 18 Pro y 18 Pro Max (versión china).
# =====================================================================
# MENU: GOOGLE | Asistentes de voz | Gemini · Meta con WhatsApp
cd "$(dirname "$0")"; source lib/comun.sh
titulo 8 "Asistentes de voz" "Gemini en el botón de encendido y llamadas de WhatsApp desde las gafas Meta."; conectar

G=com.google.android.googlequicksearchbox
paso "Gemini como asistente (mantener pulsado el botón de encendido)"
linea "Ahora: $(adb shell settings get secure voice_interaction_service | tr -d '\r' | cut -d/ -f1)"
if ! instalada $G; then warn "Falta la app de Google: instálala desde Play Store (y Gemini)."
elif pregunta "¿Poner Gemini como asistente?"; then
  VIS="$G/com.google.android.voiceinteraction.GsaVoiceInteractionService"
  VRS="$G/com.google.android.voicesearch.serviceapi.GoogleRecognitionService"
  for k in "secure voice_interaction_service" "secure voice_recognition_service" "secure assistant" "global power_button_long_press" "system long_press_power_key"; do
    registrar "ASISTENTE_ORIGINAL|$k|$(adb shell settings get $k | tr -d '\r')"
  done
  registrar "ROL|ASSISTANT|$(adb shell cmd role get-role-holders android.app.role.ASSISTANT | tr -d '\r')"
  en_movil "VIS='$VIS' VRS='$VRS' G='$G'" << 'PHONE'
settings put secure voice_interaction_service "$VIS"
settings put secure voice_recognition_service "$VRS"
settings put secure assistant "$VIS"
settings put global power_button_long_press 5
settings put system long_press_power_key launch_google_search
cmd role add-role-holder android.app.role.ASSISTANT $G 0 2>/dev/null
echo "    · Asistente: $(settings get secure voice_interaction_service | cut -d/ -f1)"
echo "    · Pulsación larga del encendido: $(settings get system long_press_power_key)"
PHONE
  info "Para que sobreviva a los reinicios: guardian (opción 7) con GEMINI=1."
fi

EX=SYSTEM_EXEMPT_FROM_ACTIVITY_BG_START_RESTRICTION
paso "Meta AI compatible con WhatsApp (llamar por voz con el móvil bloqueado)"
if ! instalada com.whatsapp; then linea "WhatsApp no está instalado: se omite."
else
  linea "WhatsApp: $(adb shell cmd appops get com.whatsapp $EX | tr -d '\r' | head -1)"
  if pregunta "¿Permitir que WhatsApp abra su pantalla de llamada en segundo plano?"; then
    permitir com.whatsapp $EX
    if instalada com.facebook.stella; then
      for op in $EX CALL_PHONE ANSWER_PHONE_CALLS RECORD_AUDIO; do permitir com.facebook.stella $op; done
      adb shell cmd appops set com.facebook.stella RUN_ANY_IN_BACKGROUND allow
      info "Añade com.facebook.stella a PROTEGER en guardian/guardian.conf para que HyperOS no la congele."
    fi
    linea "Prueba con el móvil bloqueado: «Oye Meta, llama a … por WhatsApp»."
    linea "Si alguna vez falla a mitad de llamada: toca la notificación de la llamada."
  fi
fi
fin "Asistentes de voz listos."
