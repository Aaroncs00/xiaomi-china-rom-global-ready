# Guardian: sustituto gratuito y open source de las macros de MacroDroid

**Por qué:** MacroDroid gratis deja de ejecutar las macros cuando se acaban sus "días gratuitos".
Guardian hace lo mismo que las macros "Proteger avisos" y "Gemini al arrancar", sin apps de pago ni anuncios.

**Índice:** [Qué hace](#qué-hace) · [Piezas](#piezas-todas-gratis) · [Instalación](#instalación-paso-a-paso) · [Comandos](#comandos-útiles) · [Problemas](#problemas-encontrados-y-solución--móvil-de-pruebas-9-dic-2026) · [Wallet con doble pulsación](#doble-pulsación-del-botón-de-encendido--google-wallet) · [Modo dormida](#modo-dormida-para-apps-chinas-dormir) · [Asistente](#asistente)

> Instalación rápida: menú **opción 17** (`17_guardian.sh`) copia el guardian al móvil, extrae `rish` y deja el instalador de Termux en `Descargas/guardian/`. Luego solo hay que seguir los pasos 2–7.

## Qué hace
- **Al arrancar** (tras 30 s): pone Gemini al mantener pulsado el botón de encendido.
- **Cada 30 s:**
  - Si Xiaomi quita *Servicios de Google Play* (u otras apps de `PROTEGER`) de la lista protegida del congelador (`MILLET_NO_RESTRICT_APP`), las vuelve a añadir.
  - Si HyperOS devuelve el asistente a XiaoAI, vuelve a poner Gemini.
  - Opcional (`WALLET_DOBLE=1`): doble pulsación del botón de encendido → Google Wallet.
- **Cada ~5 min** (opcional, `DORMIR="..."`): mantiene dormidas las apps chinas que no se pueden borrar.
- Vuelve a poner el **candado de la multitarea** a las apps de `PROTEGER` si HyperOS lo quita.
- Opcional (`BOTON_PLAY="paquete/receptor"`): el botón play de los auriculares o del casco siempre despierta esa app (p. ej. Spotify), aunque tras un reinicio Android lo haya olvidado.
- Opcional (`ABRIR_AL_ARRANCAR="..."`): tras encender el móvil, abre esas apps un momento y vuelve al inicio (p. ej. Spotify, para que el botón play del casco la despierte).
- Corre con permisos de ADB (uid 2000), no como una app, así que **el congelador de Xiaomi no puede dormirlo**.
- Registro en `/data/local/tmp/guardian.log`.

## Piezas (todas gratis)
| Pieza | Para qué | De dónde |
|---|---|---|
| `guardian.sh` + `guardian.conf` | El vigilante y su configuración | Este kit → se copian a `/data/local/tmp/` |
| **Shizuku** | Da permisos de ADB sin cable. Ya arranca solo al encender el móvil. | Play Store |
| **rish** | Comando de Shizuku para usar esos permisos desde una terminal | Shizuku → "Usar Shizuku en apps de terminal" → Exportar |
| **Termux** + **Termux:Boot** | Lanzan el guardian al encender el móvil | **F-Droid** (no la versión de Play Store) |

## Instalación paso a paso
1. **Copiar el guardian al móvil** (con cable, desde el Mac):
   ```bash
   adb push guardian/guardian.sh guardian/guardian.conf /data/local/tmp/
   adb shell chmod 755 /data/local/tmp/guardian.sh
   adb shell sh /data/local/tmp/guardian.sh start     # ya queda funcionando hasta el próximo reinicio
   ```
2. **Instalar F-Droid:** desde https://f-droid.org/F-Droid.apk (descarga → abrir → permitir instalar).
3. **En F-Droid, instalar Termux y Termux:Boot.**
   - Abre **Termux:Boot una vez** desde su icono, para que Android le deje ejecutarse al arrancar.
4. **Exportar rish:** el script `17_guardian.sh` del kit lo extrae solo a `Download/rish`. A mano: abre Shizuku → "Usar Shizuku en apps de terminal" → Exportar archivos → elige una carpeta, por ejemplo `Download/rish`.
5. **En Termux** (copiar y pegar):
   ```bash
   termux-setup-storage                         # aceptar permiso de almacenamiento
   mkdir -p ~/bin ~/.termux/boot
   cp ~/storage/downloads/rish/rish ~/storage/downloads/rish/rish_shizuku.dex ~/bin/
   sed -i 's/PKG/com.termux/' ~/bin/rish 2>/dev/null; chmod 700 ~/bin/rish
   cat > ~/.termux/boot/guardian << 'X'
   #!/data/data/com.termux/files/usr/bin/sh
   sleep 40     # espera a que Shizuku esté listo
   ~/bin/rish -c 'sh /data/local/tmp/guardian.sh start'
   X
   chmod 700 ~/.termux/boot/guardian
   ~/bin/rish -c 'sh /data/local/tmp/guardian.sh status'
   ```
   La primera vez, Shizuku pregunta **"¿Permitir Termux?"** → **Permitir siempre**.
6. **Batería y candado:** pon **Termux**, **Termux:Boot** y **Shizuku** en **"Sin restricciones"**: Ajustes → Apps → (app) → Batería, pulsando primero "Ahorro" y luego "Sin restricciones". Ponles también el **candado** en la multitarea.
6b. **Xiaomi: inicio automático.** Sin él, Termux:Boot no actúa al arrancar. Por ADB:
   `for p in com.termux com.termux.boot moe.shizuku.privileged.api; do adb shell cmd appops set $p 10008 allow; done`
6c. **Android 17 bloquea instalar Termux** ("Unsafe app blocked": hecho para Android 9). Hay que instalarlo por ADB **solo a estas dos apps**:
   `adb shell pm install -r --bypass-low-target-sdk-block /data/local/tmp/com.termux_1002.apk` (y lo mismo con `com.termux.boot_1000.apk`).
   APKs oficiales: https://f-droid.org/repo/com.termux_1002.apk y https://f-droid.org/repo/com.termux.boot_1000.apk
> **Vigilante (dic 2026):** el script de Termux:Boot que crea `instalar_en_termux.sh` ya no se rinde a los 2,5 min: comprueba el guardian cada 5 min y lo relanza si se cae; si Shizuku no arranca (reinicio fuera de una WiFi de confianza) reintenta sin límite y, a los 10 min, **abre la app Shizuku** para que pulses *Iniciar*. Registro: `~/vigilante.log` en Termux.

7. **Comprobar:** reinicia el móvil, espera 1–2 minutos y ejecuta en Termux:
   `~/bin/rish -c 'sh /data/local/tmp/guardian.sh status'` → debe decir **ACTIVO**.
8. Cuando todo funcione, **desactiva o desinstala MacroDroid**.

## Comandos útiles
| Qué | Comando (desde Termux con `~/bin/rish -c '...'`, o desde el Mac con `adb shell`) |
|---|---|
| Estado | `sh /data/local/tmp/guardian.sh status` |
| Parar | `sh /data/local/tmp/guardian.sh stop` |
| Arrancar | `sh /data/local/tmp/guardian.sh start` |
| Ver registro | `cat /data/local/tmp/guardian.log` |

Para proteger más apps del sistema, añádelas a `PROTEGER` en `guardian.conf`.
Las apps normales no hacen falta aquí: basta con ponerlas en "Sin restricciones".

## Problemas encontrados (y solución) — móvil de pruebas, 9-dic-2026
| Síntoma | Causa | Solución |
|---|---|---|
| "Unsafe app blocked" al instalar Termux | Android 17 bloquea apps hechas para Android 9 | `pm install --bypass-low-target-sdk-block` (solo Termux y Termux:Boot) |
| Brave no descarga el APK, sin error | Aviso "El archivo puede ser dañino" escondido | Pulsar "Descargar igualmente" |
| Tras el 1er reinicio, el guardian no arranca y rish da "Request timeout" | Shizuku vuelve a pedir permiso para Termux (el primero no se guardó) | Conceder "Permitir siempre" otra vez; el script reintenta solo durante ~2,5 min. En el 2º reinicio ya arranca solo |
| Comprobar permisos de Shizuku | La pantalla "Authorized N apps" puede salir desactualizada | Mirar `/data/user_de/0/com.android.shell/shizuku.json` |
| Al emparejar Shizuku no salen los botones de la notificación para meter el código | El estilo de notificaciones "Clásico" de HyperOS esconde las acciones | Ajustes → Notificaciones y barra de estado → Estilo → **Android** mientras emparejas; luego vuelve a "Clásico" |
| `INSTALL_FAILED_USER_RESTRICTED` al instalar por cable | HyperOS pide confirmar en pantalla cada instalación por USB | Pulsar **"Instalar"** en el móvil |
| "Depuración inalámbrica: no se permite en esta red" | La WiFi no está marcada como de confianza | Activarla a mano en Ajustes y aceptar **"Permitir siempre en esta red"** |

> **Limitación:** Shizuku arranca solo mediante la *depuración inalámbrica*, que solo funciona en WiFi de confianza. Si el móvil se reinicia fuera de casa, el guardian no arranca hasta volver a esa WiFi (o conectarlo por cable). Mientras tanto todo sigue funcionando; solo se pierde la reparación automática.

**Resultado verificado:** tras reiniciar, el guardian arranca solo en ~40 s, sin avisos.

## Doble pulsación del botón de encendido → Google Wallet
HyperOS China solo ofrece Mi Pay, Alipay o WeChat en *Ajustes → Ajustes adicionales → Accesos directos por gestos → Pulsa dos veces el Botón de encendido*. Google Wallet no aparece, pero el sistema acepta un valor oculto:

```sh
settings put system double_click_power_key launch_QAW_wallet   # abre la wallet predeterminada (Quick Access Wallet)
settings put secure double_tap_power_button_gesture_enabled 1
settings put secure double_tap_power_button_gesture 1
```

Con `WALLET_DOBLE=1` en `guardian.conf`, el guardian lo restablece si HyperOS lo cambia. No elijas otra opción en ese menú de Ajustes: el guardian la pisaría a los 30 s.
> Ojo: poner `double_click_power_key=none` **no** funciona con el botón físico (HyperOS se queda la pulsación); hay que usar `launch_QAW_wallet`.

## Modo dormida para apps chinas (`DORMIR`)
HyperOS China no deja desinstalar ni desactivar sus apps del sistema sin root (`Cannot disable system packages` / `only root can delete system app`). Lo más que se puede hacer es dormirlas: sin segundo plano, sin inicio automático y en el cubo `restricted`.

Pon los paquetes en `DORMIR="..."` dentro de `guardian.conf`. Cada ~5 min el guardian vuelve a aplicar el modo dormida si Xiaomi lo deshace y cierra las que el sistema arranca al encender.
> Algunas (telemetría, anuncios del sistema, navegador y buscador de Xiaomi) las relanza el propio sistema al instante: siguen sin permiso de segundo plano, pero no se pueden mantener cerradas sin root.

Las apps chinas que **no son del sistema** sí se pueden quitar para el usuario: `pm uninstall --user 0 <paquete>` (se recupera con `cmd package install-existing <paquete>`). Algunas devuelven `Failure [-1000]` porque Xiaomi las protege: esas, a `DORMIR`.

## Asistente
Además de los ajustes de Gemini, el guardian comprueba el **rol de asistente** de Android (`cmd role get-role-holders android.app.role.ASSISTANT`), que en la ROM china puede seguir apuntando a XiaoAI aunque el botón abra Gemini.

## Consejos para que no falle nunca
- **Más WiFi de confianza:** Shizuku arranca solo en cualquier WiFi donde hayas aceptado "Permitir siempre en esta red" en la depuración inalámbrica (casa, trabajo, familia…). Cuantas más, menos veces dependerás de pulsar *Iniciar*.
- **No cierres deslizando** (multitarea) las apps que dependan de una conexión Bluetooth continua: HyperOS las mata aunque tengan candado. Usa el botón X de "cerrar todo", que respeta el candado.
- **Nunca "Forzar detención"** a Termux, Shizuku ni a las apps protegidas.
