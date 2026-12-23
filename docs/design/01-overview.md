# Overview

## What Wartime is

**Locked decisions:**

- Modern-military, turn-based strategy. 2D top-down, touch-first, playable on
  phone, tablet, and PC.
- A Civilization-style **strategic layer**: a hex map of a real-world region
  where players expand, build, recruit squads, and manoeuvre.
- An XCOM-like **tactical layer**: when squads fight, the battle is resolved
  either as a turn-based tactical battle or by an auto-resolve simulation
  (see [08](08-tactical-battles-deployment.md) and
  [09](09-auto-resolve.md)).
- Digital board game feel: legible state, flat readable modifiers, numbers on
  the board rather than hidden systems.
- **2–4 players, hotseat only. No AI** — there is no computer opponent, ever.
  Every faction in a game is driven by a person sharing the device.
- Built in **Godot**, targeting **Windows and Android**, with ultra-light
  system requirements.
- Light, realistic RPG elements at the unit level: each unit carries one
  specific real-world weapon (M4 vs AK-74M is a real choice, not a skin) plus
  one special-training skill. See [04](04-squads-units-loadouts.md).

## Core loop

1. **Between games** — customise your faction: design squads, set each unit's
   loadout, spend Gold on technology
   ([03](03-factions.md), [04](04-squads-units-loadouts.md),
   [05](05-technology-economy.md)).
2. **Pick a world and a region** — worlds persist; regional ownership carries
   between games ([02](02-worlds-regions-persistence.md)).
3. **Play a regional game** — expand across the hex map, build, recruit
   squads with Materials, and fight for territory and the other players'
   HQs ([06](06-strategic-layer.md)).
4. **Earn Gold from the result** — performance-based, paid at elimination
   or at game end, whichever comes first; spend it on technology and go
   again
   ([05](05-technology-economy.md#gold--the-meta-currency)).

## Victory

**Locked (2026-12-23):** **victory is achieved when one player captures the
other player's HQ.** A player who loses their HQ is **immediately
eliminated — all of their units and buildings are removed** — and the game
goes until **only one HQ is left standing**; that player wins. This covers
3–4 player games the same way: each HQ capture eliminates that player, and
play continues until a single HQ remains. There is no turn-limit/score
victory and no research victory (an earlier Research Lab building was
dropped).

Whether there is also a hard turn limit as a safety valve, and how
concession works, is [open](13-open-questions.md#game-structure) — the
draft Gold formula already assumes a concession placement exists
([05](05-technology-economy.md#gold--the-meta-currency)). Gold payout
timing is locked (2026-12-23): **a player's Gold is paid at their
elimination or when the game ends, whichever comes first**
([05](05-technology-economy.md#gold--the-meta-currency)).

## Game configuration

Chosen when a game is created in a region (New Game pop-up,
[12](12-screens-flow.md#new-game-pop-up)):

| Setting | State |
| --- | --- |
| Players | Locked: 2–4, selected specifically from the factions that have joined the world — not chosen by count. If a region is held by a player, a new game in that region **must include that region's owner**. |
| Map size | Locked (2026-12-23): Small / Medium / Large controls **coarser/finer hex detail over the same region** — the region does not change, only the hex granularity. |
| Fog of war | Locked: On/Off per game ([07](07-fog-of-war.md)). |
| Battle mode | Locked: **Fight** (tactical battles) or **Auto-Resolve**, chosen per game before it starts. |

There is **no game-length setting** (locked 2026-12-23) — map size is the
only scale setting. Configuration is fixed once the game starts.
