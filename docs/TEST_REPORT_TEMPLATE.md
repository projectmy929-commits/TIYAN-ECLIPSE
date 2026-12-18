# TIYAN ECLIPSE 7 — MANUAL TEST REPORT

## 1. Run information
- Test run ID:
- Date/time (include timezone):
- Tester:
- Target: Web / Native Godot Android
- Repository: https://github.com/projectmy929-commits/TIYAN-ECLIPSE
- Commit SHA:
- Published URL (Web):
- Device/model:
- OS version:
- Browser/version (Web):
- Screen size and orientation:
- Network: Wi-Fi / Mobile data / Slow / Interrupted
- Save state: Fresh / Existing
- Build or APK artifact link:

## 2. Summary
| Metric | Count |
|---|---:|
| Total test cases | |
| PASS | |
| FAIL | |
| BLOCKED | |
| NOT TESTED | |
| Open P0 / P1 bugs | |
| Retested and fixed | |

- Overall result: PASS / FAIL / CONDITIONAL
- Release recommendation: GO / NO-GO
- Reason:

## 3. Test results
| Test ID | Area | Preconditions | Steps performed | Expected result | Actual result | Status | Evidence URL |
|---|---|---|---|---|---|---|---|
| TE-001 | Startup | Browser online | Open published game | Menu and 3D scene load | | NOT TESTED | |
| TE-009 | Controls | Run active | Move left/right | Correct lane movement | | NOT TESTED | |
| TE-024 | Guardian | Sector 5/10/15/20 | Reach Guardian encounter | Correct boss appears | | NOT TESTED | |
| TE-028 | Guardian | Boss cooldown | Hit during weakness window | 1.5x damage | | NOT TESTED | |
| TE-038 | Save | Progress recorded | Reload page | Progress persists | | NOT TESTED | |
| TE-046 | Planet Survival | Fewer than 30 minerals | Attempt base build | Build is rejected | | NOT TESTED | |
| TE-047 | Planet Survival | 30 minerals | Build base | 30 minerals consumed; base built | | NOT TESTED | |
| TE-064 | Stability | Supported device | Play for 10 minutes | No crash/input lock | | NOT TESTED | |
| TE-078 | Android build | CI configured | Run Android workflow | Debug APK artifact produced | | NOT TESTED | |

## 4. Defect log
| Bug ID | Title | Severity | Priority | Build/device | Reproduction steps | Expected | Actual | Evidence | Status |
|---|---|---|---|---|---|---|---|---|---|
| TE-BUG-001 | | P0/P1/P2/P3 | P0/P1/P2/P3 | | 1. 2. 3. | | | | Open |

## 5. Automated checks
- Command: `node --test tests/*.test.mjs`
- Result:
- Passed / failed test count:
- GitHub Actions run URL:
- Pages deployment result:
- Android build result:
- Commit SHA tested:

## 6. Environment limitations and known issues
- Web engine CDN dependency / offline limitation:
- Device/browser coverage not completed:
- Android export or installation limitations:
- Other known issues:

## 7. Release decision
- [ ] APPROVED — all release gates passed with evidence.
- [ ] APPROVED WITH KNOWN ISSUES — no P0/P1; remaining issues documented.
- [ ] REJECTED — one or more release blockers remain.
- [ ] RETEST REQUIRED — fixes need verification.

Decision rationale:

Tester:
Reviewer:
Date:
