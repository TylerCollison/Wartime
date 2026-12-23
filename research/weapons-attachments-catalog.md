# Weapons and Attachments Catalog — Godot Turn-Based Strategy Game

**Purpose:** Background research for light, realistic loadouts. Each unit gets one specific
primary weapon plus armor and movement upgrades in its loadout (per the parent design).
This file is game-data research only, from public sources. It is not a purchase or
instruction document.

**How to read this file**

- **Real role** describes what the weapon does in reality, in plain terms. It is not a
  full specification sheet.
- **Proposed game effect** is a *proposal* for Tyler to tune. It uses relative tiers
  (Low / Medium / High / Very High) and directional modifiers (+accuracy, +range,
  −movement, quieter), not invented real-world numbers. No damage, range, or accuracy
  number in the "Proposed game effect" column is a real-world spec.
- **Caliber** is included only where a search result in this pass stated it. A blank
  means "not re-verified in this pass", not "unknown in the world".
- **Origin** is country / bloc of origin as stated in the cited source. "NATO",
  "Eastern", and "Other" in the design notes are game groupings, not formal alliances.
- Source keys like `[S1]` refer to the Sources section at the end. One key may cover a
  small group of related items. Full URLs are listed verbatim there.

**Proposed loadout model (for the data files, to confirm)**

- Slots per infantry unit (proposal): 1× primary weapon, 1× optic, 1× muzzle device,
  1× underbarrel *or* foregrip/bipod, 1× laser/illuminator. Sidearm is a fallback
  weapon, not a second primary.
- Vehicle weapons are tied to the vehicle in the units catalog: a vehicle entry names
  its gun + its missile/rocket option. Do not let an IFV freely swap a tank main gun.
- Origin gating (proposal): a faction's chosen arsenal origin (NATO / Eastern / Chinese /
  mixed) sets its starting weapons. Other origins' weapons require Loadouts-tree research.
  This keeps M-16 vs AK-47 a meaningful faction choice instead of a cosmetic label.
- IDs are suggested stable keys for JSON, e.g. `W_AR_M4A1`, `A_OPT_ACOG_TA31`.

---

## 1. Infantry weapons

### 1A. Assault rifles and carbines

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_AR_M16A4 | M16A4 | Assault rifle | United States | 5.56×45mm NATO | Full-length US service rifle; longer barrel than the M4, rail for optics [S1][S2] | Baseline rifle. Medium damage, Long range, Medium accuracy | [S1][S2] |
| W_AR_M4A1 | M4 / M4A1 carbine | Carbine | United States | 5.56×45mm NATO | Shortened M16; standard US Army/Marine carbine [S1][S2] | Baseline carbine. Medium damage, Medium range, Medium accuracy, +1 movement vs M16A4 (proposal: shorter/lighter) | [S1][S2] |
| W_AR_M7 | SIG M7 (XM7) | Assault rifle | United States | 6.8×51mm | NGSW winner; replaces M4 in US close-combat units; issued with suppressor and XM157 fire control [S15] | High damage, Long range, better vs armor (proposal). Higher cost, −movement vs M4 (heavier system, proposal) | [S15] |
| W_AR_HK416 | Heckler & Koch HK416 / HK416A5 | Carbine / assault rifle | Germany | 5.56×45mm NATO | Piston AR-pattern carbine; special-forces use; French standard rifle; USMC M27 is a variant family [S3] | Medium damage, Medium range, High accuracy (proposal). High cost | [S3] |
| W_AR_SCARL | FN SCAR-L / Mk 16 | Assault rifle | Belgium (also US-made) | 5.56×45mm NATO | Modular special-operations rifle, quick-change barrels [S3] | Medium damage, Medium range, High accuracy (proposal). High cost | [S3] |
| W_AR_G36 | Heckler & Koch G36 | Assault rifle | Germany | 5.56×45mm NATO | German standard-issue rifle 1997 onward; lightweight polymer design [S3] | Medium damage, Medium range, Medium accuracy | [S3] |
| W_AR_AUG | Steyr AUG A3 | Bullpup assault rifle | Austria | 5.56×45mm NATO | Bullpup: full-length barrel in a compact body; integral optic on early models, quick-change barrels [S3] | Medium damage, Medium range, Medium accuracy, +1 movement in close terrain (proposal: compact) | [S3] |
| W_AR_L85A3 | SA80 / L85A3 | Bullpup assault rifle | United Kingdom | 5.56×45mm NATO | British standard rifle since 1987; A3 is the H&K-upgraded current variant [S4] | Medium damage, Medium range, Medium accuracy | [S4] |
| W_AR_FAMAS | FAMAS F1 / FELIN | Bullpup assault rifle | France | 5.56×45mm NATO | French bullpup service rifle; distinctive long carrying handle / sights [S3] | Medium damage, Medium range, Medium accuracy | [S3] |
| W_AR_BREN2 | CZ BREN 2 | Assault rifle | Czechia | 5.56×45mm NATO / 7.62×39mm variants | Light, ambidextrous, multi-calibre Czech standard rifle [S3] | Medium damage, Medium range, Medium accuracy. Calibre variant is a data variant, not a separate weapon in game (proposal) | [S3] |
| W_AR_MCX | SIG MCX Virtus | Carbine / assault rifle | United States | 5.56×45mm NATO | Modular AR-pattern carbine family; special-operations use [S3] | Medium damage, Medium range, High accuracy (proposal) | [S3] |
| W_AR_TAVOR | IWI Tavor X95 / TAR-21 | Bullpup assault rifle | Israel | 5.56×45mm NATO | Israeli bullpup; compact, magazine behind grip [S3][S4] | Medium damage, Medium range, Medium accuracy, +1 movement in close terrain (proposal) | [S3][S4] |
| W_AR_GALILACE | IWI Galil ACE | Assault rifle | Israel | 5.56×45mm NATO / 7.62×39mm variants | Modernised Galil (AK-derived action); side-folding stock [S3][S4] | Medium damage, Medium range, Medium accuracy | [S3][S4] |
| W_AR_AK47 | AK-47 | Assault rifle | Soviet Union | 7.62×39mm | Original Kalashnikov, adopted 1949; milled receiver on early production [S5] | High damage, Short–Medium range, Low–Medium accuracy (proposal: heavier round, looser accuracy at range) | [S5] |
| W_AR_AKM | AKM | Assault rifle | Soviet Union | 7.62×39mm | Modernised AK-47 (1959); stamped receiver, lighter, slant muzzle device; most-produced Kalashnikov variant [S5] | High damage, Short–Medium range, Low–Medium accuracy (proposal). Low cost | [S5] |
| W_AR_TYPE56 | Type 56 | Assault rifle | China | 7.62×39mm | Chinese AK copy, adopted 1956; hooded front sight and spike bayonet distinguish it [S5] | As AKM (proposal). Low cost | [S5] |
| W_AR_AK74M | AK-74M | Assault rifle | Soviet Union / Russia | 5.45×39mm | Improved AK-74; Russian Army standard issue; side rail for optics [S1][S2] | Medium damage, Medium range, Medium accuracy | [S1][S2] |
| W_AR_AK12 | AK-12 / AK-15 | Assault rifle | Russia | 5.45×39mm (AK-12) / 7.62×39mm (AK-15) | Modern Russian service rifle family, AK-74M lineage, railed [S1] | Medium damage (AK-12) / High damage (AK-15), Medium range, Medium accuracy (proposal) | [S1] |
| W_AR_QBZ95 | QBZ-95 / Type 95 | Bullpup assault rifle | China | 5.8×42mm | PLA standard-issue bullpup; Chinese 5.8mm cartridge family [S2] | Medium damage, Medium range, Medium accuracy | [S2] |
| W_AR_QBZ191 | QBZ-191 | Assault rifle | China | 5.8×42mm | Conventional-layout PLA next-generation rifle replacing QBZ-95; modular rail [S3] | Medium damage, Medium range, Medium accuracy | [S3] |
| W_AR_K2 | Daewoo K2 | Assault rifle | South Korea | 5.56×45mm NATO | Republic of Korea Army standard rifle [S2] | Medium damage, Medium range, Medium accuracy | [S2] |

### 1B. Battle rifles

Full-power cartridge rifles. In game terms: harder hitting and longer ranged than
assault rifles, heavier, worse on the move (proposal).

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_BR_FAL | FN FAL | Battle rifle | Belgium | 7.62×51mm NATO | Cold War NATO rifle, used by 90+ countries; 20/30-round magazines [S6] | High damage, Long range, Medium accuracy, −movement (proposal) | [S6] |
| W_BR_G3 | Heckler & Koch G3 | Battle rifle | West Germany | 7.62×51mm NATO | Roller-delayed blowback rifle, exported to 70+ countries, ~7.8m built [S6] | High damage, Long range, Medium accuracy, −movement (proposal) | [S6] |
| W_BR_M14 | M14 | Battle rifle | United States | 7.62×51mm NATO | US service rifle 1959–1970; later DMR/ceremonial roles; hard to control in full auto [S6] | High damage, Long range, Medium accuracy, −movement (proposal) | [S6] |
| W_BR_SCARH | FN SCAR-H / Mk 17 | Battle rifle | Belgium | 7.62×51mm NATO | 7.62mm SCAR variant for special operations [S3] | High damage, Long range, High accuracy (proposal), high cost | [S3] |
| W_BR_HK417 | Heckler & Koch HK417 | Battle rifle / DMR base | Germany | 7.62×51mm NATO | 7.62mm HK416-scale rifle; basis for G28 DMR (see §1D) [S2] | High damage, Long range, High accuracy (proposal) | [S2] |

