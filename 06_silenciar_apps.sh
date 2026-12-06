#!/bin/bash
# =====================================================================
#  06 — SILENCIAR APPS (bloquear sus notificaciones por completo)
#  Usa config/apps_silenciar.txt (por defecto vacío: edítalo antes).
#  Además impide que la app vuelva a pedir el permiso.
#  Para una app suelta usa 07_notificaciones_app.sh. Reversible con 99_revertir.sh
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar; guardar_estado_original
APPS=$(solo_instaladas "$(leer_lista config/apps_silenciar.txt)")
[ -z "$APPS" ] && { warn "config/apps_silenciar.txt está vacío o ninguna app está instalada. Edítalo primero."; exit 0; }
echo "Se van a SILENCIAR: $APPS"; read -rp "¿Continuar? (s/n) " r; [ "$r" = "s" ] || exit 0
en_movil "APPS='$APPS'" << 'PHONE'
for p in $APPS; do
  pm revoke $p android.permission.POST_NOTIFICATIONS 2>/dev/null
  pm set-permission-flags $p android.permission.POST_NOTIFICATIONS user-set user-fixed 2>/dev/null
  cmd appops set $p POST_NOTIFICATION ignore 2>/dev/null
  echo "  · $p → silenciada"
done
PHONE
for p in $APPS; do registrar "SILENCIO|$p"; done
ok "Hecho. Las notificaciones de reproducción (Spotify, YouTube Music...) siguen funcionando."
