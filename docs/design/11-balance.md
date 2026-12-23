# Balance state

**All numbers are draft.** Balance so far is a **static audit** (2026-12-21)
and a **balance pass** applying its recommendations plus additional flagged
fixes (2026-12-22), directed by the designer. There has been **no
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

- Minimum range; half cover penalty; **no firing after moving**; mortar
  output capped below artillery.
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

- Anti-air is defined (draft examples: IFV 25mm, Hydra cannon, AMRAAM).
- **Damage-vs-type** (infantry / armour / air) is stated on every weapon.
- **Air units cannot capture or hold hexes.**

## Other pass changes (draft)

- Recon squad cost 3 (was 2, which allowed six under the cap); **IFV carries
  3 infantry**; Javelin / Anti-Armour Specialist toned down; Special Forces
  Operator made worth its cost (+3% inherent accuracy, detection, cheaper);
  drone sensor pod unarmed; Medic / Driver-Mechanic heal limits; Supply
  Depot payback (150 cost, +25/turn, max two); Fortification −15% / Mk II
  −25% stated; Gold formula scaled by player count/map size with
  peak/final-average territory, lower destruction cap, concession placement
  ([05](05-technology-economy.md#gold--the-meta-currency)).
- Barracks moved into starting technology, closing the new-faction deadlock
  (0 starting Gold but Barracks behind an 85-Gold tech).
