# VOIDFALL release checklist

This repository is a development build. Do not upload it to a store until every required item below is complete.

## Project and gameplay
- [ ] Import and run in the target Godot 4.x stable release without parser errors.
- [ ] Test a complete run: menu, movement, targeting, enemy hits, XP, all upgrades, pause, defeat, retry and return to menu.
- [ ] Test on at least one low-end and one current Android phone.
- [ ] Verify touch controls around the pause button and screen edges.
- [ ] Balance difficulty, enemy spawn rate, damage, XP curve and upgrade values.
- [ ] Check memory use, frame rate, battery use and long-session stability.
- [ ] Add and verify final audio, haptics and accessibility settings if included in the release scope.

## Android build
- [ ] Install matching Godot export templates and Android SDK/JDK.
- [ ] Set a permanent unique package ID and version.
- [ ] Configure a private release keystore; never commit it or its passwords.
- [ ] Export a signed release APK/AAB and install it on a physical device.
- [ ] Verify orientation, safe areas, back-button behavior and app resume after backgrounding.
- [ ] Verify the final binary's target SDK and 64-bit architecture requirements for the chosen store.

## Store and legal
- [ ] Replace the draft privacy policy contact placeholder and host the policy publicly.
- [ ] Capture genuine screenshots from the final build.
- [ ] Complete the store content rating and data-safety declarations truthfully.
- [ ] Verify all fonts, sounds, artwork and third-party components are licensed for commercial use.
- [ ] Check store-specific policies and listing requirements immediately before submission.

## Release gate
A successful GitHub workflow confirms only the automated smoke test and debug export. It is not proof of device compatibility, a signed release binary, store approval, or commercial readiness.