### 1C. Light machine guns, squad automatic weapons, general-purpose and heavy machine guns

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_LMG_M249 | M249 SAW (FN Minimi) | Light machine gun / SAW | Belgium / United States | 5.56×45mm NATO | US adaptation of FN Minimi; belt-fed, also magazine-fed; squad sustained fire [S7] | Medium damage, Medium range, suppression / multi-shot (proposal), −movement when firing on the move | [S7] |
| W_LMG_MG4 | Heckler & Koch MG4 | Light machine gun | Germany | 5.56×45mm NATO | German squad LMG family [S7] | As M249 (proposal) | [S7] |
| W_LMG_NEGEV | IWI Negev | Light machine gun | Israel | 5.56×45mm NATO (7.62mm variant exists) | Israeli squad LMG, belt/drum fed [S7] | As M249 (proposal) | [S7] |
| W_LMG_RPK74 | RPK-74 | Light machine gun | Soviet Union | 5.45×39mm | AK-74-based squad gun; longer barrel, bipod, 45-round magazine [S7] | Medium damage, Medium range, Medium accuracy (proposal) | [S7] |
| W_LMG_RPK | RPK | Light machine gun | Soviet Union | 7.62×39mm | AKM-based squad gun [S7] | Medium–High damage, Medium range (proposal) | [S7] |
| W_GPMG_M240 | M240B / FN MAG | General-purpose machine gun | Belgium / United States | 7.62×51mm NATO | Belt-fed GPMG; infantry bipod/tripod and vehicle/coaxial use; replaced M60 in US infantry use [S7] | High damage, Long range, suppression (proposal), −movement, needs setup/bipod for full accuracy (proposal) | [S7] |
| W_GPMG_MK48 | Mk 48 Mod 0 | Lightweight GPMG | United States (FN design) | 7.62×51mm NATO | Lightened M240 derivative for special operations; lighter than M240, more firepower than M249 [S7] | High damage, Long range, −movement (less penalty than M240, proposal) | [S7] |
| W_GPMG_PKM | PKM | General-purpose machine gun | Soviet Union / Russia | 7.62×54mmR | Modernised PK; man-portable, belt-fed, 100-round box [S7] | High damage, Long range, suppression (proposal), −movement | [S7] |
| W_GPMG_PECHENEG | Pecheneg (PKP) | General-purpose machine gun | Russia | 7.62×54mmR | PKM derivative with fixed heavy barrel for sustained fire — listed here as a variant note; treat as PKM variant in data unless Tyler wants a separate entry | As PKM, +sustained fire (proposal) | [S7] |
| W_GPMG_MG5 | Heckler & Koch MG5 / HK121 | General-purpose machine gun | Germany | 7.62×51mm NATO | German GPMG replacing MG3 in Bundeswehr service — identity from MG family listings in this pass; detailed spec not re-verified, see Unverified section | As M240 (proposal) | [S7] |
| W_LMG_M250 | SIG M250 (XM250) | Automatic rifle / LMG | United States | 6.8×51mm | NGSW automatic rifle replacing M249 SAW in close-combat units; belt-fed, common 6.8mm cartridge with M7 [S15] | High damage, Long range, suppression (proposal), high cost | [S15] |
| W_HMG_M2 | Browning M2 / M2HB (.50 cal) | Heavy machine gun | United States | 12.7×99mm (.50 BMG) | Century-old heavy gun; infantry tripod, vehicle, and aircraft mounts; anti-vehicle / anti-personnel [S16] | Very High damage, Very Long range, anti-light-armor (proposal), static / vehicle only, −movement (proposal) | [S16] |
| W_HMG_KPVT | KPVT (vehicle) / KPV | Heavy machine gun | Soviet Union | 14.5×114mm | Very powerful heavy gun; infantry version withdrawn, survives as vehicle (BTR/BRDM) and AA mount [S17] | Very High damage, Very Long range, anti-light-armor (proposal), vehicle mount only | [S17] |
| W_MMG_PKT | PKT (coaxial) | Vehicle machine gun | Soviet Union / Russia | 7.62×54mmR | Tank/IFV coaxial version of PK family; see §2 for vehicle use | Vehicle-only; see §2 | [S18] |
| W_MMG_M240C | M240C (coaxial) | Vehicle machine gun | United States | 7.62×51mm NATO | Coaxial version fitted to Bradley/Abrams family [S16] | Vehicle-only; see §2 | [S16] |

### 1D. Designated marksman rifles (DMRs)

Semi-automatic precision rifles issued inside squads for longer-range fire. Game
distinction from sniper rifles (proposal): faster follow-up shot, shorter max range,
no bolt-action penalty.

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_DMR_M110 | KAC M110 SASS | DMR | United States | 7.62×51mm NATO | US Army semi-auto sniper/DMR system on SR-25 action; 20-round magazine, suppressor, Leupold optic in service [S8] | High damage, Very Long range, High accuracy, can fire and move (proposal, no bolt penalty) | [S8] |
| W_DMR_M110A1 | Heckler & Koch M110A1 (G28 / CSASS) | DMR | Germany / United States | 7.62×51mm NATO | Compact semi-auto sniper system replacing M110 at squad level; HK417/G28 lineage [S8] | High damage, Very Long range, High accuracy (proposal) | [S8] |
| W_DMR_MK14 | Mk 14 EBR (Enhanced Battle Rifle) | DMR | United States | 7.62×51mm NATO | M14 in modern chassis/stock for DMR use [S8] | High damage, Very Long range, Medium–High accuracy (proposal) | [S8] |
| W_DMR_SVD | SVD Dragunov | DMR | Soviet Union | 7.62×54mmR | Semi-auto squad marksman rifle since 1963; 10-round magazine, PSO-1 scope; ~800 m class [S8] | High damage, Very Long range, Medium–High accuracy (proposal) | [S8] |
| W_DMR_QBU88 | Norinco QBU-88 / Type 88 | DMR | China | 5.8×42mm | Bullpup PLA DMR replacing SVD; 3–9× scope, heavier sniper loading of 5.8mm [S9] | Medium–High damage, Long range, Medium accuracy (proposal) | [S9] |
| W_DMR_G28 | Heckler & Koch G28 | DMR | Germany | 7.62×51mm NATO | HK417-derived DMR; adopted as M110A1 in US service — cross-reference, do not duplicate as a separate unit weapon unless a German faction needs a distinct entry | As M110A1 (proposal) | [S8] |
| W_DMR_SR25 | KAC SR-25 / Mk 11 Mod 0 | DMR | United States | 7.62×51mm NATO | Predecessor to M110; AR-10-pattern precision rifle [S8] | High damage, Very Long range, High accuracy (proposal) | [S8] |

### 1E. Sniper and anti-materiel rifles

Bolt-action (or heavy semi-auto) precision rifles. Game distinction (proposal):
highest accuracy and range, slow rate of fire / cannot fire after a full move, high cost.

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_SNP_M24 | M24 Sniper Weapon System | Bolt-action sniper rifle | United States | 7.62×51mm NATO | US Army sniper rifle from 1988, Remington 700-based, Leupold fixed 10× scope [S10] | High damage, Very Long range, Very High accuracy, slow fire (proposal) | [S10] |
| W_SNP_M40 | M40A5 / M40A6 | Bolt-action sniper rifle | United States | 7.62×51mm NATO | USMC Scout Sniper rifle, Remington 700-based, Schneider barrel [S10] | High damage, Very Long range, Very High accuracy, slow fire (proposal) | [S10] |
| W_SNP_L115 | Accuracy International L115A3 (AW Super Magnum) | Bolt-action sniper rifle | United Kingdom | .338 Lapua Magnum | British sniper rifle; Schmidt & Bender 5–25× scope; ~60% greater max range than .308 class in source comparison [S10] | Very High damage, Very Long range, Very High accuracy (proposal) | [S10] |
| W_SNP_M82 | Barrett M82 / M107 | Anti-materiel rifle | United States | 12.7×99mm (.50 BMG) | Semi-auto .50 rifle for materiel, light vehicles, and long-range personnel targets; heavy (~29 lb class) [S10] | Very High damage, Very Long range, anti-light-armor / anti-materiel (proposal), −movement, slow fire | [S10] |
| W_SNP_MRAD | Barrett MRAD / Mk 22 | Bolt-action sniper rifle | United States | Multi-calibre (.338 / .300 / 7.62 class) | Current US precision rifle (Mk 22) replacing older bolt guns; modular calibre change [S10] | Very High damage, Very Long range, Very High accuracy (proposal). Calibre choice is a data variant (proposal) | [S10] |
| W_SNP_TAC50 | McMillan Tac-50 | Bolt-action sniper rifle | United States / Canada | 12.7×99mm (.50 BMG) | .50 bolt-action precision rifle; long-range record association in source [S10] | Very High damage, Very Long range, Very High accuracy, slow fire (proposal) | [S10] |
| W_SNP_QBU10 | QBU-10 | Anti-materiel rifle | China | 12.7×108mm class | Chinese semi-auto heavy sniper rifle — identity noted in Chinese precision-rifle overview in this pass; detailed spec not re-verified, see Unverified section | As M82 (proposal), Eastern/Chinese origin only | [S9] |

