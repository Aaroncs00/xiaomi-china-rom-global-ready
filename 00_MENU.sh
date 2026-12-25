#!/bin/bash
# =====================================================================
#  KIT XIAOMI ROM CHINA — MENÚ PRINCIPAL
#  Ejecuta:  bash 00_MENU.sh
# =====================================================================
cd "$(dirname "$0")"
while true; do
  clear
  cat << 'M'
 ╔══════════════════════════════════════════════════════╗
 ║        KIT XIAOMI ROM CHINA — Menú principal         ║
 ╚══════════════════════════════════════════════════════╝
  CONFIGURACIÓN INICIAL (en este orden)
   1) Diagnóstico general .................. (solo lee)
   2) Arreglar notificaciones/llamadas ..... ⭐ el más importante
   3) Limitar apps chinas
   4) Optimizar (animaciones, privacidad)
   5) Silenciar apps (config/apps_silenciar.txt)
   6) Sincronizar Google Calendar con Xiaomi
  12) Voz de navegación (Waze habla) ....... motor de voz de Google
  14) Gemini como asistente (botón de encendido)
  15) Google Wallet como app de pago NFC
  17) Guardian ............................. ⭐ mantiene todo tras reiniciar (Termux + Shizuku, gratis)
  18) Ajustes extra: reloj doble, foto con volumen, Wallet con doble pulsación, navegador...
  19) Asistente de voz Meta compatible con WhatsApp (gafas: «Oye Meta, llama a…»)

  ANTIGUO
  13) Protección con MacroDroid ............ sustituido por el Guardian (17)

  COMPROBACIONES
   7) Comprobar notificaciones (prueba con móvil bloqueado)
   8) Comprobar VoLTE / banda (durante una llamada)

  UTILIDADES
   9) Gestionar una app (buscar / silenciar / permitir / prioridad)
  10) TODO DE GOLPE (1 → 2 → 3 → 4 → 5 → 6)
  99) Revertir todos los cambios en este móvil
   0) Salir
M
  read -rp " Opción: " o; echo
  # El número de cada opción es el del script: 3 → 03_*.sh, 17 → 17_*.sh
  case $o in
    0) exit 0;;
    10) for n in 01 02 03 04 05 06; do s=$(ls ${n}_*.sh); echo; echo "════ $s ════"; bash "$s" < /dev/tty; done;;
    *[!0-9]*|"") echo "Opción no válida";;
    *) s=$(ls "$(printf %02d "$((10#$o))")"_*.sh 2>/dev/null | head -1)
       [ -n "$s" ] && bash "$s" || echo "Opción no válida";;
  esac
  echo; read -rp "Pulsa Enter para volver al menú..." _
done
