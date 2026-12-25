#!/bin/bash
# =====================================================================
#  12 — GESTIONAR APPS
#   1) Buscar el nombre de paquete de una app (ej: insta)
#   2) Silenciar una app (bloquea sus notificaciones y que vuelva a pedirlas)
#   3) Volver a permitir sus notificaciones
#   4) Proteger una app del congelador (la añade a la opción 4 y la aplica)
#   5) Silenciar de golpe las apps de config/apps_silenciar.txt
#  También por argumentos: bash 12_gestionar_apps.sh buscar|silenciar|permitir|proteger|lista [paquete]
#  Reversible con la opción 99.
# =====================================================================
# MENU: HERRAMIENTAS | Gestionar apps | buscar · silenciar · proteger
cd "$(dirname "$0")"; source lib/comun.sh
titulo 12 "Gestionar apps" "Buscar, silenciar o proteger apps concretas."; conectar; guardar_estado_original
silenciar(){ for p in "$@"; do
  adb shell "pm revoke $p android.permission.POST_NOTIFICATIONS; pm set-permission-flags $p android.permission.POST_NOTIFICATIONS user-set user-fixed; cmd appops set $p POST_NOTIFICATION ignore" 2>/dev/null
  registrar "SILENCIO|$p"; linea "$p → silenciada"; done; }
A=$1; P=$2
if [ -z "$A" ]; then
  echo; echo "      1) Buscar app   2) Silenciar   3) Permitir   4) Proteger   5) Silenciar lista"
  read -rp "    Acción: " A
  case $A in 1) A=buscar;; 2) A=silenciar;; 3) A=permitir;; 4) A=proteger;; 5) A=lista;; esac
  case $A in buscar) read -rp "    Texto a buscar: " P;; silenciar|permitir|proteger) read -rp "    Paquete (usa 1 para buscarlo): " P;; esac
fi
case "$A" in
  buscar) paso "Apps que contienen «$P»"; adb shell pm list packages | sed 's/package:/    · /' | grep -i "$P" || warn "Nada encontrado";;
  silenciar) paso "Silenciar"; silenciar "$P";;
  permitir) paso "Permitir"; adb shell "pm clear-permission-flags $P android.permission.POST_NOTIFICATIONS user-fixed; pm grant $P android.permission.POST_NOTIFICATIONS; cmd appops set $P POST_NOTIFICATION allow"; linea "$P → notificaciones permitidas";;
  proteger|prioridad) echo "$P" >> config/apps_prioritarias.txt; linea "Añadida a config/apps_prioritarias.txt"; bash 04_notificaciones_llamadas.sh; exit;;
  lista) APPS=$(solo_instaladas "$(leer_lista config/apps_silenciar.txt)")
    [ -z "$APPS" ] && { warn "config/apps_silenciar.txt está vacío o ninguna está instalada. Edítalo primero."; exit 0; }
    paso "Silenciar config/apps_silenciar.txt"; linea "$APPS"
    pregunta "¿Continuar?" && silenciar $APPS
    info "Las notificaciones de reproducción (Spotify, YouTube Music...) siguen funcionando.";;
  *) err "Acción no válida"; exit 1;;
esac
fin "Hecho."
