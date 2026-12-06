#!/bin/bash
# =====================================================================
#  04 — LIMITAR APPS CHINAS (telemetría, anuncios, XiaoAI, navegador...)
#  HyperOS 4 China NO deja desinstalarlas ni desactivarlas sin root.
#  Lo que sí se puede: prohibirles ejecutarse en segundo plano y cerrarlas.
#  Lista editable: config/bloatware_cn.txt  — Reversible con 99_revertir.sh
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar; guardar_estado_original
APPS=$(solo_instaladas "$(leer_lista config/bloatware_cn.txt)")
info "Apps chinas encontradas: $(echo $APPS | wc -w | tr -d ' ')"
en_movil "APPS='$APPS'" << 'PHONE'
for p in $APPS; do
  cmd appops set $p RUN_ANY_IN_BACKGROUND ignore 2>/dev/null
  cmd appops set $p RUN_IN_BACKGROUND ignore 2>/dev/null
  am set-standby-bucket $p restricted 2>/dev/null
  am force-stop $p 2>/dev/null
  echo "  · $p → $(cmd appops get $p RUN_ANY_IN_BACKGROUND | head -1)"
done
PHONE
for p in $APPS; do registrar "BLOAT|$p"; done
ok "Hecho. (Algunas el sistema las marca como 'exentas': reducen actividad, pero no desaparecen del todo.)"
