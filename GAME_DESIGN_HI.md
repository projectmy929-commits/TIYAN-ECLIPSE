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
