# Checklist: configurar el Xiaomi (ROM china) nuevo

Lista de lo imprescindible, aprendido configurando un Xiaomi 18 Pro Max chino (dic 2026). Sigue el orden.

## A. Antes de empezar (en el móvil)
- [ ] Opciones de desarrollador activadas. Activa **Depuración USB** y **Depuración USB (ajustes de seguridad)**.
- [ ] Conecta el móvil por cable al Mac, ejecuta `bash ~/xiaomi-lab/bridge.sh` (o el kit directamente) y acepta "Permitir depuración USB".
- [ ] Instala desde Play Store: **MacroDroid**, **Shizuku** y **Reconocimiento y síntesis de voz de Google**.
- [ ] **NO instales** la app de Temas global de Xiaomi, porque rompe Ajustes → Personalización.
  Si ya está instalada, se arregla con `pm uninstall-system-updates com.android.thememanager`.

## B. Kit (`bash 00_MENU.sh`)
- [ ] **1** Diagnóstico.
- [ ] **2** Arreglar notificaciones. Edita antes `config/apps_prioritarias.txt` con las apps nuevo: WhatsApp, bancos, etc.
  Ahora también protege Servicios de Google Play.
- [ ] **3** Limitar apps chinas · **4** Optimizar · **5** Silenciar apps · **6** Google Calendar.
- [ ] **12** Voz de navegación: motor de texto a voz para Waze.
- [ ] **14** Gemini como asistente (opcional).
- [ ] **15** Google Wallet como app de pago NFC (si en Ajustes solo sale la wallet china).
- [ ] **13** Protección automática de avisos, y después crea las macros con `GUIA_MACRODROID.md`.

## C. A mano en el móvil (no se puede por ADB)
- [ ] Ajustes → Apps → **Ahorro de batería → "Sin restricciones"** para WhatsApp, las apps prioritarias, **MacroDroid**, **Shizuku** y **Voz de Google**.
  Pulsa primero "Ahorro de batería" y después "Sin restricciones", para que Xiaomi lo guarde.
- [ ] Bloquear WhatsApp en la multitarea: mantén pulsada la tarjeta y toca el candado.
- [ ] Shizuku: Emparejar + Iniciar con la depuración inalámbrica (ver guía).
- [ ] Macros "Gemini al arrancar" (si se quiere Gemini) y "Proteger avisos".
- [ ] Waze: Ajustes → Voz y sonido → "Usar sonido desde el teléfono" **desactivado**.
- [ ] Copia de seguridad de Google One activada.

## D. Comprobaciones finales
- [ ] **7** Comprobar notificaciones: un WhatsApp y una llamada con el móvil bloqueado unos minutos.
- [ ] **8** VoLTE durante una llamada.
- [ ] Reinicia el móvil y vuelve a pasar el 7. Comprueba también que Shizuku sigue "ejecutándose".
- [ ] Pago con Google Wallet (requisitos en `GUIA_WALLET.md`).

## Causas conocidas (por si algo falla)
| Síntoma | Causa | Arreglo |
|---|---|---|
| WhatsApp no avisa con el móvil bloqueado | El congelador (Greezer) duerme la app | Script 2 + Sin restricciones + candado en la multitarea |
| WhatsApp falla "a veces" | El congelador duerme **Servicios de Google Play** (FCM) | `MILLET_NO_RESTRICT_APP` + macro "Proteger avisos" |
| Waze "intenta hablar" y no se oye | No hay motor de texto a voz | Script 12 (Voz de Google) |
| Las macros no saltan | El congelador duerme MacroDroid | MacroDroid en "Sin restricciones" |
| Asistente vuelve a XiaoAI | HyperOS lo resetea en cada arranque | Macro "Gemini al arrancar" |
