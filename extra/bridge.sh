#!/bin/bash
LAB="$HOME/xiaomi-lab"
IN="$LAB/inbox"; OUT="$LAB/outbox"; DONE="$LAB/done"; BK="$LAB/backups"
mkdir -p "$IN" "$OUT" "$DONE" "$BK"
command -v adb >/dev/null || { echo "Falta adb"; exit 1; }
adb start-server >/dev/null 2>&1
echo "Puente activo en $LAB  (Ctrl+C para parar)"
while true; do
  { date '+%F %T'; adb devices -l | sed '1d'; } > "$LAB/status.txt" 2>&1
  for f in "$IN"/*.sh; do
    [ -e "$f" ] || continue
    name=$(basename "$f" .sh); sleep 0.5
    echo "[$(date '+%T')] Ejecutando $name en el móvil..."
    { echo "### $name  $(date '+%F %T')"; adb shell sh -s < "$f"; echo "### exit=$?"; } > "$OUT/$name.tmp" 2>&1
    mv "$OUT/$name.tmp" "$OUT/$name.out"; mv "$f" "$DONE/"
    echo "[$(date '+%T')] Hecho: outbox/$name.out"
  done
  sleep 1
done
