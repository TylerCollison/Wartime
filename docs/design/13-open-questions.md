# Open questions

Everything explicitly undecided as of 2026-12-23. **Do not fill these with
defaults** — each needs a designer decision. Draft values that exist in the
mockup are noted where relevant; a draft value is not a decision.

Resolved 2026-12-23 (recorded in the design docs, no longer open): no
game-length setting, map size only, and map size means coarser/finer hex
detail over the same region ([01](01-overview.md#game-configuration),
[02](02-worlds-regions-persistence.md#regions-draft)); unit upkeep is 5% of
unit cost per turn in Materials, inability to pay accrues a negative
Materials balance that blocks Materials purchases until paid off, and
players can disband squads to stop their upkeep, with no refund and no
timing restrictions
([05](05-technology-economy.md#materials--the-in-game-currency),
[06](06-strategic-layer.md#disbanding-squads)); Gold payouts occur at a
player's elimination or at game end, whichever comes first
([05](05-technology-economy.md#gold--the-meta-currency));
no explicit new-faction catch-up mechanism
([03](03-factions.md#gold-and-record)); a hex is captured when a non-air
unit moves into it
([06](06-strategic-layer.md#squad-movement-on-the-hex-map)); each player
starts with only their pre-placed HQ, HQs pre-placed at the far edges of
the hex map maximising distance from one another
([06](06-strategic-layer.md#starting-state)); victory by capturing the
other player's HQ; a player who loses their HQ is immediately eliminated
(all their units and buildings removed) and the game ends when only one
HQ is left standing ([01](01-overview.md#victory)); the Deployment
interpretation (attacker-only unit selection, defender fights with the
squad as it stands) is correct
([08](08-tactical-battles-deployment.md#deployment)); Vehicle Factory is
the correct name, with no separate vehicle depot
([06](06-strategic-layer.md#buildings)); inspection of enemy hexes is
allowed ([06](06-strategic-layer.md#hex-interaction)); drag panning stays
([06](06-strategic-layer.md#the-board)); factions and worlds carry UUIDs,
and a transferred faction/world whose UUID matches an existing one
replaces it — no merge, no duplicate
([02](02-worlds-regions-persistence.md#cross-device-transfer-lan)); armour is locked behind techs (medium/heavy tiers, 6 techs, tree now 68)
and the HQ produces +100 Materials/turn draft income with one HQ per
player per region ([05](05-technology-economy.md#starting-state),
[06](06-strategic-layer.md#buildings)); every
implementation milestone ends with an executable Windows + Android product
increment for user testing, with export presets and Android device
testing pulled forward to M0 (M4 keeps deeper LAN transfer testing, M5
final export polish)
([implementation plan](../implementation-plan.md#milestones)).

## Accepted for now (2026-12-23, revisit when tuning)

- **Authored unit upkeep values stand** even where they are not exactly the
  locked 5% of unit cost (6 units off by 1–3 Materials; audit warnings).
  Tyler: "That's fine for now."
- **Advanced unit techs at 180–260 Gold** stand, above the 80–95 basic
  band. Tyler: "This is fine for now."
- **Special buildings:** the 45-facility North America list was approved
  by Tyler 2026-12-23 (Fort Knox + Oak Ridge in the Midwest) and is
  authored with draft numbers; category pictograms stand in for
  facility-specific art. Other-continent starters not yet authored.

## Gold formula

- The **performance-Gold formula numbers** (placement / territory /
  destruction / special-building values, caps, scaling) are a draft proposal
  implemented in the mockup, never explicitly approved. See
  [05](05-technology-economy.md#gold--the-meta-currency).

## Game structure

- **First-player advantage:** whether turn order needs compensation.
- **Turn limit:** HQ capture is the victory condition, but whether a hard
  turn limit exists as a safety valve (and what happens then) is open.
  Concession mechanics likewise.

## Hex-map interaction details

- Fog sight numbers and concealment rules are a draft awaiting refinement
  ([07](07-fog-of-war.md)).

## Special-building region placements

North America placements are settled (Tyler, 2026-12-23: U.S. Bullion
Depository/Fort Knox and Oak Ridge are in the Midwest). Still open for
other continents, once those regions exist:

- **Itaipu Dam** — region placement.
- **Suez Canal** — region placement.

## Image credits before any open-source release

Some web-sourced product shots in `assets/` are flagged in the credits file
and must be **checked, licensed, or replaced** before an open-source
release. Wikimedia Commons public-domain/CC images carry attribution there.
Font licensing (Barlow / IBM Plex Mono) also needs a redistribution check.

## Solo / Godot experience

Whether the designer is **building solo** and how much **Godot 4 experience**
they have is unknown — it affects how much of the
[implementation plan](../implementation-plan.md) should assume engine
familiarity vs. learning time.
