# Strategic hex layer

## The board

**Locked / current mockup:**

- The map **fills the entire screen**, with UI laid over it at top and
  bottom. The map is **draggable to pan** (locked 2026-12-23).
- One continuous **satellite-graded tactical map per region** (graded in
  satellite style, not true satellite photography), with borders and city
  labels retained, behind **contiguous, gapless, semi-transparent hexes
  tinted by terrain type**.
- **Each hex's terrain is derived from the geography under it** — e.g. in the
  Midwest, Lake Michigan hexes are water; Milwaukee/Chicago/Peoria hexes are
  urban.
- Hex tiles have **no names or labels**. Instead, large icons show the
  building and/or squad on the hex: building pictograms and squad emblems
  ([10](10-visual-design.md)).
- **At most one building and one squad per hex.**
- Fog dims explored hexes and shrouds unexplored geography
  ([07](07-fog-of-war.md)).

### Ownership display

Ownership is shown as a **territory boundary inset inside each faction's
hexes**, in the faction's primary colour — gapless hexes share edges, so a
coloured hex border cannot work. (Supersedes an earlier border-colour
approach.)

## Starting state

**Locked (2026-12-23):** at the start of a game, **each player has only
their pre-placed HQ** — no starting squads or other buildings. HQs are
explicitly pre-placed at the **far edges of the hex map, maximising
distance from one another**.

## Buildings

Approved building list:

