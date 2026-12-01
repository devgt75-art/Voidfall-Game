# Android export guide

1. The repository includes an Android export preset and a GitHub Actions workflow that attempts to build a **debug APK** and attach it as a workflow artifact. After a successful run, open the repository's Actions tab, open the latest successful run, and download the `voidfall-debug-apk` artifact. This debug build is for device testing, not store publication.
2. For a signed store release, open the project in Godot 4.x on a computer with the Android build toolchain configured. A phone-only workflow cannot safely create your private release keystore or verify the final release on a device.
3. Install the export templates matching the exact Godot editor version.
4. Configure the Android SDK, JDK and debug keystore in Editor Settings.
5. Open **Project → Export**, add an Android preset, and confirm the package identifier `com.devgt75.voidfall` in the included preset (change it before the first store release if you prefer another ID).
6. Enable ARM64 (and ARMv7 only if required by the intended device range). Keep the orientation portrait.
7. For a store release, create a private release keystore and keep its file and passwords outside this repository. Back them up securely.
8. Export a signed release APK for direct testing, or an AAB if the target store requires it.
9. Install the exported file on a real phone and test a complete play session before submission.

Never commit keystore files, signing passwords, private API keys, or personal credentials to GitHub. Replace the example package identifier with one you control before the first public release.
