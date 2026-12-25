#!/bin/bash
# =====================================================================
#  11 — AJUSTES DE HYPEROS CHINA (los que se notan en el día a día)
#  Cada ajuste se pregunta por separado (s/N) y se guarda el valor
#  original para poder revertirlo con la opción 99.
#   1. Reloj doble con la hora de China en la pantalla de inicio → solo hora local.
#   2. Doble pulsación de "bajar volumen" → abre la cámara y hace una foto → desactivar.
#   3. Fondo de la pantalla de bloqueo → quitar el carrusel chino de fondos (con anuncios).
#   4. Navegador predeterminado → el que elijas de los instalados (Chrome, Brave, Firefox...).
#  (El asistente está en la opción 8 y la doble pulsación para Wallet en la 9.)
#  ✅ Probado (9-dic-2026) en Xiaomi 18 Pro y 18 Pro Max (versión china).
# =====================================================================
# MENU: GOOGLE | Ajustes de HyperOS | reloj, cámara, fondo, navegador
cd "$(dirname "$0")"; source lib/comun.sh
titulo 11 "Ajustes de HyperOS" "Pequeñas molestias de la ROM china, una a una."; conectar; guardar_estado_original
TZ_MOVIL=$(adb shell getprop persist.sys.timezone | tr -d '\r')
g(){ adb shell settings get "$1" "$2" | tr -d '\r'; }

paso "Reloj doble con la hora de China"
linea "Ahora: reloj doble=$(g system auto_dual_clock) · ciudad de origen=$(g system resident_timezone) · zona del móvil=$TZ_MOVIL"
if pregunta "¿Mostrar solo la hora local?"; then
  cambiar system auto_dual_clock 0; cambiar system resident_timezone "$TZ_MOVIL"
  linea "Si el widget sigue con dos relojes, reinicia el escritorio o el móvil."
fi

paso "Foto con doble pulsación de bajar volumen"
linea "Ahora: $(g system volumekey_launch_camera) (0 = desactivado)"
pregunta "¿Desactivarla?" && cambiar system volumekey_launch_camera 0

paso "Fondo de la pantalla de bloqueo"
linea "Ahora: $(g system lock_wallpaper_provider_authority)"
pregunta "¿Quitar el carrusel chino de fondos (deja tu fondo fijo)?" && cambiar system lock_wallpaper_provider_authority com.miui.home.none_provider

paso "Navegador predeterminado"
linea "Ahora: $(adb shell cmd role get-role-holders android.app.role.BROWSER | tr -d '\r')"
NAVS=""; for b in com.android.chrome com.brave.browser org.mozilla.firefox com.microsoft.emmx com.opera.browser com.duckduckgo.mobile.android com.vivaldi.browser; do
  instalada $b && NAVS="$NAVS $b"; done
if [ -n "$NAVS" ]; then
  i=0; for b in $NAVS; do i=$((i+1)); echo "      $i) $b"; done
  read -rp "    Número del navegador (Enter = no cambiar): " n
  case $n in ""|*[!0-9]*) B="";; *) B=$(echo $NAVS | tr ' ' '\n' | sed -n "${n}p");; esac
  if [ -n "$B" ]; then
    registrar "ROL|BROWSER|$(adb shell cmd role get-role-holders android.app.role.BROWSER | tr -d '\r')"
    adb shell cmd role add-role-holder android.app.role.BROWSER $B 0
    linea "Navegador: $(adb shell cmd role get-role-holders android.app.role.BROWSER | tr -d '\r')"
  fi
else linea "No hay otro navegador instalado (Chrome, Brave, Firefox...): se deja el de Xiaomi."; fi
fin "Ajustes revisados. Todo se deshace con la opción 99."