### 1F. Submachine guns and personal defense weapons (SMGs / PDWs)

Pistol-calibre or small high-velocity calibre, compact, close-quarters. Game use
(proposal): special forces / recon / vehicle-crew fallback, not general infantry.

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_SMG_MP5 | Heckler & Koch MP5 | SMG | West Germany | 9×19mm Parabellum | Closed-bolt 9mm SMG, benchmark for accuracy/controllability; special-forces and police use since 1966 [S11] | Medium damage, Short range, High accuracy in close quarters (proposal), quiet with suppressor | [S11] |
| W_SMG_MP5K | Heckler & Koch MP5K | Compact SMG | Germany | 9×19mm Parabellum | Short MP5 without stock class; concealable / vehicle-crew use [S11] | Medium damage, Very Short range, +movement (proposal) | [S11] |
| W_SMG_UMP | Heckler & Koch UMP45 / UMP9 | SMG | Germany | .45 ACP / 9×19mm variants | Polymer SMG successor family to MP5; special-operations use [S11] | Medium damage, Short range (proposal) | [S11] |
| W_PDW_MP7 | Heckler & Koch MP7 | PDW | Germany | 4.6×30mm | Compact PDW for crews/support troops; high-velocity small calibre for soft-armor penetration; 20+ countries [S11] | Medium damage, Short–Medium range, anti-soft-armor (proposal), +movement | [S11] |
| W_PDW_P90 | FN P90 | PDW | Belgium | 5.7×28mm | Bullpup PDW, 50-round top magazine, 5.7mm for armor penetration; 40+ countries [S11] | Medium damage, Short–Medium range, anti-soft-armor, high magazine (proposal: multi-shot) | [S11] |
| W_SMG_MPX | SIG Sauer MPX | SMG | United States | 9×19mm Parabellum | Modern AR-ergonomics 9mm SMG; special-operations / military-police use [S11] | Medium damage, Short range, High accuracy (proposal) | [S11] |
| W_SMG_APC9 | B&T APC9 / APC9K | SMG | Switzerland | 9×19mm Parabellum | Swiss compact SMG; US Army Sub-Compact Weapon purchase in small numbers [S11] | Medium damage, Short range, +movement (proposal) | [S11] |
| W_SMG_PP19 | PP-19 Bizon / Vityaz class | SMG | Russia | 9×18mm / 9×19mm variants | Russian helical/compact SMG family — listed as a family entry; specific variant specs not re-verified, see Unverified section | Medium damage, Short range (proposal), Eastern origin only | [S11] |

### 1G. Shotguns

Close-quarters / breaching. Game use (proposal): breacher skill units, urban maps.

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_SG_M1014 | Benelli M4 / M1014 | Semi-auto shotgun | Italy | 12-gauge | US Joint Service Combat Shotgun; semi-auto, gas-operated, dual pistons [S12] | Very High damage at Very Short range, no damage beyond Short (proposal), breaching bonus | [S12] |
| W_SG_M590 | Mossberg 500 / 590 | Pump-action shotgun | United States | 12-gauge | Military breaching/security shotgun [S12] | Very High damage at Very Short range, slower follow-up than M1014 (proposal) | [S12] |
| W_SG_870 | Remington 870 | Pump-action shotgun | United States | 12-gauge | Widely used pump shotgun — military/police identity is general knowledge; not re-verified in a dedicated source in this pass, see Unverified section | As M590 (proposal) | — |

### 1H. Sidearms

Fallback weapons. In the light model, a sidearm is not a loadout choice that
replaces the primary; it is the weapon a unit falls back to at Very Short range or
when its primary is out of action (proposal — confirm with Tyler).

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_PIS_M17 | SIG Sauer M17 (P320) | Pistol | United States | 9×19mm NATO | US Army standard sidearm; modular handgun system, replaced Beretta M9 [S12] | Low damage, Very Short range (fallback only) | [S12] |
| W_PIS_M18 | SIG Sauer M18 (P320 Compact) | Pistol | United States | 9×19mm NATO | Compact M17 variant [S12] | As M17, +concealment (proposal, if the game models it) | [S12] |
| W_PIS_GLOCK17 | Glock 17 | Pistol | Austria | 9×19mm Parabellum | Polymer striker pistol; widespread military/special-operations use [S12] | Low damage, Very Short range (fallback only) | [S12] |
| W_PIS_GLOCK19 | Glock 19 | Pistol | Austria | 9×19mm Parabellum | Compact Glock 17; special-operations use [S12] | As Glock 17 (proposal) | [S12] |
| W_PIS_M9 | Beretta M9 (92FS) | Pistol | Italy | 9×19mm Parabellum | US service pistol 1985–2017, replaced by M17; 15-round magazine, DA/SA [S12] | Low damage, Very Short range (fallback only) | [S12] |
| W_PIS_MAKAROV | Makarov PM | Pistol | Soviet Union | 9×18mm Makarov | Soviet/Russian service pistol — identity from pistol overview in this pass (social infographic source, low authority); treat as verified identity only, see Unverified section | Low damage, Very Short range (fallback only), Eastern origin only | [S13] |
| W_PIS_QSZ92 | Norinco QSZ-92 | Pistol | China | 5.8×21mm | Chinese service pistol — identity from pistol overview in this pass (social infographic source, low authority); see Unverified section | Low damage, Very Short range (fallback only), Chinese origin only | [S13] |
| W_PIS_FIVESEVEN | FN Five-seveN | Pistol | Belgium | 5.7×28mm | Pistol in P90's 5.7mm calibre; armor-penetration intent — identity from pistol overview in this pass; see Unverified section | Low damage, Very Short range, anti-soft-armor (proposal) | [S13] |
| W_PIS_CZ75 | CZ 75 SP-01 | Pistol | Czechoslovakia / Czechia | 9×19mm Parabellum | Steel-frame pistol family — identity from pistol overview in this pass; see Unverified section | Low damage, Very Short range (fallback only) | [S13] |

### 1I. Underbarrel and standalone grenade launchers, automatic grenade launchers

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_GL_M203 | M203 | Underbarrel grenade launcher | United States | 40×46mm | Single-shot launcher under M16/M4; HEDP, smoke, flare rounds [S14] | Area damage, Medium range, indirect / over-cover (proposal), 1 shot then reload, occupies underbarrel slot | [S14] |
| W_GL_M320 | Heckler & Koch M320 GLM | Underbarrel / standalone grenade launcher | Germany / United States | 40×46mm | M203 replacement; side-opening barrel, usable underbarrel or standalone [S14] | As M203, faster reload (proposal) | [S14] |
| W_GL_GP25 | GP-25 Kostyor | Underbarrel grenade launcher | Soviet Union | 40mm caseless (VOG-25 family) | AK-family underbarrel launcher, in service 1978, muzzle-loaded [S14] | As M203 (proposal), Eastern origin only | [S14] |
| W_GL_GP30 | GP-30 / GP-34 | Underbarrel grenade launcher | Russia | 40mm caseless | Lighter GP-25 successors for AK-74M/AK-12 family [S14] | As GP-25 (proposal) | [S14] |
| W_GL_EGLM | FN EGLM / AG36 | Underbarrel grenade launcher | Belgium / Germany | 40×46mm | SCAR/G36-family underbarrel launcher [S14] | As M203 (proposal) | [S14] |
| W_GL_M79 | M79 | Standalone grenade launcher | United States | 40×46mm | Single-shot break-action launcher, Vietnam-era; ~150 m point / ~350 m area class in general references [S14] | As M203, standalone (occupies primary slot, proposal) | [S14] |
| W_AGL_MK19 | Mk 19 Mod 3 | Automatic grenade launcher | United States | 40×53mm | Belt-fed automatic grenade launcher, tripod/vehicle mounted, indirect fire to ~2,200 m class [S19] | Area damage, Long range, suppression (proposal), static/vehicle only | [S19] |
| W_AGL_AGS17 | AGS-17 Plamya | Automatic grenade launcher | Soviet Union | 30×29mm | Soviet counterpart to Mk 19; tripod-mounted, ~1,700 m effective in source [S19] | Area damage, Long range, suppression (proposal), static/vehicle only, Eastern origin only | [S19] |

