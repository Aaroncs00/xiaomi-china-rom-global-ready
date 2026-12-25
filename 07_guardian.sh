#!/bin/bash
# =====================================================================
#  07 — GUARDIAN: mantiene los arreglos tras reiniciar  [9-dic-2026]
#  Copia guardian.sh/.conf al móvil y lo arranca, extrae rish de Shizuku
#  y deja en Descargas el instalador para Termux. Ver guardian/GUIA_GUARDIAN.md
#  Requisitos en el móvil: Shizuku (Play Store) y, para el arranque
#  automático, Termux + Termux:Boot (F-Droid). Sustituye a MacroDroid (extra/).
# =====================================================================
# MENU: PUESTA | Guardian: mantener tras reiniciar | ⭐ Termux + Shizuku
cd "$(dirname "$0")"; source lib/comun.sh
titulo 7 "Guardian" "Vuelve a aplicar los arreglos que HyperOS deshace al reiniciar."; conectar
paso "Copiar y arrancar el guardian"
adb push guardian/guardian.sh guardian/guardian.conf /data/local/tmp/ >/dev/null && adb shell chmod 755 /data/local/tmp/guardian.sh
adb shell sh /data/local/tmp/guardian.sh start
linea "En marcha (hasta el próximo reinicio)."
paso "Preparar el arranque automático"
if adb shell pm list packages moe.shizuku.privileged.api | grep -q shizuku; then
  A=$(adb shell pm path moe.shizuku.privileged.api | head -1 | cut -d: -f2 | tr -d '\r')
  adb shell "mkdir -p /sdcard/Download/rish /sdcard/Download/guardian; unzip -o -j '$A' assets/rish assets/rish_shizuku.dex -d /sdcard/Download/rish/ >/dev/null"
  adb push guardian/instalar_en_termux.sh /sdcard/Download/guardian/ >/dev/null
  linea "rish → Descargas/rish · instalador → Descargas/guardian"
else warn "Instala Shizuku (Play Store): sin él el guardian no arrancará solo tras reiniciar."; fi
for p in com.termux com.termux.boot; do instalada $p && linea "$p ✓" || warn "Falta $p → instálalo desde F-Droid (ver guía)"; done
a_mano "En Termux: termux-setup-storage  y luego  bash ~/storage/downloads/guardian/instalar_en_termux.sh" "Termux, Termux:Boot y Shizuku: batería «Sin restricciones» y candado en recientes"
fin "Guardian listo. Guía completa: guardian/GUIA_GUARDIAN.md"
