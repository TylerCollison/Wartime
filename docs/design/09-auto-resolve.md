# Auto-resolve simulation design

**Status: approved by the designer on 2026-12-21; implemented in M2
(2026-12-23); M2.1 rebalance 2026-12-24** — effective-stats engine,
seeded round-by-round simulation, ~500-run Monte Carlo projection in
the confirmation pop-up, balance harness (`--balance`). Fight mode
resolves through the same simulation after Deployment until M3
tactical battle. All numbers below are **draft**, for playtesting to
tune. Cover stacking cap implemented at 25% (draft, in
`game_rules.json`).

Applies to games in **Auto-Resolve** battle mode, and as the projection
engine behind the attack confirmation.

## Principle

Auto-resolve is an **abstract round-by-round simulation using the same
effective loadout stats** as tactical battles — not force-value outcome
bands. If a loadout choice matters in Fight mode, it matters here, the same
way.

## The simulation

Each round:

1. **Firing order is by range** — longer-range units fire first. Outranged
   short-range units spend round 1 **closing**, using their Battle Move.
   **Indirect-fire units take an opening shot in round 1** before any
   direct fire or closing (M2.1), if the target is inside their range
   and outside their minimum range.
2. **Targeting:** each unit targets the enemy it deals the **most expected
   damage** to. Damage is split by target type (infantry / armour / air).
   Ground direct-fire weapons without authored air damage can target air
   at **−50% accuracy, damage vs air capped at 2**; authored anti-air
   weapons keep their values; indirect fire cannot target air (M2.1).
3. **Hit chance** = accuracy modified by the defender's hex cover (below).
4. **Conditional effects translate directly** from their written rules:
   smoke blocks targeting for a round; APS/flares negate the first
   applicable hit; Medic heals instead of firing; auras and skills apply as
   written.

### Hit chance

Draft cover modifiers to attacker hit chance, by defender's hex:

| Defender position | Draft modifier |
| --- | --- |
| Forest | −10% |
| Urban | −15% |
| Hills | −5% |
| Fortification | −10% |
| Fortification Mk II | −18% |

- Cover modifiers **stack, capped at 25%** (draft).
- **Indirect fire ignores half** the cover penalty.
- Accuracy itself is balanced so the maximum achievable stack is 90%, with
  no hard cap ([11](11-balance.md#accuracy-no-cap-90-maximum-by-design)).

## Break-off and outcomes

- A squad that loses its break-off share of starting value withdraws:
  **attacker 50%, defender 40%** (M2.1 second pass; package was 50%/45%).
  The attacker withdraws back to its origin hex; the defender to an
  adjacent enterable hex, or it is **destroyed if none exists**.
- A **fortified defender holds to 50%** loss before withdrawing (M2.1;
  package was 60%).
- **Survivors keep their remaining HP** on the hex map; dead units are
  removed from the squad.
- **Attacker wins** = defender gone or withdrawn, and the attacker advances
  into the hex.
- **Defender holds** = attacker stays on its hex.
- **Both wiped in the same round = defender holds.**

## Force value and projection

- **Force value** = loadout-adjusted Materials value of the squad, scaled by
  current HP fraction, with the defender's terrain/fortification bonus
  folded in. It is displayed as **just a number** — no explanatory text.
- Before an auto-resolve attack, a **confirmation pop-up** states your force
  value, the enemy force value, and the **projected outcome**, and asks for
  confirmation to proceed.
- The projection is a **Monte Carlo estimate: ~500 simulation runs**,
  showing the **median outcome, win chance, and expected losses on each
  side**.
- The actual attack is **one real run** of the simulation, so the result can
  differ from the projection. That variance is intended.

## Implementation notes

The simulation must be deterministic given a seed (seeded RNG) so results
are reproducible and testable, and the same code should power the headless
balance-simulation harness — see
[implementation plan](../implementation-plan.md#testing-and-balance-simulation).
