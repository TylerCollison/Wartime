# Open questions

Everything explicitly undecided as of 2026-12-23. **Do not fill these with
defaults** — each needs a designer decision. Draft values that exist in the
mockup are noted where relevant; a draft value is not a decision.

Resolved 2026-12-23 (recorded in the design docs, no longer open): no
game-length setting, map size only, and map size means coarser/finer hex
detail over the same region ([01](01-overview.md#game-configuration),
[02](02-worlds-regions-persistence.md#regions-draft)); unit upkeep exists at
5% of unit cost ([05](05-technology-economy.md#materials--the-in-game-currency));
no explicit new-faction catch-up mechanism
([03](03-factions.md#gold-and-record)); a hex is captured when a non-air
unit moves into it
([06](06-strategic-layer.md#squad-movement-on-the-hex-map)); each player
starts with only their pre-placed HQ, HQs pre-placed at the far edges of
the hex map maximising distance from one another
([06](06-strategic-layer.md#starting-state)); victory by capturing the
other player's HQ ([01](01-overview.md#victory)); the Deployment
interpretation (attacker-only unit selection, defender fights with the
squad as it stands) is correct
([08](08-tactical-battles-deployment.md#deployment)); Vehicle Factory is
the correct name, with no separate vehicle depot
([06](06-strategic-layer.md#buildings)); inspection of enemy hexes is
allowed ([06](06-strategic-layer.md#hex-interaction)); drag panning stays
([06](06-strategic-layer.md#the-board)).

## Unit upkeep detail

Unit upkeep is locked at **5% of unit cost** (2026-12-23). Still open:
the **cadence and currency** — per-turn Materials is the working
assumption, not designer-confirmed — and what happens if a player cannot
pay.

## Gold payment timing and formula

- Is a player whose HQ is captured (or who concedes) **paid at that point
  or at game end**? Raised, not decided.
- The **performance-Gold formula numbers** (placement / territory /
  destruction / special-building values, caps, scaling) are a draft proposal
  implemented in the mockup, never explicitly approved. See
  [05](05-technology-economy.md#gold--the-meta-currency).

## Game structure

- **3–4 player HQ capture:** victory is capturing the other player's HQ,
  but in a 3–4 player game does victory require capturing **all** other
  HQs / last-HQ-standing? And what happens to a player whose HQ is
  captured — immediate elimination, and are their units/buildings removed?
- **First-player advantage:** whether turn order needs compensation.
- **Turn limit:** HQ capture is the victory condition, but whether a hard
  turn limit exists as a safety valve (and what happens then) is open.
  Concession mechanics likewise.

## Hex-map interaction details

- Fog sight numbers and concealment rules are a draft awaiting refinement
  ([07](07-fog-of-war.md)).

## Special-building region placements

Borderline placements to confirm once region boundaries are drawn:

- **U.S. Bullion Depository** (Fort Knox) — Midwest vs Southeast.
- **Oak Ridge** — Midwest vs Southeast.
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
