#!/bin/bash
# =====================================================================
#  ANTIGUO — PROTECCIÓN AUTOMÁTICA DE AVISOS (MacroDroid + Shizuku) [6-dic-2026]
#  ⚠️ ANTIGUO: sustituido por el GUARDIAN (opción 7, guardian/GUIA_GUARDIAN.md),
#  porque MacroDroid gratis deja de ejecutar macros al acabarse sus días gratis.
#  PROBLEMA: el congelador de HyperOS China congela "Servicios de Google
#  Play" (canal de TODOS los avisos FCM) con la pantalla apagada ->
#  WhatsApp/llamadas fallan "a veces". Se arregla añadiéndolo a
#  MILLET_NO_RESTRICT_APP, pero el gestor de batería de Xiaomi reescribe
#  esa lista cada vez que se instala una app o se cambia un ajuste de
#  batería y lo QUITA. Esta macro lo vuelve a añadir en ~10 s.
#  REQUISITOS: MacroDroid + Shizuku instalados (Play Store). Ver
#  docs/GUIA_MACRODROID.md para crear las macros a mano (una vez).
# =====================================================================
# Se ejecuta aparte:  bash extra/macrodroid_antiguo.sh
cd "$(dirname "$0")/.."; source lib/comun.sh; warn "Script antiguo: lo recomendado ahora es el guardian (opción 7 del menú)."; conectar
info "Copiando el script al móvil (/data/local/tmp/proteger_avisos.sh)..."
adb push extra/proteger_avisos.sh /data/local/tmp/proteger_avisos.sh >/dev/null && adb shell chmod 755 /data/local/tmp/proteger_avisos.sh
adb shell sh /data/local/tmp/proteger_avisos.sh
echo "  · Lista protegida: $(adb shell settings get system MILLET_NO_RESTRICT_APP)"
for p in com.arlosoft.macrodroid moe.shizuku.privileged.api; do
  adb shell pm list packages $p | grep -q "package:$p$" && ok "$p instalado" || warn "Falta $p: instálalo desde Play Store"
done
adb shell pm grant com.arlosoft.macrodroid android.permission.WRITE_SECURE_SETTINGS 2>/dev/null && ok "MacroDroid: permiso WRITE_SECURE_SETTINGS"
adb shell cmd appops set com.arlosoft.macrodroid WRITE_SETTINGS allow 2>/dev/null
adb shell cmd appops set com.arlosoft.macrodroid 10008 allow 2>/dev/null
adb shell pidof shizuku_server >/dev/null && ok "Shizuku en marcha" || warn "Shizuku NO está en marcha: ábrelo e inícialo (ver guía)"
warn "MUY IMPORTANTE: pon MacroDroid y Shizuku en 'Sin restricciones' (Ajustes > Apps > Ahorro de batería), o el congelador los duerme y la macro no salta."
info "Ahora crea las macros siguiendo docs/GUIA_MACRODROID.md"
