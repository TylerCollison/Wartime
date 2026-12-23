# Real-World Modern Military Units Catalog — Godot Turn-Based Strategy Game

**Purpose:** Background research for game data only. Public, published sources only. No classified information.
**Date researched:** 2026-12-03 (web searches, see Sources).
**Game context:** Modern military, Civ-style strategic hex layer + XCOM-like tactical battles, 2D top-down, per-unit movement values, researchable movement upgrades applied in loadouts, funds as the only resource, elimination as the only victory condition, no AI, 2–4 player hotseat, persistent factions/world.

## How to read this catalog

- **Designation** is the exact real-world name used in the sources checked. Variant suffixes matter (e.g. M1A2 SEPv3, not just "Abrams"; Leopard 2A7/2A8, not just "Leopard 2").
- **Primary armament** is stated only at the level verified in the sources checked. Where a detail was not confirmed in this pass it is marked **Unverified** — do not lock it into game data without a further check.
- **Distinguishing trait → game stat** is the design translation: what makes this unit different in play, and which stat it should feed. It is not a real-world performance claim.
- **Tier\* and Move hint\*** are **game-design suggestions only, not real specifications**:
  - Tier 1 = widely available / early unlock / low funds cost. Tier 2 = modern standard / mid unlock / medium cost. Tier 3 = advanced / late unlock / high cost.
  - Move hint is a *relative* suggestion in strategic hexes per turn, for tuning: Foot 2, Slow tracked/towed 2, Standard tracked 3, Fast wheeled 4–5, Helicopter 6, Fixed-wing/drone (air, abstracted) 7–8+. Air units should not be assumed to crawl hex-by-hex like ground units; their Move hint is better read as operational reach / sorties per turn in implementation.
- **Origin** uses: NATO/Western, Eastern/Russian, Chinese, Other. A unit's origin is a starting point for faction arsenal restrictions, not a claim that only that country operates it — many of these are exported widely.
- **Unverified** also flags Russian/Chinese/Iranian manufacturer or state figures that the sources themselves flagged as claims, not independently verified, and units with limited or unconfirmed fielding (notably T-14 Armata).

## Summary counts

| Category | Entries |
|---|---:|
| 1. Infantry squad | 6 |
| 2. Special forces infantry | 8 |
| 3. Reconnaissance | 6 |
| 4. Anti-tank | 7 |
| 5. Mortar | 6 |
| 6. Infantry fighting vehicle (IFV) | 8 |
| 7. Main battle tank (MBT) | 8 |
| 8. Artillery — towed / self-propelled / rocket (composite category) | 12 |
| 9. Attack helicopter | 8 |
| 10. Fighter | 8 |
| 11. Drone / UAV (composite: MALE / loitering / reconnaissance) | 10 |
| 12. Air defence | 7 |
| 13. Engineer | 5 |
| 14. Logistics / support | 6 |
| 15. Armoured personnel carrier (APC) / wheeled transport | 5 |
| **Total** | **110** |

Additional verified alternates named in the same sources but not given a full row (to avoid exceeding 8 per category) are listed in notes under the relevant category.

---

## 1. Infantry squad

Infantry squads are *formations*, not single platforms. The armament column is squad-level. Only the US squad's composition was confirmed in detail in the sources checked; other nations' current rifles are in transition and are marked Unverified — confirm before locking data.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| US Army Rifle Squad | USA (NATO) | Line infantry, 9 soldiers in 2 fire teams + squad leader | M4/M4A1 carbines, M249 SAW, M203/M320 grenade launcher | Balanced baseline; flexible fire teams → standard infantry stats, no penalty | 1 | 2 | [S21] |
| Russian Motor Rifle Squad | Russia (Eastern) | Motorised line infantry, dismounts from BMP/BTR | AK-74-family rifles + light machine gun + grenade launcher — specific current issue Unverified | Mass / low cost → cheap, numerous, weaker at long range | 1 | 2 | [S22] |
| PLA Infantry Squad | China | Line infantry | QBZ-family rifles — specific current issue (QBZ-95 vs QBZ-191 transition) Unverified | Mass / low cost → cheap, numerous | 1 | 2 | [S22] |
| German Panzergrenadier Squad | Germany (NATO) | Mechanised infantry, fights with/around IFV | G36-family rifles — Unverified in sources checked | Disciplined combined-arms → small bonus when stacked with IFV | 2 | 2 | [S22] |
| British Rifle Section | UK (NATO) | Line infantry section | L85A3 (SA80) rifles + light machine gun — Unverified in sources checked | Urban / close combat emphasis → small close-range bonus (design suggestion) | 1 | 2 | [S22] |
| French Infantry Squad (Section) | France (NATO) | Line infantry | HK416F rifles (replacing FAMAS) — Unverified in sources checked | Balanced, modern optics → small accuracy bonus (design suggestion) | 2 | 2 | [S22] |

Note: "Squad" size, fire-team split, and the M4/M249/M203 mix for the US squad are confirmed in [S21]. Do not copy the US 9-soldier structure onto other nations without checking their own tables of organisation.

## 2. Special forces infantry

