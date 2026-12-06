#!/bin/bash
# =====================================================================
#  99 — REVERTIR TODOS LOS CAMBIOS DEL KIT EN ESTE MÓVIL
#  Usa el registro dispositivos/<móvil>/cambios.log y el estado original
#  guardado la primera vez. Pide confirmación.
#  OJO: si se revierte, las notificaciones con pantalla bloqueada volverán a fallar.
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar
O="$DEV_DIR/estado_original.txt"
[ -f "$LOG" ] || { warn "No hay cambios registrados para este móvil."; exit 0; }
read -rp "¿Deshacer TODOS los cambios del kit en $MODELO? (s/n) " r; [ "$r" = "s" ] || exit 0
B=$(grep '|BLOAT|' "$LOG" | cut -d'|' -f3 | sort -u | tr '\n' ' ')
S=$(grep '|SILENCIO|' "$LOG" | cut -d'|' -f3 | sort -u | tr '\n' ' ')
P=$(grep '|PRIORIDAD|' "$LOG" | cut -d'|' -f3 | sort -u | tr '\n' ' ')
val(){ grep "^$1=" "$O" 2>/dev/null | cut -d= -f2-; }
en_movil "B='$B' S='$S' P='$P'" << 'PHONE'
for p in $B; do cmd appops set $p RUN_ANY_IN_BACKGROUND allow; cmd appops set $p RUN_IN_BACKGROUND allow; am set-standby-bucket $p active; done 2>/dev/null
for p in $S; do pm clear-permission-flags $p android.permission.POST_NOTIFICATIONS user-fixed; pm grant $p android.permission.POST_NOTIFICATIONS; cmd appops set $p POST_NOTIFICATION allow; done 2>/dev/null
for p in $P; do cmd deviceidle whitelist -$p >/dev/null; done 2>/dev/null
cmd notification allow_listener com.xiaomi.barrage/com.xiaomi.barrage.service.NotificationMonitorService 2>/dev/null
echo "  · Apps restauradas"
PHONE
if [ -f "$O" ]; then
  adb shell settings put system locked_apps "'$(val locked_apps)'"
  adb shell settings put secure immobulus_mode_switch_restrict "$(val immobulus)"
  for k in window_animation_scale transition_animation_scale animator_duration_scale; do adb shell settings put global $k "$(val $k)"; done
  adb shell '[ -f /data/local/tmp/millet_original.txt ] && settings put system MILLET_NO_RESTRICT_APP "$(cat /data/local/tmp/millet_original.txt)"'
  echo "  · Ajustes del sistema restaurados al estado original"
fi
mv "$LOG" "$LOG.revertido_$(date +%Y%m%d_%H%M)"
ok "Revertido. (El permiso 'Inicio automático' se deja como está: quítalo a mano si quieres.)"
