#!/data/data/com.termux/files/usr/bin/bash
# Configura Termux para lanzar el guardian al arrancar (vía rish de Shizuku).
# Uso (dentro de Termux):  bash ~/storage/downloads/guardian/instalar_en_termux.sh
set -e
D=~/storage/downloads
R=""; for c in "$D/rish" "$D/Shizuku" "$D" ~/storage/shared/Shizuku ~/storage/shared/rish; do [ -f "$c/rish" ] && [ -f "$c/rish_shizuku.dex" ] && { R=$c; break; }; done
[ -z "$R" ] && { echo "❌ No encuentro rish. En Shizuku: 'Usar Shizuku en apps de terminal' > Exportar a Download/rish"; exit 1; }
mkdir -p ~/bin ~/.termux/boot
rm -f ~/bin/rish ~/bin/rish_shizuku.dex; cp "$R/rish" "$R/rish_shizuku.dex" ~/bin/
sed -i 's/PKG/com.termux/g' ~/bin/rish; chmod 700 ~/bin/rish; chmod 400 ~/bin/rish_shizuku.dex
cat > ~/.termux/boot/guardian << 'X'
#!/data/data/com.termux/files/usr/bin/sh
# Vigilante del guardian: se lanza al encender el móvil y NO se rinde nunca.
#  - Si el guardian no está activo, lo arranca (en cuanto Shizuku esté disponible).
#  - Si Shizuku no está (p. ej. reinicio fuera de una WiFi de confianza), reintenta cada
#    minuto la primera hora y luego cada 5 min. Si lleva 10 min sin Shizuku, ABRE la app
#    Shizuku en pantalla para que pulses "Iniciar" (y lo repite cada hora como máximo).
#  - Con el guardian ya activo, lo comprueba cada 5 min y lo relanza si se cayó.
# Solo coge el "wake lock" mientras arranca, para no gastar batería.
LOG=~/vigilante.log; N=0; SIN_SHIZUKU=0; AVISO=0
echo "$(date '+%F %T') vigilante iniciado" >> $LOG
while true; do
  if ~/bin/rish -c 'sh /data/local/tmp/guardian.sh status' 2>/dev/null | grep -q ACTIVO; then
    SIN_SHIZUKU=0; sleep 300
  else
    termux-wake-lock 2>/dev/null
    if ~/bin/rish -c 'true' >/dev/null 2>&1; then
      SIN_SHIZUKU=0
      ~/bin/rish -c 'sh /data/local/tmp/guardian.sh start' >/dev/null 2>&1 && echo "$(date '+%F %T') guardian (re)arrancado" >> $LOG
    else
      AHORA=$(date +%s); [ $SIN_SHIZUKU = 0 ] && SIN_SHIZUKU=$AHORA
      if [ $((AHORA - SIN_SHIZUKU)) -ge 600 ] && [ $((AHORA - AVISO)) -ge 3600 ]; then
        am start -n moe.shizuku.privileged.api/moe.shizuku.manager.MainActivity >/dev/null 2>&1
        AVISO=$AHORA; echo "$(date '+%F %T') Shizuku parado: abierta la app para pulsar Iniciar" >> $LOG
      fi
    fi
    termux-wake-unlock 2>/dev/null
    N=$((N+1)); [ $N -lt 60 ] && sleep 60 || sleep 300
  fi
  [ "$(wc -c < $LOG)" -gt 50000 ] && tail -100 $LOG > $LOG.t && mv $LOG.t $LOG
done
X
chmod 700 ~/.termux/boot/guardian
# Arranca ya el vigilante (sin esperar al próximo reinicio)
pkill -f ".termux/boot/guardian" 2>/dev/null || true; nohup sh ~/.termux/boot/guardian >/dev/null 2>&1 &
echo "✅ Termux:Boot configurado (vigilante activo). Probando rish (Shizuku te pedirá permiso: 'Permitir siempre')..."
~/bin/rish -c 'sh /data/local/tmp/guardian.sh status'
