# Technology & economy

Two currencies, deliberately separated:

- **Materials** — in-game only. Earned and spent during a game; resets every
  game.
- **Gold** — meta currency. Never collected during a game; awarded after a
  game based on performance; spent on technology outside a game.

## Technology tree

**Locked decisions:**

- The tech tree covers **loadouts** (weapons/armour for infantry and
  vehicles), **units**, and **buildings**.
- It is a Civ-style **prerequisite tree**: techs connected by prerequisite
  lines, purchasable only after their prerequisites are unlocked, with
  progression logically and realistically grounded.
- **No tiers.** Layout is by prerequisite depth only. (Tiers were removed
  2026-12-21; gating is research + cost, never origin or tier.)
- **One unlock per tech.** Unlocks were deliberately broken up (17 → 41 → 64
  → 62 after removals) so every tech unlocks exactly one unit, building,
  weapon, or attachment.
- **62 techs** in the current tree (after the 2026-12-22 balance pass).
- Technology is accessible **only from the Faction Editor**.

### Starting state

- Only **Rifleman, Recon Scout, and Anti-Tank Gunner** start unlocked, each
  with **exactly one starting weapon** (M4 / M4 / AT4) and **no attachments**.
- Every other unit, every non-starting weapon, and **all attachments** sit
  behind a paid tech.
- **Barracks is in the starting Combined Arms Doctrine** (2026-12-22), so a
  new faction can always recruit its starting units. Vehicle Factory,
  Airfield, Radar, and Fortification stay gated, and construction enforces
  those gates.
- The generic "suppressed carbine" was replaced by a real, specific gun: the
  **AAC Honey Badger**.
- Removed and not to be re-added: the **Mobility Kits** tech (Active
  Protection now requires only Cage Armour).

### Tech pricing (draft)

After the balance pass, draft bands:

| Band | Draft price |
| --- | --- |
| Minor attachments | 30–50 Gold |
| Basic unit/building techs | 80–95 Gold |
| Advanced attachments | ≤ 130 Gold |

Design intent (locked): a **basic tech costs about a winner's take** from one
game; advanced techs require **saving across games**. Aircraft-attachment
prerequisites require the aircraft line; rifle attachments are not locked to
a single rifle line.

## Gold — the meta currency

**Locked decisions:**

- Gold is **not collected during a game** and is awarded **after** a game.
- **Performance-based**, not winner-only: placement, territory,
  destruction, and special-building capture all contribute. (This superseded
  a flat winner-only reward; losers earn something, the winner earns most.)
- **New factions start at 0 Gold.**
- The Game Results screen shows the per-player breakdown (placement /
  territory / destruction / special buildings), totals, and balances. It has
  **no "How Gold is earned" formula section** — removed at the designer's
  direction; do not re-add.

**Draft formula** (proposed and implemented in the mockup; the specific
numbers were never explicitly approved, and the balance pass then rescaled
it):

- Placement: 50 / 30 / 15 / 5 (1st–4th).
- Territory: 1 per 2 peak hexes, capped at 25.
- Destruction: 1 per 100 Materials destroyed, capped at 30.
- Special-building capture: 5 each, once per building per player.

Balance-pass adjustments (draft): the formula is **scaled by player count and
map size**; territory uses a **peak/final average** (anti-farming); the
destruction cap was lowered; a **concession placement** was added. Under the
rescaled draft, a winner takes about **+88 Gold** — matching the 80–95 basic
tech band.

**Open:** whether a player eliminated by HQ capture (or who concedes) is
paid at that point or at game end;
final formula numbers. See
[13](13-open-questions.md#gold-payment-timing-and-formula).

## Materials — the in-game currency

**Locked:**

- Materials are earned per turn during a game and spent on recruiting squads
  and constructing buildings.
- **Materials reset every game.** Nothing carries over.
- Recruitment is **unlimited, limited only by economy** (and the per-turn /
  per-hex limits in [06](06-strategic-layer.md#recruitment)).
- Income sources include region bonuses and supply lines
  ([02](02-worlds-regions-persistence.md#region-bonuses-and-supply-lines))
  and buildings such as the Supply Depot (draft: 150 cost, +25/turn, maximum
  two per player).

**Locked (2026-12-23):** there is **unit upkeep of 5% of unit cost**.
Working assumption, not designer-confirmed: upkeep is charged per turn in
Materials. Cadence/currency detail beyond the 5% figure is
[open](13-open-questions.md#unit-upkeep-detail).