### 1J. Shoulder-fired anti-tank weapons (infantry)

Unguided rockets and guided missiles are different game tools (proposal):
unguided = cheap, short, inaccurate on the move; guided = expensive, long, accurate,
often fire-and-forget or guided (must stay exposed).

| ID | Weapon | Type | Origin | Caliber / warhead | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_AT_RPG7 | RPG-7 | Reusable rocket launcher | Soviet Union | 40mm tube, 85mm+ warheads | Most widely used reusable launcher since 1961; many warhead types; HEAT [S20] | High anti-armor, Short–Medium range, Low accuracy on the move (proposal), low cost, reusable | [S20] |
| W_AT_AT4 | AT4 (M136) | Disposable recoilless launcher | Sweden | 84mm | Single-use, pre-loaded, disposable tube [S20] | High anti-armor, Short range, one shot per unit per battle (proposal), low cost | [S20] |
| W_AT_M72 | M72 LAW | Disposable rocket launcher | United States | 66mm | Light telescoping disposable tube; small/light [S20] | Medium anti-armor, Short range, one shot (proposal), very low cost | [S20] |
| W_AT_CGUSTAF | Carl Gustaf M4 (M3/M4) | Recoilless rifle | Sweden | 84mm | Reusable recoilless rifle; HEAT, HE, smoke, illumination, guided rounds; US Ranger/SOF use [S20] | High anti-armor, Medium range, reusable, multi-ammo (proposal: HE vs HEAT choice) | [S20] |
| W_AT_PZF3 | Panzerfaust 3 | Reusable launcher | Germany | 110mm | Reusable firing unit, disposable warhead cartridge protruding from tube; tandem HEAT variants [S20][S21] | Very High anti-armor, Short–Medium range (proposal) | [S20][S21] |
| W_AT_RGW90 | MATADOR / RGW 90 | Disposable launcher | Germany / Singapore / Israel | 90mm | Disposable tube, anti-armor / anti-structure [S20] | High anti-armor, Short range, one shot (proposal) | [S20] |
| W_AT_SMAW | Mk 153 SMAW | Reusable launcher | United States | 83mm | Reusable launcher with spotting rifle; anti-armor / bunker [S21] | High anti-armor, Medium range, anti-structure bonus (proposal) | [S21] |
| W_AT_JAVELIN | FGM-148 Javelin | Guided ATGM, fire-and-forget | United States | 127mm class | Infrared-guided, top-attack, tandem warhead; ~2.5 km class, very expensive per shot in public reporting [S20] | Very High anti-armor, Long range, top-attack (ignores frontal armor bonus, proposal), fire-and-forget (move after firing, proposal), very high cost | [S20] |
| W_AT_NLAW | NLAW (MBT LAW) | Guided missile, predicted line-of-sight | Sweden / United Kingdom | 150mm class | Short-range fire-and-forget / overfly top-attack; ~12.5 kg system in public reporting [S20] | Very High anti-armor, Short–Medium range, top-attack (proposal), high cost | [S20] |
| W_AT_KORNET_INF | 9M133 Kornet (infantry/tripod) | Guided ATGM, laser beam-riding | Russia | 152mm class | Laser-guided, tandem warhead, tripod/vehicle/helicopter; ~5.5 km class in source [S22] | Very High anti-armor, Long range, must stay exposed while guiding (proposal), Eastern origin only | [S22] |
| W_AT_MILAN | MILAN | Guided ATGM, wire-guided | France / Germany | 115mm class | Tripod/launcher wire-guided missile; gunner guides throughout flight [S21] | Very High anti-armor, Medium–Long range, must stay exposed (proposal) | [S21] |
| W_AT_ERYX | Eryx | Guided missile, short-range | France | 136mm | Short-range guided missile, fire unit + disposable tube; ~600 m class [S21] | Very High anti-armor, Short range (proposal) | [S21] |
| W_AT_KONKURS_INF | 9M113 Konkurs (AT-5 Spandrel) | Guided ATGM | Soviet Union | 135mm class | SACLOS wire-guided; tripod and BMP-2 launcher; ~4 km class [S22] | Very High anti-armor, Long range, must stay exposed (proposal), Eastern origin only | [S22] |
| W_AT_HJ12 | HJ-12 Red Arrow | Guided ATGM | China | 130mm | Chinese fire-and-forget ATGM family — listed in MANPATS table in this pass; detailed spec not re-verified, see Unverified section | As Javelin (proposal), Chinese origin only | [S21] |

### 1K. MANPADS (man-portable air-defence systems)

Infantry air-defence only. Game use (proposal): dedicated AA infantry / recon with
AA secondary; cannot target ground units except as a weak fallback, if at all.

| ID | Weapon | Type | Origin | Guidance | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_AA_STINGER | FIM-92 Stinger | MANPADS | United States | IR/UV homing, fire-and-forget | Shoulder-fired IR missile since 1981; lock tone, then fire-and-forget; ~4.8 km / ~3,800 m altitude class [S23] | Very High vs aircraft/helicopters, Long range, fire-and-forget (proposal) | [S23] |
| W_AA_IGLA | 9K38 Igla (SA-18) | MANPADS | Soviet Union | IR homing, fire-and-forget | Soviet Igla family; rolling airframe, dual seeker on later models; ~5.2 km class [S23] | Very High vs aircraft, Long range (proposal), Eastern origin only | [S23] |
| W_AA_STRELA2 | 9K32 Strela-2 (SA-7) | MANPADS (legacy) | Soviet Union | IR homing | Early, simple MANPADS; older/thinner tube than Igla; easily decoyed in later service (general role, proposal) | Medium vs aircraft, Short range, Low accuracy vs flares/countermeasures (proposal) | [S23] |
| W_AA_STARSTREAK | Starstreak HVM | MANPADS | United Kingdom | Laser beam-riding SACLOS | Very fast (Mach 3.5 class in source); three tungsten darts, operator guides beam to impact [S23] | Very High vs aircraft, Long range, must stay exposed, ignores flare countermeasures (proposal) | [S23] |
| W_AA_PIORUN | Piorun (Grom-M) | MANPADS | Poland | IR homing, fire-and-forget | Polish Igla-derived missile; larger warhead, more sensitive seeker in source reporting [S23] | Very High vs aircraft, Long range (proposal) | [S23] |
| W_AA_MISTRAL | Mistral | MANPADS (tripod) | France | IR homing, fire-and-forget | Missile on light tripod post with seat/sight; not shoulder-fired in the same way [S23] | Very High vs aircraft, Long range, static/tripod (proposal) | [S23] |
| W_AA_RBS70 | RBS 70 / RBS 70 NG | MANPADS (laser) | Sweden | Laser beam-riding SACLOS | Laser-guided; operator keeps beam on target throughout flight; longer range class (~8–9 km in source) [S23] | Very High vs aircraft, Very Long range, must stay exposed (proposal) | [S23] |

---

## 2. Vehicle weapons

Rule from the brief: only distinct real weapon systems tied to a vehicle. A vehicle
entry in the units catalog should name one entry from §2A/§2B as its main gun and,
where fitted, one entry from §2C/§2D as its missile/rocket option. Coaxial machine
guns (§2E) are secondary weapons, not primaries.

### 2A. Autocannons (IFV / light armor / air defence)

| ID | Weapon | Type | Origin | Caliber | Fitted to (examples) | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|---|
| W_V_M242 | M242 Bushmaster | Chain gun | United States | 25mm | M2/M3 Bradley | IFV chain gun; AP and HE rounds vs light armor, infantry, low helicopters; plus TOW launcher on Bradley [S24] | High damage vs light armor/infantry, Medium range (proposal) | [S24] |
| W_V_2A42 | Shipunov 2A42 | Autocannon | Soviet Union / Russia | 30mm | BMP-2, BMD-2, Mi-28 | Faster/harder-hitting per round than 25mm in source comparison; dual feed [S24] | High damage vs light armor/infantry, Medium range (proposal) | [S24] |
| W_V_2A72 | Shipunov 2A72 | Autocannon | Russia | 30mm | BMP-3 (coaxial to 100mm gun) | Lower rate of fire than 2A42, lighter; 500-round load in BMP-3 source [S18] | High damage, Medium range (proposal) | [S18] |
| W_V_BM57 | BM-57 (AU-220M) | Autocannon | Russia | 57mm | BMP-3 Derivatsiya / AU-220M turret variant | Larger-calibre remote turret gun; air-defence / light-armor role — variant-level entry, not baseline BMP-3 | Very High damage vs light armor/air, Long range (proposal), high cost | [S18] |
| W_V_2A70 | 2A70 | Rifled gun / missile launcher | Soviet Union / Russia | 100mm | BMP-3 | Low-velocity 100mm gun firing HE-FRAG shells *and* 9M117 Bastion ATGMs through the same tube [S18] | Very High damage (HE) + ATGM option (see §2C), Long range (proposal) | [S18] |
| W_V_2A28 | 2A28 Grom | Low-velocity gun | Soviet Union | 73mm | BMP-1 | Early IFV smoothbore gun + ATGM rail; short-range, low velocity — legacy entry | High damage, Short range (proposal), legacy/low cost | [S18] |
| W_V_KBA2 | KBA-2 / ZTM-2 (30mm) | Autocannon | Ukraine | 30mm | BTR-3 / BTR-4 family — identity is general; detailed spec not re-verified in this pass, see Unverified section | 30mm IFV gun (proposal) | As 2A42 (proposal) | — |

