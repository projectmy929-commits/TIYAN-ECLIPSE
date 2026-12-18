# TIYAN ECLIPSE 3D

A mobile-friendly 3D sci-fi space-survival campaign built with Three.js and JavaScript.

## Play

https://projectmy929-commits.github.io/TIYAN-ECLIPSE/

## Current features

- 3D third-person spaceflight scene with a procedural pilot avatar seated in the spacecraft
- Procedural 3D spacecraft, starfield, illuminated flight corridor and fog
- 20 campaign sectors with increasing difficulty
- Guardian encounters every fifth sector
- Three-lane movement, hostile drones and asteroids
- Collectible energy cores, coins and shield pickups
- Temporary ion boost and upgrade hangar, including shield, magnet, boost and laser-power upgrades
- Planet Survival mineral and base progress saved locally
- Automated Guardian state-machine regression tests in GitHub Actions
- Level select and campaign unlock progression
- Local browser save for unlocked sectors, coins, best score and upgrades
- Keyboard, touch buttons and swipe controls
- Pause/resume and responsive mobile layout

## Controls

- Desktop: Left/Right arrows or A/D
- Boost: Space
- Pause: P
- Mobile: on-screen arrows, swipe left/right and BOOST button

## Technical notes

- Uses Three.js 0.160.0 from jsDelivr CDN; an internet connection is required to load the 3D engine.
- Open `index.html` in a modern browser or use the GitHub Pages link.
- The pilot is a procedural in-game 3D character, not a photorealistic scan of the developer.
- Playgama Bridge integration, archive qualification and catalog publishing are not yet complete.
- Browser compatibility and real-device gameplay testing are still required before calling this release production-ready.


## Native Android game project (Godot)
A separate Godot 4 project is now available in the `godot/` folder. Open that folder in Godot Editor to run the first native 3D prototype. See `godot/README_ANDROID.md` for setup and Android export notes. This is an early playable-slice foundation, not a finished APK; Android export and device testing are still pending.

## Player feedback and bug reports

- [Submit player feedback](../../issues/new?template=feedback.yml)
- [Report a reproducible bug](../../issues/new?template=bug_report.yml)

Please do not include passwords, API keys, phone numbers or other sensitive personal information in reports.

## Free QA and testing
- [90-point manual testing checklist](docs/MANUAL_TEST_CHECKLIST.md)
- [Manual test report template](docs/TEST_REPORT_TEMPLATE.md)
- [Bug report template](docs/BUG_REPORT_TEMPLATE.md)
- [Open real-device QA tracking issue](https://github.com/projectmy929-commits/TIYAN-ECLIPSE/issues/2)

Run the automated JavaScript regression suite with `node --test tests/*.test.mjs`.
Manual mobile, browser, performance and native APK checks must be recorded separately; CI does not claim those tests passed.
