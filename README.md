# Xiaomi China ROM → Global-ready 🇨🇳➡️🇪🇺

![No root](https://img.shields.io/badge/root-not%20needed-success) ![HyperOS](https://img.shields.io/badge/HyperOS-3%E2%80%934%20China-orange) ![Android](https://img.shields.io/badge/Android-15%E2%80%9317-3DDC84) ![Shell](https://img.shields.io/badge/made%20with-bash%20%2B%20adb-informational)  ![License: MIT](https://img.shields.io/badge/license-MIT-blue)

**🌐 Language:** **English** · [Español](README.es.md)

Bought a **China-version** Xiaomi (cheaper, released earlier) and want to use it as your daily phone in Europe?
The China ROM works, but it has some nasty surprises: **WhatsApp doesn't notify you while the phone is locked**, calls don't ring, Waze stays silent, Chinese apps run in the background, the assistant keeps going back to XiaoAI…

This kit fixes all of that **without root and without unlocking the bootloader**, using ADB scripts run from your computer, a small on-phone "guardian" that keeps the fixes after every reboot, and step-by-step guides.

> ⚠️ **What this is NOT:** it does not replace the China ROM with the EU/Global ROM. That requires unlocking the bootloader, which breaks Google Wallet and many banking apps.
> Instead, it makes **the China ROM behave like a Global ROM** where it matters day to day.

✅ No root · ✅ Google Wallet & banking apps keep working · ✅ Fully reversible (option 99) · ✅ Saves each phone's original state before changing anything · ✅ Free and open source (no paid apps)

**✅ Tested on: XIAOMI 18 PRO MAX — CHINESE VERSION** (codename madrid), HyperOS OS4.0.31.0.XEOCNXM, Android 17, Spanish carrier (VoLTE and band 20 OK).
Also tested on the **Xiaomi 18 Pro — Chinese version** (codename hongkong, HyperOS OS4.0.33.0.XFRCNXM).
It should work on other Xiaomi / Redmi / POCO phones with a China ROM and HyperOS 3–4.

**Contents:** [What it fixes](#-what-does-it-fix) · [Quick start](#-quick-start) · [Recommended order](#-recommended-order) · [Documentation](#-documentation) · [Scripts](#-scripts) · [The guardian](#-the-guardian) · [Troubleshooting](#-troubleshooting) · [Known limitations](#-known-limitations) · [Warnings](#%EF%B8%8F-warnings)

---

## 🧭 What does it fix?

| Problem on the China ROM | Why it happens | How the kit fixes it |
|---|---|---|
| WhatsApp messages / calls don't arrive while locked | Xiaomi's process "freezer" (*Greezer*) freezes apps and rejects their push messages | Autostart, background permissions, "Lock app" and the protected-apps list (option 4) |
| Notifications fail **"sometimes"**, even with all of the above | The freezer also puts **Google Play Services** to sleep, and that is what delivers ALL push notifications (FCM) | Adds it to the hidden list the freezer actually respects (`MILLET_NO_RESTRICT_APP`); the **guardian** keeps it there |
| Waze "tries to speak" but you hear nothing | The China ROM ships **without a text-to-speech engine** | Installs and configures Google's TTS (option 10) |
| Chinese apps running in the background | Pre-installed bloatware that can't be uninstalled without root | Blocks their background activity (option 5) and keeps them asleep (guardian `DORMIR`) |
| The assistant goes back to XiaoAI after every reboot | HyperOS resets it at boot | Gemini on the power button (option 8) + guardian |
| Only the Chinese wallet can be chosen for NFC payments | ROM default | Google Wallet as default payment app (option 9) — [GUIA_WALLET.md](docs/GUIA_WALLET.md) |
| Double-press of the power button opens Mi Pay | Settings only offers Mi Pay / Alipay / WeChat | Hidden value `launch_QAW_wallet` → **opens Google Wallet** (option 9 + guardian) |
| Home-screen clock shows **China time** next to yours | "Dual clock" with Shanghai as home city | Local time only (option 11) |
| Double-press volume-down **takes a photo** | Camera shortcut enabled by default | Turned off (option 11) |
| "Hey Meta, call X" (smart glasses) calls on WhatsApp but **nobody hears you** until you open WhatsApp | Android blocks WhatsApp from opening its call screen in the background, so it also blocks its microphone | Exemption for WhatsApp (and Meta AI) to open in the background (option 8) — works with the phone locked |
| Google Calendar isn't shown in Xiaomi Calendar or on the rear screen | Calendars hidden by default | Makes them visible (option 10) |

## 🚀 Quick start

**You need:** a **Mac or Linux** computer (Windows: WSL), **adb** (`brew install android-platform-tools` on Mac) and a USB-C **data** cable.

**Prepare the phone (once):**
1. Settings → About phone → tap "HyperOS version" **7 times**.
2. Settings → Additional settings → **Developer options** → turn on **USB debugging** and **USB debugging (Security settings)** (needs a SIM card and a signed-in Xiaomi account).
3. Connect the phone, unlock it and accept **"Always allow from this computer"**.

**Run the kit:**
```bash
git clone https://github.com/Aaroncs00/xiaomi-china-rom-global-ready.git
cd xiaomi-china-rom-global-ready
bash 00_MENU.sh
```
*(Scripts, menus and detailed guides are in Spanish; this README summarises them.)*

Changes: [CHANGELOG.md](CHANGELOG.md)

## 🧩 Recommended order

| Step | Menu option | Time |
|---|---|---|
| 1. Edit `config/apps_prioritarias.txt` (your WhatsApp, banks…) | — | 2 min |
| 2. Diagnostics → notifications → Chinese apps → optimise | **0** (all at once) or 1 → 4 → 5 → 6 | 5 min |
| 3. **Guardian** (keeps everything after reboots) | **7** + [guardian guide](guardian/GUIA_GUARDIAN.md) | 15 min |
| 4. Voice assistants · Google Wallet · Calendar and Waze voice · HyperOS tweaks | **8**, **9**, **10**, **11** (each item is asked) | 5 min |
| 5. Manual steps on the phone ("No restrictions", lock in recents, open each app once) | [checklist](docs/CHECKLIST_MOVIL_NUEVO.md) §C | 10 min |
| 6. Tests: locked-screen WhatsApp, VoLTE, reboot twice | **2**, **3** | 10 min |

## 📚 Documentation

| Document | When to read it |
|---|---|
| **[CHECKLIST_MOVIL_NUEVO.md](docs/CHECKLIST_MOVIL_NUEVO.md)** | ⭐ Setting up a new phone: everything in order, plus a table of known causes |
| [GUIA_PASO_A_PASO.md](docs/GUIA_PASO_A_PASO.md) | The same, with every manual step on the phone explained |
| [guardian/GUIA_GUARDIAN.md](guardian/GUIA_GUARDIAN.md) | Installing and configuring the guardian (Termux + Termux:Boot + Shizuku) |
| [GUIA_WALLET.md](docs/GUIA_WALLET.md) | Google Wallet / NFC payments: requirements, fix and what not to touch |
| [GUIA_MACRODROID.md](docs/GUIA_MACRODROID.md) | *Legacy:* the old MacroDroid method, replaced by the guardian |

### Customise the lists (`config/` folder)
| File | Purpose |
|---|---|
| `apps_prioritarias.txt` | Apps whose notifications and calls MUST arrive: WhatsApp, Telegram, Gmail, common Spanish banks… |
| `apps_silenciar.txt` | Apps whose notifications are fully blocked |
| `bloatware_cn.txt` | Chinese apps that are denied background activity |

One package name per line; `#` starts a comment. Apps that aren't installed are skipped.
To find an app's package name: Menu → option 12 → “Buscar app” (search).

## 🛠 Scripts

The menu has four groups and **builds itself**: each script declares a `# MENU:` line, and its file number is its option (4 runs `04_…sh`). All scripts share one format: numbered steps, the current value before anything changes, one (y/N) question per change, and a final summary of what is left to do by hand. The interface is in Spanish.

```
  🔍 REVISAR                          (check)
    1  Diagnóstico completo ...................... solo lee
    2  Prueba de notificaciones .................. con el móvil bloqueado
    3  Prueba de VoLTE y banda ................... durante una llamada
  ⚙️  PUESTA A PUNTO                   (setup, in order · 0 = all)
    4  Notificaciones y llamadas ................. ⭐ lo más importante
    5  Limitar apps chinas ....................... telemetría, anuncios, XiaoAI
    6  Optimizar sistema ......................... animaciones, privacidad
    7  Guardian: mantener tras reiniciar ......... ⭐ Termux + Shizuku
  🟢 GOOGLE Y DÍA A DÍA               (Google & everyday)
    8  Asistentes de voz ......................... Gemini · Meta con WhatsApp
    9  Google Wallet ............................. pago NFC · doble pulsación
   10  Calendar y voz de navegación .............. Xiaomi · Waze
   11  Ajustes de HyperOS ........................ reloj, cámara, fondo, navegador
  🧰 HERRAMIENTAS                     (tools)
   12  Gestionar apps ............................ buscar · silenciar · proteger
   99  Deshacer todos los cambios ................ en este móvil
```

| Option · script | What it does | Changes anything? |
|---|---|---|
| **1** · `01_diagnostico.sh` | Report: system, battery, network, NFC, calendar, status of the fixes | No |
| **2** · `02_probar_notificaciones.sh` | Live test in a single run: is the freezer blocking notifications? | No |
| **3** · `03_probar_volte.sh` | During a call: is VoLTE active? Band 20? | No |
| **4** · `04_notificaciones_llamadas.sh` | ⭐ **The key one.** Protects priority apps and Google Play Services from the freezer | Yes |
| **5** · `05_apps_chinas.sh` | Blocks background activity for Chinese bloatware | Yes |
| **6** · `06_optimizar_sistema.sh` | Animations at 0.5x, privacy tweaks | Yes |
| **7** · `07_guardian.sh` | ⭐ Installs the **guardian** (see below) | Yes |
| **8** · `08_asistentes_voz.sh` | **Gemini** on the power button · **Meta AI compatible with WhatsApp**: "Hey Meta, call X" works with the phone locked (smart glasses) | Yes |
| **9** · `09_google_wallet.sh` | Google Wallet as default NFC payment app · **power double-press → Google Wallet** | Yes |
| **10** · `10_calendar_y_voz.sh` | Google Calendar in Xiaomi Calendar and on the rear screen · Google TTS so Waze can speak | Yes |
| **11** · `11_ajustes_hyperos.sh` | Local-time-only clock, no photo on volume double-press, no Chinese wallpaper carousel, default browser | Yes |
| **12** · `12_gestionar_apps.sh` | Find an app's package, mute it, allow it, protect it from the freezer, or mute everything in `config/apps_silenciar.txt` | Yes |
| **99** · `99_revertir.sh` | Undoes everything the kit changed on THAT phone | Yes |

Your own scripts? Create `13_whatever.sh` with a `# MENU: MINE | Text | note` line and it shows up under “🔒 Mis scripts”. The legacy MacroDroid method lives in `extra/macrodroid_antiguo.sh`.

## 🛡 The guardian

A tiny shell script that runs on the phone with ADB-level permissions (via Shizuku), so Xiaomi's freezer **cannot** put it to sleep. Started at boot by Termux:Boot. Free, no ads — it replaces MacroDroid, whose free version stops running macros after its trial days.

Every 30 s it puts back what HyperOS undoes:
- Google Play Services (and any app in `PROTEGER`) in the freezer's protected list.
- Gemini as assistant on the power button (`GEMINI=1`).
- Power double-press → Google Wallet (`WALLET_DOBLE=1`).
- Every ~5 min, Chinese apps in `DORMIR` stay asleep (no background, no autostart).

Configuration: [`guardian/guardian.conf`](guardian/guardian.conf) · Guide: [guardian/GUIA_GUARDIAN.md](guardian/GUIA_GUARDIAN.md)

## 🩺 Troubleshooting

| Symptom | Fix |
|---|---|
| "No authorised phone" | Unlock the phone and accept the debugging prompt. Try another cable. |
| `SecurityException` when changing settings | Turn on **"USB debugging (Security settings)"**. |
| `INSTALL_FAILED_USER_RESTRICTED` | HyperOS asks you to confirm every USB install on screen: tap **"Install"**. |
| WhatsApp still doesn't notify | Settings → Apps → WhatsApp → Battery saver → **No restrictions**, lock it in recents, open it once, then run option 2. |
| Notifications fail only sometimes | Check the guardian: `adb shell sh /data/local/tmp/guardian.sh status` → must say **ACTIVO**. |
| Gemini can't be set as assistant | Open the **Google app** once, then run option 8 again. |
| Waze is silent over Bluetooth | Option 10, and in Waze → Voice & sound → "Play sound to phone speaker" **off**. |
| Voice-started WhatsApp calls have no microphone | Option 8. Quick fix mid-call: tap the WhatsApp call notification. |
| Guardian doesn't start after a reboot | Shizuku only auto-starts on a **trusted Wi-Fi** (wireless debugging). See the [guardian guide](guardian/GUIA_GUARDIAN.md#problemas-encontrados-y-solución--móvil-de-pruebas-9-dic-2026). |

## 🚧 Known limitations

- **WhatsApp calls can't be answered with a Bluetooth headset/intercom button** (calls from the phone app work fine). On this ROM WhatsApp doesn't register its calls with Android's call system: it opens a "virtual call" only to play the ringtone in the headset, and the button hangs that up. Answer on screen.
- If several call-capable Bluetooth devices are connected (e.g. smart glasses and a helmet intercom), call audio may go to the wrong one: disconnect the ones you don't use.
- Without root it's **not possible** to uninstall or disable Chinese system apps (`Cannot disable system packages`), control the freezer directly, add third-party widgets to the rear screen, or get Android Auto / Quick Share (they don't exist on the China ROM). A few Chinese system apps are restarted by the system right away even when "asleep".

## ⚠️ Warnings
- **Don't unlock the bootloader or root:** you'd lose Wallet and banking apps, and it's hard to undo on China phones.
- Use it only on your own phones or with the owner's permission. Use at your own risk.
- Xiaomi Cloud on the China ROM stores data in China; use Google Photos and Drive instead.

---
Built by diagnosing two real China-version Xiaomi phones (18 Pro Max and 18 Pro) with `dumpsys`, `logcat` and a lot of patience. If it helps you, leave a ⭐.
