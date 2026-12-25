# Xiaomi ROM china → lista para usar en Europa 🇨🇳➡️🇪🇺

![No root](https://img.shields.io/badge/root-sin%20root-success) ![HyperOS](https://img.shields.io/badge/HyperOS-3%E2%80%934%20China-orange) ![Android](https://img.shields.io/badge/Android-15%E2%80%9317-3DDC84) ![Shell](https://img.shields.io/badge/hecho%20con-bash%20%2B%20adb-informational)  ![License: MIT](https://img.shields.io/badge/license-MIT-blue)

**🌐 Idioma:** [English](README.md) · **Español**

¿Te has comprado un Xiaomi **versión china** (más barato, sale antes) y lo quieres usar como móvil principal en Europa?
La ROM china funciona, pero tiene sorpresas desagradables: **WhatsApp no avisa con el móvil bloqueado**, las llamadas no suenan, Waze no habla, las apps chinas trabajan en segundo plano, el asistente vuelve a XiaoAI…

Este kit lo arregla **sin root y sin desbloquear el bootloader**, con scripts ADB desde el ordenador, un pequeño "guardian" en el móvil que mantiene los arreglos tras cada reinicio y guías paso a paso.

> ⚠️ **Qué NO es:** no cambia la ROM china por la europea (para eso hay que desbloquear el bootloader, con lo que se pierden Google Wallet y muchas apps de bancos).
> Lo que hace es que **la ROM china se comporte como la global** en lo que importa en el día a día.

✅ Sin root · ✅ Google Wallet y bancos siguen funcionando · ✅ Todo reversible (`99_revertir.sh`) · ✅ Guarda el estado original de cada móvil antes de tocar nada · ✅ Gratis y open source (sin apps de pago)

**✅ Probado en: XIAOMI 18 PRO MAX — VERSIÓN CHINA** (nombre interno madrid), HyperOS OS4.0.31.0.XEOCNXM, Android 17, operador español (VoLTE y banda 20 OK).
También probado en el **Xiaomi 18 Pro — versión china** (nombre interno hongkong, HyperOS OS4.0.33.0.XFRCNXM).
Debería servir en otros Xiaomi / Redmi / POCO con ROM china y HyperOS 3–4.

**Índice:** [Qué arregla](#-qué-arregla) · [Empezar](#-empezar) · [Orden recomendado](#-orden-recomendado) · [Documentación](#-documentación) · [Scripts](#-scripts) · [El guardian](#-el-guardian) · [Problemas](#-problemas-frecuentes) · [Limitaciones](#-limitaciones-conocidas) · [Avisos](#%EF%B8%8F-avisos)

---

## 🧭 ¿Qué arregla?

| Problema en la ROM china | Por qué pasa | Cómo lo arregla el kit |
|---|---|---|
| WhatsApp no avisa / no suenan las llamadas con el móvil bloqueado | El "congelador" de Xiaomi (*Greezer*) congela las apps y rechaza sus avisos | Inicio automático, segundo plano, candado y lista de apps protegidas (script 2) |
| Los avisos fallan **"a veces"**, aunque esté todo lo anterior | El congelador también duerme **Servicios de Google Play**, que es quien entrega TODOS los avisos (FCM) | Lo añade a la lista oculta que el congelador sí respeta (`MILLET_NO_RESTRICT_APP`); el **guardian** lo mantiene ahí |
| Waze "intenta hablar" y no se oye | La ROM china viene **sin motor de texto a voz** | Instala y configura la voz de Google (script 12) |
| Apps chinas trabajando en segundo plano | Apps preinstaladas que no se pueden desinstalar sin root | Les quita el segundo plano (script 3) y las mantiene dormidas (guardian `DORMIR`) |
| El asistente vuelve a XiaoAI tras cada reinicio | HyperOS lo resetea al arrancar | Gemini en el botón de encendido (script 14) + guardian |
| Para pagar con NFC solo deja elegir la wallet china | Valor por defecto de la ROM | Google Wallet como app de pago (script 15) — [GUIA_WALLET.md](docs/GUIA_WALLET.md) |
| La doble pulsación del botón de encendido abre Mi Pay | Ajustes solo ofrece Mi Pay / Alipay / WeChat | Valor oculto `launch_QAW_wallet` → **abre Google Wallet** (opción 18 + guardian) |
| El reloj de inicio muestra **la hora de China** junto a la tuya | "Reloj doble" con Shanghái como ciudad de origen | Solo hora local (opción 18) |
| Al pulsar dos veces bajar volumen **hace una foto** | Atajo de cámara activado de serie | Desactivado (opción 18) |
| «Oye Meta, llama a X» (gafas inteligentes) llama por WhatsApp pero **no te oyen** hasta que abres WhatsApp | Android impide a WhatsApp abrir su pantalla de llamada en segundo plano, y con ello le bloquea el micrófono | Exención para que WhatsApp (y Meta AI) puedan abrirse en segundo plano (opción 19) — funciona con el móvil bloqueado |
| Google Calendar no se ve en el Calendario de Xiaomi ni en la pantalla trasera | Calendarios ocultos por defecto | Los hace visibles (script 6) |

## 🚀 Empezar

**Necesitas:** un ordenador **Mac o Linux** (en Windows: WSL), **adb** (`brew install android-platform-tools` en Mac) y un cable USB-C **de datos**.

**Preparar el móvil (una vez):**
1. Ajustes → Sobre el teléfono → pulsa **7 veces** en "Versión de HyperOS".
2. Ajustes → Ajustes adicionales → **Opciones de desarrollador** → activa **Depuración USB** y **Depuración USB (ajustes de seguridad)** (necesita SIM y cuenta Xiaomi).
3. Conecta el móvil, desbloquéalo y acepta **"Permitir siempre desde este ordenador"**.

**Ejecutar el kit:**
```bash
git clone https://github.com/Aaroncs00/xiaomi-china-rom-global-ready.git
cd xiaomi-china-rom-global-ready
bash 00_MENU.sh
```

Cambios: [CHANGELOG.md](CHANGELOG.md)

## 🧩 Orden recomendado

| Paso | Opción del menú | Tiempo |
|---|---|---|
| 1. Edita `config/apps_prioritarias.txt` (tu WhatsApp, bancos…) | — | 2 min |
| 2. Diagnóstico → arreglar avisos → limitar apps chinas → optimizar → silenciar → calendario | **10** (todo de golpe) o 1 → 2 → 3 → 4 → 5 → 6 | 5 min |
| 3. Voz para Waze · Gemini · Google Wallet | **12**, **14**, **15** | 3 min |
| 4. **Guardian** (mantiene todo tras reiniciar) | **17** + [guía del guardian](guardian/GUIA_GUARDIAN.md) | 15 min |
| 5. Ajustes extra (reloj doble, foto con volumen, Wallet con doble pulsación, navegador…) | **18** | 2 min |
| 6. Pasos a mano en el móvil ("Sin restricciones", candado, abrir cada app una vez) | [checklist](docs/CHECKLIST_MOVIL_NUEVO.md) §C | 10 min |
| 7. Pruebas: WhatsApp con el móvil bloqueado, VoLTE, reiniciar dos veces | **7**, **8** | 10 min |

## 📚 Documentación

| Documento | Cuándo leerlo |
|---|---|
| **[CHECKLIST_MOVIL_NUEVO.md](docs/CHECKLIST_MOVIL_NUEVO.md)** | ⭐ Configurar un móvil nuevo: todo en orden, más una tabla de causas conocidas |
| [GUIA_PASO_A_PASO.md](docs/GUIA_PASO_A_PASO.md) | Lo mismo, con cada paso a mano en el móvil explicado |
| [guardian/GUIA_GUARDIAN.md](guardian/GUIA_GUARDIAN.md) | Instalar y configurar el guardian (Termux + Termux:Boot + Shizuku) |
| [GUIA_WALLET.md](docs/GUIA_WALLET.md) | Google Wallet / pago NFC: requisitos, arreglo y qué no tocar |
| [GUIA_MACRODROID.md](docs/GUIA_MACRODROID.md) | *Antigua:* el método con MacroDroid, sustituido por el guardian |

### Personalizar las listas (carpeta `config/`)
| Archivo | Para qué |
|---|---|
| `apps_prioritarias.txt` | Apps cuyos avisos y llamadas TIENEN que llegar: WhatsApp, Telegram, Gmail, bancos españoles habituales… |
| `apps_silenciar.txt` | Apps cuyos avisos se bloquean del todo |
| `bloatware_cn.txt` | Apps chinas a las que se les quita el segundo plano |

Un nombre de paquete por línea; `#` empieza un comentario. Las apps que no estén instaladas se saltan.
Para saber el nombre de paquete de una app: Menú → opción 9 → `buscar`.

## 🛠 Scripts

> El número de cada script **es** su opción del menú: la opción 3 ejecuta `03_…sh`, la 17 ejecuta `17_…sh`.


| Script (opción del menú) | Qué hace | ¿Cambia algo? |
|---|---|---|
| `01_diagnostico.sh` (1) | Informe: sistema, batería, red, NFC, calendario, estado de los arreglos | No |
| `02_arreglar_notificaciones.sh` (2) | ⭐ **El más importante.** Protege las apps prioritarias y Servicios de Google Play del congelador | Sí |
| `03_limitar_apps_chinas.sh` (3) | Quita el segundo plano a las apps chinas | Sí |
| `04_optimizar_sistema.sh` (4) | Animaciones a 0,5x y privacidad | Sí |
| `05_silenciar_apps.sh` (5) / `09_gestionar_app.sh` (9) | Silenciar o permitir avisos de apps | Sí |
| `06_calendario_google.sh` (6) | Google Calendar visible en el Calendario de Xiaomi y en la pantalla trasera | Sí |
| `07_comprobar_notificaciones.sh` (7) | Prueba en vivo: ¿el congelador bloquea avisos? | No |
| `08_comprobar_red_volte.sh` (8) | Durante una llamada: ¿VoLTE activo? ¿Banda 20? | No |
| `12_voz_navegacion.sh` (12) | Voz de Google para que Waze hable | Sí |
| `14_gemini_asistente.sh` (14) | Gemini en el botón de encendido y como asistente del sistema | Sí |
| `15_wallet_nfc.sh` (15) | Google Wallet como app de pago NFC (si solo deja la wallet china) | Sí |
| `17_guardian.sh` (17) | ⭐ Instala el **guardian** (ver abajo) | Sí |
| `18_ajustes_extra.sh` (18) | Pregunta uno a uno: reloj solo con hora local, sin foto al pulsar dos veces el volumen, Google como asistente, sin carrusel chino de fondos de bloqueo, **doble pulsación del botón → Google Wallet**, navegador predeterminado | Sí |
| `19_asistente_voz_meta.sh` (19) | **Asistente de voz Meta compatible con WhatsApp**: «Oye Meta, llama a X» por WhatsApp funciona con el móvil bloqueado (gafas inteligentes) | Sí |
| `13_macrodroid_antiguo.sh` (13) | Método *antiguo* con MacroDroid | Sí |
| `99_revertir.sh` (99) | Deshace todo lo que el kit cambió en ESE móvil | Sí |

## 🛡 El guardian

Un pequeño script que corre en el móvil con permisos de ADB (vía Shizuku), así que el congelador de Xiaomi **no puede** dormirlo. Lo lanza Termux:Boot al encender. Gratis y sin anuncios: sustituye a MacroDroid, cuya versión gratuita deja de ejecutar macros al acabarse los días de prueba.

Cada 30 s vuelve a poner lo que HyperOS deshace:
- Servicios de Google Play (y las apps de `PROTEGER`) en la lista protegida del congelador.
- Gemini como asistente en el botón de encendido (`GEMINI=1`).
- Doble pulsación del botón de encendido → Google Wallet (`WALLET_DOBLE=1`).
- Cada ~5 min, mantiene dormidas las apps chinas de `DORMIR` (sin segundo plano ni inicio automático).

Configuración: [`guardian/guardian.conf`](guardian/guardian.conf) · Guía: [guardian/GUIA_GUARDIAN.md](guardian/GUIA_GUARDIAN.md)

## 🩺 Problemas frecuentes

| Síntoma | Solución |
|---|---|
| "No hay ningún móvil autorizado" | Desbloquea el móvil y acepta el aviso de depuración. Prueba otro cable. |
| `SecurityException` al cambiar ajustes | Activa **"Depuración USB (ajustes de seguridad)"**. |
| `INSTALL_FAILED_USER_RESTRICTED` | HyperOS pide confirmar en pantalla cada instalación por USB: pulsa **"Instalar"**. |
| WhatsApp sigue sin avisar | Ajustes → Apps → WhatsApp → Ahorro de batería → **Sin restricciones**, candado en la multitarea, ábrelo una vez y pasa la opción 7. |
| Los avisos fallan solo a veces | Comprueba el guardian: `adb shell sh /data/local/tmp/guardian.sh status` → debe decir **ACTIVO**. |
| No deja poner Gemini como asistente | Abre la **app Google** una vez y repite la opción 14. |
| Waze no habla por Bluetooth | Opción 12, y en Waze → Voz y sonido → "Reproducir el sonido por el altavoz del teléfono" **desactivado**. |
| Las llamadas de WhatsApp lanzadas por voz no tienen micrófono | Opción 19. Arreglo rápido en plena llamada: toca la notificación de llamada de WhatsApp. |
| El guardian no arranca tras reiniciar | Shizuku solo arranca solo en una **WiFi de confianza** (depuración inalámbrica). Ver la [guía del guardian](guardian/GUIA_GUARDIAN.md#problemas-encontrados-y-solución--móvil-de-pruebas-9-dic-2026). |

## 🚧 Limitaciones conocidas

- **Las llamadas de WhatsApp no se pueden coger con el botón de unos auriculares o intercomunicador Bluetooth** (las llamadas normales sí). En esta ROM WhatsApp no registra sus llamadas en el sistema de llamadas de Android: abre una "llamada virtual" solo para que suene el tono en el casco, y el botón la cuelga. Cógelas desde la pantalla.
- Si hay varios dispositivos Bluetooth de llamadas conectados (por ejemplo, gafas con altavoz y un intercomunicador), el audio puede irse al que no es: desconecta los que no uses.
- Sin root **no se puede** desinstalar ni desactivar las apps chinas del sistema (`Cannot disable system packages`), controlar el congelador directamente, poner widgets de terceros en la pantalla trasera ni tener Android Auto o Quick Share (no existen en la ROM china). Algunas apps chinas del sistema las vuelve a abrir el propio sistema al instante aunque estén "dormidas".

## ⚠️ Avisos
- **No desbloquees el bootloader ni rootees:** perderías Wallet y apps de bancos, y en móviles chinos es difícil de revertir.
- Úsalo solo en tus móviles o con permiso de su dueño. Bajo tu responsabilidad.
- Xiaomi Cloud en la ROM china guarda los datos en China; usa Google Fotos y Drive.

---
Hecho a base de diagnosticar dos Xiaomi chinos reales (18 Pro Max y 18 Pro) con `dumpsys`, `logcat` y mucha paciencia. Si te sirve, ⭐ al repo.
