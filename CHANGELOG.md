# Changelog

## 2026-12-25 — New menu: 12 options in 4 groups
- Menu regrouped (Check · Setup · Google & everyday · Tools) and **built automatically** from a `# MENU:` line in each script; header shows the connected phone. `0` = full setup, `q` = quit.
- Merged duplicates: Gemini + Meta/WhatsApp → **8 Voice assistants**; Wallet NFC + power double-press → **9 Google Wallet**; Calendar + Waze voice → **10**; mute list + app manager → **12 Manage apps**. Extra tweaks → **11 HyperOS tweaks** (no longer repeats the assistant).
- Notification test (2) now runs in one pass. MacroDroid script moved to `extra/`.
- Same output style everywhere: numbered steps, current value first, one (y/N) per change, "by hand on the phone" summary.
- Old `cambios.log` files still work with option 99 (same log keys).

## 2026-12-25 — Meta voice assistant compatible with WhatsApp
- New option (now part of 8, `08_asistentes_voz.sh`): "Hey Meta, call X" on WhatsApp had no microphone with the phone locked (Android blocked WhatsApp's call screen from opening in the background). Fix: `SYSTEM_EXEMPT_FROM_ACTIVITY_BG_START_RESTRICTION` for WhatsApp, plus call/mic permissions for Meta AI. Reversible with option 99.

## 2026-12-20 — Tidy-up
- Script numbers now match menu options (option 3 → `03_…sh`, option 17 → `17_…sh`); the menu finds scripts by number.
- Guides moved to `docs/`; all scripts executable; badges, changelog and MIT license.

## 2026-12-19 — Guardian: play button
- `BOTON_PLAY`: the headset/intercom play button always wakes the chosen music app (Android forgets it after a reboot).
- The log now shows which app had taken the button.

## 2026-12-16 — Guardian: watchdog
- Termux:Boot watchdog never gives up: restarts the guardian if it dies and opens Shizuku if it hasn't started after 10 min.
- Guardian puts back the recents lock when HyperOS removes it; `ABRIR_AL_ARRANCAR` opens chosen apps after boot.

## 2026-12-09 — Guardian, Wallet double-press, extra tweaks
- **Guardian** (Termux + Termux:Boot + Shizuku): free replacement for MacroDroid.
- Power double-press → Google Wallet (hidden value `launch_QAW_wallet`).
- Sleep mode for Chinese system apps that can't be removed (`DORMIR`); assistant role watchdog.
- Option 18: dual clock, volume-key photo, assistant, lock-screen carousel, default browser.
- Also tested on Xiaomi 18 Pro (China).

## 2026-12-08 — Gemini & Google Wallet
- Gemini on the power button; Google Wallet as default NFC payment app.

## 2026-12-06 — First release
- ADB kit: notifications fix (Greezer + Google Play Services), Chinese bloatware limits, TTS for Waze, calendar sync, VoLTE check, full revert.