Small, elite teams. In game terms: high veterancy/accuracy, stealth/vision, expensive, small stack footprint. Specific small-arms issue varies by unit and mission and is largely Unverified in the sources checked — treat "carbines" as generic unless confirmed.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| US Army Special Forces (Green Berets) | USA (NATO) | Unconventional warfare, foreign internal defence, special reconnaissance | Carbines (HK416/M4 family reported) | Training/advising → buff to adjacent allied infantry (design suggestion) | 2 | 3 | [S15] |
| 1st SFOD-D (Delta Force) | USA (NATO) | Counter-terrorism, hostage rescue, direct action | Carbines — specific issue Unverified | Highest accuracy / close-quarters → elite firepower, very high cost | 3 | 3 | [S15] |
| Navy SEALs (incl. DEVGRU) | USA (NATO) | Maritime direct action, special reconnaissance, counter-terrorism | Carbines (HK416 reported) | Amphibious / maritime → no water-movement penalty (design suggestion) | 3 | 3 | [S15] |
| Special Air Service (SAS) | UK (NATO) | Reconnaissance, direct action, counter-terrorism | Carbines — specific issue Unverified | Deep reconnaissance → extended vision, stealth | 3 | 3 | [S15] |
| Spetsnaz — GRU / SSO (umbrella term) | Russia (Eastern) | Reconnaissance, sabotage, direct action | AK-12/AK-15 reported in recent use — Unverified | Sabotage → bonus vs buildings/supply (design suggestion) | 2 | 3 | [S15] |
| Sayeret Matkal | Israel (Other) | Deep reconnaissance, intelligence, counter-terrorism | Carbines — specific issue Unverified | Deep reconnaissance → extended vision, stealth | 3 | 3 | [S15] |
| Kommando Spezialkräfte (KSK) | Germany (NATO) | Special operations, direct action, reconnaissance | Carbines — specific issue Unverified | Balanced elite → standard SOF stats, high cost | 3 | 3 | [S15] |
| JW GROM | Poland (NATO) | Special operations, counter-terrorism | Carbines — specific issue Unverified | Medic-heavy (reported) → self-heal / revive adjacent (design suggestion) | 3 | 3 | [S15] |

Note: "Spetsnaz" is an umbrella term for many units under different institutions, not a single unit [S15]. Do not present it as one formation in faction data without that caveat.

## 3. Reconnaissance

Recon units trade firepower/armour for vision, speed, and stealth. Game stat priority: vision radius > movement > firepower.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| Fennek | Germany/Netherlands (NATO) | Light wheeled reconnaissance, surveillance | 40mm grenade launcher / MG (variant-dependent) — Unverified in sources checked | Sensor mast, low signature → highest vision, stealth; very light firepower | 2 | 5 | [S16] |
| EBRC Jaguar | France (NATO) | Armoured reconnaissance / combat | 40mm CTAS cannon + Akeron MP missiles + 7.62mm RWS | Networked sensors + 40mm → vision + credible anti-armour for a recon unit | 3 | 4 | [S16] |
| Ajax | UK (NATO) | Tracked armoured reconnaissance | 40mm CT cannon + 7.62mm MG | Heavy recon → vision + armour, slower than wheeled recon | 3 | 3 | [S16] |
| M3 Bradley (Cavalry Fighting Vehicle) | USA (NATO) | Armoured cavalry / reconnaissance | 25mm M242 Bushmaster + TOW + 7.62mm MG | Recon that can fight → vision + IFV-level firepower, tracked | 2 | 3 | [S17] |
| LAV-25 | USA/Canada (NATO) | Wheeled reconnaissance / light armour | 25mm Bushmaster — Unverified in sources checked | Fast wheeled recon → high movement, light armour | 1 | 5 | [S18] |
| BRDM-2 | Soviet Union/Russia (Eastern) | Amphibious scout car | 14.5mm KPVT — Unverified in sources checked | Cheap, amphibious, thin armour → low cost, high movement, fragile | 1 | 4 | [S17] |

## 4. Anti-tank

Includes dismounted missile teams and dedicated ATGM carriers. Game stat priority: anti-armour damage and range > mobility > survivability. Fire-and-forget vs beam-riding guidance is a real distinction that can map to "shoot-and-move" vs "must stay exposed" in tactical battles.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| FGM-148 Javelin Team | USA (NATO) | Dismounted anti-tank team | FGM-148 Javelin (fire-and-forget, top-attack) | Fire-and-forget → shoot and move, top-attack bonus vs armour | 2 | 2 | [S19] |
| 9M133 Kornet Team | Russia (Eastern) | Dismounted / tripod anti-tank team | 9M133 Kornet (laser beam-riding) | Long range, heavy warhead → high damage, must maintain line of sight | 2 | 2 | [S19] |
| Spike LR Team | Israel (Other) | Dismounted anti-tank team | Spike LR/LR2 (EO/IR + datalink) | Lock-on before/after launch → flexible engagement, high cost | 2 | 2 | [S19] |
| BGM-71 TOW — M1134 Stryker ATGM | USA (NATO) | Vehicle-mounted heavy ATGM | BGM-71 TOW-2B | Vehicle-mounted → faster repositioning than foot teams, older guidance | 1 | 4 | [S19] |
| NLAW Team | UK/Sweden (NATO) | Short-range shoulder-fired anti-tank | NLAW (fire-and-forget, predicted line of sight) | Very short range, light → cheap ambush unit, fragile | 1 | 2 | [S19] |
| Stugna-P Team | Ukraine (Other) | Dismounted anti-tank team | Stugna-P (laser-guided, remote launcher) | Remote firing position → can fire from cover (design suggestion) | 2 | 2 | [S19] |
| HJ-12 (Red Arrow 12) Team | China | Dismounted fire-and-forget anti-tank team | HJ-12 — range/performance Unverified (state claim) | Fire-and-forget, Eastern equivalent → as Javelin, lower cost (design suggestion) | 2 | 2 | [S19] |

Note: Ranges quoted in sources vary by variant (e.g. Javelin ~4 km, Kornet 5.5 km / Kornet-EM 8–10 km claimed, Spike NLOS 32 km vehicle-launched) and several are manufacturer/state claims. Do not convert real-world km directly to hex range without a separate range-scaling pass.