### 2B. Tank main guns

| ID | Weapon | Type | Origin | Caliber | Fitted to (examples) | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|---|
| W_T_M68 | M68 (L7) | Rifled tank gun | United States / United Kingdom | 105mm | M60, early M1 Abrams | Dominant Western tank gun of its era; US version of British L7 [S25] | Very High damage, Long range (proposal), legacy | [S25] |
| W_T_M256 | M256 (Rh-120 L/44) | Smoothbore tank gun | United States (German design) | 120mm | M1A1/A2 Abrams | US licence production of Rheinmetall L/44; 120×570mm rounds [S25] | Very High damage, Long range, anti-armor (proposal) | [S25] |
| W_T_RH120L44 | Rheinmetall Rh-120 L/44 | Smoothbore tank gun | West Germany | 120mm | Leopard 2 (early) | Original Rh-120; 5.28 m barrel [S25] | Very High damage, Long range (proposal) | [S25] |
| W_T_RH120L55 | Rheinmetall Rh-120 L/55 / L55A1 | Smoothbore tank gun | Germany | 120mm | Leopard 2A6/A7/A8, Challenger 3 | 1.32 m longer than L/44, higher muzzle velocity, same ammunition [S25] | Very High damage, Very Long range (proposal), high cost | [S25] |
| W_T_L30 | Royal Ordnance L30A1 | Rifled tank gun | United Kingdom | 120mm | Challenger 2 | British rifled 120mm, two-piece ammunition, L55 length class [S25] | Very High damage, Long range (proposal) | [S25] |
| W_T_CN120 | GIAT CN120-26/52 | Smoothbore tank gun | France | 120mm | Leclerc | French 120mm built around 120×570mm NATO rounds for commonality with Rh-120 [S25] | Very High damage, Long range (proposal) | [S25] |
| W_T_2A46 | 2A46 / 2A46M | Smoothbore tank gun | Soviet Union / Russia | 125mm | T-64B, T-72, T-80, T-90 | 125mm family with carousel autoloader; developed from 2A26/D-81T [S25] | Very High damage, Long range, autoloader (proposal: faster reload, no loader casualty effect) + gun-launched ATGM option (§2C) | [S25] |
| W_T_2A82 | 2A82-1M | Smoothbore tank gun | Russia | 125mm | T-14 Armata | Next-generation 125mm gun — identity only in this pass; detailed spec not re-verified, see Unverified section | As 2A46M, higher tier (proposal) | — |

### 2C. Vehicle and helicopter anti-tank guided missiles

| ID | Weapon | Type | Origin | Guidance | Fitted to (examples) | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|---|
| W_M_TOW | BGM-71 TOW / TOW-2 | ATGM, wire-guided | United States | Wire-guided SACLOS | Bradley, HMMWV, helicopters, tripod | Long-range wire-guided missile; operator guides throughout; Bradley standoff to ~3,750 m in source [S24][S22] | Very High anti-armor, Very Long range, must stay exposed / stationary (proposal) | [S24][S22] |
| W_M_HELLFIRE | AGM-114 Hellfire | Air-to-ground missile | United States | Laser / radar guided variants | AH-64 Apache, AH-1, drones, vehicles | Helicopter precision anti-armor missile; Apache carries up to 16 in source reporting [S16] | Very High anti-armor, Very Long range, fire-and-forget on radar variants (proposal: variant-dependent) | [S16] |
| W_M_JAGM | AGM-179 JAGM | Air-to-ground missile | United States | Multi-mode seeker | AH-64E (successor/partial replacement for Hellfire) — identity from Apache armament listings; detailed spec not re-verified, see Unverified section | Hellfire successor (proposal) | As Hellfire (proposal) | [S16] |
| W_M_KONKURS_V | 9M113 Konkurs (vehicle) | ATGM | Soviet Union | Wire-guided SACLOS | BMP-2 (9P135M launcher), tripod | Vehicle/tripod SACLOS missile, ~4 km class [S22] | Very High anti-armor, Long range, must stay exposed (proposal) | [S22] |
| W_M_KORNET_V | 9M133 Kornet / Kornet-EM | ATGM | Russia | Laser beam-riding | Tripod, BMP-3 Berezhok, helicopters, vehicles | Tandem warhead vs ERA; ~5.5 km class [S22] | Very High anti-armor, Very Long range, must stay exposed (proposal) | [S22] |
| W_M_SPIKE | Spike LR / LR2 / ER | ATGM | Israel | Fire-and-forget / man-in-the-loop | Vehicles, helicopters, tripod | Family with fire-and-forget and fire-observe-update modes; LR2/ER longer ranges [S22] | Very High anti-armor, Very Long range, fire-and-forget option (proposal) | [S22] |
| W_M_AKERON | Akeron MP (MMP) | ATGM | France | Fire-and-forget / man-in-the-loop | Infantry tripod, vehicles | French medium ATGM; warhead close to NLAW lineage in source note [S22] | Very High anti-armor, Long range (proposal) | [S22] |
| W_M_ATAKA | 9M120 Ataka (AT-9) | ATGM | Soviet Union / Russia | Radio-command / laser variants | Mi-24/28, Ka-52, BMP-T | Helicopter/vehicle ATGM, air-launched lineage from Shturm [S22] | Very High anti-armor, Long range (proposal) | [S22] |
| W_M_VIKHR | 9K121 Vikhr (AT-16) | ATGM | Russia | Laser beam-riding | Ka-50/52, Su-25T | Air-launched laser missile, often confused with Ataka in sources [S22] | Very High anti-armor, Long range (proposal) | [S22] |
| W_M_REFLEKS | 9M119 Svir / Refleks (AT-11) | Gun-launched ATGM | Soviet Union / Russia | Laser beam-riding | T-64/72/80/90 via 125mm gun | Fired through the tank main gun tube [S22] | Very High anti-armor, Very Long range, uses tank-gun action (proposal) | [S22] |
| W_M_BASTION | 9M117 Bastion (AT-10) | Gun-launched ATGM | Soviet Union / Russia | Laser beam-riding | BMP-3 via 100mm 2A70 gun; T-55 via 100mm gun | Fired through 100mm gun; 650mm RHA penetration claim in one source — treat penetration figure as unverified, do not use as a game number | Very High anti-armor, Long range (proposal) | [S18] |
| W_M_MILAN_V | MILAN (vehicle) | ATGM | France / Germany | Wire-guided | Vehicles, tripod | As infantry MILAN (§1J), vehicle-mounted [S21] | Very High anti-armor, Long range, must stay exposed (proposal) | [S21] |

### 2D. Helicopter guns and rockets

| ID | Weapon | Type | Origin | Caliber | Fitted to (examples) | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|---|
| W_H_M230 | M230 Chain Gun | Single-barrel chain gun | United States | 30mm | AH-64 Apache (chin mount) | Apache standard gun; HEDP rounds; ~600–650 rpm, 1,200 rounds in Apache source [S16] | High damage vs infantry/light armor, Medium range, area/suppression (proposal) | [S16] |
| W_H_M197 | M197 | 3-barrel Gatling gun | United States | 20mm | AH-1 Cobra | Cobra nose gun family [S16] | High damage, Medium range (proposal) | [S16] |
| W_H_GSH30 | GSh-30-2 / 2A42 (helicopter) | Autocannon | Soviet Union / Russia | 30mm | Mi-28, Ka-52 (2A42 chin mount on Mi-28 in source listing) | Helicopter chin autocannon — 2A42 entry in §2A also applies; list here only as a fitment cross-reference, do not duplicate data | As 2A42 (proposal) | [S16] |
| W_H_HYDRA | Hydra 70 (Mk 66 rocket) | Unguided rocket | United States | 70mm (2.75 in) | AH-64, AH-1, many helicopters | Folding-fin unguided rocket; many warheads; area suppression [S16] | Area damage, Medium–Long range, Low accuracy vs point targets (proposal), salvo/multi-shot | [S16] |
| W_H_APKWS | APKWS (Advanced Precision Kill Weapon System) | Laser-guided rocket | United States | 70mm | AH-64, helicopters, fixed-wing | Laser-guided Hydra 70 conversion; precision vs point targets [S16] | High damage, Long range, High accuracy (proposal), high cost | [S16] |
| W_H_CRV7 | CRV7 | Unguided rocket | Canada | 70mm | Apache (UK), helicopters | Canadian 70mm rocket family, alternative to Hydra 70 [S16] | As Hydra 70 (proposal) | [S16] |

