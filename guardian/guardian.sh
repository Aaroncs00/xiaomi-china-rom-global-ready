#!/system/bin/sh
# =====================================================================
#  GUARDIAN — sustituye a las macros de MacroDroid (sin apps de pago)
#  Corre con permisos de ADB (vía Shizuku/rish o adb shell), por eso el
#  congelador de Xiaomi no puede dormirlo. Se lanza al arrancar con
#  Termux:Boot (ver GUIA_GUARDIAN.md).
#   1) Al arrancar (tras 30 s): Gemini en el botón de encendido.
#   (opcional) DORMIR="pkg ...": apps en modo dormida (sin segundo plano, sin
#      inicio automático, cubo "restricted"); se revisa cada ~5 min.
#   (opcional) ABRIR_AL_ARRANCAR="pkg ...": tras encender el móvil, abre esas apps un
#      momento y vuelve al inicio (p. ej. Spotify, para que el botón play de unos
#      auriculares la despierte sin abrirla a mano).
#   (opcional) BOTON_PLAY="paquete/receptor": el botón play de auriculares/casco
#      siempre despierta esa app aunque no haya música sonando (p. ej. Spotify).
#   (opcional) WALLET_DOBLE=1: doble pulsación del botón de encendido → Google Wallet.
#   2) Cada 30 s: si Xiaomi quita Servicios de Google Play (u otras apps
#      de PROTEGER) de MILLET_NO_RESTRICT_APP, las vuelve a añadir; y si
#      HyperOS devuelve el asistente a XiaoAI, vuelve a poner Gemini.
#  Registro: /data/local/tmp/guardian.log   Parar: guardian.sh stop
# =====================================================================
DIR=/data/local/tmp; LOG=$DIR/guardian.log; PIDF=$DIR/guardian.pid
CONF=$DIR/guardian.conf          # opcional: PROTEGER="..." GEMINI=1 INTERVALO=30
PROTEGER="com.google.android.gms"; GEMINI=1; WALLET_DOBLE=0; DORMIR=""; ABRIR_AL_ARRANCAR=""; BOTON_PLAY=""; INTERVALO=30
[ -f "$CONF" ] && . "$CONF"
G=com.google.android.googlequicksearchbox
VIS="$G/com.google.android.voiceinteraction.GsaVoiceInteractionService"
VRS="$G/com.google.android.voicesearch.serviceapi.GoogleRecognitionService"
log(){ echo "$(date '+%F %T') $*" >> $LOG; }

case "$1" in
  stop) [ -f $PIDF ] && kill "$(cat $PIDF)" 2>/dev/null; rm -f $PIDF; echo parado; exit 0;;
  status) if [ -f $PIDF ] && kill -0 "$(cat $PIDF)" 2>/dev/null; then echo "ACTIVO pid=$(cat $PIDF)"; else echo "PARADO"; fi; tail -5 $LOG 2>/dev/null; exit 0;;
  start) # relanza en segundo plano, desligado de la terminal
    [ -f $PIDF ] && kill -0 "$(cat $PIDF)" 2>/dev/null && { echo "ya activo pid=$(cat $PIDF)"; exit 0; }
    nohup sh "$0" run >/dev/null 2>&1 &
    sleep 1; echo "lanzado pid=$(cat $PIDF 2>/dev/null)"; exit 0;;
  run) ;;
  *) echo "uso: $0 start|stop|status"; exit 1;;
esac

echo $$ > $PIDF
[ -f $LOG ] && [ "$(wc -c < $LOG)" -gt 200000 ] && tail -200 $LOG > $LOG.tmp && mv $LOG.tmp $LOG
log "guardian iniciado (uid=$(id -u), proteger: $PROTEGER, gemini=$GEMINI)"