## 5. Mortar

Indirect fire, high-angle, short-to-medium range. Game stat priority: indirect fire / ignore cover > range > mobility. Towed/mortar teams are slow; vehicle-mounted mortars are faster but costlier.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| M252 (L16) 81mm Mortar Team | UK/USA (NATO) | Battalion-level medium mortar | 81mm mortar | Light, man-portable → cheap indirect fire, short range | 1 | 2 | [S20] |
| M120/M121 120mm Mortar | Israel/USA (NATO) | Heavy mortar, towed or vehicle-mounted (M1064/M1129) | 120mm smoothbore mortar | Heavier shell, longer range than 81mm → more damage, slower to move | 2 | 2 | [S20] |
| 2S9 Nona-S | Soviet Union/Russia (Eastern) | Self-propelled 120mm gun-mortar (airborne chassis) | 120mm rifled gun-mortar | Direct + indirect fire → can engage in direct fire at short range | 2 | 3 | [S20] |
| 2S31 Vena | Russia (Eastern) | Self-propelled 120mm gun-mortar (BMP-3 chassis) | 120mm gun-mortar, automated | Automated loading → higher rate of fire (design suggestion) | 3 | 3 | [S20] |
| AMOS / NEMO (Patria) | Finland/Sweden (NATO) | Turreted 120mm mortar (twin-barrel AMOS, single-barrel NEMO) | 120mm mortar(s) | Turreted, rapid fire, direct-fire capable → premium mortar, high cost | 3 | 3 | [S20] |
| Cardom (Keshet) — M1129 Stryker Mortar Carrier | Israel/USA (NATO) | Vehicle-mounted 120mm recoil mortar | 120mm Cardom mortar | Shoot-and-scoot wheeled → fast repositioning after firing | 2 | 4 | [S20] |

Note: 2S12 Sani (120mm towed, 2B11 tube) and 2B14 Podnos (82mm) are also verified in the same sources and can be Tier 1 alternates if a towed Eastern mortar is needed.

---

## 6. Infantry fighting vehicle (IFV)

Carries infantry into battle and fights alongside them. Distinguish from APCs (Section 15): IFVs have a cannon + ATGM and are expected to fight; APCs primarily transport. Game stat priority: firepower + troop-carrying (if the game models embarked infantry) > armour > mobility.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| M2A4 Bradley | USA (NATO) | Tracked IFV | 25mm M242 Bushmaster + TOW + 7.62mm MG | Combat-proven, balanced → reliable all-round IFV | 2 | 3 | [S2] |
| BMP-3 | Russia (Eastern) | Tracked IFV, amphibious | 100mm 2A70 gun-launcher + 30mm 2A72 + 7.62mm MGs | Heaviest IFV gun suite → high firepower, thin armour | 2 | 3 | [S2] |
| CV90 Mk IV | Sweden (NATO) | Tracked IFV family | 30–40mm cannon (variant-dependent; 40mm Bofors on CV9040) | Modular armour/cannon → upgradeable, export-proven | 2 | 3 | [S2] |
| Puma | Germany (NATO) | Tracked IFV, unmanned turret | 30mm MK 30-2/ABM airburst + Spike LR | Best-protected in class (reported) → high armour, high cost, airburst vs infantry/drones | 3 | 3 | [S2] |
| K21 | South Korea (Other) | Tracked IFV, amphibious | 40mm autocannon + 7.62mm MG | Light, amphibious, 9 dismounts (reported) → fast, troop-heavy | 2 | 3 | [S2] |
| ZBD-04A | China | Tracked IFV | 100mm gun-launcher + 30mm cannon (BMP-3-style turret) | As BMP-3 → high firepower, thin armour, amphibious | 2 | 3 | [S2] |
| Lynx KF41 | Germany/Hungary (NATO) | Tracked IFV, modular | 30/35mm cannon + missiles (variant-dependent) | Modular → flexible loadout (design suggestion), high cost | 3 | 3 | [S2] |
| BMP-2 | Soviet Union/Russia (Eastern) | Tracked IFV | 30mm 2A42 + AT-5 Spandrel ATGM | Older, cheap, numerous → Tier 1 mass IFV | 1 | 3 | [S2] |

Notes: Namer (Israel, 30mm + Spike, ~60 t reported) and Warrior (UK, 30mm RARDEN) are verified in the same sources and are Tier 2–3 alternates. Kurganets-25 (Russia, 30mm + Kornet-EM claimed) is reported but its fielding status is Unverified — do not lock it as a standard unit without a further check.

## 7. Main battle tank (MBT)

