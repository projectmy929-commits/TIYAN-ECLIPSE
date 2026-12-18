# TIYAN ECLIPSE 7 — FREE MANUAL TESTING CHECKLIST

**Project:** 3D sci-fi space-survival game  
**Web build:** https://projectmy929-commits.github.io/TIYAN-ECLIPSE/  
**Platforms:** Android mobile browser + desktop browser; separate Godot Android prototype  
**Status rule:** Mark each case PASS only after performing it. Use FAIL, BLOCKED or NOT TESTED otherwise.

## Test setup
- [ ] Record run ID, date/time, tester, commit SHA, device, OS, browser/version, resolution/orientation and network.
- [ ] Record whether testing the Web build or Godot Android build; do not mix results.
- [ ] Preserve existing game save before testing reset/clear-storage scenarios.
- [ ] Web build requires internet to download Three.js from jsDelivr or fallback unpkg CDN. Offline gameplay is not currently a supported expectation.

## A. Startup, rendering and navigation
- [ ] TE-001 Open the published Pages URL; page responds successfully.
- [ ] TE-002 Main menu appears without blank screen or uncaught startup error.
- [ ] TE-003 Three.js loads; 3D scene, spacecraft/pilot and starfield render.
- [ ] TE-004 CDN primary failure shows usable fallback attempt.
- [ ] TE-005 If both CDNs fail, clear retry/error message appears.
- [ ] TE-006 Main menu, intro, lobby and all visible navigation buttons open correct screens.
- [ ] TE-007 Reload returns to a usable screen.
- [ ] TE-008 Browser back/forward does not leave a broken overlay or frozen game.

## B. Controls and core gameplay
- [ ] TE-009 Desktop A/D and left/right arrows move the ship between lanes.
- [ ] TE-010 Mobile left/right touch buttons move the ship.
- [ ] TE-011 Mobile swipe left/right moves the ship.
- [ ] TE-012 Space / BOOST activates boost and cooldown is respected.
- [ ] TE-013 X / FIRE control fires where supported by the active build.
- [ ] TE-014 Repeated input does not lock controls or freeze rendering.
- [ ] TE-015 Pause and resume preserve the current run correctly.
- [ ] TE-016 Restart and return-to-menu work from gameplay and failure screens.
- [ ] TE-017 Asteroid/drone collisions behave as designed.
- [ ] TE-018 Shield prevents or absorbs the intended collision damage.
- [ ] TE-019 Energy cores, coins and shield pickups are collected once, not repeatedly.
- [ ] TE-020 Score, distance, coins and sector HUD update consistently.
- [ ] TE-021 Mission-failed and victory states display the correct actions.

## C. Campaign and Guardian encounters
- [ ] TE-022 Sector selection only permits unlocked sectors.
- [ ] TE-023 Completing a sector unlocks the next sector according to progression rules.
- [ ] TE-024 Guardian encounters trigger at sectors 5, 10, 15 and 20.
- [ ] TE-025 Correct Guardian name, health and attack pattern are shown.
- [ ] TE-026 Attack telegraph appears before the attack.
- [ ] TE-027 One attack callback occurs per attack cycle.
- [ ] TE-028 Cooldown/weakness window applies the documented 1.5x damage.
- [ ] TE-029 Guardian at zero HP stops attacking and cannot take more damage.
- [ ] TE-030 Victory reward and next-sector progression are correct.
- [ ] TE-031 Sector 20 completion reaches a valid end state.

## D. Hangar, upgrades and local save
- [ ] TE-032 Shield, Boost, Magnet and Laser upgrades are displayed in the Web build.
- [ ] TE-033 Purchase is blocked when the player has insufficient coins.
- [ ] TE-034 Successful purchase deducts the correct coin amount once.
- [ ] TE-035 Upgrade levels and maximum level are enforced.
- [ ] TE-036 Laser upgrade changes projectile damage as designed.
- [ ] TE-037 Shield, Boost and Magnet upgrades affect gameplay as described.
- [ ] TE-038 Coins, best score, unlocked sectors and upgrades persist after reload.
- [ ] TE-039 Empty, malformed or unavailable local save does not cause a fatal crash.
- [ ] TE-040 Clearing site data resets progress only after the tester confirms the destructive action.

