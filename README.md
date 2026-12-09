# Xiaomi China ROM → Global-ready 🇨🇳➡️🇪🇺

**🌐 Language:** **English** · [Español](README.es.md)

Bought a **China-version** Xiaomi (cheaper, released earlier) and want to use it as your daily phone in Europe?
The China ROM works, but it has some nasty surprises: **WhatsApp doesn't notify you while the phone is locked**, calls don't ring, Waze stays silent, Chinese apps run in the background…

This kit fixes all of that **without root and without unlocking the bootloader**, using ADB scripts run from your computer plus step-by-step guides.

> ⚠️ **What this is NOT:** it does not replace the China ROM with the EU/Global ROM. That requires unlocking the bootloader, which breaks Google Wallet and many banking apps.
> Instead, it makes **the China ROM behave like a Global ROM** where it matters day to day.

✅ No root · ✅ Google Wallet & banking apps keep working · ✅ Fully reversible (`99_revertir.sh`) · ✅ Saves each phone's original state before changing anything

**✅ Tested on: XIAOMI 18 PRO MAX — CHINESE VERSION** (codename madrid), HyperOS OS4.0.31.0.XEOCNXM, Android 17, Spanish carrier (VoLTE and band 20 OK).
Also tested on the **Xiaomi 18 Pro — Chinese version** (codename hongkong, HyperOS OS4.0.33.0.XFRCNXM).
It should work on other Xiaomi / Redmi / POCO phones with a China ROM and HyperOS 3–4.

---

## 🧭 What does it fix?

| Problem on the China ROM | Why it happens | How the kit fixes it |
|---|---|---|
| WhatsApp messages / calls don't arrive while locked | Xiaomi's process "freezer" (*Greezer*) freezes apps and rejects their push messages | Autostart, background permissions, "Lock app" and the protected-apps list |
| Notifications fail **"sometimes"**, even with all of the above | The freezer also puts **Google Play Services** to sleep, and that is what delivers ALL push notifications (FCM) | Adds it to the hidden list the freezer actually respects (`MILLET_NO_RESTRICT_APP`); a macro keeps it there |
| Waze "tries to speak" but you hear nothing | The China ROM ships **without a text-to-speech engine** | Installs and configures Google's TTS |
| Chinese apps running in the background | Pre-installed bloatware | Blocks their background activity |
| The assistant goes back to XiaoAI after every reboot | HyperOS resets it at boot | Macro that keeps Gemini on the power button |
| Google Calendar isn't shown in Xiaomi Calendar or on the rear screen | Calendars hidden by default | Makes them visible |
| Google Wallet / NFC payments | Works if the bootloader stays locked; some China ROMs only offer the Chinese wallet as payment app | [GUIA_WALLET.md](GUIA_WALLET.md): requirements, fix (`13_wallet_nfc.sh`) and what not to touch |