Game stat priority: armour + firepower > mobility > cost. All modern MBTs use a 120mm (NATO) or 125mm (Eastern/Chinese) smoothbore gun unless noted. APS/ERA claims are manufacturer/state claims in several cases.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| M1A2 SEPv3 Abrams | USA (NATO) | MBT | 120mm M256 smoothbore | Heavy armour, turbine mobility, Trophy APS (reported) → high armour + survivability, high upkeep | 3 | 3 | [S1] |
| Leopard 2A7 / 2A8 | Germany (NATO) | MBT | 120mm L55/L55A1 smoothbore | Accuracy, modular armour, Trophy on 2A8 (reported) → high firepower + armour | 3 | 3 | [S1] |
| Challenger 3 | UK (NATO) | MBT (entering service; 148 planned, reported) | 120mm L55A1 smoothbore | New turret/fire control → high firepower, slower (reported) | 3 | 3 | [S1] |
| Leclerc XLR | France (NATO) | MBT, autoloader (3 crew) | 120mm CN120-26 smoothbore | Autoloader, high rate of fire, light for class → firepower + mobility, 3 crew | 3 | 3 | [S1] |
| T-90M Proryv | Russia (Eastern) | MBT, autoloader (3 crew) | 125mm 2A46M-5 smoothbore | Relikt ERA + Shtora soft-kill → armour via ERA, lower cost than NATO Tier 3 | 2 | 3 | [S1] |
| T-14 Armata | Russia (Eastern) | Next-generation MBT, unmanned turret, autoloader | 125mm 2A82-1M — fielding/combat record Unverified | Unmanned turret + APS (claimed) → high survivability on paper; treat as prototype/limited in game, do not present as mass-fielded | 3 | 3 | [S1] |
| Type 99A | China | MBT, autoloader (3 crew) | 125mm ZPT-98 smoothbore — performance Unverified (state claim) | Composite armour + ERA + APS (claimed) → as T-90M, higher cost (design suggestion) | 3 | 3 | [S1] |
| K2 Black Panther | South Korea (Other) | MBT, autoloader (3 crew) | 120mm L55 smoothbore | High power-to-weight, hydropneumatic suspension → highest MBT mobility, high cost | 3 | 4 | [S1] |

Notes: Merkava Mk IV (Israel, 120mm MG253, Trophy, troop-carrying rear compartment), Type 10 (Japan, 120mm, ~44–48 t, high power-to-weight), and Altay (Türkiye, 120mm L/55, AKKOR APS claimed, serial production reported 2026) are all verified in the same sources and are Tier 3 alternates. T-14 and Type 99A figures are state/manufacturer claims — flag as Unverified in data comments.

## 8. Artillery — towed / self-propelled / rocket

Composite category: three distinct sub-types with different mobility and range behaviour. Do not collapse them into one stat line. Towed guns are cheap and slow and need a tow/positioning turn; tracked SP guns keep up with armour; wheeled SP guns shoot-and-scoot; rocket launchers are area/long-range with reload cost.

### 8a. Towed

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| M777A2 | UK/USA (NATO) | Light towed 155mm howitzer, helicopter-transportable | 155mm howitzer | Titanium-light → air-transportable, cheap, slow on ground | 1 | 2 | [S5] |
| 2A65 Msta-B | Soviet Union/Russia (Eastern) | Towed 152mm howitzer | 152mm howitzer | Eastern calibre → separate ammunition/logistics in faction design (design suggestion) | 1 | 2 | [S6] |

### 8b. Self-propelled (tracked and wheeled)

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| M109A7 Paladin | USA (NATO) | Tracked SP 155mm howitzer | 155mm howitzer | Armoured, keeps up with Bradleys/Abrams → standard SP gun | 2 | 3 | [S5] |
| PzH 2000 | Germany (NATO) | Tracked SP 155mm howitzer, automated loading | 155mm howitzer | Very high rate of fire / MRSI (reported) → burst damage, high cost | 3 | 3 | [S5] |
| K9 Thunder | South Korea (Other) | Tracked SP 155mm howitzer | 155mm howitzer | Mass-produced, export-proven → reliable Tier 2, good value | 2 | 3 | [S5] |
| CAESAR | France (NATO) | Wheeled (truck) SP 155mm howitzer | 155mm howitzer | Light, highly deployable → fast road movement, thin armour | 2 | 4 | [S6] |
| Archer Artillery System | Sweden (NATO) | Wheeled SP 155mm, automated, crewless mount | 155mm howitzer | Fully automated → very fast shoot-and-scoot, high cost | 3 | 4 | [S6] |
| 2S19 Msta-S | Soviet Union/Russia (Eastern) | Tracked SP 152mm howitzer | 152mm howitzer | Eastern standard SP gun → as Paladin, Eastern calibre | 2 | 3 | [S6] |
| PLZ-05 | China | Tracked SP 155mm howitzer | 155mm howitzer — performance Unverified (state claim) | Networked / rapid targeting (claimed) → as K9, higher cost (design suggestion) | 2 | 3 | [S6] |

### 8c. Rocket / MLRS

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| M142 HIMARS | USA (NATO) | Wheeled rocket launcher (1 pod) | GMLRS rockets / ATACMS / PrSM (pod-dependent) | Wheeled, fast, precision → long range, expensive reload, small salvo | 3 | 5 | [S5] |
| M270 / M270A2 MLRS | USA (NATO) | Tracked rocket launcher (2 pods) | GMLRS rockets / ATACMS / PrSM (pod-dependent) | Double HIMARS salvo, tracked → area damage, slower road movement | 3 | 3 | [S5] |
| BM-30 Smerch / Tornado-S | Soviet Union/Russia (Eastern) | Wheeled heavy rocket launcher (12 tubes, 300mm) | 300mm rockets — Tornado-S range/performance Unverified (state claim) | Heavy area salvo → largest area damage, long reload | 3 | 4 | [S6] |

Notes: PHL-16 (China, 370mm claimed, very long range claimed) and BM-21 Grad (122mm, mass-produced) are verified in the same sources as alternates; PHL-16 figures are state claims — Unverified. FH70 and L118/L119 light guns are verified towed alternates for Tier 1.

---

## 9. Attack helicopter

