# Fog of war

Fog of war is a per-game On/Off setting ([01](01-overview.md#game-configuration)).

**Status:** the mechanics below were implemented in the mockup on 2026-12-19
as a builder draft for the designer to react to. **The structure is the
design; the specific sight numbers are draft and not locked.**

## Visibility states

Per player, every hex is one of:

- **Visible** — currently in sight of the player's squads/buildings; shown
  fully, including enemy squads.
- **Explored** — seen before, not currently visible; dimmed, showing
  last-seen state, with a "?" ghost for a last-seen enemy squad.
- **Unexplored** — never seen; geography shrouded.

Each player has their own fog state. Ending a turn swaps to the next
player's fog and Materials.

## Sight ranges (draft)

| Source | Draft sight |
| --- | --- |
| Squad | 2 hexes |
| Recon / drone squad | 3 hexes |
| Building | 1 hex |
| HQ | 2 hexes |
| Radar | 4 hexes |
| Hills | +1 sight from a hill hex |

Modifiers exist in skills (draft: Scout gives its squad +1 hex-map sight).

## Concealment

- Enemy squads in **forest or urban** hexes are **concealed** until an
  adjacent squad, a drone, or Radar detects them (draft rule; Scout skill
  detects concealed squads within 2 hexes, draft).

## Interaction with play

- **Movement reveals** hexes as a squad moves, and **stops with a Contact
  prompt** when it runs into a hidden enemy squad.
- Inspect and hex actions **respect visibility** — you cannot inspect what
  you cannot see beyond the explored/last-seen state. Within that,
  **inspection of enemy hexes is allowed** (locked 2026-12-23).
- A sight-range reference is available in-game (via the region chip in the
  mockup). There is **no fog legend on the hex map** and no explanatory text
  on the pass-device screen
  ([10](10-visual-design.md#functional-only-ui-text)).

## Pass-device hand-off

Hotseat with fog means the device changes hands each turn. **End Turn**
brings up a pass-device screen so the next player does not see the previous
player's view; confirming swaps to the next player's fog state and
Materials.

## Fog Off

With fog off, the **full board is shown** to everyone — open-map play.
The pass-device screen still shows at every turn change (Tyler M2.3).

M2.3: the next-player (pass-device) pop-up shows at every turn change whether fog of war is on or off.
