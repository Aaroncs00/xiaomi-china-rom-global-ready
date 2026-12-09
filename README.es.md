# Xiaomi ROM China → lista para usar como una ROM Global 🇨🇳➡️🇪🇺

**🌐 Idioma:** [English](README.md) · **Español**

¿Te has comprado un Xiaomi **versión china** (más barato, sale antes) y quieres usarlo en Europa como móvil principal?
La ROM china funciona, pero viene con trampas: **WhatsApp no avisa con el móvil bloqueado**, las llamadas no entran, Waze no habla, apps chinas en segundo plano…

Este kit lo arregla **sin root y sin desbloquear el bootloader**, con scripts ADB desde el ordenador y guías paso a paso.

> ⚠️ **Qué NO es:** no cambia la ROM china por la europea (para eso hay que desbloquear el bootloader, con lo que se pierden Google Wallet y muchas apps de bancos).
> Lo que hace es que **la ROM china se comporte como una global** en lo que importa en el día a día.

✅ Sin root · ✅ Google Wallet y bancos siguen funcionando · ✅ Todo reversible (`99_revertir.sh`) · ✅ Guarda el estado original de cada móvil antes de tocar nada

**✅ Probado en: XIAOMI 18 PRO MAX — VERSIÓN CHINA** (nombre interno madrid), HyperOS OS4.0.31.0.XEOCNXM, Android 17, operador español (VoLTE y banda 20 OK).
También probado en el **Xiaomi 18 Pro — versión china** (nombre interno hongkong, HyperOS OS4.0.33.0.XFRCNXM).
Debería servir para otros Xiaomi / Redmi / POCO con ROM china y HyperOS 3–4.

---

## 🧭 ¿Qué problemas arregla?

| Problema en la ROM china | Por qué pasa | Cómo lo arregla el kit |
|---|---|---|
| WhatsApp / llamadas no llegan con el móvil bloqueado | El "congelador" de Xiaomi (*Greezer*) congela las apps y rechaza sus avisos | Inicio automático, segundo plano, "Bloquear apps" y lista de apps protegidas |
| Los avisos fallan **"a veces"**, aunque todo lo anterior esté bien | El congelador también duerme **Servicios de Google Play**, que es quien trae TODOS los avisos | Lo añade a la lista oculta que el congelador respeta (`MILLET_NO_RESTRICT_APP`) y una macro lo mantiene ahí |
| Waze "intenta hablar" y no se oye | La ROM china **no trae motor de texto a voz** | Instala y configura el de Google |
| Apps chinas consumiendo en segundo plano | Bloatware de serie | Les prohíbe el segundo plano |
| El asistente vuelve a XiaoAI en cada reinicio | HyperOS lo restablece al arrancar | Macro que deja Gemini en el botón de encendido |
| Google Calendar no se ve en el calendario de Xiaomi ni en la pantalla trasera | Calendarios ocultos por defecto | Los hace visibles |
| Google Wallet / pago NFC | Funciona con el bootloader bloqueado; algunas ROM chinas solo ofrecen la wallet china como app de pago | [GUIA_WALLET.md](GUIA_WALLET.md): requisitos, arreglo (`13_wallet_nfc.sh`) y qué no tocar |