Helicopters are high-mobility, high-firepower, and vulnerable to air defence / MANPADS — that vulnerability should be a core game balance lever, not an afterthought. Game stat priority: anti-armour firepower + mobility > survivability.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| AH-64E Apache Guardian | USA (NATO) | Heavy attack helicopter | 30mm M230 chain gun + Hellfire (up to 16 reported) + Hydra 70 rockets | Longbow radar, drone teaming → best sensors, highest firepower | 3 | 6 | [S3] |
| AH-1Z Viper | USA (NATO) | Attack helicopter (Marine Corps) | 20mm cannon + Hellfire + rockets — cannon calibre Unverified in sources checked | Fastest in class (reported) → highest helicopter movement | 2 | 6 | [S3] |
| Ka-52 / Ka-52M Alligator | Russia (Eastern) | Heavy attack helicopter, coaxial rotors | 30mm cannon + Vikhr/Ataka + LMUR (M variant, claimed) | Coaxial agility, ejection seats, standoff LMUR (claimed) → agile, long-range ATGM | 3 | 6 | [S3] |
| Mi-28NM Havoc | Russia (Eastern) | Heavy attack helicopter | 30mm 2A42 + Ataka/Shturm + rockets, LMUR (claimed) | Armoured, mast radar (NM) → survivable, heavy salvo | 3 | 6 | [S3] |
| Z-10 / Z-10ME | China | Attack helicopter | 23mm chain gun + HJ-10 ATGMs + rockets | Improved engines/protection on ME (reported) → standard Eastern/Chinese attack helicopter | 2 | 6 | [S3] |
| Tiger HAD | France/Germany/Spain (NATO) | Attack / armed reconnaissance helicopter | 30mm cannon + HOT/Trigaf/Hellfire (variant-dependent) | Agile, composite airframe → high mobility, lighter armour | 2 | 6 | [S3] |
| T129 ATAK | Türkiye/Italy (NATO) | Attack helicopter (A129 derivative) | 20mm cannon + UMTAS/Cirit + rockets — specific load Unverified | Hot-and-high performance → mountain/high-terrain bonus (design suggestion) | 2 | 6 | [S3] |
| AH-2 Rooivalk | South Africa (Other) | Attack helicopter | 20mm cannon + Mokopa ATGMs | Tiny fleet, rugged → cheap Tier 2 alternate, limited availability (design suggestion) | 2 | 6 | [S3] |

Notes: A129 Mangusta (Italy), Mi-24 Hind (Soviet/Russia, troop-carrying gunship), and LCH Prachand (India, high-altitude specialist) are verified in the same sources as alternates.

## 10. Fighter

Fighters in this game are best modelled as air units with range/sortie behaviour, not as hex-crawling ground units. Game stat priority depends on role: air superiority (anti-air, stealth, speed) vs multirole/strike (payload, ground attack). Stealth and sensor-fusion claims should be treated as design traits, not measured values.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| F-35 Lightning II | USA (NATO) | 5th-gen multirole stealth fighter | Internal/external AAMs + precision bombs (load-dependent) | Sensor fusion, stealth, networked → best situational awareness / stealth, multirole | 3 | 8 | [S4] |
| F-22 Raptor | USA (NATO) | 5th-gen air-superiority stealth fighter | AAMs + cannon (load-dependent) | Supercruise, agility, stealth → best air-to-air, US-only, very high cost | 3 | 8 | [S4] |
| F-16 Fighting Falcon (Block 70/72 / F-16V) | USA (NATO) | Multirole fighter | 20mm M61 Vulcan + AAMs + bombs, 11 hardpoints | Proven, numerous, large payload → reliable multirole, medium cost | 2 | 8 | [S4] |
| Dassault Rafale | France (NATO) | 4.5-gen omnirole fighter | Cannon + AAMs + precision weapons (load-dependent) | Omnirole + SPECTRA EW (reported) → balanced air/ground, EW bonus | 2 | 8 | [S4] |
| Eurofighter Typhoon | Europe (NATO) | 4.5-gen multirole / air-superiority fighter | Cannon + AAMs + bombs (load-dependent) | Agility, supercruise (reported) → strong air-to-air, non-stealth | 2 | 8 | [S4] |
| Su-35 Flanker-E | Russia (Eastern) | 4++-gen air-superiority / multirole fighter | Cannon + AAMs (load-dependent) — specific load Unverified | Thrust-vectoring agility → strong dogfighting, non-stealth | 2 | 8 | [S4] |
| Su-57 Felon | Russia (Eastern) | 5th-gen multirole stealth fighter | AAMs + precision weapons (load-dependent) — performance Unverified (state claim) | Stealth + agility (claimed), limited fleet (reported ~30–42) → stealth multirole, limited availability | 3 | 8 | [S4] |
| Chengdu J-20 Mighty Dragon | China | 5th-gen stealth interceptor / air-superiority fighter | Long-range AAMs (load-dependent) — performance Unverified (state claim) | Long-range interception → anti-support / long-range air-to-air (design suggestion) | 3 | 8 | [S4] |

Notes: F-15EX Eagle II (USA, heavy multirole, very large payload), JAS 39 Gripen E (Sweden, 27mm BK-27, Meteor/IRIS-T, road-strip operations, low operating cost), J-10C (China, multirole), and F/A-18E/F Super Hornet (USA, carrier-based multirole) are verified in the same sources and are Tier 2 alternates. Gripen's dispersed/road-strip trait is a distinctive game trait if airfield dependence is modelled.

## 11. Drone / UAV

Composite category: MALE strike drones, loitering munitions (one-shot), and reconnaissance drones behave differently and should not share one stat line. Loitering munitions are expended on use; MALE drones persist but are vulnerable to air defence; recon drones give vision, not firepower.