gemini(){
  [ "$GEMINI" = 1 ] || return 0
  pm list packages $G | grep -q "package:$G$" || return 0
  if [ "$(settings get secure voice_interaction_service)" != "$VIS" ] || [ "$(settings get global power_button_long_press)" != 5 ] || ! cmd role get-role-holders android.app.role.ASSISTANT 2>/dev/null | grep -q "$G"; then
    cmd role add-role-holder android.app.role.ASSISTANT $G 0 >/dev/null 2>&1
    settings put secure voice_interaction_service "$VIS"
    settings put secure voice_recognition_service "$VRS"
    settings put secure assistant "$VIS"
    settings put global power_button_long_press 5
    settings put system long_press_power_key launch_google_search
    log "Gemini restablecido en el botón de encendido"
  fi
}
wallet(){
  # Doble pulsación del botón de encendido → Google Wallet (HyperOS solo ofrece Mi Pay/Alipay/WeChat)
  [ "$WALLET_DOBLE" = 1 ] || return 0
  pm list packages com.google.android.apps.walletnfcrel | grep -q walletnfcrel || return 0
  if [ "$(settings get system double_click_power_key)" != launch_QAW_wallet ] || [ "$(settings get secure double_tap_power_button_gesture)" != 1 ]; then
    settings put system double_click_power_key launch_QAW_wallet
    settings put secure double_tap_power_button_gesture_enabled 1
    settings put secure double_tap_power_button_gesture 1
    log "Doble pulsación del botón de encendido → Google Wallet restablecida"
  fi
}
dormir(){
  [ -n "$DORMIR" ] || return 0
  N=0
  for P in $DORMIR; do
    pm path "$P" >/dev/null 2>&1 || continue
    if [ "$(cmd appops get $P RUN_ANY_IN_BACKGROUND 2>/dev/null | grep -oE 'ignore' | head -1)" != ignore ]; then
      cmd appops set $P RUN_ANY_IN_BACKGROUND ignore; cmd appops set $P RUN_IN_BACKGROUND ignore
      cmd appops set $P 10008 ignore 2>/dev/null
      am set-standby-bucket $P restricted 2>/dev/null   # el cubo puede no aplicarse a apps del sistema
      am force-stop $P; N=$((N+1))
    elif pidof "$P" >/dev/null 2>&1; then
      am force-stop $P                # el sistema las arranca al encender: se cierran (algunas las relanza el sistema)
    fi
  done
  [ $N -gt 0 ] && log "modo dormida reaplicado a $N apps"
}
boton_play(){
  [ -n "$BOTON_PLAY" ] || return 0
  A=$(settings get secure media_button_receiver)
  case "$A" in "$BOTON_PLAY"*) ;;
    *) settings put secure media_button_receiver "$BOTON_PLAY,0,1"; log "botón play devuelto a ${BOTON_PLAY%%/*} (lo tenía ${A%%/*})";; esac
}
proteger(){
  M=$(settings get system MILLET_NO_RESTRICT_APP); [ "$M" = null ] && M=""
  N="$M"; ADD=""
  for P in $PROTEGER; do case ", $N," in *", $P,"*) ;; *) [ -n "$N" ] && N="$N, "; N="$N$P"; ADD="$ADD $P";; esac; done
  [ -n "$ADD" ] && { settings put system MILLET_NO_RESTRICT_APP "$N"; log "re-añadido a la lista protegida:$ADD"; }
  # Candado de la multitarea (locked_apps): HyperOS a veces lo reescribe y quita apps
  L=$(settings get system locked_apps); LADD=""
  case "$L" in *'{"u":0,"pkgs":['*)
    for P in $PROTEGER; do
      case "$L" in *"\"$P\""*) ;; *) L=$(echo "$L" | sed "s/{\"u\":0,\"pkgs\":\[/{\"u\":0,\"pkgs\":[\"$P\",/"); LADD="$LADD $P";; esac; done
    [ -n "$LADD" ] && { settings put system locked_apps "$L"; log "candado repuesto:$LADD"; };;
  esac
}

abrir_al_arrancar(){
  [ -n "$ABRIR_AL_ARRANCAR" ] || return 0
  for P in $ABRIR_AL_ARRANCAR; do
    pidof "$P" >/dev/null 2>&1 && continue
    A=$(cmd package resolve-activity --brief -c android.intent.category.LAUNCHER "$P" 2>/dev/null | tail -1)
    case "$A" in */*) am start -n "$A" >/dev/null 2>&1; sleep 4
      am start -a android.intent.action.MAIN -c android.intent.category.HOME >/dev/null 2>&1
      log "abierta al arrancar: $P";; esac
  done
}

# Tras arrancar el móvil, HyperOS resetea el asistente unos segundos después
UP=$(cut -d. -f1 /proc/uptime); [ "$UP" -lt 120 ] && sleep 30
# (el guardian arranca tras el primer desbloqueo; si es en los primeros 15 min, abre las apps)
[ "$(cut -d. -f1 /proc/uptime)" -lt 900 ] && abrir_al_arrancar
I=0
while true; do proteger; gemini; wallet; boton_play; [ $((I % 10)) = 0 ] && dormir; I=$((I+1)); sleep $INTERVALO; done
