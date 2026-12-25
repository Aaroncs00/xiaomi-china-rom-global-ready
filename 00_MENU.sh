#!/bin/bash
# =====================================================================
#  KIT XIAOMI ROM CHINA — MENÚ PRINCIPAL          bash 00_MENU.sh
#  El menú se genera solo: cada script declara una línea
#     # MENU: GRUPO | texto | nota
#  y el número de la opción es el del archivo (4 → 04_*.sh).
#  ¿Scripts propios? Crea 13_loquesea.sh con su línea MENU y aparecerá
#  en «Mis scripts» (cualquier grupo que no sea de los cuatro de abajo).
# =====================================================================
cd "$(dirname "$0")"
TODO="01 04 05 06"   # opción 0: puesta a punto completa, en este orden
GRUPOS="REVISAR:🔍 REVISAR
PUESTA:⚙️  PUESTA A PUNTO          en orden · 0 = todo
GOOGLE:🟢 GOOGLE Y DÍA A DÍA
HERRAMIENTAS:🧰 HERRAMIENTAS"

B=$'\033[1m'; D=$'\033[2m'; C=$'\033[1;36m'; N=$'\033[0m'
trim(){ local v="$*"; v="${v#"${v%%[![:space:]]*}"}"; printf %s "${v%"${v##*[![:space:]]}"}"; }

movil(){
  command -v adb >/dev/null || { echo "⚠️  falta adb"; return; }
  local s m v; s=$(adb devices 2>/dev/null | awk 'NR>1 && $2=="device"{print $1; exit}')
  [ -z "$s" ] && { echo "🔌 sin móvil conectado"; return; }
  m=$(adb -s "$s" shell getprop ro.product.marketname | tr -d '\r')
  v=$(adb -s "$s" shell getprop ro.mi.os.version.incremental | tr -d '\r' | cut -d. -f1-3)
  echo "📱 ${m:-Android} · HyperOS ${v#OS} · conectado"
}

item(){ # item <nº> <texto> [nota]
  local t="$2" pad
  if [ -n "$3" ]; then   # longitud en caracteres (sin bytes de continuación UTF-8)
    pad=$((42 - $(printf %s "$t" | LC_ALL=C tr -d '\200-\277' | wc -c))); [ $pad -lt 2 ] && pad=2
    printf "  ${B}%3s${N}  %s ${D}%s %s${N}\n" "$1" "$t" "$(printf "%${pad}s" | tr ' ' '.')" "$3"
  else printf "  ${B}%3s${N}  %s\n" "$1" "$t"; fi
}

pintar(){
  local f g t nota n lista="" conocidos="" clave titulo
  for f in [0-9][0-9]_*.sh; do
    IFS='|' read -r g t nota <<< "$(sed -n 's/^# MENU: *//p' "$f" | head -1)"
    [ -z "$t" ] && continue
    lista="$lista$(trim "$g")|$((10#${f%%_*}))|$(trim "$t")|$(trim "$nota")"$'\n'
  done
  clear
  printf " ${C}╭──────────────────────────────────────────────────────╮${N}\n"
  printf "   ${B}KIT XIAOMI · ROM CHINA${N}\n   ${D}%s${N}\n" "$(movil)"
  printf " ${C}╰──────────────────────────────────────────────────────╯${N}\n"
  while IFS=: read -r clave titulo; do
    conocidos="$conocidos $clave"
    printf "\n  ${B}%s${N}\n" "$titulo"
    echo "$lista" | awk -F'|' -v g="$clave" '$1==g' | while IFS='|' read -r _ n t nota; do item "$n" "$t" "$nota"; done
  done <<< "$GRUPOS"
  local mios; mios=$(echo "$lista" | awk -F'|' -v k="$conocidos" 'BEGIN{split(k,a," ");for(i in a)x[a[i]]=1} NF>2 && !($1 in x)')
  if [ -n "$mios" ]; then printf "\n  ${B}🔒 MIS SCRIPTS${N}\n"
    echo "$mios" | while IFS='|' read -r _ n t nota; do item "$n" "$t" "$nota"; done; fi
  printf "\n  ${B}%3s${N}  Salir\n\n" q
}

while true; do
  pintar
  read -rp " Opción: " o; echo
  case $o in
    q|Q|s|S|salir) exit 0;;
    0) for n in $TODO; do s=$(ls ${n}_*.sh); bash "$s" < /dev/tty || break; done;;
    *[!0-9]*|"") echo " Opción no válida";;
    *) s=$(ls "$(printf %02d "$((10#$o))")"_*.sh 2>/dev/null | head -1)
       [ -n "$s" ] && bash "$s" || echo " Opción no válida";;
  esac
  echo; read -rp " ↩  Enter para volver al menú " _
done
