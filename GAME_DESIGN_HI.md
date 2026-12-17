# TIYAN-ECLIPSE — Game Design & Technical Bible

## पहचान
- शैली: 3D Sci-Fi Action, Exploration, Survival और Boss Battles
- Campaign: 20 Sectors; Guardian मुकाबले Sector 5, 10, 15 और 20 पर
- खिलाड़ी: Pioneer Pilot — Space और Planet दोनों मोड में एक ही मुख्य पात्र

## कहानी
The Great Eclipse ने Tiyan Sector को बाकी अंतरिक्ष से अलग कर दिया और Eclipse Core को चार ऊर्जा-ताले में बाँट दिया। एक रहस्यमय सिग्नल का पीछा करता Pioneer Pilot इस क्षेत्र में फँस जाता है। उसे स्पेस कॉरिडोर पार करने, ग्रहों से मिनरल जुटाने, Survival Base बनाने और चार Guardians को हराकर Eclipse Core तक पहुँचना है।

## मुख्य पात्र — हिंदी डायलॉग
- Boost: “चलो, रफ़्तार बढ़ाते हैं!” / “बूस्ट ऑन—अब कोई पीछे नहीं छूटेगा!”
- संसाधन: “एक और काम का माल हाथ लग गया!”
- Upgrade: “शिप और सूट दोनों अब और तगड़े होंगे!”
- Base: “अपना ठिकाना खड़ा हो गया!” / “यहाँ से अब अपना राज चलेगा!”
- Boss: “आजा, देखते हैं तुझमें कितना दम है!”
- खतरा: “शील्ड डाउन है, बच के रहना!”

## चार Guardians
| Sector | Guardian | संवाद | Attack identity | कमजोरी |
|---|---|---|---|---|
| 5 | VEX-01 — The Gatekeeper | “आगे का रास्ता बंद है। वापस लौट जाओ!” | सीधी volley और lane-sweep | volley के बाद cooldown |
| 10 | SOLARIS WARDEN | “इन खनिजों पर मेरा अधिकार है!” | फैलती energy-ring / multi-lane pressure | overheat के बाद cooldown |
| 15 | ASTRAL SENTINEL | “तुम्हारी हर चाल मैंने पहले ही पढ़ ली है।” | खिलाड़ी की lane पर targeted strike | Phase Shift के बाद cooldown |
| 20 | THE ECLIPSE PRIME | “Eclipse के अंधेरे में तुम्हारा सफ़र यहीं खत्म होता है!” | volley, ring और तेज़ targeted pattern | charged-core window |

हर भारी हमले से 0.75 सेकंड पहले स्पष्ट warning/telegraph दिखना चाहिए। हमला पूरा होने पर 2 सेकंड की कमजोरी window; इस दौरान damage multiplier 1.5x।

## Guardian state machine
- IDLE: खिलाड़ी combat range में आने तक प्रतीक्षा।
- ATTACK: पहले telegraph, फिर pattern एक बार execute; attack duration 1.8 सेकंड।
- COOLDOWN: 2 सेकंड का recovery; weakness multiplier 1.5x।
- DEFEATED: HP शून्य; attacks बंद, reward और sector progression।

Implementation: `guardianStateMachine.js` — reusable Web module. Attack callbacks pattern को गेम के projectile/hazard system से जोड़ते हैं। Cooldown में damage bonus मिलता है। Repeated per-frame attack trigger रोकने के लिए हर ATTACK cycle में केवल एक बार onAttack call होता है।

## Android/Web performance baseline
- पहले Sector 1–5 का core loop स्थिर करें; open-world विस्तार बाद में।
- Web pixel ratio cap 1.5; mobile पर antialiasing off; shadows off।
- Laser और particle object pooling।
- अगला optimization चरण: static props के लिए instancing, distance culling/LOD, compressed textures और lazy loading।
- UI: safe-area margins; left movement, right FIRE/BOOST; Planet mode में COLLECT/BUILD BASE।
- FPS लक्ष्य: सामान्य Android पर स्थिर 30 FPS; सक्षम डिवाइस पर 60 FPS का प्रयास। वास्तविक FPS device testing के बिना घोषित नहीं किया जाएगा।

