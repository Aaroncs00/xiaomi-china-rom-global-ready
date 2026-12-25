#!/bin/bash
# =====================================================================
#  99 — REVERTIR TODOS LOS CAMBIOS DEL KIT EN ESTE MÓVIL
#  Usa el registro dispositivos/<móvil>/cambios.log y el estado original
#  guardado la primera vez. Pide confirmación.
#  OJO: si se revierte, las notificaciones con pantalla bloqueada volverán a fallar.
# =====================================================================
# MENU: HERRAMIENTAS | Deshacer todos los cambios | en este móvil
cd "$(dirname "$0")"; source lib/comun.sh
titulo 99 "Deshacer todos los cambios" "Deja el móvil como estaba antes del kit."; conectar
O="$DEV_DIR/estado_original.txt"
[ -f "$LOG" ] || { warn "No hay cambios registrados para este móvil."; exit 0; }
pregunta "¿Deshacer TODOS los cambios del kit en $MODELO?" || exit 0
paso "Restaurando"
B=$(grep '|BLOAT|' "$LOG" | cut -d'|' -f3 | sort -u | tr '\n' ' ')
S=$(grep '|SILENCIO|' "$LOG" | cut -d'|' -f3 | sort -u | tr '\n' ' ')
P=$(grep '|PRIORIDAD|' "$LOG" | cut -d'|' -f3 | sort -u | tr '\n' ' ')
val(){ grep "^$1=" "$O" 2>/dev/null | cut -d= -f2-; }
en_movil "B='$B' S='$S' P='$P'" << 'PHONE'
for p in $B; do cmd appops set $p RUN_ANY_IN_BACKGROUND allow; cmd appops set $p RUN_IN_BACKGROUND allow; am set-standby-bucket $p active; done 2>/dev/null
for p in $S; do pm clear-permission-flags $p android.permission.POST_NOTIFICATIONS user-fixed; pm grant $p android.permission.POST_NOTIFICATIONS; cmd appops set $p POST_NOTIFICATION allow; done 2>/dev/null
for p in $P; do cmd deviceidle whitelist -$p >/dev/null; done 2>/dev/null
cmd notification allow_listener com.xiaomi.barrage/com.xiaomi.barrage.service.NotificationMonitorService 2>/dev/null
echo "    · Apps restauradas"
PHONE
if [ -f "$O" ]; then
  adb shell settings put system locked_apps "'$(val locked_apps)'"
  adb shell settings put secure immobulus_mode_switch_restrict "$(val immobulus)"
  for k in window_animation_scale transition_animation_scale animator_duration_scale; do adb shell settings put global $k "$(val $k)"; done
  adb shell '[ -f /data/local/tmp/millet_original.txt ] && settings put system MILLET_NO_RESTRICT_APP "$(cat /data/local/tmp/millet_original.txt)"'
  echo "    · Ajustes del sistema restaurados al estado original"
fi
# Ajustes sueltos (opciones 8, 9, 11 y 12): se restauran en orden inverso con su valor original
grep -E '\|(AJUSTE|ASISTENTE_ORIGINAL|NFC_PAGO_ORIGINAL|ROL|APPOP)\|' "$LOG" | awk '{a[NR]=$0} END{for(i=NR;i>0;i--)print a[i]}' | while IFS='|' read -r _ tipo a b c; do
  case $tipo in
    AJUSTE)            [ "$c" = null ] && adb shell -n settings delete "$a" "$b" >/dev/null || adb shell -n settings put "$a" "$b" "'$c'";;
    ASISTENTE_ORIGINAL) set -- $a; [ "$b" = null ] && adb shell -n settings delete $1 $2 >/dev/null || adb shell -n settings put $1 $2 "'$b'";;
    NFC_PAGO_ORIGINAL) [ "$a" != null ] && adb shell -n settings put secure nfc_payment_default_component "'$a'";;
    ROL)               [ -n "$b" ] && adb shell -n cmd role add-role-holder android.app.role.$a $b 0;;
    APPOP)             adb shell -n cmd appops set "$a" "$b" "${c:-default}";;
  esac
done
echo "    · Ajustes sueltos restaurados (asistente, Wallet, reloj, navegador, permisos de llamadas...)"
mv "$LOG" "$LOG.revertido_$(date +%Y%m%d_%H%M)"
fin "Revertido. (El permiso 'Inicio automático' se deja como está: quítalo a mano si quieres.)"
