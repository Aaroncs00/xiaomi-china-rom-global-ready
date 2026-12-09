#!/bin/bash
# =====================================================================
#  16 — AJUSTES EXTRA DE LA ROM CHINA (los que se notan en el día a día)
#  Cada ajuste se pregunta por separado (s/N) y se guarda el valor
#  original para poder revertirlo con 99_revertir.sh.
#   1. Reloj doble con la hora de China en la pantalla de inicio → solo hora local.
#   2. Doble pulsación de "bajar volumen" → abre la cámara y hace una foto → desactivar.
#   3. Rol de asistente del sistema → Google/Gemini (en la ROM china suele seguir en XiaoAI).
#   4. Fondo de la pantalla de bloqueo → quitar el carrusel chino de fondos (con anuncios).
#   5. Doble pulsación del botón de encendido → Google Wallet
#      (Ajustes solo ofrece Mi Pay, Alipay y WeChat; se usa el valor oculto launch_QAW_wallet).
#   6. Navegador predeterminado → el que elijas de los instalados (Chrome, Brave, Firefox...).
#  ✅ Probado (9-dic-2026) en Xiaomi 18 Pro y 18 Pro Max (versión china).
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar; guardar_estado_original
TZ_MOVIL=$(adb shell getprop persist.sys.timezone | tr -d '\r')
pregunta(){ read -rp "$1 (s/N) " r; [ "$r" = s ]; }
cambiar(){ # cambiar <ns> <clave> <valor>  → guarda el original y aplica
  local ant; ant=$(adb shell settings get "$1" "$2" | tr -d '\r')
  registrar "AJUSTE|$1|$2|$ant"; adb shell settings put "$1" "$2" "'$3'"
  echo "  · $2: $ant → $(adb shell settings get "$1" "$2" | tr -d '\r')"
}

echo; info "1) Reloj doble (dual_clock=$(adb shell settings get system auto_dual_clock | tr -d '\r'), ciudad de origen=$(adb shell settings get system resident_timezone | tr -d '\r'), zona del móvil=$TZ_MOVIL)"
if pregunta "   ¿Mostrar solo la hora local?"; then
  cambiar system auto_dual_clock 0; cambiar system resident_timezone "$TZ_MOVIL"
  warn "   Si el widget sigue mostrando dos relojes, reinicia el escritorio o el móvil."
fi

echo; info "2) Atajo de cámara con el volumen (volumekey_launch_camera=$(adb shell settings get system volumekey_launch_camera | tr -d '\r'); 0=desactivado)"
pregunta "   ¿Desactivar la foto con doble pulsación de bajar volumen?" && cambiar system volumekey_launch_camera 0

G=com.google.android.googlequicksearchbox
echo; info "3) Rol de asistente: $(adb shell cmd role get-role-holders android.app.role.ASSISTANT | tr -d '\r')"
if adb shell pm list packages $G | grep -q "package:$G$" && pregunta "   ¿Poner Google/Gemini como asistente del sistema?"; then
  registrar "ROL|ASSISTANT|$(adb shell cmd role get-role-holders android.app.role.ASSISTANT | tr -d '\r')"
  adb shell cmd role add-role-holder android.app.role.ASSISTANT $G 0
  echo "  · Asistente: $(adb shell cmd role get-role-holders android.app.role.ASSISTANT | tr -d '\r')"
fi

echo; info "4) Fondo de bloqueo: $(adb shell settings get system lock_wallpaper_provider_authority | tr -d '\r')"
pregunta "   ¿Quitar el carrusel chino de fondos (deja tu fondo fijo)?" && cambiar system lock_wallpaper_provider_authority com.miui.home.none_provider

echo; info "5) Doble pulsación del botón de encendido: $(adb shell settings get system double_click_power_key | tr -d '\r')"
if adb shell pm list packages com.google.android.apps.walletnfcrel | grep -q walletnfcrel && pregunta "   ¿Que abra Google Wallet?"; then
  cambiar system double_click_power_key launch_QAW_wallet
  cambiar secure double_tap_power_button_gesture_enabled 1
  cambiar secure double_tap_power_button_gesture 1
  info "   OJO: no elijas otra opción en Ajustes > Accesos directos por gestos, o se pierde. El guardian (opción 17, WALLET_DOBLE=1) lo mantiene."
fi

echo; info "6) Navegador predeterminado: $(adb shell cmd role get-role-holders android.app.role.BROWSER | tr -d '\r')"
NAVS=""; for b in com.android.chrome com.brave.browser org.mozilla.firefox com.microsoft.emmx com.opera.browser com.duckduckgo.mobile.android com.vivaldi.browser; do
  adb shell pm list packages $b | grep -q "package:$b$" && NAVS="$NAVS $b"; done
if [ -n "$NAVS" ]; then
  echo "   Instalados:"; i=0; for b in $NAVS; do i=$((i+1)); echo "     $i) $b"; done
  read -rp "   Número del navegador a usar (Enter = no cambiar): " n
  if [ -n "$n" ]; then B=$(echo $NAVS | tr ' ' '\n' | sed -n "${n}p")
    [ -n "$B" ] && { registrar "ROL|BROWSER|$(adb shell cmd role get-role-holders android.app.role.BROWSER | tr -d '\r')"
      adb shell cmd role add-role-holder android.app.role.BROWSER $B 0
      echo "  · Navegador: $(adb shell cmd role get-role-holders android.app.role.BROWSER | tr -d '\r')"; }
  fi
else echo "   No hay otro navegador instalado (Chrome, Brave, Firefox...): se deja el de Xiaomi."; fi
echo; ok "Hecho. Todo se puede deshacer con la opción 99."