### 11a. MALE / HALE strike & reconnaissance-strike

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| MQ-9A Reaper | USA (NATO) | MALE hunter-killer UAV | Hellfire + GBU-12 (typical load) | Large payload (~1,700 kg reported), long endurance → heavy strike drone, expensive, vulnerable to SAMs | 3 | 7 | [S7] |
| Bayraktar TB2 | Türkiye (NATO) | MALE strike UAV | Laser-guided munitions (MAM family) | Small payload (150 kg reported), export-proven → cheap strike drone, fragile | 2 | 7 | [S7] |
| Bayraktar Akıncı | Türkiye (NATO) | HALE strike UAV | Larger precision munitions / cruise missiles (load-dependent) | Large payload (~1,500 kg reported), long range → heavy strike drone, high cost | 3 | 7 | [S7] |
| Wing Loong II (GJ-2) | China | MALE armed UAV | Precision munitions — specific load Unverified | MQ-9-class, export-priced → as TB2/Reaper middle ground, lower cost (design suggestion) | 2 | 7 | [S7] |
| RQ-4 Global Hawk | USA (NATO) | HALE strategic reconnaissance UAV (unarmed) | None (sensors only) | Very long endurance/range → strategic vision, no strike, very expensive | 3 | 8 | [S8] |

### 11b. Loitering munitions / one-way attack drones

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| ZALA Lancet-3 | Russia (Eastern) | Tactical loitering munition | 3 kg warhead (reported) | Short range (~40 km claimed), precise vs armour → cheap one-shot anti-armour | 1 | 5 | [S7] |
| Shahed-136 (Geran-2) | Iran (Other) | Long-range one-way attack drone | ~40–50 kg warhead (claimed) | Very long range (claimed 2,500 km; Ukrainian estimate lower), slow → cheap deep-strike, easily intercepted | 1 | 5 | [S7] |
| Switchblade 600 | USA (NATO) | Tube-launched loitering munition | Anti-armour warhead | Soldier-portable, short range (~40 km reported) → tactical one-shot, very cheap | 1 | 5 | [S7] |
| IAI Harop | Israel (Other) | Loitering munition (SEAD / anti-radar) | 23 kg warhead (reported) | Anti-radar / SEAD role → bonus vs air-defence units (design suggestion) | 2 | 6 | [S7] |

### 11c. Tactical reconnaissance UAV

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| Orlan-10 | Russia (Eastern) | Tactical ISR UAV, artillery spotting | None (sensors; EW variant reported) | Cheap, numerous, artillery cueing → vision + artillery accuracy buff (design suggestion) | 1 | 6 | [S8] |

Notes: MQ-1C Gray Eagle (USA), CH-4 Rainbow (China, MALE, payload claimed), Kronshtadt Orion (Russia, MALE, limited fielding), and RQ-170 Sentinel (USA, stealth recon, details Unverified) are verified in the same sources as alternates. Shahed-136 range and Lancet-3 performance are contested/state claims — flag as Unverified in data comments and do not use claimed maxima as game range without scaling.

---

## 12. Air defence

Layered defence: long-range systems engage aircraft at distance, medium systems protect areas/units, short-range systems are the last layer vs helicopters, drones, and cruise missiles. In game terms, air-defence units should primarily be *reaction* / area-denial units, not general-purpose combat units. Ranges in sources are manufacturer/state claims in many cases — use only as relative ordering, not as hex values.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| MIM-104 Patriot (PAC-3) | USA (NATO) | Long-range SAM / missile defence | PAC-3 interceptors | Wide-area, ballistic-missile capable → longest air-defence reach, high cost, immobile when emplaced | 3 | 2 | [S9] |
| S-400 Triumf | Russia (Eastern) | Long-range SAM | Multiple missile types, up to 400 km claimed | Very long claimed range, multi-missile → as Patriot, Eastern equivalent; range claim Unverified | 3 | 2 | [S9] |
| NASAMS | Norway/USA (NATO) | Medium-range SAM (AMRAAM-based) | AIM-120 AMRAAM | Networked, multi-missile → flexible medium defence, good vs aircraft/cruise missiles | 2 | 3 | [S9] |
| IRIS-T SLM | Germany (NATO) | Medium-range SAM | IRIS-T SL missiles | Truck-mounted, 40 km claimed → mobile medium defence | 2 | 3 | [S9] |
| HQ-9 | China | Long-range SAM (S-300-class) | HQ-9 missiles — performance Unverified (state claim) | As S-400/Patriot class → long-range, high cost | 3 | 2 | [S9] |
| Pantsir-S1 | Russia (Eastern) | Short-range gun/missile air defence | 30mm twin cannons + 12 SAMs | Gun + missile, point defence → best vs drones/helicopters at short range | 2 | 4 | [S9] |
| Tor-M2 | Russia (Eastern) | Short-range tracked SAM | Vertical-launch SAMs | Tracked, mobile with armour → short-range defence that moves with ground forces | 2 | 3 | [S9] |

Notes: THAAD (USA, upper-tier ballistic-missile defence), Iron Dome (Israel, short-range rocket/artillery defence), SAMP/T (France/Italy, Aster 30), Buk-M2/M3 (Russia, medium), and S-500 (Russia, claimed, limited fielding Unverified) are verified in the same sources. THAAD/Iron Dome are specialists — include them only if the game models ballistic missiles / rocket barrages as distinct threats; otherwise they duplicate Patriot/S-400.

## 13. Engineer

