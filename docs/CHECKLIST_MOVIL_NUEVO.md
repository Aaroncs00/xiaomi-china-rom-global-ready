# Checklist: configurar un Xiaomi nuevo (ROM china)

Lo imprescindible, en orden. Aprendido configurando dos Xiaomi chinos (18 Pro Max y 18 Pro, dic 2026).
Detalle de cada paso a mano: [GUIA_PASO_A_PASO.md](GUIA_PASO_A_PASO.md) · Resumen del kit: [README](../README.es.md)

## A. Antes de empezar (en el móvil)
- [ ] Cuenta de Google iniciada y Play Store funcionando.
- [ ] Opciones de desarrollador → **Depuración USB** y **Depuración USB (ajustes de seguridad)** (necesita SIM y cuenta Xiaomi).
- [ ] Conecta el cable, desbloquea y acepta **"Permitir siempre desde este ordenador"**.
- [ ] Desde Play Store: **Shizuku**, **Reconocimiento y síntesis de voz de Google**, Google Wallet, la app **Google** y Gemini.
- [ ] Abre **la app Google una vez** (si no, HyperOS rechaza poner Gemini como asistente).
- [ ] **NO instales** la app de Temas global de Xiaomi: rompe Ajustes → Personalización.
  Si ya está, se arregla con `adb shell pm uninstall-system-updates com.android.thememanager`.

## B. Kit (`bash 00_MENU.sh`)
- [ ] Edita antes `config/apps_prioritarias.txt` con sus apps (WhatsApp, bancos…).
- [ ] **1** Diagnóstico → **2** Arreglar notificaciones (también protege Servicios de Google Play).
- [ ] **3** Limitar apps chinas · **4** Optimizar · **5** Silenciar apps · **6** Google Calendar.
- [ ] **12** Voz de navegación (Waze habla).
- [ ] **14** Gemini como asistente · **15** Google Wallet como app de pago NFC.
- [ ] **17** Guardian → sigue [guardian/GUIA_GUARDIAN.md](../guardian/GUIA_GUARDIAN.md) (Termux + Termux:Boot + Shizuku).
  - En `guardian.conf`: `WALLET_DOBLE=1` si quieres Wallet con doble pulsación, y `DORMIR="..."` con las apps chinas a dormir.
- [ ] **18** Ajustes extra: reloj doble con hora de China, foto con doble pulsación de volumen, asistente, fondo de bloqueo, Wallet con doble pulsación y navegador.

## C. A mano en el móvil (no se puede por ADB)
- [ ] **"Sin restricciones"** de batería para las apps prioritarias, **Shizuku**, **Termux** y **Termux:Boot**:
  Ajustes → Apps → (app) → Ahorro de batería. Pulsa primero "Ahorro" y después "Sin restricciones", para que Xiaomi lo guarde.
- [ ] **Candado** en la multitarea para WhatsApp, Shizuku, Termux y Termux:Boot.
- [ ] **Shizuku:** Emparejar + Iniciar con la depuración inalámbrica y aceptar **"Permitir siempre en esta red"**.
  Si no salen los botones de la notificación de emparejamiento: estilo de notificaciones **"Android"** mientras tanto (luego "Clásico").
- [ ] **Abrir cada app una vez** e iniciar sesión: mientras no se abra, no recibe avisos.
- [ ] **Waze:** Ajustes → Voz y sonido → "Reproducir el sonido por el altavoz del teléfono" **desactivado**.
- [ ] Copia de seguridad de **Google One** activada.

## D. Comprobaciones finales
- [ ] **7** Comprobar notificaciones: WhatsApp y llamada con el móvil bloqueado unos minutos.
- [ ] **8** VoLTE durante una llamada.
- [ ] **Reinicia dos veces**: el guardian debe arrancar solo (en el 1.er reinicio Shizuku puede volver a pedir permiso para Termux).
- [ ] Doble pulsación del botón de encendido → abre Wallet · mantener pulsado → Gemini.
- [ ] Pago con Google Wallet (requisitos en [GUIA_WALLET.md](GUIA_WALLET.md)).

## Causas conocidas (por si algo falla)
| Síntoma | Causa | Arreglo |
|---|---|---|
| WhatsApp no avisa con el móvil bloqueado | El congelador (Greezer) duerme la app | Script 2 + "Sin restricciones" + candado |
| WhatsApp falla "a veces" | El congelador duerme **Servicios de Google Play** (FCM) | `MILLET_NO_RESTRICT_APP`; el **guardian** lo mantiene |
| Waze "intenta hablar" y no se oye | No hay motor de texto a voz | Script 12 (Voz de Google) |
| Asistente vuelve a XiaoAI tras reiniciar | HyperOS lo resetea en cada arranque | Guardian (`GEMINI=1`) |
| Mantener pulsado abre Gemini pero el sistema sigue con XiaoAI | El rol de asistente no cambió | Opción 18 (o el guardian lo corrige solo) |
| En Ajustes solo sale la wallet china | Valor por defecto de la ROM | Script 15 |
| Doble pulsación del botón abre Mi Pay | Ajustes no ofrece Google Wallet | Opción 18 + `WALLET_DOBLE=1` en el guardian |
| Al bajar dos veces el volumen hace una foto | Atajo de cámara de serie | Opción 18 |
| El reloj de inicio muestra la hora de China | Reloj doble con ciudad de origen Shanghái | Opción 18 |
| Llamada de **WhatsApp** no se coge con el botón del casco/intercomunicador | WhatsApp no se integra con el sistema de llamadas en esta ROM: usa una "llamada virtual" solo para el tono y el botón la cuelga | Sin solución por ajustes: coger desde la pantalla. Las llamadas normales sí funcionan |
| La llamada va a otro auricular | Varios dispositivos de llamadas conectados (p. ej. gafas con altavoz) | Desconectar los que no uses al ir en moto |
| El guardian no arranca tras reiniciar fuera de casa | Shizuku solo arranca en WiFi de confianza | Volver a esa WiFi o conectar por cable |
