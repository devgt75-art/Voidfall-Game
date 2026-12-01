# Android export guide

1. Open the project in Godot 4.x on a computer with the Android build toolchain configured. A phone-only GitHub workflow cannot create a signed Android release by itself.
2. Install the export templates matching the exact Godot editor version.
3. Configure the Android SDK, JDK and debug keystore in Editor Settings.
4. Open **Project → Export**, add an Android preset, and set a permanent package identifier such as `com.yourstudio.voidfall`.
5. Enable ARM64 (and ARMv7 only if required by the intended device range). Keep the orientation portrait.
6. For a store release, create a private release keystore and keep its file and passwords outside this repository. Back them up securely.
7. Export a signed release APK for direct testing, or an AAB if the target store requires it.
8. Install the exported file on a real phone and test a complete play session before submission.

Never commit keystore files, signing passwords, private API keys, or personal credentials to GitHub. Replace the example package identifier with one you control before the first public release.
