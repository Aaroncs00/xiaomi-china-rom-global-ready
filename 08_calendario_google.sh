#!/bin/bash
# =====================================================================
#  08 — SINCRONIZAR GOOGLE CALENDAR CON EL CALENDARIO DE XIAOMI
#  (y con la tarjeta "Próximos eventos" de la pantalla trasera)
#
#  La app Google Calendar ya trae el sincronizador; en la ROM china suele
#  fallar la primera sincronización. Este script:
#   1. Da prioridad a Google Calendar (inicio automático, segundo plano).
#   2. Muestra qué calendarios de Google hay y si son visibles.
#   3. Permite hacer visible cualquiera (ej: "Festivos en España").
#   4. Abre la pantalla de cuentas para pulsar "Sincronizar ahora".
#  NOTA: calendario lunar / festivos chinos se quitan a mano en Calendario de Xiaomi > Ajustes.
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar
en_movil "" << 'PHONE'
p=com.google.android.calendar
pm list packages | grep -q "$p" || { echo "❌ Instala Google Calendar desde Play Store primero."; exit 1; }
cmd appops set $p 10008 allow 2>/dev/null; cmd appops set $p RUN_ANY_IN_BACKGROUND allow 2>/dev/null
echo "Calendarios en el sistema (visible=1 → se ve en Xiaomi y pantalla trasera):"
content query --uri content://com.android.calendar/calendars --projection _id:account_type:calendar_displayName:visible 2>/dev/null
echo "Eventos futuros: $(content query --uri content://com.android.calendar/events --projection _id --where "dtstart>$(($(date +%s)*1000))" 2>/dev/null | grep -c Row)"
PHONE
read -rp "¿Hacer visible algún calendario? Escribe su _id (o Enter para saltar): " id
if [ -n "$id" ]; then
  adb shell content update --uri content://com.android.calendar/calendars --bind visible:i:1 --bind sync_events:i:1 --where "_id=$id"
  registrar "CALVISIBLE|$id"; ok "Calendario $id visible."
fi
adb shell am start -a android.settings.SYNC_SETTINGS >/dev/null
info "Te he abierto Cuentas en el móvil: entra en Google > tu cuenta > activa Calendario > 'Sincronizar ahora'."
info "Si no aparece ningún calendario de Google, vuelve a ejecutar este script tras sincronizar."
