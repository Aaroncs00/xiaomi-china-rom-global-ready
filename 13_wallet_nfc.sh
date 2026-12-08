#!/bin/bash
# =====================================================================
#  13 — GOOGLE WALLET COMO APP DE PAGO NFC POR DEFECTO
#  PROBLEMA: en algunas ROM chinas, Ajustes > NFC > Pago sin contacto
#  solo ofrece la wallet de Xiaomi (Mi Wallet / tsmclient) y no deja
#  elegir Google Wallet.
#  SOLUCIÓN: fijar por ADB el servicio de pago de Google (TpHceService).
#  ⚠️ Valor comprobado en el móvil de pruebas (con Wallet funcionando y
#  pagos reales en datáfono), pero el arreglo partiendo del problema aún
#  no se ha probado. Si lo pruebas, abre un issue con el resultado.
# =====================================================================
cd "$(dirname "$0")"; source lib/comun.sh; conectar
W=com.google.android.apps.walletnfcrel
TP="com.google.android.gms/com.google.android.gms.tapandpay.hce.service.TpHceService"
adb shell pm list packages $W | grep -q "package:$W$" || { err "Instala Google Wallet desde Play Store y añade una tarjeta primero."; exit 1; }
[ "$(adb shell getprop ro.boot.verifiedbootstate | tr -d '\r')" = green ] || warn "El sistema no está verificado (bootloader desbloqueado/root?): Wallet probablemente no pagará."
ACT=$(adb shell settings get secure nfc_payment_default_component | tr -d '\r')
echo "  · App de pago actual: $ACT"
if [ "$ACT" = "$TP" ]; then ok "Google Wallet ya es la app de pago por defecto. No hay nada que cambiar."; exit 0; fi
registrar "NFC_PAGO_ORIGINAL|$ACT"
read -rp "¿Poner Google Wallet como app de pago por defecto? (s/N) " r; [ "$r" = s ] || exit 0
adb shell settings put secure nfc_payment_default_component "$TP"
NEW=$(adb shell settings get secure nfc_payment_default_component | tr -d '\r')
[ "$NEW" = "$TP" ] && ok "Hecho. Comprueba en Ajustes > NFC > Pago sin contacto y haz un pago pequeño." || err "No se ha aplicado (valor actual: $NEW)."
info "Para volver atrás: adb shell settings put secure nfc_payment_default_component '$ACT'"