### 2E. Coaxial, pintle, and secondary vehicle guns

These are secondaries. A vehicle that already has a main gun in §2A/§2B may also
carry one of these; they do not replace the main gun.

| ID | Weapon | Type | Origin | Caliber | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|---|
| W_SEC_PKT | PKT | Coaxial MG | Soviet Union / Russia | 7.62×54mmR | BMP/BTR/tank coaxial and bow guns [S18] | Medium damage, Medium range, anti-infantry (proposal) | [S18] |
| W_SEC_M240C | M240C | Coaxial MG | United States | 7.62×51mm NATO | Bradley/Abrams coaxial gun [S16] | Medium damage, Medium range (proposal) | [S16] |
| W_SEC_M2V | M2HB (vehicle/pintle) | Heavy MG | United States | 12.7×99mm | Pintle/RWS gun on vehicles, HMMWV, MRAP [S16] | High damage, Long range, anti-light-armor (proposal) | [S16] |
| W_SEC_KPVT2 | KPVT (vehicle) | Heavy MG | Soviet Union | 14.5×114mm | BTR-60/70/80 and BRDM-2 main/pintle gun [S17] | Very High damage, Long range (proposal) | [S17] |
| W_SEC_M134 | M134 Minigun | Rotary MG | United States | 7.62×51mm NATO | Helicopter door gun / vehicle mount; very high rate of fire [S16] | Medium damage, Short–Medium range, multi-shot/suppression (proposal) | [S16] |

---

## 3. Attachments

Attachment slots are a proposal (see header). One entry per slot per unit, except
optics + magnifier which combine. All effects below are proposals. "Noise" means
detection / enemy reaction in the tactical layer, if the game models it; if it does
not, treat a suppressor as a pure accuracy/flash benefit with a cost penalty.

### 3A. Optics — unmagnified / 1×

| ID | Attachment | Type | Origin | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|
| A_OPT_IRON | Iron sights | Iron sights | — (generic) | Default backup sights on every rifle | Baseline accuracy. No bonus, no cost | — (baseline) |
| A_OPT_COMPM4 | Aimpoint CompM4 | Red-dot sight (tube) | Sweden | Military tube red dot; very long battery life, NV-compatible [S26] | +accuracy at Short–Medium range, fast acquisition (proposal: +accuracy on first shot / after moving) | [S26] |
| A_OPT_MICROT2 | Aimpoint Micro T-2 | Micro red-dot sight | Sweden | Compact 2 MOA red dot; 30,000–50,000 hr battery class; duty rifle/pistol use [S26] | +accuracy at Short–Medium range, no movement penalty (proposal: lightest optic) | [S26] |
| A_OPT_MRO | Trijicon MRO | Red-dot sight | United States | Miniature rifle optic, 2 MOA, ~5-year battery class at mid setting [S26] | +accuracy at Short–Medium range (proposal) | [S26] |
| A_OPT_EXPS3 | EOTech EXPS3 | Holographic sight | United States | Holographic 68 MOA ring + 1 MOA dot; NV settings; SOF/LE issue [S26] | +accuracy at Short range, +accuracy in low light with NV (proposal) | [S26] |
| A_OPT_RMR | Trijicon RMR Type 2 | Miniature reflex sight | United States | Pistol / offset rifle reflex sight [S26] | +accuracy at Very Short range as offset/secondary optic (proposal) | [S26] |
| A_OPT_ROMEO4T | SIG Sauer Romeo4T | Red-dot sight | United States | Military-pattern red dot in approved-optics lists [S26] | +accuracy at Short–Medium range (proposal) | [S26] |

### 3B. Optics — magnified / prism / variable

| ID | Attachment | Type | Origin | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|
| A_OPT_ACOG | Trijicon ACOG TA31 (4×32) | Fixed-power prism scope | United States | Fixed 4× prism scope; fiber-optic + tritium illumination, no batteries for illumination; forged housing [S26] | +accuracy and +range (Medium–Long), −accuracy at Very Short range (proposal: fixed magnification) | [S26] |
| A_OPT_VCOG | Trijicon VCOG 1–6×24 | LPVO | United States | Variable 1–6× combat optic — listed as a magnified-optic family entry; detailed spec not re-verified, see Unverified section | +accuracy at Medium–Long range, no Very Short penalty at 1× (proposal), high cost | [S26] |
| A_OPT_RAZOR16 | Vortex Razor HD Gen II / Gen II-E 1–6×24 | LPVO | United States | 1–6× low-power variable optic; true 1× at low end, 6× at top; VMR-2 reticle [S27] | +accuracy at Medium–Long range, usable at Short (proposal), −movement (weight, proposal) | [S27] |
| A_OPT_M157 | Vortex XM157 / M157 NGSW Fire Control | Fire-control optic (1–8×) | United States | NGSW optic: laser rangefinder, ballistic calculator, digital reticle, visible/IR lasers, compass; ~2.2 kg class in source [S15] | +accuracy at Long range, +range, rangefinder (proposal: ignores range penalty), very high cost, −movement | [S15] |
| A_OPT_MARK5 | Leupold Mark 5HD (3.6–18× / 5–25× / 7–35×) | Precision riflescope | United States | Long-range precision scope family; lightweight/precise in enthusiast comparisons [S28] | Sniper/DMR only: +accuracy at Very Long range (proposal) | [S28] |
| A_OPT_PMII | Schmidt & Bender PM II (5–25×56) | Precision riflescope | Germany | Long-range precision scope; "tactical standard" in enthusiast comparisons; L115A3 optic is 5–25×56 S&B class [S10][S28] | Sniper/DMR only: +accuracy at Very Long range (proposal) | [S10][S28] |
| A_OPT_PSO1 | PSO-1 (4×24) | Fixed-power scope | Soviet Union | SVD standard 4× scope; rangefinder reticle [S9] | DMR only (SVD family): +accuracy at Long range (proposal), Eastern origin only | [S9] |
| A_OPT_G33 | EOTech G33 Magnifier (3×) | Flip-to-side magnifier | United States | 3× magnifier behind a red dot/holographic sight [S26] | Combines with §3A optic: +range/accuracy at Medium range, flip-away (proposal: no Short penalty when flipped) | [S26] |

### 3C. Night vision, thermal, and laser / illuminator

These are capability unlocks, not just accuracy bonuses (proposal): they change
what a unit can see/shoot in night, smoke, or fog conditions, if the game models
those conditions. If it does not, use the accuracy fallback in the right column.

| ID | Attachment | Type | Origin | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|
| A_NV_PVS14 | AN/PVS-14 | Night-vision monocular (image intensifier) | United States | Helmet/handheld/weapon-mountable NV monocular; most versatile US NV device [S29] | Night/low-light: can see and shoot at normal accuracy; day: no bonus (proposal) | [S29] |
| A_TH_PAS13 | AN/PAS-13 (Thermal Weapon Sight family) | Thermal weapon sight | United States | Thermal imaging weapon sight; detects heat, works through darkness/smoke in the thermal role [S29] | Night/smoke: can see heat targets, +accuracy vs concealed targets (proposal), high cost | [S29] |
| A_LAS_PEQ15 | AN/PEQ-15 ATPIAL | Laser / illuminator | United States | Visible + IR aiming laser and IR illuminator; successor to PEQ-2; rail-mounted [S29] | With NV: +accuracy at night; without NV: visible-laser +accuracy at Short range but +detection (proposal) | [S29] |
| A_LAS_PEQ2 | AN/PEQ-2A | Laser / illuminator (legacy) | United States | Earlier IR pointer/illuminator, larger/heavier than PEQ-15 [S29] | As PEQ-15, weaker/shorter (proposal), legacy/low cost | [S29] |
| A_NV_ENVG | AN/PSQ-42 ENVG-B | Fused NV goggle (I² + thermal) | United States | Binocular fused night vision (image intensifier + thermal overlay) [S29] | Night: +vision range and +accuracy (proposal), very high cost, special-forces tier only | [S29] |

### 3D. Muzzle devices and suppressors

