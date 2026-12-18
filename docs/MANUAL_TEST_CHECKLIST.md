# TIYAN ECLIPSE — Free Manual Testing Checklist

Version: 3D web build | Target: Android Chrome + desktop Chrome/Firefox
Test type: Manual functional, UI, compatibility, regression and exploratory

## 1. Test setup
- [ ] Record device, OS, browser/version, screen size and network type.
- [ ] Open https://projectmy929-commits.github.io/TIYAN-ECLIPSE/ in a fresh tab.
- [ ] Confirm internet is available (Three.js is loaded from a CDN).
- [ ] Start with a fresh save only when safe; preserve the existing save first.

## 2. Startup and lobby
- [ ] Page loads without a blank screen or uncaught error.
- [ ] 3D scene, pilot/ship and starfield render.
- [ ] Main menu buttons open the correct screens.
- [ ] Intro skip/replay and lobby navigation work.
- [ ] Reload returns to a usable menu and preserves intended progress.

## 3. Flight controls and gameplay
- [ ] Left/right buttons and keyboard A/D or arrow keys move one lane at a time.
- [ ] Swipe left/right works on touch screens.
- [ ] Fire button / X fires lasers; repeated taps do not freeze the game.
- [ ] Space / BOOST activates boost and cooldown behaves correctly.
- [ ] Pause, resume, restart and return-to-menu work.
- [ ] Ship collision, shield protection and mission-failed flow work.
- [ ] Energy cores, coins and shield pickups are collected once only.
- [ ] Score, coins, distance and sector HUD update correctly.

## 4. Campaign and Guardian bosses
- [ ] Sectors 1–4 complete and unlock the next sector.
- [ ] Guardian encounters appear at sectors 5, 10, 15 and 20.
- [ ] Boss health bar decreases when lasers hit.
- [ ] Boss attack telegraph appears before its attack.
- [ ] Guardian cooldown exposes its weakness window.
- [ ] Defeated Guardian cannot attack or receive additional damage.
- [ ] Victory, reward bonus and next-sector progression work.
- [ ] Sector 20 completion returns to a valid end state.

## 5. Hangar, upgrades and save
- [ ] Hangar displays Shield, Boost, Magnet and Laser upgrades.
- [ ] Buy button is disabled when coins are insufficient.
- [ ] Each upgrade costs more at higher levels and stops at level 3.
- [ ] Laser upgrade increases laser damage in a later run.
- [ ] Shield, boost and magnet upgrades affect gameplay as described.
- [ ] Coins, best score, unlocked sectors and upgrades survive reload.
- [ ] Corrupt/empty local save does not prevent the game from opening.

## 6. Planet Survival
- [ ] Planet Survival scene opens and player movement works.
- [ ] Nearby crystals can be collected; distant crystals cannot.
- [ ] Mineral count increments and persists after reload/re-entry.
- [ ] Base cannot be built below 30 minerals.
- [ ] Base builds at 30 minerals, costs 30 and persists after re-entry.
- [ ] Exit returns to the main menu without leaving duplicate HUD elements.

## 7. Mobile, accessibility and stability
- [ ] Portrait and landscape layouts remain usable.
- [ ] Touch controls do not trigger page scrolling/zoom during play.
- [ ] HUD/buttons do not overlap critical gameplay or device safe areas.
- [ ] Low graphics setting improves performance on weaker phones.
- [ ] Backgrounding the tab pauses safely; returning does not break the clock.
- [ ] 10-minute play session has no crash, runaway slowdown or stuck input.
- [ ] Test on a real Android phone; emulator/browser checks are not a substitute.

## 8. Regression and release gate
- [ ] Run automated tests: `npm test`.
- [ ] Check GitHub Actions workflow is green on the tested commit.
- [ ] Verify GitHub Pages serves the latest commit.
- [ ] Test on at least one real Android device and one desktop browser.
- [ ] No open P0/P1 bugs; record all remaining known issues before release.

## Severity
- P0 Blocker: game cannot start / progress or save is lost.
- P1 Critical: core gameplay, boss, controls or purchase flow unusable.
- P2 Major: feature partially broken with workaround.
- P3 Minor: visual/layout defect with little gameplay impact.

Mark each item PASS / FAIL / BLOCKED / NOT TESTED. Attach screenshots or screen recordings to every FAIL where possible.
