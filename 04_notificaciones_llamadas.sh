#!/bin/bash
# =====================================================================
#  04 — NOTIFICACIONES Y LLAMADAS CON EL MÓVIL BLOQUEADO
#
#  PROBLEMA: la ROM china tiene un congelador de procesos ("Greezer") que
#  congela las apps ~10 s después de pasar a segundo plano y RECHAZA los
#  avisos de Google (FCM). Resultado: WhatsApp, bancos, Gmail... no avisan
#  hasta que desbloqueas y abres la app. Las llamadas de WhatsApp no suenan.
#
#  QUÉ HACE (para cada app de config/apps_prioritarias.txt que esté instalada):
#   1. Activa el "Inicio automático" de Xiaomi (permiso MIUIOP 10008).
#   2. Permite ejecución en segundo plano.
#   3. La excluye de la optimización de batería de Android (solo mensajería).
#   4. La añade a "Bloquear apps" de Seguridad (locked_apps) — SIN borrar las que ya hubiera.
#   5. La añade a la lista blanca del congelador profundo (immobulus).
#   6. Protege Google Play Services + estas apps en MILLET_NO_RESTRICT_APP (lo que el
#      congelador respeta de verdad). Sin esto los avisos fallan de forma aleatoria.
#   7. Avisa de las apps "detenidas" que hay que abrir una vez a mano.
#
#  Es SEGURO repetirlo: no duplica nada. Ejecútalo tras cada actualización de HyperOS.
#  Se puede deshacer con 99_revertir.sh
# =====================================================================
# MENU: PUESTA | Notificaciones y llamadas | ⭐ lo más importante
cd "$(dirname "$0")"; source lib/comun.sh
titulo 4 "Notificaciones y llamadas" "Que WhatsApp, bancos y llamadas avisen con el móvil bloqueado."; conectar; guardar_estado_original
APPS=$(solo_instaladas "$(leer_lista config/apps_prioritarias.txt)")
[ -z "$APPS" ] && { err "Ninguna app de config/apps_prioritarias.txt está instalada."; exit 1; }
paso "Proteger del congelador $(echo $APPS | wc -w | tr -d ' ') apps de config/apps_prioritarias.txt"
en_movil "APPS='$APPS'" << 'PHONE'
for p in $APPS; do
  cmd appops set $p 10008 allow 2>/dev/null
  cmd appops set $p RUN_ANY_IN_BACKGROUND allow 2>/dev/null
  cmd appops set $p RUN_IN_BACKGROUND allow 2>/dev/null
  case $p in com.whatsapp*|org.telegram*|com.google.android.gm|com.discord) cmd deviceidle whitelist +$p >/dev/null 2>&1;; esac
done
echo "    · Inicio automático y segundo plano: OK"

# --- locked_apps (fusiona con lo existente) ---
cur=$(settings get system locked_apps)
case "$cur" in null|"") cur='[{"u":0,"pkgs":[]}]';; esac
echo "$cur" | grep -q '{"u":0,' || cur=$(echo "$cur" | sed 's/^\[/[{"u":0,"pkgs":[]},/')
u0=$(echo "$cur" | sed -n 's/.*{"u":0,"pkgs":\[\([^]]*\)\]}.*/\1/p')
new="$u0"
for p in $APPS; do echo "$u0" | grep -q "\"$p\"" || { [ -n "$new" ] && new="$new,"; new="$new\"$p\""; }; done
res=$(echo "$cur" | sed "s|{\"u\":0,\"pkgs\":\[[^]]*\]}|{\"u\":0,\"pkgs\":[$new]}|")
settings put system locked_apps "$res"
echo "    · Bloquear apps: $(settings get system locked_apps | grep -o '"u":0,"pkgs":\[[^]]*\]' | tr ',' '\n' | grep -c '\.') apps bloqueadas"

# --- immobulus (lista blanca congelador) ---
O=$(settings get secure immobulus_mode_switch_restrict)
if echo "$O" | grep -q '_allowlist_'; then
  ADD=""; for p in $APPS; do echo "_${O}_" | grep -q "_${p}_" || ADD="${ADD}${p}_"; done
  if [ -n "$ADD" ]; then
    N=$(echo "$O" | sed "s/_allowlist_/_allowlist_${ADD}/")
    echo "$N" | grep -q '_wakeuplist_' && N=$(echo "$N" | sed "s/_wakeuplist_/_wakeuplist_${ADD}/")
    settings put secure immobulus_mode_switch_restrict "$N"; echo "    · Lista blanca del congelador: añadidas $(echo $ADD | tr '_' ' ' | wc -w | tr -d ' ') apps"
  else echo "    · Lista blanca del congelador: ya estaba completa"; fi
else echo "    · Lista blanca del congelador: no existe en esta versión de HyperOS (se omite)"; fi

# --- MILLET_NO_RESTRICT_APP (lista que respeta de verdad el congelador) ---
# Clave: Google Play Services trae los avisos de TODAS las apps (FCM). Si se congela con
# la pantalla apagada, WhatsApp y llamadas fallan de forma aleatoria. Xiaomi oculta su
# ajuste de bateria en la interfaz, asi que se escribe aqui. Se mantiene tras reiniciar.
M=$(settings get system MILLET_NO_RESTRICT_APP); case "$M" in null) M="";; esac
echo "$M" > /data/local/tmp/millet_original.txt
NM="$M"; for p in com.google.android.gms $APPS; do echo ", $NM," | grep -q ", $p," || { [ -n "$NM" ] && NM="$NM, "; NM="$NM$p"; }; done
[ "$NM" != "$M" ] && settings put system MILLET_NO_RESTRICT_APP "$NM"
echo "    · Lista protegida del congelador: $(settings get system MILLET_NO_RESTRICT_APP | tr ',' '\n' | grep -c '\.') apps (incluye Google Play Services)"

echo "    · Apps DETENIDAS (ábrelas una vez a mano para que empiecen a recibir avisos):"
n=0; for p in $APPS; do dumpsys package $p 2>/dev/null | grep -q 'stopped=true' && { echo "       - $p"; n=1; }; done; [ $n = 0 ] && echo "       (ninguna)"
PHONE
for p in $APPS; do registrar "PRIORIDAD|$p"; done
a_mano "Ajustes > Apps > [cada app] > Ahorro de batería > «Sin restricciones»" "Abre una vez las apps que salgan como «detenidas»"
fin "Arreglo aplicado. Compruébalo con la opción 2 (prueba de notificaciones)."
