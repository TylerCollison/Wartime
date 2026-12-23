# Open questions

Everything explicitly undecided as of 2026-12-22. **Do not fill these with
defaults** — each needs a designer decision. Draft values that exist in the
mockup are noted where relevant; a draft value is not a decision.

## Map size meaning

What do **Small / Medium / Large** mean for a real region: the same region at
coarser/finer hex detail, or a smaller slice of it? (Open since 2026-12-02;
the New Game pop-up offers the choice with no "coarse"/"fine" wording.)

## Unit upkeep

Is there **unit upkeep** at all? Draft numbers assume upkeep around 5% of
recruit cost and some attachments carry upkeep, but the mechanic itself was
never explicitly confirmed.

## Gold payment timing and formula

- Is an **eliminated player paid at elimination or at game end**? Raised,
  not decided.
- The **performance-Gold formula numbers** (placement / territory /
  destruction / special-building values, caps, scaling) are a draft proposal
  implemented in the mockup, never explicitly approved. See
  [05](05-technology-economy.md#gold--the-meta-currency).

## New-faction catch-up

New factions start at **0 Gold** with only the starting tech floor. What
**catch-up mechanism**, if any, lets a new faction compete with established
ones in a persistent world? (The Barracks deadlock is fixed; the broader
progression gap is not addressed.)

## Game structure

- **Hex capture / ownership-change detail**: exactly how and when a hex
  changes owner.
- **Starting deployment**: what each player starts a regional game with, and
  where.
- **HQ placement** and **first-player advantage**: how starting HQ spots are
  chosen and whether turn order needs compensation.
- **Turn limit**: elimination is the only victory condition, but whether a
  hard turn limit exists as a safety valve (and what happens then) is open.
  Concession mechanics likewise.

## Deployment interpretation

The instruction defining Deployment was **truncated mid-sentence** ("only
the attacker gets to choo—"). The mockup interprets it as: Deployment is
attacker-only unit selection, separated from the Tactical Battle, and the
defender goes straight to battle. **This interpretation is unconfirmed.**
See [08](08-tactical-battles-deployment.md#deployment).

## "Vehicle depot" naming

Early design text says a tank squad "requires the player to have a **vehicle
depot** first", while the approved building list says **Vehicle Factory**.
Confirm the building's name (and that they are the same building).

## Hex-map interaction details

- **Inspect on enemy hexes:** view-only Inspect currently appears on
  enemy-controlled hexes; should enemy hexes show nothing at all?
- **Drag-panning:** keep or disable map drag-to-pan?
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
