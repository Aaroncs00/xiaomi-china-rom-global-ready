# Xiaomi China ROM → Global-ready 🇨🇳➡️🇪🇺

![No root](https://img.shields.io/badge/root-not%20needed-success) ![HyperOS](https://img.shields.io/badge/HyperOS-3%E2%80%934%20China-orange) ![Android](https://img.shields.io/badge/Android-15%E2%80%9317-3DDC84) ![Shell](https://img.shields.io/badge/made%20with-bash%20%2B%20adb-informational)  ![License: MIT](https://img.shields.io/badge/license-MIT-blue)

**🌐 Language:** **English** · [Español](README.es.md)

Bought a **China-version** Xiaomi (cheaper, released earlier) and want to use it as your daily phone in Europe?
The China ROM works, but it has some nasty surprises: **WhatsApp doesn't notify you while the phone is locked**, calls don't ring, Waze stays silent, Chinese apps run in the background, the assistant keeps going back to XiaoAI…

This kit fixes all of that **without root and without unlocking the bootloader**, using ADB scripts run from your computer, a small on-phone "guardian" that keeps the fixes after every reboot, and step-by-step guides.

> ⚠️ **What this is NOT:** it does not replace the China ROM with the EU/Global ROM. That requires unlocking the bootloader, which breaks Google Wallet and many banking apps.
> Instead, it makes **the China ROM behave like a Global ROM** where it matters day to day.

✅ No root · ✅ Google Wallet & banking apps keep working · ✅ Fully reversible (`99_revertir.sh`) · ✅ Saves each phone's original state before changing anything · ✅ Free and open source (no paid apps)

**✅ Tested on: XIAOMI 18 PRO MAX — CHINESE VERSION** (codename madrid), HyperOS OS4.0.31.0.XEOCNXM, Android 17, Spanish carrier (VoLTE and band 20 OK).
Also tested on the **Xiaomi 18 Pro — Chinese version** (codename hongkong, HyperOS OS4.0.33.0.XFRCNXM).
It should work on other Xiaomi / Redmi / POCO phones with a China ROM and HyperOS 3–4.

**Contents:** [What it fixes](#-what-does-it-fix) · [Quick start](#-quick-start) · [Recommended order](#-recommended-order) · [Documentation](#-documentation) · [Scripts](#-scripts) · [The guardian](#-the-guardian) · [Troubleshooting](#-troubleshooting) · [Known limitations](#-known-limitations) · [Warnings](#%EF%B8%8F-warnings)

---

## 🧭 What does it fix?

| Problem on the China ROM | Why it happens | How the kit fixes it |
|---|---|---|
| WhatsApp messages / calls don't arrive while locked | Xiaomi's process "freezer" (*Greezer*) freezes apps and rejects their push messages | Autostart, background permissions, "Lock app" and the protected-apps list (script 2) |
| Notifications fail **"sometimes"**, even with all of the above | The freezer also puts **Google Play Services** to sleep, and that is what delivers ALL push notifications (FCM) | Adds it to the hidden list the freezer actually respects (`MILLET_NO_RESTRICT_APP`); the **guardian** keeps it there |
| Waze "tries to speak" but you hear nothing | The China ROM ships **without a text-to-speech engine** | Installs and configures Google's TTS (script 12) |
| Chinese apps running in the background | Pre-installed bloatware that can't be uninstalled without root | Blocks their background activity (script 3) and keeps them asleep (guardian `DORMIR`) |
| The assistant goes back to XiaoAI after every reboot | HyperOS resets it at boot | Gemini on the power button (script 14) + guardian |
| Only the Chinese wallet can be chosen for NFC payments | ROM default | Google Wallet as default payment app (script 15) — [GUIA_WALLET.md](docs/GUIA_WALLET.md) |
| Double-press of the power button opens Mi Pay | Settings only offers Mi Pay / Alipay / WeChat | Hidden value `launch_QAW_wallet` → **opens Google Wallet** (option 18 + guardian) |
| Home-screen clock shows **China time** next to yours | "Dual clock" with Shanghai as home city | Local time only (option 18) |
| Double-press volume-down **takes a photo** | Camera shortcut enabled by default | Turned off (option 18) |
| "Hey Meta, call X" (smart glasses) calls on WhatsApp but **nobody hears you** until you open WhatsApp | Android blocks WhatsApp from opening its call screen in the background, so it also blocks its microphone | Exemption for WhatsApp (and Meta AI) to open in the background (option 19) — works with the phone locked |
| Google Calendar isn't shown in Xiaomi Calendar or on the rear screen | Calendars hidden by default | Makes them visible (script 6) |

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
| 2. Diagnostics → fix notifications → limit Chinese apps → optimise → mute apps → calendar | **10** (all at once) or 1 → 2 → 3 → 4 → 5 → 6 | 5 min |
| 3. Voice for Waze · Gemini · Google Wallet | **12**, **14**, **15** | 3 min |
| 4. **Guardian** (keeps everything after reboots) | **17** + [guardian guide](guardian/GUIA_GUARDIAN.md) | 15 min |
| 5. Extra tweaks (dual clock, volume photo, Wallet double-press, browser…) | **18** | 2 min |
| 6. Manual steps on the phone ("No restrictions", lock in recents, open each app once) | [checklist](docs/CHECKLIST_MOVIL_NUEVO.md) §C | 10 min |
| 7. Tests: locked-screen WhatsApp, VoLTE, reboot twice | **7**, **8** | 10 min |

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
To find an app's package name: Menu → option 9 → `buscar` (search).

## 🛠 Scripts

> Each script's number **is** its menu option: option 3 runs `03_…sh`, option 17 runs `17_…sh`.


| Script (menu option) | What it does | Changes anything? |
|---|---|---|
| `01_diagnostico.sh` (1) | Report: system, battery, network, NFC, calendar, status of the fixes | No |
| `02_arreglar_notificaciones.sh` (2) | ⭐ **The key one.** Protects priority apps and Google Play Services from the freezer | Yes |
| `03_limitar_apps_chinas.sh` (3) | Blocks background activity for Chinese bloatware | Yes |
| `04_optimizar_sistema.sh` (4) | Animations at 0.5x, privacy tweaks | Yes |
| `05_silenciar_apps.sh` (5) / `09_gestionar_app.sh` (9) | Mute or allow app notifications | Yes |
| `06_calendario_google.sh` (6) | Google Calendar visible in Xiaomi Calendar and on the rear screen | Yes |
| `07_comprobar_notificaciones.sh` (7) | Live test: is the freezer blocking notifications? | No |
| `08_comprobar_red_volte.sh` (8) | During a call: is VoLTE active? Band 20? | No |
| `12_voz_navegacion.sh` (12) | Google TTS engine so Waze can speak | Yes |
| `14_gemini_asistente.sh` (14) | Gemini on the power button and as system assistant | Yes |
| `15_wallet_nfc.sh` (15) | Google Wallet as default NFC payment app (when only the Chinese wallet is offered) | Yes |
| `17_guardian.sh` (17) | ⭐ Installs the **guardian** (see below) | Yes |
| `18_ajustes_extra.sh` (18) | Asks one by one: local-time-only clock, no photo on volume double-press, Google as assistant role, no Chinese lock-screen wallpaper carousel, **power double-press → Google Wallet**, default browser | Yes |
| `19_asistente_voz_meta.sh` (19) | **Meta voice assistant compatible with WhatsApp**: "Hey Meta, call X" on WhatsApp works with the phone locked (smart glasses) | Yes |
| `13_macrodroid_antiguo.sh` (13) | *Legacy* MacroDroid method | Yes |
| `99_revertir.sh` (99) | Undoes everything the kit changed on THAT phone | Yes |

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
| WhatsApp still doesn't notify | Settings → Apps → WhatsApp → Battery saver → **No restrictions**, lock it in recents, open it once, then run option 7. |
| Notifications fail only sometimes | Check the guardian: `adb shell sh /data/local/tmp/guardian.sh status` → must say **ACTIVO**. |
| Gemini can't be set as assistant | Open the **Google app** once, then run option 14 again. |
| Waze is silent over Bluetooth | Option 12, and in Waze → Voice & sound → "Play sound to phone speaker" **off**. |
| Voice-started WhatsApp calls have no microphone | Option 19. Quick fix mid-call: tap the WhatsApp call notification. |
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