| Building | Notes |
| --- | --- |
| HQ | **Pre-placed** at game start at the **far edges of the hex map, maximising distance from the other HQs** (locked 2026-12-23); **indestructible**; a player can never place an HQ (no HQ option in Construction). Recruits squads. **Produces +100 Materials/turn income** (draft number; locked 2026-12-23). **Each player has one HQ in a region.** Losing your HQ means immediate elimination (see Elimination below); the game ends when only one HQ is left standing ([01](01-overview.md#victory)). |
| Barracks | In starting technology ([05](05-technology-economy.md#starting-state)). Recruits squads. |
| Vehicle Factory | Tech-gated. Required to field vehicle units. **Vehicle Factory is the correct name** (locked 2026-12-23) — there is no separate vehicle depot building; vehicle squads gate on the Vehicle Factory. |
| Airfield | Tech-gated. Required to field air units. |
| Supply Depot | Draft: 150 Materials, +25/turn, max two per player. |
| Radar | Tech-gated. Extends sight / detects concealed squads ([07](07-fog-of-war.md)). |
| Fortification | Tech-gated. Cover for defenders (draft −15% to attacker hit chance). |
| Fortification Mk II | Stronger fortification (draft −25%). |

There is **no Research Lab** (dropped; research is the between-games tech
tree, [05](05-technology-economy.md)).

### Elimination

**Locked (2026-12-23):** a player who loses their HQ is **immediately
eliminated — all of their units and buildings are removed**. The game goes
until **only one HQ is left standing** ([01](01-overview.md#victory)). The
eliminated player's hexes become unowned, and with their buildings removed
those hexes hold no building.

### Special buildings

- Special buildings are **specific, real, iconic facilities** pre-placed on
  the map — not generic resource types. Strategic resources *are* special
  buildings.
- They **cannot be built and cannot be destroyed**; they grant a bonus while
  controlled, grounded in the facility's real function (an aircraft plant
  discounts aircraft; a bullion depository boosts income, etc.).
- **Approved list (Tyler, 2026-12-23):** 45 North America facilities
  authored in `game/data/special_buildings.json` (Alaska 4, Western Canada
  4, Eastern Canada 3, Pacific Northwest 4, California/Southwest 6, Great
  Plains 4, Midwest 6, Northeast 4, Southeast 6, Mexico/Central America
  4). The U.S. Bullion Depository (Fort Knox, Kentucky) and Oak Ridge
  National Laboratory (Tennessee) are placed in the **Midwest**. The 15
  other-continent starters in `research/` are not authored yet.
- **Draft effect numbers** (normalised against region bonus ≈ +30/turn,
  supply +20/adjacent capped +40, Supply Depot +25/turn, HQ +100/turn):
  income specials **+25 Materials/turn** (Scott AFB keeps its authored
  +30); recruit discounts **−10%** (−20% for the single-unit Fort Bragg
  and Picatinny loadout discounts), saving capped at 40 Materials/turn
  (20 for Picatinny); upkeep discounts **−20%**, capped 20/turn; accuracy
  bonuses **+4% as an aura under the highest-accuracy-aura-only rule**
  (never stacks with Spotter/Forward Observer, so the designed 90%
  maximum holds — audited in `tools/audit_data.py`); damage bonuses
  **+1**; sight **+1**; Hex Move **+1** (Soto Cano: squads containing air
  units); Los Alamos and Oak Ridge **+10 Gold at game results if held at
  game end**. Fort Bragg's mechanism is the Special Forces Operator
  recruit discount. All numbers draft.
- Pictograms: the 4 original Midwest facilities keep theirs; the other 41
  use draft category pictograms (airbase/port/dam/lab/…) pending
  facility-specific art.

## Hex interaction

**Locked / current mockup:**

- Tapping an already-selected hex **with a squad** highlights every hex the
  squad could move to or attack, based on its movement value.
- Tapping an already-selected hex shows **action buttons at the bottom of
  the map** (no large detail pane, no text at the bottom — buttons only):
  - **Construction** — if the hex has no building.
  - **Destroy Building** — if it has one (never for HQ or special buildings).
  - **Recruit Squad** — if it is an HQ or Barracks hex.
  - **Inspect** — opens the Hex Details overlay: hex type, ownership,
    building with effects, squad with unit information and stats.
  Each button opens its overlay.
- **Hex action buttons never appear for enemy-controlled hexes**, except
  view-only **Inspect, which is allowed on enemy hexes** (locked
  2026-12-23), subject to fog visibility
  ([07](07-fog-of-war.md#interaction-with-play)).
- Clicking the **Materials counter** at the top opens a turn-economy
  overlay.
- **End Turn** is always at the bottom of the hex map. With fog on, ending
  the turn hands the device to the next player
  ([07](07-fog-of-war.md#pass-device-hand-off)).
- Squads can **only attack hexes containing an enemy squad**.

## Construction

- A building can be built on **any controlled hex** (subject to tech gates).
- Each player can build **at most one building per turn**.
- Construction enforces technology gates (Vehicle Factory / Airfield /
  Radar / Fortification must be researched first).
- A player whose Materials balance is **negative cannot purchase anything
  with Materials** — construction included — until the negative balance is
  paid off ([05](05-technology-economy.md#materials--the-in-game-currency)).

## Recruitment

- Squads recruit **only at HQ or Barracks hexes**, with **no per-turn
  recruitment limit** (removed M2.3; cost/occupancy/gates still apply).
- A squad can be recruited only if **all its units can be fielded** — the
  required buildings must exist (e.g. tank → Vehicle Factory, fighter →
  Airfield). Requirements are shown as bubbles on the recruitment overlay,
  not prose.
- Recruitment is **blocked when the player lacks enough Materials**, the same
  as a missing building. This includes while the player's Materials balance
  is **negative** from unpaid upkeep: no Materials purchases until the
  negative balance is paid off
  ([05](05-technology-economy.md#materials--the-in-game-currency)).
- A squad **cannot be recruited on a hex that already has a squad** — the
  existing squad must move first.
- Recruitment is otherwise unlimited: limited only by economy and the
  per-turn limits above.

## Disbanding squads

**Locked (2026-12-23): a player can disband their squads**, stopping the
squad's per-turn upkeep from accumulating further. This is the relief valve
for a negative Materials balance from unpaid upkeep, which blocks all
Materials purchases until paid off
([05](05-technology-economy.md#materials--the-in-game-currency)).
Disbanding refunds nothing and has no timing restrictions; it simply
removes the squad and stops its upkeep.

## Squad movement on the hex map

**Locked:**

- A squad's hex movement is the **lowest Hex Move value among the units in
  the squad** — the squad moves at the speed of its slowest unit.
- **Transport exception:** units that can be transported by a transport unit
  in the squad are not considered in that calculation.
- Draft: an **IFV carries 3 infantry** (transport capacity was capped in the
  balance pass).
- Terrain affects movement cost (draft example: forest costs 2, or 1 with
  the Pathfinder skill).
- **Air units cannot capture or hold hexes.**
- Movement into fog can reveal a hidden enemy squad and stop with a Contact
  prompt ([07](07-fog-of-war.md)).

**Hex capture (locked 2026-12-23): a hex is captured when a non-air unit
moves into it.** Air units cannot capture or hold hexes (above).
First-player advantage / turn-order compensation remains
[open](13-open-questions.md#game-structure).

## M1 implementation defaults (draft, 2026-12-23 — Tyler to tune)

Implemented in M1 with these flagged defaults where the design was
silent: starting Materials **500** (mockup figure); map sizes Small
14×9 / Medium 20×11 / Large 28×17 hexes (quadrupled, then doubled in area, 2026-12-23,
Tyler M1 feedback); hex income **10 Materials/turn
per controlled hex, 25 for urban** (inferred from the mockup Turn
Economy line "City hexes (2) + controlled hexes (10) +150"); the **HQ
enables infantry recruitment** (otherwise turn 1 deadlocks — the only
controlled hex holds the HQ, so no Barracks can be built and no squad
recruited to capture one); income/upkeep settle at **end of turn**;
special buildings placed on the land hex nearest each facility's
authored approximate map position; a draft **Concede** action in the
Turn Economy overlay (concession/turn limit remain open); combat
resolution is a draft force-value model pending M2/M3. Numbers live in
`game/data/game_rules.json`.

M2.3: recruiting and End Turn ask for confirmation; recruitment screen can view each squad's units/loadouts/cost/upkeep before recruiting; a winning attack captures every hex travelled through to the attacked hex, like normal movement (air-only squads still cannot capture).
