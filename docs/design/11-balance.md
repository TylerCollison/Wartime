# Balance state

**All numbers are draft.** Balance so far is a **static audit** (2026-12-21),
a **balance pass** applying its recommendations plus additional flagged
fixes (2026-12-22), and the **M2.1 simulation-driven rebalance**
(2026-12-24, below), all directed by the designer. There has been **no
playtesting** yet; expect tuning.

The audit found the skeleton sound — upkeep around 5% of recruit cost
(confirmed 2026-12-23 at 5% of unit cost per turn in Materials, with a
negative balance blocking Materials purchases until paid off and disbanding
squads as the relief valve;
[05](05-technology-economy.md#materials--the-in-game-currency)), squad
cost tracking Materials, performance-based Gold — and flagged the issues the
pass then addressed. This document records the resulting state and the
principles behind it, so future tuning keeps the intent.

## Principles

- **Flat, legible modifiers** over conditional ones
  ([04](04-squads-units-loadouts.md#flat-modifiers-not-conditional-ones)).
- **No free upgrades:** every choice costs something — a stat tradeoff,
  Materials, upkeep, or squad cost.
- **No hard caps where balance can do the job** (accuracy, below).
- **Advantage does not stack without bound** (region/supply caps,
  [02](02-worlds-regions-persistence.md#region-bonuses-and-supply-lines)).

## Attachment tradeoffs

- **Every attachment has a stat tradeoff** — a benefit paired with a cost in
  another stat — plus a **Materials cost** (sometimes upkeep).
- Previously dominated options were differentiated (e.g. Bipod / Foregrip /
  Laser; Ballistic Computer vs Rangefinder; Stabilizer vs Tracker; Hellfire
  vs Hydra; Excalibur; AK-74M vs M4; IFV TOW vs Bushmaster).

## Loadout costs

- M2.4 audit: every component delta (weapon/armour/skill/attachment,
  all units) verified against data; blank-entry default resolution
  was the bug (see [04](04-squads-units-loadouts.md#loadouts)).
  Default Rifleman (M4 + Light) is 160 Materials / 8 upkeep, not the
  180/9 bare base the catalog used to show.

- Attachments, armour, and skill choices all **cost Materials** (some also
  upkeep), folded into loadout and squad totals. Before the pass they were
  free once the tech was bought, which made strictly-better options strictly
  dominant.
- Example-faction consistency: example factions' owned techs and balances
  were made consistent with their win/loss records (the example faction owns
  19 of 62 techs at that stage (tree since grown to 68 with armour techs, 2026-12-23) against an 18W–11L record).

## Accuracy: no cap, 90% maximum by design

- **There is no accuracy cap.** Instead, weapons, attachments, and base
  stats are balanced so that **90% is the maximum achievable accuracy**.
- Only the **highest accuracy aura** applies (auras do not stack with each
  other).
- **Fighter fix (2026-12-22):** an independent check found the Fighter with
  AIM-120 stacking to **92% vs ground targets** (71% base + Targeting Pod 6
  + Datalink 3 + CAS Specialist 6 + Spotter 6); the original audit had
  checked Fighter vs air only. The designer chose "fix all three" flagged
  items, and it was applied: **Fighter AIM-120 accuracy split 71% vs air /
  69% vs ground**, restoring the **90% maximum by design**. The same fix
  removed an explanatory paragraph that had crept into the Tactical Battle
  screen ([10](10-visual-design.md#functional-only-ui-text)) and added the
  Stabilizer indirect-fire carve-out
  ([08](08-tactical-battles-deployment.md#tactical-battle)).
- Lesson recorded for implementation: audit accuracy stacks across **every
  target type**, not just the obvious one
  ([implementation plan](../implementation-plan.md#testing-and-balance-simulation)).

## Indirect fire

- Minimum range; half cover penalty; **no firing after moving**; **opening
  shot** in round 1 before direct fire / shorter-ranged attackers close
  (M2.1); mortar output capped below artillery.
- Stabilizer's "no penalty for firing after moving" explicitly does **not**
  override the indirect-fire ban.

## Region bonuses and supply

- Region bonuses normalised to about **+30 Materials/turn expected value**
  each, so no region is strictly better to hold.
- Supply **+20 per adjacent held region, capped +40**; region + supply
  combined **capped +50**.
- Special-building effects quantified (draft).

## Tech pricing

Draft bands: minor attachments 30–50 Gold; advanced attachments ≤ 130;
basic unit/building techs 80–95 (≈ a winner's ~+88 take). Advanced techs
require saving across games. See
[05](05-technology-economy.md#tech-pricing-draft).

## Anti-air and damage-vs-type

- Anti-air is defined (IFV 25mm, FIM-92 Stinger, Hydra cannon, AMRAAM).
- **Damage-vs-type** (infantry / armour / air) is stated on every weapon.
- Ground direct-fire weapons without authored air damage target air at
  **−50% accuracy, damage vs air capped at 2** (M2.2); indirect fire
  cannot target air.
- **Air units cannot capture or hold hexes.**

## M2.1 rebalance (2026-12-24)

Tyler approved the recommended package plus a new initially-unlocked
**Anti-Air Gunner** (FIM-92 Stinger, air-only). Applied exactly, then
simulations reran (balance harness, 200 seeded runs per matchup, open
ground); targets badly missed triggered the allowed smaller second
pass. Upkeep set to ~5% of new costs (Apache 40, Fighter 46, Mortarman
12, Artillery 22, SF 12, Tank 37, Anti-Tank Gunner 12, Recon Scout 9,
Anti-Air Gunner 12).

Package: Apache HP 12→10, cost 700→800; Fighter 820→920; fortification
cover −15→−10, Mk II −25→−18, cover cap 30→25; M252 accuracy 58→64,
M109 howitzer 56→62, Mortarman 260→230, Artillery 480→430, indirect
opening shot; Honey Badger damage vs infantry 4→5 (accuracy 65→70
**not applied**: it stacks to 95% — 70+3 inherent+12 attachments+4
Marksman+6 Spotter — over the 90% designed maximum, so 65 stands);
SF HP 10→12, cost 260→240; Tank 650→730, squad cost 8→9; Anti-Tank
Gunner 220→240, Recon Scout 160→175. IFV/Drone unchanged.

First rerun missed targets (equal rifles attacker 31% open vs 40–45%
target, 13% vs fortification vs 20–30%; SF x3 7% vs rifles x4; Apache
9% / Fighter 2% vs rifles x4 — ground fire crushed air; AA x3 98–100%
vs air), so the second pass changed: ground-vs-air penalty −25%→**−35%**
(cap 2 unchanged); break-off defender 45%→**40%**, fortified defender
60%→**50%** (attacker 50% unchanged); Honey Badger range 4→**5**;
Stinger finalised at **dmg 4 vs air, rng 5, acc 62%** (draft was
7/6/68). Anti-Air Gunner: HP 8, Hex Move 3, Battle Move 4, squad cost
3, 240 Materials, upkeep 12, Barracks, starting unit with the Stinger
as its one starting weapon, Sight/Warhead attachments, skills
Interceptor/Scout/Medic/Marksman, infantry armour options.

Before → after (attacker win %, harness squads): Apache vs rifles x4
100→24, Fighter vs rifles x4 100→9, Apache vs IFV+rifles 86→64,
Fighter vs IFV+rifles 23→9; AA x3 vs Apache —→82, vs Fighter —→100
(dedicated AA hard-counters the Fighter, whose ground damage is weak;
flagged, not tuned further), rifles+AA vs Apache —→86; SF x3 vs
rifles x4 0→71; mortars x2 vs rifles x4 5→18, artillery vs rifles x4
2→17 (improved, still support); tank vs rifles x4 99→99, vs IFV+rifles
84→84; equal rifles mirror 31→45 open, fortified (cover 10) ~5→21.
Maximum achievable accuracy remains 90% by design (audit, including
derived ground-vs-air stacks).

## Other pass changes (draft)

- Recon squad cost 3 (was 2, which allowed six under the cap); **IFV carries
  3 infantry**; Javelin / Anti-Armour Specialist toned down; Special Forces
  Operator made worth its cost (+3% inherent accuracy, detection, cheaper);
  drone sensor pod unarmed; Medic / Driver-Mechanic heal limits; Supply
  Depot payback (150 cost, +25/turn, max two); Fortification −15% / Mk II
  −25% stated (M2.1: −10% / −18%); Gold formula scaled by player count/map size with
  peak/final-average territory, lower destruction cap, concession placement
  ([05](05-technology-economy.md#gold--the-meta-currency)).
- Barracks moved into starting technology, closing the new-faction deadlock
  (0 starting Gold but Barracks behind an 85-Gold tech).

## M2.2 aircraft-vs-rifles tuning (2026-12-24)

Tyler: M2.1 aircraft vs rifles was overcorrected (Apache 24%, Fighter
9% vs rifles x4). Parameter search over ground-vs-air penalty/cap and
Fighter HP/Stinger values (300 runs per candidate, 1000 for finalists):
penalty −35%→**−50%** (cap 2 unchanged) and Fighter HP 10→**12** was
the smallest set hitting the targets; cap 1 and Stinger/AAM changes
overshot or broke other matchups. After (1000 seeded runs, open):
Apache vs rifles x4 24→**68**, Fighter vs rifles x4 9→**67**, Apache
vs rifles+AA **24**, Fighter vs rifles+AA **11**, AA x3 vs Apache
**85**, vs Fighter **99** (dedicated AA still hard-counters the
Fighter — its ground damage is weak; flagged), Fighter vs IFV+rifles
**15**, Apache vs IFV+rifles **74**, Apache vs tank/artillery/mortars
still 100. Equal-rifles mirror/fortified and SF/indirect unchanged
(ground-vs-ground numbers untouched). Maximum accuracy remains 90%.
