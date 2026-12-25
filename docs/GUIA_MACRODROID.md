# Guía MacroDroid + Shizuku (Xiaomi ROM china)

> ⚠️ **Guía antigua.** La versión gratuita de MacroDroid deja de ejecutar macros cuando se acaban sus días gratis. Usa el **[Guardian](../guardian/GUIA_GUARDIAN.md)** (opción 7 del menú), que hace lo mismo gratis y sin anuncios. Esta guía se mantiene solo como referencia.


Hacen falta dos macros. Se crean una sola vez a mano y luego funcionan solas, también después de reiniciar.
La versión gratuita de MacroDroid permite hasta 5 macros y solo usamos 2. Los anuncios salen al abrir la app, nunca cuando una macro se ejecuta.

## 0. Requisitos (instalar desde Play Store)
- **MacroDroid**
- **Shizuku**: le da a MacroDroid permisos de nivel ADB, necesarios para la macro 2.
- Con el móvil conectado al Mac, ejecuta `bash extra/macrodroid_antiguo.sh`. Copia el script al móvil y da los permisos.
- **Pon MacroDroid y Shizuku en "Sin restricciones"**: Ajustes → Apps → (la app) → Ahorro de batería. Pulsa primero "Ahorro de batería" y después "Sin restricciones", para que Xiaomi lo guarde de verdad.
  Sin esto, el congelador duerme a MacroDroid (lo hacía el 93 % del tiempo) y las macros no saltan.

## 1. Arrancar Shizuku (la primera vez)
- Activa **Opciones de desarrollador → Depuración inalámbrica**, abre Shizuku y pulsa **Emparejar** y luego **Iniciar**.
  También puedes iniciarlo desde el Mac con el comando que muestra la app (`adb shell sh /storage/emulated/0/Android/data/moe.shizuku.privileged.api/start.sh`).
- En el móvil de pruebas, Shizuku vuelve a arrancar solo al encender el móvil. Si alguna vez no lo hace, ábrelo y pulsa Iniciar.

## 2. Macro "Gemini al arrancar"
HyperOS vuelve a poner XiaoAI como asistente en cada arranque. Esta macro deja a Gemini al mantener pulsado el botón de encendido.
- **Disparador:** Arranque del dispositivo
- **Acciones:**
  1. Espera antes de la siguiente acción: 30 s
  2. Configuración del sistema → Secure → `voice_interaction_service` = `com.google.android.googlequicksearchbox/com.google.android.voiceinteraction.GsaVoiceInteractionService` (tipo cadena)
  3. Configuración del sistema → Secure → `voice_recognition_service` = `com.google.android.googlequicksearchbox/com.google.android.voicesearch.serviceapi.GoogleRecognitionService` (tipo cadena)
  4. Configuración del sistema → Global → `power_button_long_press` = `5` (tipo entera)
  5. Configuración del sistema → System → `long_press_power_key` = `launch_google_search` (tipo cadena)

## 3. Macro "Proteger avisos" (IMPRESCINDIBLE para WhatsApp)
Cuando Xiaomi reescribe la lista de apps protegidas (al instalar una app o cambiar un ajuste de batería) quita Servicios de Google Play, y los avisos vuelven a fallar. Esta macro lo vuelve a añadir en unos 10 segundos.
- **Disparadores:**
  1. Cambio de Configuración del sistema → marcar solo **System** → texto `MILLET_NO_RESTRICT_APP`
  2. Arranque del dispositivo
- **Acciones:**
  1. Espera antes de la siguiente acción: 10 s
  2. Comandos de Script → modo **Shizuku** → `sh /data/local/tmp/proteger_avisos.sh`
     La primera vez, Shizuku pregunta "¿Permitir MacroDroid?" → **Permitir siempre**.
- **Comprobar:** en el editor, mantén pulsada la acción y elige "Probar acción". Cada vez que actúa, el script lo anota en `/data/local/tmp/proteger_avisos.log`.

> Una acción "Configuración del sistema" NO sirve para esta clave: Android bloquea en silencio que una app normal escriba ese ajuste privado. Por eso se usa Shizuku.