Engineers clear obstacles, build/deny routes, breach minefields, and repair. In a hex game, their value is terrain interaction, not firepower. Give them actions (clear mines, build fortification, repair, bridge) rather than high damage.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| M1150 Assault Breacher Vehicle (ABV) | USA (NATO) | Minefield / obstacle breaching (M1 chassis) | Line charges / mine ploughs (no main gun) | Breaching → clears mines/obstacles in adjacent hex (design suggestion) | 2 | 3 | [S23] |
| M9 ACE (Armored Combat Earthmover) | USA (NATO) | Combat earthmoving, fighting positions, route work | None (dozer blade / bowl) | Digging → builds fortifications faster, clears obstacles | 1 | 3 | [S24] |
| IMR-3M | Russia (Eastern) | Combat engineer vehicle (T-90 chassis, reported) | Dozer blade, mine plough, telescopic boom | As M1150/M9 combined → breaching + earthmoving, tracked | 2 | 3 | [S25] |
| M1132 Stryker Engineer Squad Vehicle (ESV) | USA (NATO) | Engineer squad transport, obstacle/marking | RWS / MG (variant-dependent) — Unverified | Carries engineer squad → engineer actions + transport | 2 | 4 | [S24] |
| M60A1 AVLB (Armored Vehicle-Launched Bridge) | USA (NATO) | Bridging | None (scissor bridge) | Bridging → lets tracked/wheeled units cross water/river hexes (design suggestion) | 2 | 3 | [S23] |

Note: M1110 Joint Assault Bridge and Heavy Assault Scissor Bridge (HASB) are verified as bridge systems in the same arms-sale source as M1150/M88/HEMTT and can be Tier 2 alternates. Kodiak/Wisent 2 (Leopard-2-based AEV) was not confirmed in the sources checked — Unverified, do not add without a further check.

## 14. Logistics / support

Logistics units should affect funds, supply range, repair, and recovery — not fight. If the game has no supply mechanic, logistics units are best implemented as funds/supply buffs or as repair/recovery actions, not as combat units. Keep their cost low and their combat value near zero.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| HEMTT (M978 tanker / M1120 LHS) | USA (NATO) | Heavy truck: fuel, cargo, load-handling | None | Supply → extends supply / funds income near front (design suggestion) | 1 | 4 | [S23] |
| Oshkosh PLS (Palletized Load System) | USA (NATO) | Heavy palletised cargo truck | None | High cargo throughput → supply buff, as HEMTT | 1 | 4 | [S23] |
| M1070 HET (Heavy Equipment Transporter) | USA (NATO) | Tank transporter (tractor + trailer) | None | Moves heavy armour by road → strategic redeployment of tanks (design suggestion) | 1 | 4 | [S23] |
| JLTV (Joint Light Tactical Vehicle) | USA (NATO) | Light tactical transport / utility | RWS / MG (variant-dependent) | Light, fast transport → moves infantry/squads, light protection | 1 | 5 | [S23] |
| FMTV (Family of Medium Tactical Vehicles) | USA (NATO) | Medium truck family | None | General logistics → cheap supply unit | 1 | 4 | [S23] |
| M88A2 Hercules | USA (NATO) | Armoured recovery vehicle | None (crane/winch) | Recovery/repair → recovers/repairs disabled armour (design suggestion) | 2 | 3 | [S23] |

Note: M88A2 is included because recovery is distinct from transport and was verified in the same source. KamAZ and MAN HX logistics trucks were not confirmed in detail in the sources checked — Unverified alternates only.

## 15. Armoured personnel carrier (APC) / wheeled transport

APCs transport infantry with light protection and a light weapon. They are cheaper and faster than IFVs, but should not be expected to fight IFVs or tanks. Game stat priority: transport + speed > firepower > armour.

| Designation | Origin | Role | Primary armament | Distinguishing trait → game stat | Tier* | Move* | Source |
|---|---|---|---|---|---|---|---|
| M1126 Stryker ICV | USA (NATO) | Wheeled APC/ICV, 8×8 | RWS with .50 cal / grenade launcher (variant-dependent) | Fast wheeled transport → high road movement, light armour | 1 | 5 | [S26] |
| BTR-82A | Russia (Eastern) | Wheeled APC/IFV, 8×8, amphibious | 30mm 2A72 cannon | Heavily armed for an APC → APC that can fight light armour, thin armour | 2 | 5 | [S26] |
| ZBL-08 (ZBL-09) | China | Wheeled IFV/APC family, 8×8 | 30mm cannon (IFV variant) — Unverified in sources checked | Wheeled family → transport + fire support variants (design suggestion) | 2 | 5 | [S26] |
| Boxer | Germany/Netherlands (NATO) | Wheeled APC, modular mission modules, 8×8 | RWS / 30mm (variant-dependent) — Unverified in sources checked | Modular → swap transport/medical/command modules (design suggestion) | 2 | 5 | [S26] |
| Patria AMV / VBCI | Finland/France (NATO) | Wheeled APC/IFV, 8×8 | 25–30mm cannon (variant-dependent) — Unverified in sources checked | Fast, protected wheeled transport → as Stryker, European equivalent | 2 | 5 | [S26] |

Notes: M113 (USA, tracked APC, 12.7mm MG) is the classic Tier 1 tracked APC and is verified in the same sources; BTR-80/80A and MT-LB are older Eastern Tier 1 alternates. If the game models embarked infantry, APCs and IFVs need a shared "carries X squad" rule — decide that before assigning troop capacity numbers, which vary by variant and were not consistently verified here.

---

## Gaps, weak verification, and what not to lock yet

