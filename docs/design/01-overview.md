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
   squads with Materials, fight for territory until everyone else is
   eliminated ([06](06-strategic-layer.md)).
4. **Earn Gold from the result** — performance-based, paid after the game;
   spend it on technology and go again
   ([05](05-technology-economy.md#gold--the-meta-currency)).

## Victory

**Locked:** **elimination is the only victory condition.** There is no
turn-limit/score victory and no research victory (an earlier Research Lab
building was dropped). A game ends when one player remains.

Whether there is also a hard turn limit as a safety valve, and how concession
interacts with elimination, is [open](13-open-questions.md#game-structure) —
the draft Gold formula already assumes a concession placement exists
([05](05-technology-economy.md#gold--the-meta-currency)).

## Game configuration

Chosen when a game is created in a region (New Game pop-up,
[12](12-screens-flow.md#new-game-pop-up)):

| Setting | State |
| --- | --- |
| Players | Locked: 2–4, selected specifically from the factions that have joined the world — not chosen by count. If a region is held by a player, a new game in that region **must include that region's owner**. |
| Map size | Locked as a setting (Small / Medium / Large); what it means for a real region is [open](13-open-questions.md#map-size-meaning). |
| Game length | Locked as a configurable setting; exact meaning/values draft. |
| Fog of war | Locked: On/Off per game ([07](07-fog-of-war.md)). |
| Battle mode | Locked: **Fight** (tactical battles) or **Auto-Resolve**, chosen per game before it starts. |

Configuration is fixed once the game starts.
