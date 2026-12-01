# VOIDFALL

A portrait-mode, offline 2D sci-fi survival roguelite built with Godot 4.

## Current project features
- Neon animated title screen and touch-friendly menu
- Portrait arena with touch-drag and keyboard movement
- Automatic nearest-enemy targeting and projectile combat
- Escalating enemy pressure and survival waves
- Health and XP HUD
- Four selectable level-up upgrades: repair, weapon damage, fire rate and maximum health
- Pause, defeat, retry and return-to-menu flows
- Local career save: best score, best kills, best survival time, total runs, total kills and credits
- Hangar economy with three permanent upgrade tracks and 10 levels each
- Original procedural sound effects with a saved sound on/off setting
- Original SVG launcher icon
- GitHub Actions headless gameplay smoke test and Android debug APK artifact workflow

## Open the project
Open this folder in Godot 4.3 or a compatible later Godot 4 release. Main scene: `res://scenes/main_menu.tscn`.

## Automated validation and APK
Every push to `main` starts the [Godot project check workflow](.github/workflows/godot-check.yml). It runs a headless project import, a gameplay smoke test, and an Android debug APK export. Open the repository's **Actions** tab to see whether each job passed. The `voidfall-debug-apk` artifact is available only when the Android export job succeeds.

## Android export
See [Android export guide](docs/ANDROID_EXPORT.md). A signed release requires a configured Android toolchain and a private release keystore. Never commit signing credentials.

## Publishing preparation
- [Release checklist](RELEASE_CHECKLIST.md)
- [Privacy policy draft](docs/PRIVACY_POLICY.md)
- [Store listing draft](docs/STORE_LISTING.md)

## Important status
This repository contains the Godot source project, not a verified signed APK/AAB. The automated workflow runs a headless gameplay smoke test and attempts to produce a downloadable debug APK artifact. Neither is proof of a signed store release. The project still needs a successful Godot import/run, real-device gameplay testing, performance and balance review, final audio/accessibility decisions, store assets, and a signed Android export before it can honestly be called release-ready.
