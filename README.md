# NutriWalk AI (Flutter) — Codemagic Friendly (Cheap Plan)

This is a Flutter MVP aligned to your PRD and designed to build cleanly on Codemagic **even on basic plans**.

## Codemagic
- YAML file: `codemagic.yaml` (repo root)
- Start with workflow: **android-debug-apk**
- Output: `app-debug.apk`

For Play Store (optional):
- Add keystore in Codemagic named `nutriwalk_keystore`
- Run workflow: **android-release-aab**

## Backend
Set your backend base URL in the app (Settings screen) or in `lib/app_config.dart` default.

Backend endpoints expected:
- POST `/v1/meals/analyze-upload` (multipart field `image`) -> `{ items: [{name, calories, confidence}] }`

## What works in this MVP
- Meal photo capture → backend upload → editable calories + portion multiplier
- Daily weight logging + 7-day moving average + plateau detection (14 days)
- Steps via pedometer (device sensor), daily steps estimate
- Calorie → movement engine (BMR/TDEE + steps suggestion)
- Weekly intelligence (weekly deficit gate)
- Evening nudge logic (runs when app opens; schedules a local notification if conditions met)
- Local encrypted storage (AES-ish: device key + HMAC-derived key; JSON encrypted, stored in SharedPreferences)
- Reset/delete local data, AI logging toggle

Reality check:
- True background 30-min sync requires WorkManager/background fetch; this MVP schedules nudges when the app is opened/active.
