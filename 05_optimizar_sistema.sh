#!/bin/bash
# =====================================================================
#  05 — OPTIMIZACIÓN GENERAL
#   • Animaciones a 0,5x (el móvil se siente el doble de rápido).
#   • Quita al servicio chino 'barrage' (notificaciones flotantes) el acceso
#     a leer todas tus notificaciones.
#  Reversible con 99_revertir.sh
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar; guardar_estado_original
read -rp "Velocidad de animaciones (0.5 recomendado / 1.0 normal / 0 sin animaciones) [0.5]: " v; v=${v:-0.5}
en_movil "V='$v'" << 'PHONE'
settings put global window_animation_scale $V; settings put global transition_animation_scale $V; settings put global animator_duration_scale $V
echo "  · Animaciones: $(settings get global window_animation_scale)"
cmd notification disallow_listener com.xiaomi.barrage/com.xiaomi.barrage.service.NotificationMonitorService 2>/dev/null
echo "  · Acceso de 'barrage' a notificaciones: $(settings get secure enabled_notification_listeners | grep -c barrage | sed 's/0/retirado/;s/1/sigue activo/')"
PHONE
registrar "ANIM|$v"; registrar "BARRAGE|off"
ok "Hecho."