## वर्तमान prototype की सीमा
यह design target है, पूर्ण production game नहीं। मौजूदा build में campaign और Planet Survival prototype मौजूद हैं; अलग Guardian visuals, पूर्ण attack animations, voice acting, विस्तृत open world और real-device performance validation अभी बाकी हैं।


## Cinematic intro — SIGNAL FROM ECLIPSE
First deployment पर लगभग 16 सेकंड का तीन-दृश्य intro:
1. 00:00–00:05 — Great Eclipse, बंद Tiyan Sector और पुराना खतरा।
2. 00:05–00:11 — Pilot ship की entry और चार Guardians के hostile signatures।
3. 00:11–00:16 — Planet landing का narrative handover और Pilot का हिंदी संवाद।
SKIP उपलब्ध है; पहली बार पूरा होने या skip होने पर intro-seen flag localStorage में रखा जाता है। Lobby से WATCH INTRO द्वारा दोबारा देखा जा सकता है। यह अभी text-led cinematic sequence है, rendered cutscene/voice-over नहीं।

## Lobby, Loadout और Settings
- Lobby: Pioneer rank, current sector, coins और local minerals; DEPLOY, PLANET SURVIVAL, LOADOUT, SECTORS, DATA LOGS, SETTINGS और WATCH INTRO।
- PILOT / SUIT: Shield Armor upgrade और Core Magnet/Scanner upgrade; Eclipse Pulse slot अभी concept/coming soon।
- STARSHIP: Boost/Thruster upgrade और Laser Power upgrade (तीन स्तर; प्रति स्तर +4 damage)। Hull upgrade अभी अलग से उपलब्ध नहीं।
- Settings: Performance (1.0x pixel ratio) और Balanced (device pixel ratio cap 1.5) render options। Audio settings अभी उपलब्ध नहीं।
- Sector map: 1–20; Guardian sectors के नाम स्पष्ट दिखते हैं।

## Story Data Logs
Sector 4, 9, 14 और 19 पर क्रमशः चार रेडियो/रिसर्च/खंडहर/Core logs unlock होते हैं। HUD toast गेमप्ले रोके बिना दिखाई देता है। DATA LOGS archive में unlocked entries फिर पढ़ी जा सकती हैं। Unlock state browser localStorage save में रहती है।

## Implementation status (current web prototype)
- Implemented in current web build: text-led intro with skip/replay, lobby navigation, two Loadout tabs, coin upgrades (shield, magnet, boost, laser), graphics scale controls, named Guardian sector map, four persistent Data Log unlocks, persistent Planet Survival minerals/base.
- Partial/UI-only: Pilot and ship presentation reuses existing 3D scene; there are no dedicated 3D loadout turntables or equipable weapon/armor models.
- Not implemented: cinematic rendered video, voice acting, real audio settings, Eclipse Pulse, independent hull upgrade, fully animated unique Guardian models/arenas.
- Validation performed: JavaScript module syntax check. Real browser, Android device, touch usability, and FPS/RAM profiling remain unverified.


## Regression tests and recent progression update
- `tests/guardianStateMachine.test.mjs` covers IDLE range gating, one attack callback per cycle, cooldown weakness multiplier, defeated-state damage lockout, and invalid damage.
- `.github/workflows/guardian-tests.yml` runs the Guardian tests on pushes and pull requests using Node.js 20.
- Planet Survival mineral count and base-built flag are stored in the existing local save. A built base is reconstructed when Planet Survival is entered again.
- Laser upgrade is purchased with coins (maximum level 3); each level adds 4 damage to each laser hit. Existing saves migrate with laser level 0.
- CI execution is pending after workflow creation; no real Android device/FPS test is claimed.
