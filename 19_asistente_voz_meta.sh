#!/bin/bash
# =====================================================================
#  19 — ASISTENTE DE VOZ META COMPATIBLE CON WHATSAPP
#  Para gafas Meta Ray-Ban / Oakley Meta (o cualquier asistente que llame por voz).
#  Síntoma: «Oye Meta, llama a X» llama por WhatsApp, pero nadie te oye hasta que
#           desbloqueas el móvil y abres WhatsApp. Las llamadas normales sí van.
#  Causa:   Android no deja a WhatsApp abrir su pantalla de llamada en segundo plano
#           ("Background activity launch blocked") y, sin pantalla delante, le corta el micro.
#  Arreglo: exención de sistema para que WhatsApp (y Meta AI) puedan abrirse en segundo
#           plano + permisos de llamada y micrófono para Meta AI. Funciona con el móvil bloqueado.
#  Se guarda el valor original de cada permiso: se deshace con 99_revertir.sh.
#  ✅ Probado (25-dic-2026) en Xiaomi 18 Pro Max (versión china) con gafas Ray-Ban Meta.
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar; guardar_estado_original
pregunta(){ read -rp "$1 (s/N) " r; [ "$r" = s ]; }
instalada(){ adb shell pm list packages "$1" | tr -d '\r' | grep -q "^package:$1$"; }
permitir(){ # permitir <paquete> <operación> → guarda el modo original y pone allow
  local ant; ant=$(adb shell cmd appops get "$1" "$2" | tr -d '\r' | sed -n "s/^$2: \([a-z]*\).*/\1/p" | tail -1)
  registrar "APPOP|$1|$2|${ant:-default}"; adb shell cmd appops set "$1" "$2" allow
  echo "  · $1 → $2: ${ant:-default} → allow"
}
EXENTO=SYSTEM_EXEMPT_FROM_ACTIVITY_BG_START_RESTRICTION

instalada com.whatsapp || { warn "WhatsApp no está instalado: no hay nada que arreglar."; exit 0; }
info "WhatsApp: $(adb shell cmd appops get com.whatsapp $EXENTO | tr -d '\r' | head -1)"
pregunta "¿Permitir que WhatsApp abra su pantalla de llamada en segundo plano?" || exit 0
permitir com.whatsapp $EXENTO

if instalada com.facebook.stella; then
  echo; info "Meta AI (app de las gafas) detectada."
  for op in $EXENTO CALL_PHONE ANSWER_PHONE_CALLS RECORD_AUDIO; do permitir com.facebook.stella $op; done
  adb shell cmd appops set com.facebook.stella RUN_ANY_IN_BACKGROUND allow
  info "Para que HyperOS no congele Meta AI, añade com.facebook.stella a PROTEGER en guardian/guardian.conf (opción 17)."
fi
echo; ok "Hecho. Prueba con el móvil bloqueado: «Oye Meta, llama a … por WhatsApp»."
info "Si alguna vez falla en plena llamada: toca la notificación de llamada de WhatsApp y el micro se activa."