## E. Planet Survival
- [ ] TE-041 Planet Survival opens and its scene/HUD render.
- [ ] TE-042 Player movement works in the planet area.
- [ ] TE-043 Nearby mineral pickups can be collected.
- [ ] TE-044 Out-of-range pickups cannot be collected.
- [ ] TE-045 Mineral count increases once per pickup.
- [ ] TE-046 Base cannot be built below the required 30 minerals.
- [ ] TE-047 Base build consumes 30 minerals and shows the built state.
- [ ] TE-048 Mineral count and base-built state persist after re-entry/reload.
- [ ] TE-049 Exit returns to the correct menu without duplicate HUD elements.

## F. UI, mobile and accessibility
- [ ] TE-050 Portrait layout keeps HUD and controls visible.
- [ ] TE-051 Landscape layout remains playable.
- [ ] TE-052 Touch controls do not accidentally scroll or zoom the page during play.
- [ ] TE-053 Buttons have usable touch targets and visible pressed/disabled states.
- [ ] TE-054 Text, panels and HUD do not overlap or clip on a small screen.
- [ ] TE-055 Safe-area insets do not hide important controls.
- [ ] TE-056 Keyboard focus and button activation work on desktop.
- [ ] TE-057 Color/text contrast is sufficient to read essential HUD information.

## G. Network, performance and stability
- [ ] TE-058 Wi-Fi launch and CDN load.
- [ ] TE-059 Mobile-data launch and CDN load.
- [ ] TE-060 Switch Wi-Fi/mobile data during a fresh load; retry gives a recoverable result.
- [ ] TE-061 Slow or interrupted CDN connection shows a recoverable loading/error state.
- [ ] TE-062 Confirm and document that Web build does not promise offline startup while Three.js is CDN-hosted.
- [ ] TE-063 Record initial load time and approximate stable gameplay frame rate/device.
- [ ] TE-064 Run a continuous 10-minute session; note crashes, input lock or severe slowdown.
- [ ] TE-065 Background and restore the browser tab; game returns to a usable state.
- [ ] TE-066 Check browser console for uncaught errors and failed resource requests.
- [ ] TE-067 Check memory/battery/thermal behaviour on a real phone where tools permit.

## H. Compatibility and security basics
- [ ] TE-068 Test current Android Chrome on a real phone.
- [ ] TE-069 Test one desktop Chromium browser.
- [ ] TE-070 Test Firefox if available.
- [ ] TE-071 Test at least one small and one large viewport.
- [ ] TE-072 Confirm game progress is stored only in the intended browser-local save.
- [ ] TE-073 Confirm no private API keys, passwords or signing secrets are committed.
- [ ] TE-074 Confirm external scripts are loaded only from the documented HTTPS CDNs.
- [ ] TE-075 Confirm no unexpected permission prompt is shown by the Web build.

## I. Native Godot Android build — separate test track
- [ ] TE-076 Godot project imports and starts in the supported Godot 4 version.
- [ ] TE-077 Android export preset validates without configuration errors.
- [ ] TE-078 Android debug APK build completes in GitHub Actions.
- [ ] TE-079 APK installs on a real ARM64 Android phone.
- [ ] TE-080 Native touch controls, HUD, sound toggle and screen scaling work.
- [ ] TE-081 Native campaign, Guardian encounters, upgrades and local save work.
- [ ] TE-082 Native app survives background/foreground and repeated launches.
- [ ] TE-083 Record actual device model, Android version and APK artifact/commit SHA.

## J. Automated checks and release gate
- [ ] TE-084 Run `node --test tests/*.test.mjs` locally or in CI.
- [ ] TE-085 Confirm GitHub Actions test workflow is green on the exact commit.
- [ ] TE-086 Confirm Pages deployment is successful and serves the tested commit.
- [ ] TE-087 Confirm Android build workflow result separately from Web tests.
- [ ] TE-088 Retest every fixed P0/P1/P2 defect.
- [ ] TE-089 No open P0/P1 defects remain before release approval.
- [ ] TE-090 Attach evidence and publish a completed test report.

## Severity and status
- **P0 Blocker:** cannot start, progress/save loss, or severe security issue.
- **P1 Critical:** core movement/combat/progression/purchase path unusable.
- **P2 Major:** important feature partially broken; workaround exists.
- **P3 Minor:** cosmetic or low-impact issue.
- **Status:** PASS / FAIL / BLOCKED / NOT TESTED.

**Important:** Automated tests do not prove real-device touch, performance, audio, compatibility or APK installation. Those require hands-on testing and evidence.
