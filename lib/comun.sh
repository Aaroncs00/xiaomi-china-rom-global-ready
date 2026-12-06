# =====================================================================
#  lib/comun.sh — funciones compartidas por todos los scripts del kit.
#  No se ejecuta directamente: lo cargan los demás con "source".
# =====================================================================
KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="$KIT_DIR/config"

ok()   { printf "\033[32m✅ %s\033[0m\n" "$*"; }
warn() { printf "\033[33m⚠️  %s\033[0m\n" "$*"; }
err()  { printf "\033[31m❌ %s\033[0m\n" "$*"; }
info() { printf "\033[36m▶ %s\033[0m\n" "$*"; }

# Lee un archivo de config ignorando comentarios (#) y líneas vacías → lista separada por espacios
leer_lista() { [ -f "$1" ] && grep -vE '^\s*(#|$)' "$1" | awk '{print $1}' | tr '\n' ' '; }

# Comprueba adb y selecciona el móvil (si hay varios, pregunta)
conectar() {
  command -v adb >/dev/null || { err "Falta adb. Instálalo con: brew install android-platform-tools"; exit 1; }
  adb start-server >/dev/null 2>&1
  local devs; devs=$(adb devices | awk 'NR>1 && $2=="device"{print $1}')
  local n; n=$(echo "$devs" | grep -c . )
  if [ "$n" -eq 0 ]; then
    err "No hay ningún móvil autorizado."
    echo "   1) Conecta el móvil por USB (cable de datos)."
    echo "   2) Activa Opciones de desarrollador > Depuración USB y 'Depuración USB (ajustes de seguridad)'."
    echo "   3) Desbloquea el móvil y acepta el aviso 'Permitir depuración USB'."
    adb devices | grep -q unauthorized && warn "Aparece como 'unauthorized': acepta el aviso en el móvil."
    exit 1
  elif [ "$n" -gt 1 ]; then
    echo "Hay varios móviles conectados:"; echo "$devs" | nl
    read -rp "Elige número: " i; SERIAL=$(echo "$devs" | sed -n "${i}p")
  else SERIAL="$devs"; fi
  export ANDROID_SERIAL="$SERIAL"
  MODELO=$(adb shell getprop ro.product.marketname | tr -d '\r')
  [ -z "$MODELO" ] && MODELO=$(adb shell getprop ro.product.model | tr -d '\r')
  VERSION=$(adb shell getprop ro.mi.os.version.incremental | tr -d '\r')
  REGION=$(adb shell getprop ro.miui.region | tr -d '\r')
  DEV_ID="$(echo "$MODELO" | tr ' ' '_')_${SERIAL}"
  DEV_DIR="$KIT_DIR/dispositivos/$DEV_ID"; mkdir -p "$DEV_DIR"
  LOG="$DEV_DIR/cambios.log"
  ok "Conectado: $MODELO | HyperOS $VERSION | región $REGION | serie $SERIAL"
  [ "$REGION" != "CN" ] && warn "Este kit está pensado para ROM china (región CN). En ROM global la mayoría no hace falta."
  return 0
}

# Registra un cambio para poder revertirlo después
registrar() { echo "$(date '+%F %T')|$*" >> "$LOG"; }

# Ejecuta en el móvil un bloque de shell. Uso: en_movil "VAR1='x' VAR2='y'" <<'EOF' ... EOF
en_movil() { { echo "$1"; cat; } | adb shell sh -s; }

# Filtra una lista dejando solo los paquetes instalados en el móvil
solo_instaladas() {
  local inst; inst=$(adb shell pm list packages | sed 's/package://' | tr -d '\r')
  for p in $1; do echo "$inst" | grep -qx "$p" && printf "%s " "$p"; done
}

# Guarda el estado original la PRIMERA vez que se toca un móvil (no se sobrescribe)
guardar_estado_original() {
  local f="$DEV_DIR/estado_original.txt"
  [ -f "$f" ] && return 0
  info "Guardando estado original del móvil (solo la primera vez)..."
  {
    echo "# Estado original — $(date '+%F %T') — $MODELO $VERSION"
    echo "locked_apps=$(adb shell settings get system locked_apps | tr -d '\r')"
    echo "immobulus=$(adb shell settings get secure immobulus_mode_switch_restrict | tr -d '\r')"
    echo "window_animation_scale=$(adb shell settings get global window_animation_scale | tr -d '\r')"
    echo "transition_animation_scale=$(adb shell settings get global transition_animation_scale | tr -d '\r')"
    echo "animator_duration_scale=$(adb shell settings get global animator_duration_scale | tr -d '\r')"
    echo "notification_listeners=$(adb shell settings get secure enabled_notification_listeners | tr -d '\r')"
  } > "$f"
  adb shell pm list packages -f -U > "$DEV_DIR/paquetes_originales.txt" 2>&1
  ok "Estado original guardado en dispositivos/$DEV_ID/"
}

pausa() { read -rp "Pulsa Enter para continuar..." _; }