## 1. What you need
- A **Mac or Linux** computer with a terminal (on Windows: WSL).
- **adb**: on Mac, `brew install android-platform-tools` (Homebrew: https://brew.sh).
- A USB-C **data** cable (some cables only charge).

## 2. Prepare the phone (once)
1. Settings → About phone → tap "HyperOS version" **7 times**.
2. Settings → Additional settings → **Developer options** → turn on:
   - **USB debugging**
   - **USB debugging (Security settings)**. This needs a SIM card and a signed-in Xiaomi account.
3. Connect the phone to your computer, unlock it and accept **"Always allow from this computer"**.

## 3. Usage
```bash
git clone https://github.com/Aaroncs00/xiaomi-china-rom-global-ready.git
cd xiaomi-china-rom-global-ready
bash 00_MENU.sh
```
For a new phone, follow **[CHECKLIST_MOVIL_NUEVO.md](CHECKLIST_MOVIL_NUEVO.md)**, which covers everything in order.
Steps you have to do by hand on the phone are in **[GUIA_PASO_A_PASO.md](GUIA_PASO_A_PASO.md)** and **[GUIA_MACRODROID.md](GUIA_MACRODROID.md)**.
*(The detailed guides and the script messages are in Spanish; this README summarises them.)*

## 4. Customise the lists (`config/` folder)
| File | Purpose |
|---|---|
| `apps_prioritarias.txt` | Apps whose notifications and calls MUST arrive: WhatsApp, Telegram, Gmail, common Spanish banks… |
| `apps_silenciar.txt` | Apps whose notifications are fully blocked |
| `bloatware_cn.txt` | Chinese apps that are denied background activity |

Put one package name per line; `#` starts a comment. Apps that aren't installed are skipped.
To find an app's package name: Menu → option 9 → `buscar` (search).

## 5. Scripts
| Script (menu option) | What it does | Changes anything? |
|---|---|---|
| `01_diagnostico.sh` (1) | Report: system, battery, network, NFC, calendar, status of the fixes | No |
| `02_arreglar_notificaciones.sh` (2) | ⭐ **The key one.** Protects priority apps and Google Play Services from the freezer | Yes |
| `03_comprobar_notificaciones.sh` (7) | Live test: is the freezer blocking notifications? | No |
| `04_limitar_apps_chinas.sh` (3) | Blocks background activity for Chinese bloatware | Yes |
| `05_optimizar_sistema.sh` (4) | Animations at 0.5x, privacy tweaks | Yes |
| `06_silenciar_apps.sh` (5) / `07_notificaciones_app.sh` (9) | Mute or allow app notifications | Yes |
| `08_calendario_google.sh` (6) | Google Calendar visible in Xiaomi Calendar and on the rear screen | Yes |
| `09_comprobar_red_volte.sh` (8) | During a call: is VoLTE active? Band 20? | No |
| `10_voz_navegacion.sh` (12) | Google TTS engine so Waze can speak | Yes |
| `11_proteger_avisos_auto.sh` (13) | Sets up the macro that keeps Google Play Services protected | Yes |
| `12_gemini_asistente.sh` (14) | Gemini on the power button (+ MacroDroid permissions) | Yes |
| `13_wallet_nfc.sh` (15) | Sets Google Wallet as default NFC payment app (when only the Chinese wallet is offered) | Yes |
| `15_guardian.sh` (17) | **Guardian**: free, open-source replacement for MacroDroid (Termux + Termux:Boot + Shizuku). Keeps Google services protected from the freezer, puts non-removable Chinese apps to sleep, keeps Gemini as assistant on the power button and **double-press power → Google Wallet** (HyperOS China only offers Mi Pay/Alipay/WeChat there). See [guardian/GUIA_GUARDIAN.md](guardian/GUIA_GUARDIAN.md) | Yes |
| `99_revertir.sh` (99) | Undoes everything the kit changed on THAT phone | Yes |

## 6. Troubleshooting
| Symptom | Fix |
|---|---|
| "No authorised phone" | Unlock the phone and accept the debugging prompt. Try another cable. |
| `SecurityException` when changing settings | Turn on **"USB debugging (Security settings)"**. |
| WhatsApp still doesn't notify | Settings → Apps → WhatsApp → Battery saver → **No restrictions**, lock it in the recents screen, then run script 7. |
| Notifications fail only sometimes | Check the "Proteger avisos" macro ([GUIA_MACRODROID.md](GUIA_MACRODROID.md)). |
| Waze is silent over Bluetooth | Script 12, and in Waze → Voice & sound → "Play sound to phone speaker" **off**. |
| Macros don't fire | Set MacroDroid and Shizuku to **"No restrictions"**, otherwise the freezer puts them to sleep. |

## 7. Not possible without root
- Uninstalling or disabling Chinese system apps.
- Controlling the freezer (*Greezer*) directly.
- Third-party widgets on the rear screen.
- Android Auto and Quick Share don't exist on the China ROM.

## 8. ⚠️ Warnings
- **Don't unlock the bootloader or root:** you'd lose Wallet and banking apps, and it's hard to undo on China phones.
- Use it only on your own phones or with the owner's permission. Use at your own risk.
- Xiaomi Cloud on the China ROM stores data in China; use Google Photos and Drive instead.

---
Built by diagnosing a real China-version Xiaomi 18 Pro Max with `dumpsys`, `logcat` and a lot of patience. If it helps you, leave a ⭐.