| ID | Attachment | Type | Origin | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|
| A_MZ_A2 | A2 Birdcage flash hider | Flash hider | United States | Standard M16/M4 muzzle device; reduces visible flash [S30] | Baseline. Small flash reduction, no accuracy change (proposal) | [S30] |
| A_MZ_SF3P | SureFire SF3P | Flash hider / suppressor mount | United States | Three-prong flash hider, also a suppressor adapter [S30] | Flash reduction + suppressor-ready (proposal: required mount for SOCOM suppressors) | [S30] |
| A_MZ_BRAKE | Muzzle brake (generic) | Muzzle brake | — (generic type) | Redirects gas sideways/rearward to cut recoil; increases side blast/noise | +accuracy on follow-up shots (proposal), +noise/detection (proposal) | — (generic type, see note) |
| A_MZ_COMP | Compensator (generic) | Compensator | — (generic type) | Reduces muzzle rise; trade-off vs flash/noise | +accuracy on rapid fire (proposal) | — (generic type, see note) |
| A_SUP_SOCOM556 | SureFire SOCOM556-RC2 / SOCOM Series (5.56mm) | Suppressor | United States | SOCOM Fast-Attach suppressor on Mk 18/M4 since 2011; sound/flash/dust reduction, minimal point-of-impact shift [S31] | Quieter (−detection), −flash, +accuracy (proposal: minimal zero shift), −movement (weight/length, proposal), high cost | [S31] |
| A_SUP_SOCOM762 | SureFire SOCOM762-RC2 | Suppressor | United States | 7.62mm SOCOM suppressor; Mk 13 sniper-rifle selection; Total Signature Reduction [S31] | As 5.56mm suppressor, for 7.62mm weapons (proposal) | [S31] |
| A_SUP_PBS1 | PBS-1 / PBS-4 (AK suppressor family) | Suppressor | Soviet Union / Russia | AK-family suppressors — family entry; specific model specs not re-verified, see Unverified section | Quieter, −flash (proposal), Eastern origin only | — |
| A_SUP_GENERIC | Suppressor (generic, other origins) | Suppressor | — (generic type) | Any other-origin suppressor; use this row rather than inventing a model name | Quieter, −flash (proposal) | — (generic type) |

### 3E. Foregrips, bipods, and weapon lights

| ID | Attachment | Type | Origin | Real role | Proposed game effect | Source |
|---|---|---|---|---|---|---|
| A_FG_AFG2 | Magpul AFG-2 Angled Fore Grip | Angled foregrip | United States | Angled grip for natural hand position and control [S30] | +accuracy when firing on the move / standing (proposal) | [S30] |
| A_FG_RVG | Magpul RVG / MVG Vertical Grip | Vertical foregrip | United States | Basic vertical grip for railed / M-LOK handguards [S30] | +accuracy / control (proposal), small bonus | [S30] |
| A_FG_GRIPPOD | Grip Pod (GPS-02) | Foregrip + bipod | United States | Vertical grip with deployable bipod legs; SEAL Recce-listed item in source [S30] | +accuracy standing (grip) *or* +accuracy prone (bipod), not both at once (proposal) | [S30] |
| A_BP_HARRIS | Harris S-BRM / S-LM Bipod | Bipod | United States | Swivel bipod, 6–9 in / 9–13 in classes; rail/stud mount [S30] | +accuracy when prone/stationary, −movement (proposal); required for full LMG/DMR accuracy in proposal | [S30] |
| A_BP_MAGPUL | Magpul Bipod | Bipod | United States | M-LOK / Picatinny bipod [S30] | As Harris bipod (proposal) | [S30] |
| A_WL_GENERIC | Weapon light (generic) | Weapon light | — (generic type) | Rail-mounted white light for identification in darkness/CQB | Night/CQB: +accuracy and identification (proposal); +detection when on (proposal). Do not invent a specific model without a second source | — (generic type) |
| A_STOCK_GENERIC | Adjustable / folding stock (generic) | Stock | — (generic type) | Folding/collapsible stocks on AK-12, MCX, M7, MP5K class weapons (folding-stock feature noted in sources for several rifles) | +movement / compactness (proposal), small accuracy trade-off when folded (proposal) | [S1][S3][S15] |

### 3F. Armor — game abstraction only (not a verified catalog)

Armor is part of the loadout in the parent design, but this research task did not
require a verified armor catalog. Do not treat the rows below as researched specs.
They are a *proposed* three-tier abstraction for Tyler to replace with researched
entries (ESAPI/6B45-class plates, helmets, etc.) in a follow-up pass.

| ID (proposal) | Tier | Proposed game effect |
|---|---|---|
| ARM_LIGHT | Light / plate carrier, no side plates | Baseline protection, no movement penalty (proposal) |
| ARM_MEDIUM | Medium / plates + side plates | +protection vs rifle fire, −1 movement (proposal) |
| ARM_HEAVY | Heavy / full plates + helmet + extras | ++protection, −2 movement, −vision/hearing if modelled (proposal) |

Helmet, vest, and plate entries should be researched separately before they are
locked as named real products. No named armor product is claimed as verified in
this file.

---

## Compatibility notes (proposals, to confirm)

1. **Optic mounts:** NATO-rail weapons (M4, HK416, SCAR, G36 with rail, BREN 2,
   MCX, Tavor X95) accept §3A/§3B optics freely. AK-74M/AK-12 accept optics on the
   side rail; AK-47/AKM need a railed handguard/dust cover (research tier) before
   accepting a modern optic. SVD accepts PSO-1 natively. This is a game rule
   proposal, not a claim about every real variant.
2. **Suppressor mounts:** SureFire suppressors need a SureFire muzzle adapter
   (§3D). Do not allow a suppressor on a weapon with a fixed/incompatible muzzle
   without the adapter research tier (proposal).
3. **Underbarrel vs foregrip:** a rifle cannot carry both an underbarrel grenade
   launcher and a foregrip/bipod in the same slot (proposal). The M320 standalone
   variant is the exception: it occupies the primary slot as a dedicated grenadier
   weapon.
4. **Guided weapons need line of sight:** Javelin top-attack excepted in the
   proposal — it still needs a lock, but may fire over low cover. TOW, Kornet,
   MILAN, and Konkurs need the firer to remain exposed/stationary while guiding.
5. **MANPADS cannot be a primary rifle:** a unit carrying a MANPADS carries a
   carbine/pistol as its personal weapon and the MANPADS as a heavy secondary
   (proposal). In data terms, model MANPADS as the unit's primary *role* weapon
   with a carbine fallback, not as a rifle attachment.
6. **Vehicle weapons are not infantry weapons:** do not expose §2 entries in the
   infantry loadout screen. Expose them in the vehicle loadout screen only.

## Counts

- §1A Assault rifles/carbines: 21 entries
- §1B Battle rifles: 5 entries
- §1C LMG/SAW/GPMG/HMG: 15 entries (including 1 variant note and 1 coaxial cross-reference counted in §2E as well — see note below)
- §1D DMRs: 7 entries (including 1 cross-reference)
- §1E Sniper / anti-materiel: 7 entries
- §1F SMG/PDW: 8 entries
- §1G Shotguns: 3 entries
- §1H Sidearms: 9 entries
- §1I Grenade launchers / AGLs: 8 entries
- §1J Shoulder-fired anti-tank: 14 entries
- §1K MANPADS: 7 entries
- **Section 1 total: 104 entries** (counting cross-references/variant notes; 100 distinct weapon systems if cross-references are de-duplicated)
- §2A Autocannons: 7 entries
- §2B Tank main guns: 8 entries
- §2C Vehicle/helicopter ATGMs: 12 entries
- §2D Helicopter guns/rockets: 6 entries (including 1 cross-reference)
- §2E Coaxial/pintle/secondary: 5 entries
- **Section 2 total: 38 entries**
- §3A Unmagnified optics: 7 entries (including iron sights baseline)
- §3B Magnified optics: 8 entries
- §3C NV/thermal/laser: 5 entries
- §3D Muzzle/suppressors: 8 entries (including 2 generic-type rows)
- §3E Foregrips/bipods/lights/stock: 7 entries (including 2 generic-type rows)
- §3F Armor abstraction: 3 tiers (proposal only, not verified products)
- **Section 3 total: 35 attachment entries + 3 armor tiers**
- **Grand total: 177 catalog rows** (104 + 38 + 35), including cross-references and generic-type rows. Distinct named real systems: ~165.

## Items not verified / needing a second check

These were included as family/identity entries, or omitted, for the reasons given.
Do not lock them as verified game data without a dedicated source check.

1. **Remington 870** — general military/police identity not re-verified in a dedicated source in this pass.
2. **PP-19 Bizon / Vityaz** — family identity from SMG list; specific variant, calibre, and service details not re-verified.
3. **PBS-1 / PBS-4 suppressors** — family identity only; model-level specs not re-verified.
4. **Makarov PM, QSZ-92, FN Five-seveN, CZ 75 SP-01** — identity/calibre/origin from a social-media infographic summary ([S13]), which is low authority. Treat as "identity only" until checked against a manufacturer or army-equipment source.
5. **QBU-10, 2A82-1M, AGM-179 JAGM, KBA-2/ZTM-2, HJ-12 Red Arrow, Trijicon VCOG, MG5/HK121** — identity only from overview/list sources in this pass; detailed specs not re-verified.
6. **Generic-type rows** (muzzle brake, compensator, weapon light, adjustable stock, generic suppressor) — functional categories, not named products. No specific model is claimed.
7. **SV-98, Saiga-12, AS Val / VSS Vintorez, SR-3 Vikhr, 9M14 Malyutka (AT-3), 9M111 Fagot (AT-4), MILAN-ER, Spike-SR, PARS 3 LR, LAHAT** — omitted. They are real systems, but were not verified to the same standard in this pass and are not needed for a first catalog. Add them in a second pass with dedicated sources if Tyler wants them.
8. **Armor products** (ESAPI, XSAPI, 6B45, helmets) — not researched in this pass. §3F is a proposal-only abstraction.
9. **Ranges and penetration figures** quoted in a few source snippets (e.g. Stinger ~4.8 km, Kornet ~5.5 km, Bastion 650mm RHA claim) are *published/claimed* figures from those sources, not independently verified measurements. They were not converted into game numbers in this file.

