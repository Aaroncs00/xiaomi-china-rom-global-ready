#!/bin/bash
# =====================================================================
#  15 — GUARDIAN (sustituto gratuito de MacroDroid)  [9-dic-2026]
#  Copia guardian.sh/.conf al móvil y lo arranca, extrae rish de Shizuku
#  y deja en Descargas el instalador para Termux. Ver guardian/GUIA_GUARDIAN.md
#  Requisitos en el móvil: Shizuku (Play Store) y, para el arranque
#  automático, Termux + Termux:Boot (F-Droid).
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar
adb push guardian/guardian.sh guardian/guardian.conf /data/local/tmp/ >/dev/null && adb shell chmod 755 /data/local/tmp/guardian.sh
adb shell sh /data/local/tmp/guardian.sh start
ok "Guardian copiado y en marcha (hasta el próximo reinicio)."
if adb shell pm list packages moe.shizuku.privileged.api | grep -q shizuku; then
  A=$(adb shell pm path moe.shizuku.privileged.api | head -1 | cut -d: -f2 | tr -d '\r')
  adb shell "mkdir -p /sdcard/Download/rish /sdcard/Download/guardian; unzip -o -j '$A' assets/rish assets/rish_shizuku.dex -d /sdcard/Download/rish/ >/dev/null"
  adb push guardian/instalar_en_termux.sh /sdcard/Download/guardian/ >/dev/null
  ok "rish extraído en Descargas/rish y el instalador en Descargas/guardian."
else warn "Instala Shizuku (Play Store): sin él el guardian no arrancará solo tras reiniciar."; fi
for p in com.termux com.termux.boot; do adb shell pm list packages $p | grep -q "package:$p$" && ok "$p instalado" || warn "Falta $p → instálalo desde F-Droid (ver guía)"; done
info "Después, en Termux:  termux-setup-storage   y luego   bash ~/storage/downloads/guardian/instalar_en_termux.sh"
info "Pon Termux, Termux:Boot y Shizuku en 'Sin restricciones' de batería y con candado."