1. **Infantry rifles by nation:** Only the US squad was confirmed in detail. German, British, French, Russian, and Chinese squad rifles, and SOF small-arms issue, need a dedicated weapons-research pass (the parent task also asks for real-world weapons/attachments). Do not lock rifle stats from this catalog alone.
2. **Russian/Chinese performance claims:** T-14, Type 99A, PHL-16, HQ-9, PLZ-05, Wing Loong II, Shahed-136 range, and Kornet-EM/Tornado-S ranges are state/manufacturer claims in the sources. They are included because the units exist and are fielded/exported, but their performance numbers are Unverified.
3. **Limited-fielding / prototype units:** T-14 Armata, Kurganets-25, S-500, and RQ-170 Sentinel have limited, unconfirmed, or classified fielding. Use them as rare/late/limited-availability units in game, or omit them from v1.
4. **No good verified example found for:** a distinct modern *dedicated* anti-drone gun vehicle as a separate category (Pantsir, Gepard, and Tor cover this role in the air-defence section; a standalone C-UAS category was not verified as a distinct unit type in this pass), and a distinct modern *naval* unit category (out of scope for land-region maps; not researched).
5. **Troop capacities, speeds, and ranges in km:** Not consistently verified across variants and deliberately not converted to game numbers here. The Tier/Move hints are relative design suggestions. A separate balance pass must set actual hex movement, range, damage, and funds cost per unit, using one consistent scale.
6. **Engineer/logistics detail:** IMR-3M and bridge-layer details are thinner than M1150/M9/HEMTT. Kodiak/Wisent 2 and KamAZ/MAN HX were not confirmed — see notes in Sections 13–14.

## Sources

[S1] MBT comparison — https://thedefensewatch.com/military-ordnance/top-10-main-battle-tanks-in-the-world/
[S1b] MBT ranking — https://www.weaponspecs.com/articles/best-main-battle-tanks-2026/
[S1c] MBT comparison — https://envantermedya.com/en/en-top-10-main-battle-tanks-mbt-2026-explained/
[S2] IFV ranking — https://militarymachine.com/10-best-infantry-fighting-vehicles
[S2b] IFV ranking 2026 — https://defenseandtech.com/top-10-infantry-fighting-vehicles-2026/
[S2c] IFV ranking — https://www.weaponspecs.com/articles/best-ifvs-2026/
[S3] Attack helicopters — https://defenseandtech.com/top-10-attack-helicopters-2026/
[S3b] Attack helicopters — https://aerocorner.com/blog/attack-helicopters/
[S3c] Attack helicopters — https://www.aircraftinsider.com/top-attack-helicopters-power-speed-and-precision-perfected/
[S4] Fighters — https://blackjet.com/post/world-top-fighter-jet
[S4b] Fighters — https://www.defensetechnologynews.com/2026/08/fighter-jets.html
[S4c] F-16 vs Gripen — https://www.slashgear.com/2031907/gripen-jet-fighter-vs-f-16-whats-the-difference/
[S5] US artillery — https://defenseandtech.com/us-artillery-m777-paladin-himars-mlrs/
[S6] Artillery recognition / calibre — https://www.spotrep.net/learn/artillery and https://www.weaponspecs.com/articles/155mm-artillery-caliber-standardization/
[S7] Attack drones — https://www.weaponspecs.com/articles/best-attack-drones-2026/
[S7b] Drone warfare field guide — https://superweaponnews.com/article/modern-drone-warfare-a-2026-field-guide-to-the-aircraft-reshaping-combat
[S8] Drone database — https://www.defensematrixlab.com/en/military-drone-database
[S8b] Orlan-10 — https://armoryatlas.org/en/drones/orlan-10
[S8c] Drone types — https://droneincidents.com/drones/
[S9] Air defence map — https://www.defensematrixlab.com/en/air-defence-systems-map
[S9b] Air defence recognition — https://www.spotrep.net/learn/air-defence-systems
[S9c] Air defence ranges/targets — https://www.weaponspecs.com/articles/simultaneous-targets-air-defense-explained/
[S15] Special forces — https://www.defensematrixlab.com/en/best-special-forces-in-the-world
[S15b] Special operations groups — https://thegunzone.com/what-are-names-of-military-special-ops-groups/
[S16] Recon: Jaguar / Fennek / Ajax — https://www.globalmilitary.net/vehicles/ebrc-jaguar/ and https://www.globalmilitary.net/compare/vehicles/ajax-vs-fennek/
[S17] Recon: M3 Bradley / BRDM-2 — https://defensefeeds.com/military-tech/army/infantry-fighting-vehicles/m3-bradley/
[S18] Modern AFVs list (LAV-25, M3, BRDM) — https://en.wikipedia.org/wiki/List_of_modern_armoured_fighting_vehicles
[S19] ATGMs — https://defenseandtech.com/top-10-anti-tank-missiles-2026/ and https://www.weaponspecs.com/articles/best-atgms-2026/
[S20] Mortars — https://www.thefreelibrary.com/Over+the+top-a0452586687 and https://en.wikipedia.org/wiki/List_of_mortar_carriers
[S21] US rifle squad — https://www.uakron.edu/armyrotc/MS1/10.pdf and https://www.globalsecurity.org/military/systems/ground/ngsw.htm
[S22] Non-US infantry squads — no single source confirmed current rifles in this pass; flagged Unverified in tables. Do not cite this catalog as verification for those rifles.
[S23] M1150 / M88A2 / HEMTT / bridges (arms-sale notice) — https://www.govinfo.gov/content/pkg/FR-2025-05-30/pdf/2025-09788.pdf
[S24] M9 ACE — https://en.wikipedia.org/wiki/M9_armored_combat_earthmover
[S25] IMR engineer vehicles — https://en.topwar.ru/amp/61675-sozdanie-boevogo-prostranstva-boevye-inzhenernye-mashiny-21-veka-postupayut-na-vooruzhenie.html
[S26] APC/IFV recognition — https://www.spotrep.net/guide and https://www.weaponspecs.com/types/ifv/