## Sources

Full URLs, verbatim from search results. Keys are used in the tables above.

- [S1] AK-74 / M4 comparison and AK-12 notes: https://www.diffen.com/difference/AK-74_vs_M4_Carbine
- [S2] Service rifles of major armies (M16A4, AK-74M, QBZ-95, K2, INSAS): https://www.army-technology.com/features/featurea-class-apart-assault-rifles-used-by-the-worlds-biggest-armies-4280828/
- [S3] 5.56mm firearms list and modern rifle overviews (SCAR, G36, AUG, HK416, QBZ-191, Tavor, Galil ACE, BREN 2, FAMAS): https://en.wikipedia.org/wiki/List_of_5.56%C3%9745mm_NATO_firearms and https://www.battlepolicy.com/tag/assault-rifle/ and https://armoryatlas.org/en/ammunition/5-56x45mm
- [S4] SA80 / L85: https://en.wikipedia.org/wiki/SA80 and https://armoryatlas.org/en/firearms/sa80
- [S5] AK-47 / AKM / Type 56: https://naguns.com/mil-surp-guides/ak-47-akm-rifle-guide-import-variants/ and https://en.wikipedia.org/wiki/ak56
- [S6] Battle rifles (FAL, G3, M14): https://en.wikipedia.org/wiki/Battle_rifle
- [S7] Machine guns (M249, M240, PKM, RPK, Negev, MG4/MG5 listings): https://en.wikipedia.org/wiki/Medium_machine_gun and https://www.globalmilitary.net/firearms/category/lmg/?sort_by=category and https://gunscorner.com/best-machine-guns/
- [S8] DMRs (M110, SVD, G28, SR-25, Mk 14): https://militaryarchive.org/en/weapons/m110-semi-automatic-sniper-system and https://www.thegundatabase.com/category/sniper-precision/sniper-semi-auto
- [S9] QBU-88 / PSO-1 / Chinese precision rifles: http://www.dc-database.com/defence/view_main.php?weapon=QBU-88&tab=Design and https://warriormaven.com/news/land/why-china-s-snipers-should-be-feared
- [S10] Sniper rifles (M24, M40, L115A3, Barrett M82/M107, Tac-50, MRAD): https://warriormaven.com/news/land/five-sniper-rifles-that-could-make-any-soldier-a-real-killer and https://www.usa-gun-shop.com/best-military-sniper-rifles/
- [S11] SMGs / PDWs (MP5, MP7, P90, UMP, MPX, APC9): https://ssbcrackexams.com/best-sub-machine-guns/ and https://en.wikipedia.org/wiki/List_of_submachine_guns and https://www.sandboxx.us/news/do-submachine-guns-still-have-a-place-in-modern-militaries/
- [S12] Shotguns and sidearms (M1014, Mossberg 590, M17/M18, Glock, M9): https://thegunzone.com/what-type-of-gun-does-the-military-use/ and https://en.wikipedia.org/wiki/List_of_equipment_of_the_United_States_Army
- [S13] Pistol overview infographic (Makarov, QSZ-92, Five-seveN, CZ-75 identity only — low authority, see Unverified section): https://www.facebook.com/GlobalPower123/posts/pfbid02B7QjczmHUD6Qgr6mrHZTvwJD1YR4avzvcZki9mcex7b74mcu9Fhb7y1ZK2iwEmp4l
- [S14] Grenade launchers (M203, M320, GP-25/30, EGLM): https://www.thegundatabase.com/category/other-weapons/grenade-launchers and https://en.topwar.ru/289861-granatomety-stvolnye-podstvolnye-nadstvolnye.html and https://exoticammo.com/grenade-launcher/
- [S15] NGSW (M7, M250, XM157/M157 fire control): https://en.wikipedia.org/wiki/Next_Generation_Squad_Weapon and https://www.army.mil/article-amp/270462/revolutionizing_soldier_firepower_us_army_adopts_next_gen_weapons
- [S16] Helicopter / vehicle guns (M230, Hydra 70, Hellfire, M2, M240C, M134): https://thegunzone.com/what-gun-is-on-a-military-helicopter/
- [S17] KPV heavy machine gun: https://www.globalmilitary.net/firearms/kpv/
- [S18] BMP-3 armament (2A70, 2A72, PKT, Bastion): https://en.wikipedia.org/wiki/BMP-3 and http://www.globalsecurity.org/military/world/russia/bmp-3-specs.htm
- [S19] Automatic grenade launchers (Mk 19, AGS-17): https://en.wikipedia.org/wiki/Automatic_grenade_launcher
- [S20] Anti-tank recognition guide (RPG-7, AT4, Carl Gustaf, Javelin, NLAW, TOW, Panzerfaust, MATADOR): https://www.spotrep.net/learn/anti-tank-weapons and https://en.wikipedia.org/wiki/Shoulder-launched_missile_weapon
- [S21] MANPATS list and anti-tank table (Panzerfaust 3, MILAN, Eryx, SMAW, HJ-12 listing): https://en.wikipedia.org/wiki/OGMA_37mm and https://cryptome.hope-tindall.org/rpg-guide/rpg-guide.htm
- [S22] Anti-tank missiles list (TOW, Hellfire, Kornet, Spike, Konkurs, Akeron, Ataka, Vikhr, Refleks): https://en.wikipedia.org/wiki/List_of_anti-tank_missiles
- [S23] MANPADS (Stinger, Igla, Starstreak, Piorun, Mistral, RBS 70): https://www.weaponspecs.com/articles/what-guidance-type-means-on-a-manpads-spec-sheet/ and https://www.spotrep.net/learn/manpads and https://migflug.com/afterburner/manpads-explained-shoulder-fired-missile-stinger-igla-starstreak/
- [S24] Bradley vs BMP-2 (M242, 2A42, TOW, Konkurs): https://militaryvehiclesvault.com/bradley-ifv-vs-bmp-2-comparison/ and https://www.globalmilitary.net/compare/vehicles/bmp-2-vs-m2-m3-bradley/
- [S25] Tank guns (Rh-120 L44/L55, M256, 2A46, L30, CN120, M68/L7): https://euro-sd.com/2026/01/articles/exclusive/48609/tank-guns-the-path-beyond-120-mm/ and https://en.wikipedia.org/wiki/Rheinmetall_L44
- [S26] Optics (Aimpoint, EOTech, Trijicon ACOG/MRO/RMR, G33): https://superiortac.com/product-category/red-dots/ and https://vallomagazine.com/aimpoint-and-the-best-firearm-optic-brands-compared/ and https://www.pewpewtactical.com/red-dot-sights/
- [S27] Vortex Razor HD Gen II 1–6 LPVO: https://coldboremiracle.com/2026/02/08/vortex-optics-razor-hd-gen-ii-1-6-lpvo/
- [S28] Long-range scopes (Leupold Mark 5HD, Schmidt & Bender PM II): https://www.leupold.com/media/Patents.pdf (Mark 5HD model list only) and scope-comparison summary via search results for Schmidt & Bender PM II / Leupold Mark 5HD — see Unverified note for VCOG/ATACR; PM II identity is additionally supported by [S10] (L115A3 optic).
- [S29] Night vision / thermal / laser (PVS-14, PAS-13, PEQ-15, ENVG-B): https://www.vantaxnv.com/blogs/blog/blog-types-of-military-night-vision-equipment
- [S30] Foregrips, bipods, flash hiders (Harris, Magpul AFG/RVG, Grip Pod, SureFire SF3P listings): https://gunpartpicker.net/guides/seal-recce-rifle-clone-build and https://shopblackrifle.com/parts/rail-sections/?page=4
- [S31] SureFire SOCOM suppressors: https://www.surefire.com/news/?p=surefire-socom-suppressors-the-pros-choice

*Note on [S21] and [S28]: the first URL in [S21] returned a Wikipedia page whose
listed URL in search results did not match its title in the tool output; the
MANPATS content relied on is the list at the Wikipedia MANPATS article and the
Cryptome anti-tank table. The Leupold PDF in [S28] confirms Mark 5HD model names
only, not performance claims. Both are flagged here rather than silently cited
as stronger evidence than they are.*

---

*End of catalog. Next steps for the parent agent: confirm the proposed slot /
origin-gating rules, decide whether generic-type rows stay generic or get named
models in a second pass, and hand the IDs in this file to the units-catalog
research so each real-world unit names its §2 weapon correctly.*
