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
Install matching Godot export templates and Android build prerequisites, then use Project > Export > Android. This repository does not yet contain a signed APK. A release APK requires an Android export build and signing configuration.

## Remaining QA
The GitHub Actions headless startup test checks that the project launches, but does not replace hands-on Android device testing. Touch layout, boss hit detection, sound output and performance must still be verified on a real phone. Placeholder 3D meshes are still in use; final character rigs and polished effects are not included.
