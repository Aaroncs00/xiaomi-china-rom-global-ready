#!/data/data/com.termux/files/usr/bin/bash
# Configura Termux para lanzar el guardian al arrancar (vía rish de Shizuku).
# Uso (dentro de Termux):  bash ~/storage/downloads/guardian/instalar_en_termux.sh
set -e
D=~/storage/downloads
R=""; for c in "$D/rish" "$D/Shizuku" "$D" ~/storage/shared/Shizuku ~/storage/shared/rish; do [ -f "$c/rish" ] && [ -f "$c/rish_shizuku.dex" ] && { R=$c; break; }; done
[ -z "$R" ] && { echo "❌ No encuentro rish. En Shizuku: 'Usar Shizuku en apps de terminal' > Exportar a Download/rish"; exit 1; }
mkdir -p ~/bin ~/.termux/boot
cp "$R/rish" "$R/rish_shizuku.dex" ~/bin/
sed -i 's/PKG/com.termux/g' ~/bin/rish; chmod 700 ~/bin/rish; chmod 400 ~/bin/rish_shizuku.dex
cat > ~/.termux/boot/guardian << 'X'
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock 2>/dev/null
for i in 1 2 3 4 5 6 7 8 9 10; do
  ~/bin/rish -c 'sh /data/local/tmp/guardian.sh start' && break
  sleep 15     # Shizuku aún arrancando
done
termux-wake-unlock 2>/dev/null
X
chmod 700 ~/.termux/boot/guardian
echo "✅ Termux:Boot configurado. Probando rish (Shizuku te pedirá permiso: 'Permitir siempre')..."
~/bin/rish -c 'sh /data/local/tmp/guardian.sh status'