## 1. Lo que necesitas
- Un ordenador **Mac o Linux** con Terminal (en Windows: WSL).
- **adb**: en Mac, `brew install android-platform-tools` (Homebrew: https://brew.sh).
- Un cable USB-C **de datos** (algunos cables solo cargan).

## 2. Preparar el móvil (una vez)
1. Ajustes → Sobre el teléfono → toca **7 veces** "Versión de HyperOS".
2. Ajustes → Ajustes adicionales → **Opciones de desarrollador** → activa:
   - **Depuración USB**
   - **Depuración USB (ajustes de seguridad)**. Necesita SIM y cuenta Xiaomi iniciada.
3. Conecta el móvil al ordenador, desbloquéalo y acepta **"Permitir siempre desde este ordenador"**.

## 3. Uso
```bash
git clone https://github.com/Aaroncs00/xiaomi-china-rom-global-ready.git
cd xiaomi-china-rom-global-ready
bash 00_MENU.sh
```
Para un móvil nuevo sigue **[CHECKLIST_MOVIL_NUEVO.md](CHECKLIST_MOVIL_NUEVO.md)**, que lleva todo en orden.
Lo que hay que hacer a mano en el móvil está en **[GUIA_PASO_A_PASO.md](GUIA_PASO_A_PASO.md)** y **[GUIA_MACRODROID.md](GUIA_MACRODROID.md)**.

## 4. Personaliza las listas (carpeta `config/`)
| Archivo | Para qué |
|---|---|
| `apps_prioritarias.txt` | Apps cuyos avisos y llamadas DEBEN llegar: WhatsApp, Telegram, Gmail, bancos españoles comunes… |
| `apps_silenciar.txt` | Apps a las que se bloquean todas las notificaciones |
| `bloatware_cn.txt` | Apps chinas a las que se prohíbe el segundo plano |

Va una app por línea y `#` marca un comentario. Las apps que no estén instaladas se saltan.
Si no sabes el nombre de paquete de una app: Menú → opción 9 → `buscar`.

## 5. Scripts
| Script (opción del menú) | Qué hace | ¿Cambia algo? |
|---|---|---|
| `01_diagnostico.sh` (1) | Informe: sistema, batería, red, NFC, calendario, estado de los arreglos | No |
| `02_arreglar_notificaciones.sh` (2) | ⭐ **El importante.** Protege las apps prioritarias y Servicios de Google Play del congelador | Sí |
| `03_comprobar_notificaciones.sh` (7) | Prueba real: ¿el congelador está bloqueando avisos? | No |
| `04_limitar_apps_chinas.sh` (3) | Prohíbe el segundo plano al bloatware chino | Sí |
| `05_optimizar_sistema.sh` (4) | Animaciones a 0,5x y privacidad | Sí |
| `06_silenciar_apps.sh` (5) / `07_notificaciones_app.sh` (9) | Silenciar o permitir notificaciones | Sí |
| `08_calendario_google.sh` (6) | Google Calendar visible en el calendario de Xiaomi y en la pantalla trasera | Sí |
| `09_comprobar_red_volte.sh` (8) | Durante una llamada: ¿VoLTE? ¿banda 20? | No |
| `10_voz_navegacion.sh` (12) | Motor de voz de Google para que Waze hable | Sí |
| `11_proteger_avisos_auto.sh` (13) | Prepara la macro que mantiene protegido Servicios de Google Play | Sí |
| `12_gemini_asistente.sh` (14) | Gemini en el botón de encendido (+ permisos para MacroDroid) | Sí |
| `13_wallet_nfc.sh` (15) | Google Wallet como app de pago NFC por defecto (si solo deja la wallet china) | Sí |
| `15_guardian.sh` (17) | **Guardian**: sustituto gratuito y open source de MacroDroid (Termux + Termux:Boot + Shizuku). Mantiene los servicios de Google protegidos del congelador, duerme las apps chinas que no se pueden borrar, mantiene Gemini como asistente en el botón de encendido y la **doble pulsación del botón → Google Wallet** (HyperOS China solo ofrece ahí Mi Pay/Alipay/WeChat). Ver [guardian/GUIA_GUARDIAN.md](guardian/GUIA_GUARDIAN.md) | Sí |
| `99_revertir.sh` (99) | Deshace todo lo que el kit cambió en ESE móvil | Sí |

## 6. Problemas frecuentes
| Síntoma | Solución |
|---|---|
| "No hay ningún móvil autorizado" | Desbloquea el móvil y acepta el aviso de depuración. Prueba otro cable. |
| `SecurityException` al cambiar ajustes | Activa **"Depuración USB (ajustes de seguridad)"**. |
| WhatsApp sigue sin avisar | Ajustes → Apps → WhatsApp → Ahorro de batería → **Sin restricciones**, ponle el candado en la multitarea y ejecuta el script 7. |
| Los avisos fallan solo a veces | Comprueba la macro "Proteger avisos" ([GUIA_MACRODROID.md](GUIA_MACRODROID.md)). |
| Waze no habla por el Bluetooth | Script 12, y en Waze → Voz y sonido → "Usar sonido desde el teléfono" **desactivado**. |
| Las macros no saltan | MacroDroid y Shizuku en **"Sin restricciones"**, porque si no el congelador los duerme. |

## 7. Lo que NO se puede hacer sin root
- Desinstalar o desactivar apps chinas del sistema.
- Controlar directamente el congelador (*Greezer*).
- Widgets de terceros en la pantalla trasera.
- Android Auto y Quick Share no existen en la ROM china.

## 8. ⚠️ Avisos
- **No desbloquees el bootloader ni rootees:** perderías Wallet y apps de bancos, y en móviles chinos es difícil de revertir.
- Úsalo solo en tus móviles o con permiso de su dueño. Lo usas bajo tu responsabilidad.
- Xiaomi Cloud en la ROM china guarda los datos en China: mejor usa Google Fotos y Drive.
- Los mensajes de los scripts están en español.

---
Hecho a base de diagnosticar un Xiaomi 18 Pro Max chino real con `dumpsys`, `logcat` y mucha paciencia. Si te sirve, ⭐ al repo.
