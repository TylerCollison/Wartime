# Visual design — "Situation Room"

Design Language v1, **"Situation Room"**, was approved 2026-12-20 and applied
throughout the mockup (all screens and overlays; the temporary reference
board was removed). This document records the language so the Godot
implementation reproduces it rather than reinventing it.

## Direction

- **Gritty, inspired by real military war rooms**, with a restrained
  near-future flair — the cutting edge of modern day, not over the top.
  Clean and fully featured, with strong dynamic imagery even on utilitarian
  screens like the main menu.
- **Core feeling:** the user is the **commander of a near-future military
  faction**. Every screen is a room in the player's HQ; the main menu is a
  briefing wall / situation display, not key art plus buttons.
- **Avoid clichés.** Near-future means today's best command-and-control,
  slightly cleaner — not glowing holograms and decorative micro-text.

## Language

- **Palette:** matte **graphite**, **bone**, and one **brass** signal
  colour, with semantic colours used sparingly and redundantly with shape.
- **Type:** **Barlow Condensed** (display), **Barlow** (text), **IBM Plex
  Mono** (telemetry/numbers). Font licensing for redistribution must be
  checked before release
  ([implementation plan](../implementation-plan.md#asset-pipeline)).
- **Panels:** square, hairline-bordered panels; corner-bracket selection;
  chamfered decisive actions.
- **Motion:** instrument-like — status strips, sensor sweeps, tickers
  carrying real game state; nothing that exists only to look busy.
- **Real maps:** the main menu theatre map and world/region maps are real
  geography (actual coastlines, Great Lakes, Hudson Bay, city labels)
  graded graphite/olive/slate, with game state drawn over it. The strategic
  board is a satellite-graded region map behind terrain-tinted hexes
  ([06](06-strategic-layer.md#the-board)).

## Imagery rules

- **Final, realistic imagery — not placeholders, not cartoon-like.** The
  mockup carries 118+ real photographs (units, weapons, armour, skills,
  attachments, techs, buildings, aerial backdrops).
- **Subject rule:** for units, weapons, and attachments, the image is **just
  the subject with nothing else** — an AK-47 alone, not a soldier holding
  it — and every image must **match its subject correctly** (an F-16 image
  is actually an F-16). Images may be found online or generated, so long as
  they are accurate.
- Remaining drawn elements are intentional symbology: APP-6-style markers,
  faction flags, UI icons, building pictograms, squad emblems.
- **Credits:** many photos are Wikimedia Commons public-domain/CC with
  attribution in the credits file in `assets/`; some web-sourced product
  shots are flagged there to check/replace before any open-source release.
  The game is personal-use, may be open sourced, and will not be sold. See
  the README's image-credits note.

### Building pictograms

Buildings are drawn **pictograms** of each building type (including distinct
brass pictograms for special buildings), reused consistently on the board,
in Construction, and in Hex Details. The main-menu theatre map uses the HQ
pictogram.

### Squad emblems

**24 drawn squad emblems**, selectable in the Squad Editor and shown on the
board, in Recruit, and in Hex Details:

Wolf, Falcon, Rat, Scorpion, Anvil, Fist, Shield, Bastion, Spearhead,
Anchor, Gear, Bridge, Eye, Radar Sweep, Drone, Satellite, Chevrons,
Compass, Mountain, Pine, River, Storm, Flame, Wings.

## Functional-only UI text

**Locked rule:** UI text is functional only. Screens carry labels, values,
and controls — **no explanatory prose**. This was enforced screen by screen
across the mockup (menu, factions, technology, loadouts, hex overlays,
pass-device, Game Results, and more all had explanatory text stripped; do
not re-add it). Known instances:

- No "How Gold is earned" section on Game Results.
- No fog legend on the hex map; no text at the bottom of the hex map,
  buttons only.
- No explanatory text on the pass-device screen, Deployment, or in
  Create New Faction / Create New World dialogs.
- Requirements and effects are shown as **bubbles, stats, and numbers**, not
  paragraphs.

**The one exception:** skill explanations, where placed (Unit Details and
Loadout skill cards), which must state each skill's **actual numeric effect**
on the game ([04](04-squads-units-loadouts.md#skills)). Attachment options
likewise state their actual numeric/conditional effect.

M2.3: Cancel buttons carry a warn-red border everywhere; Settings offers Text Size (Small/Default/Large/Extra Large), persisted across restart and applied across the UI; Android virtual keyboard shifts the focused text field above the keyboard.
