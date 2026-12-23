# Worlds, regions & persistence

## Persistent worlds

**Locked decisions:**

- There can be **multiple persistent worlds** on one device. A world is
  always **the full world** — there is no map-scope choice when creating one.
- A world is divided into **real-world regions** (several per continent,
  divided by geographic features). A game is played in one region; winning it
  flips that region's ownership on the world map.
- **What persists between games:** regional ownership, and each faction's
  technology/unlocks, Gold, squads, and loadouts.
- **What resets each regional game:** units and buildings on the hex map, and
  Materials ([05](05-technology-economy.md)).
- **Unit veterans were removed entirely** (2026-12-08). Nothing about an
  individual unit's battlefield history carries between games.
- The World screen shows a summary of **all players' stats in that world**,
  not a single-player summary. **Gold is excluded** from world summaries — it
  is a faction stat, not a world stat.
- Joining a world: "Add Faction" on the World screen lets a player select a
  faction on the device to play as in that world, with a confirmation step
  before adding (to prevent accidental adds).
- **Region owner lock-in:** if a region is held by a player, a new game in
  that region must include that region's owner. You cannot quietly take
  someone's region in a game they are not in.
- Game setup is reachable only from the World screen; the region is selected
  from the map only, with no list. A selected region shows its info plus
  Continue Game if a game is in progress there, otherwise Start New Game.

## Regions (draft)

North America is the first fully worked continent, with **10 draft regions**
(boundaries draft; final boundaries not drawn):

Alaska · Western Canada · Eastern Canada · Pacific Northwest ·
California/Southwest · Great Plains · Midwest · Northeast · Southeast ·
Mexico/Central America.

**Map size (locked 2026-12-23):** Small / Medium / Large is a per-game
setting that controls **coarser/finer hex detail over the same region** —
not a smaller or larger slice of it. There is no separate game-length
setting ([01](01-overview.md#game-configuration)).

The 45 verified North America special buildings across these 10 regions
were **approved by Tyler 2026-12-23** and are authored in game data, with
Fort Knox (Kentucky) and Oak Ridge (Tennessee) placed in the Midwest —
see [06](06-strategic-layer.md#special-buildings). The 15 starter
examples across other continents (South America, Europe, Africa, Asia,
Oceania) in `research/` are not authored yet; Itaipu/Suez placement
remains [open](13-open-questions.md#special-building-region-placements).

## Region bonuses and supply lines

**Locked mechanics; numbers draft** (normalised in the 2026-12-22 balance
pass, [11](11-balance.md)):

- Controlling a region grants a **region-specific special bonus** in each
  game in that world while you control it.
- **Supply lines:** controlling connected regions provides a Materials bonus
  when playing a game in an adjacent region.
- Draft values after the balance pass: region bonuses normalised to about
  **+30 Materials/turn expected value** each; supply **+20 per adjacent held
  region, capped at +40**; region + supply combined **capped at +50**. The
  caps exist so a region holder's advantage does not stack without bound.

## Cross-device transfer (LAN)

**Locked decisions:**

- Factions and worlds transfer **over the local network between game
  instances** (decided 2026-12-08, superseding portable save-file
  export/import).
- **No account, no server.** Nothing leaves the local network.
- **No file import/export.** LAN transfer is the only route.
- Placement in the UI: faction transfer lives on the Factions screen
  ("Receive Faction"); world transfer lives on the Worlds screen (receive
  button there, not on the individual World screen). See
  [12](12-screens-flow.md).
- Purpose: a faction customised on one device can be brought to hotseat play
  on another; a world can move to the device the group is playing on.
- **Identity and collision rule (locked 2026-12-23):** every faction and
  every world carries a **UUID** (chosen to make ID collisions between
  independently created factions/worlds unlikely). Receiving a transferred
  faction or world whose UUID matches one already on the device **replaces
  the existing copy** — no merge, no duplicate. A transfer with a new UUID
  simply adds the faction/world alongside the existing ones.

The transfer protocol itself is an implementation choice — see
[implementation plan](../implementation-plan.md#lan-transfer).
