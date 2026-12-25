#!/bin/bash
# =====================================================================
#  02 — PRUEBA DE NOTIFICACIONES CON EL MÓVIL BLOQUEADO (solo LEE)
#  Cómo usarlo:
#  Todo en una pasada: limpia el registro, esperas con el móvil bloqueado
#  a que te escriban y pulsas Enter para analizar.
# =====================================================================
# MENU: REVISAR | Prueba de notificaciones | con el móvil bloqueado
cd "$(dirname "$0")"; source lib/comun.sh
titulo 2 "Prueba de notificaciones" "Comprueba si el congelador de HyperOS bloquea los avisos."; conectar
APPS=$(solo_instaladas "$(leer_lista config/apps_prioritarias.txt)")
paso "Preparar la prueba"
adb shell logcat -c; linea "Registro limpio."
linea "Bloquea el móvil, espera 2 minutos y pide que te escriban (o llamen) por WhatsApp."
read -rp "    Cuando haya llegado el mensaje, pulsa Enter... " _
paso "Resultado"
en_movil "APPS='$APPS'" << 'PHONE'
L=$(logcat -d 2>/dev/null)
mal=0
for p in $APPS; do
  d=$(echo "$L" | grep 'Greezer Denial' | grep -c "pkg=$p ")
  c=$(echo "$L" | grep 'result=CANCELLED' | grep -c "pkg=$p ")
  st=$(dumpsys package $p 2>/dev/null | grep -m1 -oE 'stopped=[a-z]+')
  printf "    · %-40s rechazos=%-3s cancelados=%-3s %s\n" "$p" "$d" "$c" "$st"
  [ "$d" -gt 0 ] || [ "$c" -gt 0 ] || [ "$st" = "stopped=true" ] && mal=1
done
echo
[ $mal = 1 ] && echo " ⚠️  Hay bloqueos o apps detenidas → usa la opción 4 y abre una vez las apps detenidas." || echo " ✅ Ningún bloqueo: las notificaciones llegan bien."
PHONE
