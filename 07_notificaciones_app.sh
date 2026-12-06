#!/bin/bash
# =====================================================================
#  07 — GESTIONAR UNA APP CONCRETA
#   buscar   <texto>    → encuentra el nombre de paquete (ej: buscar insta)
#   silenciar <paquete> → bloquea sus notificaciones
#   permitir  <paquete> → vuelve a permitir sus notificaciones
#   prioridad <paquete> → la protege del congelador (como el script 02)
#  Sin argumentos, pregunta.
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar
A=$1; P=$2
[ -z "$A" ] && { echo "Acción: buscar / silenciar / permitir / prioridad"; read -rp "> " A; read -rp "Paquete o texto: " P; }
case "$A" in
  buscar) adb shell pm list packages | sed 's/package://' | grep -i "$P" || warn "Nada encontrado";;
  silenciar) adb shell "pm revoke $P android.permission.POST_NOTIFICATIONS; pm set-permission-flags $P android.permission.POST_NOTIFICATIONS user-set user-fixed; cmd appops set $P POST_NOTIFICATION ignore"; registrar "SILENCIO|$P"; ok "Silenciada: $P";;
  permitir) adb shell "pm clear-permission-flags $P android.permission.POST_NOTIFICATIONS user-fixed; pm grant $P android.permission.POST_NOTIFICATIONS; cmd appops set $P POST_NOTIFICATION allow"; ok "Permitida: $P";;
  prioridad) echo "$P" >> config/apps_prioritarias.txt; ok "Añadida a config/apps_prioritarias.txt. Aplicando..."; bash 02_arreglar_notificaciones.sh;;
  *) err "Acción no válida";;
esac
