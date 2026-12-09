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
  12) Voz de navegación (Waze habla)  ...... motor de voz de Google
  13) Protección automática de avisos ...... MacroDroid + Shizuku (ver GUIA_MACRODROID.md)
  14) Gemini como asistente (botón de encendido)
  15) Google Wallet como app de pago NFC
  17) Guardian: sustituto gratuito de MacroDroid (Termux + Shizuku)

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
  case $o in
    1) bash 01_diagnostico.sh;; 2) bash 02_arreglar_notificaciones.sh;; 3) bash 04_limitar_apps_chinas.sh;;
    4) bash 05_optimizar_sistema.sh;; 5) bash 06_silenciar_apps.sh;; 6) bash 08_calendario_google.sh;;
    7) bash 03_comprobar_notificaciones.sh;; 8) bash 09_comprobar_red_volte.sh;; 9) bash 07_notificaciones_app.sh;;
    10) for s in 01_diagnostico 02_arreglar_notificaciones 04_limitar_apps_chinas 05_optimizar_sistema 06_silenciar_apps 08_calendario_google; do echo; echo "════ $s ════"; bash $s.sh < /dev/tty; done;;
    12) bash 10_voz_navegacion.sh;; 13) bash 11_proteger_avisos_auto.sh;; 14) bash 12_gemini_asistente.sh;; 15) bash 13_wallet_nfc.sh;; 17) bash 15_guardian.sh;;
    99) bash 99_revertir.sh;; 0) exit 0;; *) echo "Opción no válida";;
  esac
  echo; read -rp "Pulsa Enter para volver al menú..." _
done
