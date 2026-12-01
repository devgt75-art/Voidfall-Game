# VOIDFALL
A portrait 2D neon survival roguelite built with Godot 4.

## Current foundation
- Animated neon title/menu with responsive touch-friendly controls
- Arena survival loop with movement, auto-targeting projectiles and escalating enemy waves
- Health, XP, level-ups, pause and game-over flow
- Procedural vector-style character/enemy visuals and impact particles (no external assets required)

## Run
Open this folder in Godot 4.3+ and press Play. Main scene: `res://scenes/main_menu.tscn`.

## Android export
Install Godot export templates and Android build templates, configure the Android SDK/JDK in Editor Settings, then add an Android preset in Project > Export. Set package ID, version, icons and signing credentials before publishing.

This is the playable project foundation, not a signed APK. Device testing, balancing, sound, original sprite/animation assets and store compliance checks are still required before release.
