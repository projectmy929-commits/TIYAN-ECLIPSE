# TIYAN-ECLIPSE — Native Android prototype

This Godot 4 project is separate from the GitHub Pages browser build.

## Current playable systems
- Procedural 3D pilot and starfield with touch controls.
- Space hazards and mineral pickups.
- 20-sector campaign with mission labels and four Guardian encounters (sectors 5, 10, 15 and 20).
- Guardian shield/health and laser hit detection; defeating a Guardian rewards credits and minerals.
- Hangar upgrades: hull reinforcement, laser power and boost engine.
- Synthesized retro sound effects with an in-game sound toggle.
- HUD, campaign completion screen, hull/credits/minerals and local save data.

## Open and run
1. Install Godot 4.3 or newer.
2. Open the `godot` folder as a project.
3. Press F6 or F5 to run.

## Android APK
An Android export preset is included at `godot/export_presets.cfg`:
- Package ID: `com.projectmy929.tiyaneclipse`
- Architecture: ARM64 (64-bit Android phones)
- Build type in CI: debug APK

GitHub Actions workflow: `.github/workflows/android-apk.yml`. It installs Java 17, Android SDK packages and matching Godot export templates, then uploads the APK as a 14-day workflow artifact when the build succeeds. Open the repository's **Actions** tab, select **Build TIYAN ECLIPSE Android APK**, and download the artifact named `TIYAN-ECLIPSE-Android-debug`.

A debug APK is for testing, not Play Store release. A release build needs a private signing key and release configuration; do not put signing passwords or private keys in source files.

## Remaining QA
The Godot headless startup test checks that the project imports and launches, but does not replace hands-on Android device testing. Touch layout, sound output, performance and screen scaling still need to be checked on a real phone. Placeholder 3D meshes are still in use; final character rigs and polished effects are not included. The native project currently implements 20 sectors, not 421 levels.
