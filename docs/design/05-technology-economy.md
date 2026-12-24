# Technology & economy

Two currencies, deliberately separated:

- **Materials** — in-game only. Earned and spent during a game; resets every
  game.
- **Gold** — meta currency. Never collected during a game; awarded based
  on performance, paid at a player's elimination or at game end, whichever
  comes first; spent on technology outside a game.

## Technology tree

**Locked decisions:**

- The tech tree covers **loadouts** (weapons/armour for infantry and
  vehicles), **units**, and **buildings**.
- It is a Civ-style **prerequisite tree**: techs connected by prerequisite
  lines, purchasable only after their prerequisites are unlocked, with
  progression logically and realistically grounded.
- **No tiers.** Layout follows the mockup's staged columns (0–4):
  prerequisites are never in a later column, but columns are not strict
  prerequisite depth (e.g. the building techs sit in column 2 off the
  doctrine, and GBU-12 shares column 4 with its Fast Jets prerequisite).
  (Tiers were removed 2026-12-21; gating is research + cost, never
  origin or tier.)
- **One unlock per tech.** Unlocks were deliberately broken up (17 → 41 → 64
  → 62 after removals) so every tech unlocks exactly one unit, building,
  weapon, attachment, or armour option.
- **68 techs** in the current tree (62 after the 2026-12-22 balance pass,
  plus 6 armour techs added 2026-12-23, below).
- Technology is accessible **only from the Faction Editor**.
- **Audited against the mockup 2026-12-23:** the implemented tree
  matches the mockup's 62 techs exactly (name, category, cost,
  prerequisites, column, text, image) and every unit/weapon/attachment/
  building gate matches the mockup; the only additions are the 6 armour
  techs above. `tools/audit_data.py` now asserts this fidelity plus
  reachability from the doctrine, one unlock per tech, and gating
  coverage on every run. One presentation fix from the audit: locked
  armour cards in Loadouts now show the same "Locked — buy … (… Gold)"
  note as locked weapons/attachments, and the Technology
  screen's "TIER 1–4" column labels were removed (tier labels
  removed 2026-12-21). The mockup era-bar text was restored by the
  audit, then removed again 2026-12-23 per Tyler (M1.2 feedback):
  no era/tier labels on the Technology screen.

### Starting state

- Only **Rifleman, Recon Scout, Anti-Tank Gunner, and Anti-Air Gunner**
  start unlocked (Anti-Air Gunner added Tyler 2026-12-24), each with
  **exactly one starting weapon** (M4 / M4 / AT4 / FIM-92 Stinger) and
  **no attachments**. The starting Combined Arms Doctrine unlocks all
  four units, their starting weapons, and the Barracks.
- Every other unit, every non-starting weapon, and **all attachments** sit
  behind a paid tech.
- **Armour is locked behind techs** (locked 2026-12-23): the light/standard
  tier of each category (infantry Light, vehicle Standard armour, aircraft
  Standard fit) is starting; the medium and heavy tiers each sit behind one
  paid tech — Medium Body Armour (40 Gold, from Combined Arms Doctrine) →
  Heavy Body Armour (70); Vehicle Up-Armouring (50, from Vehicle Factory) →
  Heavy Vehicle Armour (90); Aircraft Countermeasures Fit (50, from
  Airfield) → Armoured Aircraft Fit (90). Costs draft. Skills remain
  ungated. Locked armour shows disabled in Loadouts with its tech and Gold
  cost, like locked attachments.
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
| Minor attachments / medium armour | 30–50 Gold |
| Heavy armour | 70–90 Gold |
| Basic unit/building techs | 80–95 Gold |
| Advanced attachments | ≤ 130 Gold |
| Advanced units | 180–260 Gold (accepted 2026-12-23) |

Design intent (locked): a **basic tech costs about a winner's take** from one
game; advanced techs require **saving across games**. Aircraft-attachment
prerequisites require the aircraft line; rifle attachments are not locked to
a single rifle line.

## Gold — the meta currency

**Locked decisions:**

- Gold is **not collected during a game**. **Payout timing (locked
  2026-12-23): a player's Gold is paid at their elimination or when the
  game ends, whichever comes first.**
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

**Open:** final formula numbers. See
[13](13-open-questions.md#gold-formula).

## Materials — the in-game currency

**Locked:**

- Materials are earned per turn during a game and spent on recruiting squads
  and constructing buildings.
- **Materials reset every game.** Nothing carries over.
- Recruitment is **unlimited, limited only by economy** (and the per-turn /
  per-hex limits in [06](06-strategic-layer.md#recruitment)).
- Income sources include the **HQ itself: +100 Materials/turn** (draft
  number; locked 2026-12-23 that the HQ produces income — each player has
  one HQ in a region, [06](06-strategic-layer.md#buildings)), region bonuses
  and supply lines
  ([02](02-worlds-regions-persistence.md#region-bonuses-and-supply-lines))
  and buildings such as the Supply Depot (draft: 150 cost, +25/turn, maximum
  two per player).

**Locked (2026-12-23): unit upkeep is 5% of unit cost, charged per turn
in Materials.** If a player cannot pay, they **accumulate a negative
Materials balance**, and **while the balance is negative they cannot
purchase anything with Materials until the negative balance is paid off**.
To help with this, a player **can disband squads to stop accumulating
their upkeep cost** ([06](06-strategic-layer.md#disbanding-squads)).
Disbanding refunds nothing and has no timing restrictions.
