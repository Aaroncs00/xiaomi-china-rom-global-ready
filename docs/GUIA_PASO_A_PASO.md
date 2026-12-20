# Guía paso a paso — dejar un Xiaomi ROM china listo (≈ 30 min)

Marca cada casilla según avances. 🖥️ = lo hace el kit desde el Mac · 📱 = a mano en el móvil.

## Fase 0 — Preparación
- [ ] 📱 Iniciar sesión con **cuenta de Google** (Ajustes > Cuentas) y comprobar que hay **Play Store**.
- [ ] 📱 Instalar las apps habituales (WhatsApp, bancos, Gmail, Google Calendar, Google Wallet…).
- [ ] 📱 Activar **Depuración USB** + **Depuración USB (ajustes de seguridad)** (ver README §2).
- [ ] 🖥️ Editar `config/apps_prioritarias.txt` y `config/apps_silenciar.txt` para esta persona.

## Fase 1 — Kit automático
- [ ] 🖥️ `bash 00_MENU.sh` → opción **10 (TODO DE GOLPE)**. Responde a lo que pregunte.
- [ ] 🖥️ Lee el final de la opción 2: lista de apps **"detenidas"**.
- [ ] 🖥️ Opciones **12** (voz para Waze), **14** (Gemini) y **15** (Google Wallet).
- [ ] 🖥️ Opción **17**: Guardian → sigue [guardian/GUIA_GUARDIAN.md](../guardian/GUIA_GUARDIAN.md) para que todo se mantenga tras reiniciar.
- [ ] 🖥️ Opción **18**: ajustes extra (reloj doble, foto con volumen, Wallet con doble pulsación, navegador…).

## Fase 2 — Ajustes a mano (no se pueden por ADB)
- [ ] 📱 **Para cada app prioritaria** (mantén pulsado el icono > ⓘ Info):
  - [ ] **Inicio automático** → activado (el kit ya lo hace; comprobar).
  - [ ] **Ahorro de batería** → **Sin restricciones**.
  - [ ] Abrir la app una vez (si salió como "detenida").
- [ ] 📱 **RAM virtual / Ampliación de memoria** → desactivar (Ajustes > Ajustes adicionales > Memoria) y **reiniciar**.
      (Con 12-16 GB de RAM no hace falta y ralentiza.)
- [ ] 📱 **Copia de seguridad de Google**: Ajustes > Google > Copia de seguridad → activar "Copia de seguridad de Google One".
      En ROM china suele venir sin activar y **nunca se hace copia** si no lo activas.
- [ ] 📱 **WhatsApp** > Ajustes > Chats > Copia de seguridad → Google Drive, diaria.
- [ ] 📱 **Encontrar mi dispositivo** (Google) y **Buscar dispositivo** (Xiaomi) → activados.
- [ ] 📱 **Calendario de Xiaomi** > Ajustes → quitar **calendario lunar** y festivos chinos.
- [ ] 📱 **Game Turbo** (si juega): Seguridad > Game Turbo > cada juego > **Modo rendimiento**; activar 120 FPS dentro del juego.
- [ ] 📱 Batería > Protección de batería → **Carga optimizada** / límite de carga.
- [ ] 📱 Alertas de emergencia (ES-Alert) → activadas.

## Fase 3 — Pruebas (imprescindibles)
- [ ] **Notificaciones**: menú opción 7 → "limpiar registro" → bloquear móvil 2 min → que escriban por WhatsApp → opción 7 → "analizar". Debe salir ✅.
- [ ] **Llamada de WhatsApp** con el móvil bloqueado → debe sonar.
- [ ] **VoLTE**: haz una llamada normal y, durante ella, menú opción 8 → debe salir "Llamada HD".
- [ ] **Pago con Google Wallet** en un datáfono (importe pequeño). Doble pulsación del botón de encendido → debe abrir Wallet.
- [ ] **Reinicio**: tras 1–2 min, `adb shell sh /data/local/tmp/guardian.sh status` → **ACTIVO**.
- [ ] **Calendario**: eventos de Google visibles en el Calendario de Xiaomi y en la pantalla trasera.
- [ ] **Pantalla trasera**: con el móvil bocabajo, llega una notificación de WhatsApp.

## Fase 4 — Después de cada actualización de HyperOS
- [ ] Menú opción 7 (comprobar). Si hay bloqueos → opción 2.
- [ ] Probar Wallet y app del banco.

---
### ¿Por qué hace falta todo esto? (explicación corta)
En China las notificaciones no van por Google sino por el servicio de Xiaomi, así que la ROM china
**congela** las apps "extranjeras" en segundo plano y **rechaza** los avisos de Google (FCM).
Por eso WhatsApp solo recibía al abrirlo. El kit mete esas apps en las listas que el congelador respeta
("Bloquear apps" y su lista blanca), además de Inicio automático y Sin restricciones.
Diagnóstico real (registro del sistema): `Greezer Denial ... c2dm.intent.RECEIVE ... pkg=com.whatsapp` → tras el arreglo: 0 rechazos.
