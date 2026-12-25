#!/bin/bash
# =====================================================================
#  09 — GOOGLE WALLET: PAGO NFC · DOBLE PULSACIÓN DEL ENCENDIDO
#  1. App de pago NFC por defecto → Google Wallet.
#     En algunas ROM chinas, Ajustes > NFC > Pago sin contacto solo ofrece la
#     wallet de Xiaomi. Se fija por ADB el servicio de pago de Google (TpHceService).
#  2. Doble pulsación del botón de encendido → abre Google Wallet.
#     Ajustes solo ofrece Mi Pay, Alipay y WeChat; se usa el valor oculto
#     launch_QAW_wallet. El guardian (opción 7, WALLET_DOBLE=1) lo mantiene.
#  Requisitos: Google Wallet instalada con una tarjeta. Guía: docs/GUIA_WALLET.md
#  ✅ Probado (9-dic-2026) en Xiaomi 18 Pro y 18 Pro Max (versión china).
# =====================================================================
# MENU: GOOGLE | Google Wallet | pago NFC · doble pulsación
cd "$(dirname "$0")"; source lib/comun.sh
titulo 9 "Google Wallet" "Pagar con el móvil y abrir Wallet con doble pulsación del encendido."; conectar
W=com.google.android.apps.walletnfcrel
TP="com.google.android.gms/com.google.android.gms.tapandpay.hce.service.TpHceService"
instalada $W || { err "Instala Google Wallet desde Play Store y añade una tarjeta primero."; exit 1; }
[ "$(adb shell getprop ro.boot.verifiedbootstate | tr -d '\r')" = green ] || warn "El sistema no está verificado (¿bootloader desbloqueado o root?): Wallet probablemente no pagará."

paso "App de pago NFC por defecto"
ACT=$(adb shell settings get secure nfc_payment_default_component | tr -d '\r')
linea "Ahora: ${ACT%%/*}"
if [ "$ACT" = "$TP" ]; then linea "Google Wallet ya es la app de pago. Nada que cambiar."
elif pregunta "¿Poner Google Wallet como app de pago?"; then
  registrar "NFC_PAGO_ORIGINAL|$ACT"
  adb shell settings put secure nfc_payment_default_component "$TP"
  [ "$(adb shell settings get secure nfc_payment_default_component | tr -d '\r')" = "$TP" ] \
    && linea "Hecho: compruébalo en Ajustes > NFC > Pago sin contacto y haz un pago pequeño." || err "No se ha aplicado."
fi

paso "Doble pulsación del botón de encendido"
linea "Ahora: $(adb shell settings get system double_click_power_key | tr -d '\r')"
if pregunta "¿Que abra Google Wallet?"; then
  cambiar system double_click_power_key launch_QAW_wallet
  cambiar secure double_tap_power_button_gesture_enabled 1
  cambiar secure double_tap_power_button_gesture 1
  warn "No elijas otra opción en Ajustes > Accesos directos por gestos, o se pierde."
fi
fin "Google Wallet listo."
