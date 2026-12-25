# Google Wallet (pago NFC) en un Xiaomi con ROM china

**Funciona sin root.** En el Xiaomi 18 Pro Max chino de pruebas se ha pagado en un datáfono real.
La clave es **no romper** lo que ya funciona.

## Requisitos
1. **Bootloader bloqueado y sistema verificado.** Es el estado de fábrica.
   Si desbloqueas el bootloader o rooteas, Google Wallet (Play Integrity) y la mayoría de apps de bancos dejan de funcionar.
   La opción 1 (diagnóstico) lo comprueba (`verifiedbootstate = green`).
2. **NFC activado:** Ajustes → Más conexiones → NFC.
3. **Google Wallet como app de pago por defecto:** Ajustes → Más conexiones → NFC → **Pago sin contacto** → Google Wallet.
   Por ADB se comprueba con: `adb shell settings get secure nfc_payment_default_component`, que debe devolver `com.google.android.gms/...TpHceService`.
4. **Bloqueo de pantalla con PIN, patrón o huella.** Wallet lo exige.
5. Añade la tarjeta en Google Wallet. Si el banco pide verificación, hazla dentro de su app.

## Si solo te deja elegir la wallet china
En algunas ROM chinas, Ajustes → NFC → **Pago sin contacto** solo muestra la wallet de Xiaomi.
Se arregla fijando Google Wallet por ADB, con el script **`09_google_wallet.sh`** (opción 9 del menú, que también pone Wallet en la doble pulsación del botón) o a mano:
```bash
adb shell settings put secure nfc_payment_default_component com.google.android.gms/com.google.android.gms.tapandpay.hce.service.TpHceService
```
> ✅ Probado el 9-dic-2026 en un Xiaomi 18 Pro chino (M610BB) que venía con la wallet china por defecto (`ESEWalletDummyService`): tras el comando, Ajustes → Pagos sin contacto muestra **Google Pay** seleccionado.

## Lo que el kit hace (y no hace)
- Wallet está en `config/apps_prioritarias.txt`, así que el congelador no lo duerme.
- El kit **no** limita `com.miui.tsmclient` (servicio NFC de Xiaomi) ni los servicios de Google, porque romperían el pago.
  `config/bloatware_cn.txt` lo deja avisado.
- Si el pago falla tras la opción 5 ("limitar apps chinas"), usa la opción 99 para esa parte y avisa.

## Si no funciona
| Síntoma | Qué mirar |
|---|---|
| "Este dispositivo no cumple los requisitos de seguridad" | ¿Bootloader desbloqueado o root? → no tiene arreglo sin volver a bloquear. |
| El datáfono no detecta el móvil | NFC desactivado, o la app de pago por defecto no es Wallet. Acerca la parte de arriba de la trasera. |
| Pide desbloquear el móvil en cada pago | Normal en pagos por encima del límite sin PIN del banco. |
