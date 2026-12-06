#!/bin/bash
# =====================================================================
#  03 — COMPROBAR SI EL CONGELADOR SIGUE BLOQUEANDO NOTIFICACIONES (solo LEE)
#  Cómo usarlo:
#   1. Ejecútalo y elige "limpiar registro".
#   2. Bloquea el móvil, espera 2 min y pide que te escriban por WhatsApp.
#   3. Ejecútalo otra vez y elige "analizar".
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar
APPS=$(solo_instaladas "$(leer_lista config/apps_prioritarias.txt)")
echo "1) Limpiar registro (antes de la prueba)"; echo "2) Analizar (después de la prueba)"
read -rp "Opción: " o
if [ "$o" = "1" ]; then adb shell logcat -c; ok "Registro limpio. Bloquea el móvil, espera 2 min, que te escriban y vuelve a ejecutar con la opción 2."; exit 0; fi
en_movil "APPS='$APPS'" << 'PHONE'
L=$(logcat -d 2>/dev/null)
mal=0
for p in $APPS; do
  d=$(echo "$L" | grep 'Greezer Denial' | grep -c "pkg=$p ")
  c=$(echo "$L" | grep 'result=CANCELLED' | grep -c "pkg=$p ")
  st=$(dumpsys package $p 2>/dev/null | grep -m1 -oE 'stopped=[a-z]+')
  printf "%-45s rechazos=%-3s cancelados=%-3s %s\n" "$p" "$d" "$c" "$st"
  [ "$d" -gt 0 ] || [ "$c" -gt 0 ] || [ "$st" = "stopped=true" ] && mal=1
done
echo
[ $mal = 1 ] && echo "⚠️  Hay bloqueos o apps detenidas → ejecuta 02_arreglar_notificaciones.sh y abre las apps detenidas." || echo "✅ Ningún bloqueo: las notificaciones llegan correctamente."
PHONE
