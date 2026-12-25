# Wartime — implementation plan

Godot 4 implementation plan for the design in [`docs/design/`](design/).
**Status: M0 complete 2026-12-23; M0.1 feedback patch 2026-12-23** (release `m0.1-2026-12-23`): back-navigation fix (router history stack; rules gate forward entry only), visual alignment pass replicating the mockup Situation Room design on every screen, region selection by clicking the world map (no list), fresh install starts with zero factions/worlds (demo seed only via `--seed-demo`). **M0.2 device-feedback patch 2026-12-23** (release `m0.2-2026-12-23`): touch/mouse drag scrolling on every screen (drag_scroll), squad emblem picker centring, Technology pan/zoom tree with prerequisite connectors and bottom-sheet detail, world basemap rendering fix (preloaded texture; was white). **M0.3 device-feedback patch 2026-12-23** (release `m0.3-2026-12-23`): button-press reliability — native press delivered once, drag-scroll/tech-pan cancel the pressed button by disabling it mid-gesture instead of M0.2's consume-and-replay synthetic tap; button children mouse-transparent; flag star centred in the bone stripe, small flags three-stripe. **M0.4 device-feedback patch 2026-12-23** (release `m0.4-2026-12-23`): Loadout None card centred with enlarged slashed-socket symbol; subject photos contain-fit (no top/bottom crop) on Loadout/Catalog/Unit Details and other subject rows; Add to Squad closes the selection flow back to the Squad Editor (router `return_to` unwind; forward rule had silently blocked it, causing silent duplicate adds) with a one-add guard; World map region sections are land masks (`tools/generate_region_masks.py`) tinted over a cleaned basemap, boundaries following coastlines/Great Lakes/Hudson Bay, labels integrated (no plates/chrome). **M0.5–M0.7 device-feedback patches 2026-12-23** (releases `m0.5-2026-12-23` … `m0.7-2026-12-23`): subject photos cover-fill 3:2-shaped boxes (minimal crop, no letterbox); compact themed colour picker with Done/tap-outside/Android-back dismissal; native touch→mouse emulation (synthetic translation removed — popup-window touches never reached the main scene on Android, breaking picker/text editing); catalog/loadout card heights sync to fluid photo height (no clipped text at wide aspect); the 8 formerly letterboxed photos (tank, Apache, AMRAAM, APFSDS, Javelin, 81mm mortar, TOW, Gunner skill) replaced with fill-frame Wikimedia Commons photos (PD/CC0/CC BY, credits updated) after Tyler rejected blurred-extension fills; create / New Game pop-ups compacted and recoloured to muted brass/graphite. **M0.8 correction 2026-12-23** (release `m0.8-2026-12-23`): M0.7 had compacted/muted the inline Add Faction faction-picker panel — Tyler said that was the wrong pop-up, so the panel is reverted to its pre-M0.7 full-width brass-outlined presentation and the compact/muted treatment instead applies to the add-faction confirmation pop-up (360px sheet, light backdrop, no brass accent, stacked muted actions). **M0.9 tech-tree audit 2026-12-23** (release `m0.9-2026-12-23`): implemented progression verified against the mockup — 62 mockup techs and all unit/weapon/attachment/building gates match exactly; only additions are the 6 approved armour techs (68 total). `tools/audit_data.py` extended with mockup-fidelity, reachability, column-order, duplicate-unlock, and gating-coverage invariants; headless tests assert the same progression invariants. Fixes: locked armour cards in Loadouts now show the "Locked — buy … (… Gold)" note like weapons/attachments; Technology screen "TIER 1–4" column labels removed (tiers removed 2026-12-21), mockup era bar restored. Also per Tyler: every other dialog M0.7 compacted/muted under the add-faction misunderstanding reverted to pre-M0.7 (5b35e51) — Create Faction/World panels full-width brass-outlined title 27 full-brass primary, text dialog 520px title 27, New Game 620px title 33, overlay accent back to brass; only the M0.8 add-faction confirmation pop-up (360px muted sheet) keeps the compact/muted treatment. **M0.10 confirmation-dialog colours 2026-12-23** (release `m0.10-2026-12-23`): Tyler — the confirmation dialog's colour scheme diverged from the rest. It keeps the compact 360px sheet but now uses the standard overlay scheme (dark backdrop, brass top accent, graphite panel, full-brass primary, secondary Cancel); the muted overlay variant and muted-brass button variant are removed. Screenshot inspection caught the accent bar painting over the sheet content (PanelContainer stretches children) — overlay sheets restructured so the accent is a true 3px row, fixing strategic overlays too. M1 next. **M1 strategic loop complete 2026-12-23** (release `m1-2026-12-23`): full hotseat strategic game — New Game setup (region/owner locked, 2–4 factions, Small 5×3/Medium 7×4/Large 10×6 hex density over the same region, fog, battle mode), HQ placement at far edges, 45 special buildings placed by authored map position, hex board (terrain from mockup geography tables, inset territory boundary, pictograms/emblems, pan/zoom), Materials economy (HQ/Supply/special/region/supply/hex income, authored upkeep, negative balance, disband), construction + recruitment gates, movement/transport/capture, fog with concealment/contact/ghosts, pass-device, HQ-capture elimination, Gold at elimination/game end, region flip, results, in-progress save/resume. Combat boundary: Deployment selection is real; resolution is a flagged draft force-value model for both battle modes — M2 owns the approved auto-resolve simulation, M3 tactical battle. **M1.1 device-feedback patch 2026-12-23** (release `m1.1-2026-12-23`):
Tyler's five M1 items — region-map backdrop now pans/zooms locked to
the hex grid (same board geometry); Turn Economy "started this game /
resets next game" text removed; Fog of War info sheet compacted to two
columns and only reachable when fog is on (fog-off HUD chip is a plain
label); map sizes quadrupled to Small 10×6 / Medium 14×8 / Large 20×12
(terrain resampled, Gold scale reference moved 28→112 so Gold
magnitudes hold, in-progress old-size games still resume); game-end
fixed — root cause was the router allowing Game Results only from
World, so Strategic's jump at game end was silently blocked after the
game had already finished/cleared. Eliminations now queue a persisted
pop-up (placement + Gold breakdown) shown before play continues or
results open, on HQ-capture, attack-advance, and concede paths, 2–4
players. 178 headless tests. Draft defaults needing Tyler: starting Materials 500 (mockup), hex income 10/urban 25 (inferred from mockup economy line), HQ enables infantry recruitment (else turn 1 deadlocks), concede in Turn Economy overlay, no turn limit. Model: `game/scripts/model/game_model.gd`; draft numbers `game/data/game_rules.json`; terrain `game/data/hex_terrain.json` via `tools/generate_hex_terrain.py`. **M1.2 device-feedback patch 2026-12-23** (release `m1.2-2026-12-23`): Tyler's six items — New Game "same region, hex density" text removed (label is just "MAP SIZE"; HUD chip drops "density" too); map sizes doubled in area again to Small 14×9 / Medium 20×11 / Large 28×17 (126/220/476 hexes, terrain resampled, Gold scale reference 112→220, old-size in-progress games still resume); hex board minimum zoom clamps so the board always fills the map area between HUD and action bar, pan clamped so the board can't be lost offscreen; Loadout selection preserves scroll position across the rebuild; skills get a None option card (clears skill + cost/effects, like attachments); Technology era-bar text removed. Movement/sight numbers unchanged — crossing a board takes longer again, Tyler may want tuning. 194 headless tests. **M1.3 device-feedback patch 2026-12-23** (release `m1.3-2026-12-23`): Tyler's three items — "Starting Gold: 0" / "Gold is earned from game results" chips removed from the Create Faction panel (game + mockup); delete factions and worlds (warn-red Delete on Factions/Worlds cards and in Faction Editor / World transfer cards, compact standard-scheme confirmation, persisted). Reference handling: deleting a faction removes it from all worlds, unclaims its regions, clears per-world records (last-results entries keep its name); a faction alive in an in-progress game (or in a finished game awaiting results) cannot be deleted — functional message names the world/region, finish that game first (deleting the world is the escape hatch for an abandoned game); an already-eliminated player does not block. Deleting a world removes its games/records/results; factions unaffected. Opening splash screen from Tyler-supplied art (`game/assets/splash.png`, PNG conversion of the supplied JPEG because Godot boot splash requires PNG; baked clock as supplied): full-screen cover-crop (title/prompt safe at 2400×1080), any tap/click/keypress advances to Main Menu, launch only (not in back history; Android back at menu still quits); same image configured as Godot boot splash (`boot_splash/fullsize=false`, undistorted) so launch shows it immediately, then the interactive splash. 218 headless tests. **M2 combat stats & balance complete 2026-12-23**
(release `m2-2026-12-23`): list-screen Delete buttons removed per
Tyler (Delete Faction/World remain in Faction Editor / World screen);
one effective-stats engine (unit + weapon + attachments + armour +
skill + highest-only accuracy aura incl. special buildings) feeding
Loadout Resulting Unit, Deployment stats, force values and the
simulation; approved auto-resolve simulation implemented
(range-order fire with seeded tie shuffle, closing by Battle Move,
expected-damage targeting, damage-vs-type/anti-air, cover with 30%
stack cap and indirect half-cover/min-range, conditional effects:
smoke, flares, APS/DIRCM, cage/reactive/tandem, thermobaric,
breacher, designator marking, ECM/EW, suppression/laser/comp,
Medic heal, Driver-Mechanic repair; 50%/65% break-off, retreat/
advance, HP carry-over, seeded RNG); ~500-run Monte Carlo projection
in the confirmation pop-up (force values, win chance, median
outcome, expected losses); Fight mode resolves through the same
simulation after Deployment until M3. Balance harness `--balance`
(cost-effectiveness + seeded matchup matrix). 228 headless tests.
Draft balance flags: air dominates non-AA squads (by design of
anti-air gating), fortified defender very strong, SF/Honey Badger
squads weak vs rifles (closing round), indirect squads weak vs
rifles — numbers remain Tyler's to tune. **M2.1 rebalance + Anti-Air
Gunner complete 2026-12-24** (release `m2.1-2026-12-24`): Tyler's
approved package applied (ground direct-fire vs air, fortification
cover/break-off, indirect accuracy/cost + opening shot, SF/Honey
Badger, Tank, Anti-Tank/Recon costs; Honey Badger accuracy raise
blocked by the 90% max-stack audit), new starting Anti-Air Gunner
(FIM-92 Stinger, air-only) integrated through mockup data, catalog,
details, loadout, doctrine and harness; second sim-driven adjustment
pass (ground-vs-air −35%, defender/fortified break-off 40%/50%,
Honey Badger range 5, Stinger dmg 4/rng 5/acc 62) after the first
rerun missed the equal-rifles, fortified, SF and air targets.
Before/after matrix in [design/11](design/11-balance.md#m21-rebalance-2026-12-24).
258 headless tests. **M2.2 aircraft-vs-rifles tuning 2026-12-24**
(release `m2.2-2026-12-24`): Tyler flagged M2.1 overcorrection;
parameter search chose ground-vs-air penalty −35%→−50% (cap 2) +
Fighter HP 10→12 — Apache/Fighter vs rifles x4 24/9%→68/67% (1000
runs), dedicated AA still hard-counters, other matchups unregressed.
Matrix in [design/11](design/11-balance.md#m22-aircraft-vs-rifles-tuning-2026-12-24).
 **M2.3 playtesting patch 2026-12-24** (release `m2.3-2026-12-24`): Tyler's 17-item batch — whole-card catalog taps, Android keyboard field shift, squad rename + scroll preservation + delete confirmation, five starting squads for new factions, Add to Squad at top of Unit Details, red-border Cancel buttons, changeable flag symbol, skill costs in Squad Editor totals (root cause: base-cost display), recruit confirmation + squad details, recruitment per-turn limit removed, next-player pop-up always, End Turn confirmation, Text Size setting, attack-path capture. 289 headless tests; audit passes (2 known upkeep warnings). **M2.4 loadout-cost patch 2026-12-24** (release `m2.4-2026-12-24`): Tyler — loadout customization cost not applied correctly. Root cause: effective stats defaulted blank weapon/armour to first options, cost functions did not, so blank entries (seed/demo/legacy saves) fought in light armour (−20 Materials/−1 upkeep) but were priced without it, identical units cost different amounts by creation path, and catalog/Unit Details showed bare base cost (Rifleman 180/9) while Squad Editor/recruitment charged default-loadout price (160/8). Fix: single `GameModel.cost_breakdown` (base+weapon+armour+skill+attachments, Materials+upkeep), default-aware value/upkeep/max-HP, stored entries normalised on load, catalog/details show default-loadout cost, Unit Details rows state component costs + armour options. Cost-matrix tests: every component delta vs data, blank=default all units, customised Rifleman 285/11 across value/upkeep/effective/template/force, None=0, recruit deduction=preview. 295 headless tests; audit passes.

This plan is grounded in the design docs and does not invent locked
decisions — where the design is open
([design/13-open-questions.md](design/13-open-questions.md)), the plan flags
it rather than choosing.

## Targets and constraints

- **Godot 4**, Windows + Android exports, ultra-light requirements.
- 2D top-down, touch-first (phone/tablet/PC), hotseat only, no AI, no
  account/server. LAN transfer between instances is the only networking.
- The interactive mockup (`mockup/`) is the visual/flow reference; the
  Situation Room language ([design/10](design/10-visual-design.md)) is to be
  reproduced, including functional-only UI text.

## Project structure

Layout as scaffolded in M0 (project root is `game/`):

```
project.godot
scenes/            one scene per screen (below), plus shared UI components
scripts/
  model/           pure data/logic: factions, worlds, games, combat, fog
  ui/              screen controllers binding model -> scenes
  net/             LAN discovery + transfer
data/              authored game data (Resources or JSON, see below)
assets/            photos, maps, emblems/pictograms, fonts, credits
tests/             headless logic tests + balance harness
```

Keep the **model layer engine-light**: game rules (economy, movement, fog,
combat, auto-resolve, Gold) in plain GDScript classes with no scene-tree
dependency, so they can run headless for tests and balance simulation.

## Scenes per screen

One scene per mockup screen ([design/12](design/12-screens-flow.md)), with
overlays as instanced panels:

- `MainMenu`, `Worlds`, `World` (+ `NewGamePopup`), `Strategic` (+ overlays:
  Construction, DestroyBuilding, RecruitSquad, HexDetails, TurnEconomy,
  PassDevice, Contact, AutoResolveConfirm), `Deployment`, `TacticalBattle`,
  `Factions`, `FactionEditor`, `Squads` (+ SquadEditor), `UnitCatalog`,
  `UnitDetails`, `Technology`, `Loadouts`, `GameResults`.
- Navigation rules are design-locked (Technology only from Faction Editor,
  Loadouts only from a Squad Editor unit, Receive buttons on list screens);
  encode them in a single navigation/router helper so they cannot drift.
- Shared Situation Room components: graphite/bone/brass theme, hairline
  panels, corner-bracket selection, chamfered primary buttons, telemetry
  labels (IBM Plex Mono), status strip.

## Data models

Authored, static game data — candidates: Godot **Resources** (`.tres`,
editor-friendly) or versioned **JSON** (diff-friendly, easy to audit with
scripts). Either way, one definition per entity with stable string IDs:

- `UnitDef` — roster of 11: base stats, Hex Move, Battle Move, squad cost,
  Materials cost/upkeep, allowed weapon/attachment types, real-world
  description, image.
- `WeaponDef` — damage vs infantry/armour/air, range, accuracy (including
  per-target-type accuracy where split, e.g. Fighter AIM-120 71% vs air /
  69% vs ground), anti-air capability, indirect-fire flags.
- `AttachmentDef` — type slot, stat modifiers **including the tradeoff**,
  conditional effect descriptor, Materials/upkeep cost.
- `ArmourDef`, `SkillDef` (17 skills; numeric effect text generated from the
  same fields that drive mechanics, so Unit Details and Loadout cards can
  never disagree with the rules).
- `TechDef` — 68 techs: prerequisites, Gold cost, exactly one unlock
  (unit/building/weapon/attachment/armour; 6 armour techs added 2026-12-23
  via `tools/authored_overlay.json`, merged by the extractor since armour
  gates are not in the mockup), starting-tech flag (Combined Arms
  Doctrine incl. Barracks).
- `BuildingDef` — cost, effects, tech gate, recruit capability,
  destructibility (HQ and special buildings indestructible).
- `RegionDef` — map image, hex grid definition, terrain per hex (derived
  from geography), special-building placements, region bonus, adjacency for
  supply lines.
- `SpecialBuildingDef` — real facility, region, effect.

> Data gap to close first: the full 17-skill list, exact attachment table,
> and tech tree currently live in the mockup's data. Extract them into the
> authored data files as the single source of truth; do not retype numbers
> from prose docs.

Runtime/persistent state (separate from authored data):

- `Faction` — UUID id, name, motto, two flag colours, Gold, record, owned
  techs, squads (each: name, emblem, up to 6 unit instances with
  per-instance loadouts).
- `World` — UUID id, name, region ownership, joined faction UUIDs,
  in-progress games, last game results.
- `Game` — region, configuration (map size, fog, battle mode),
  players, turn state, per-player Materials, hex ownership/buildings,
  deployed squads with unit HP, per-player fog state, Gold-tracking stats
  (peak/final territory, destruction, special-building captures, placement).

## Save format

- Local saves under `user://`: factions and worlds as versioned JSON (or
  Godot binary via `ResourceSaver` if Resources win above), with a
  `schema_version` field and migration path from day one.
- Autosave on every state-changing action (hotseat on a phone must survive
  the app being killed between turns).
- No file import/export UI (design-locked); saves are internal, transfer is
  LAN-only.

## LAN transfer

Design: factions and worlds move between game instances on the local
network; no account/server ([design/02](design/02-worlds-regions-persistence.md#cross-device-transfer-lan)).

Proposed approach (implementation choice, not design-locked):

- **Discovery:** UDP broadcast/multicast beacon on the LAN advertising
  "Wartime instance + what it offers to send", with a short pairing code
  shown on both devices to confirm the right peer.
- **Transfer:** direct TCP connection (Godot `StreamPeerTCP` / `TCPServer`)
  or a minimal HTTP exchange on the local network; payload is the same
  versioned JSON as the save format, with length + checksum framing.
- **Collision rule (design-locked 2026-12-23):** factions and worlds carry
  UUIDs; receiving a faction/world whose UUID already exists on the device
  **replaces the existing copy** — no merge, no duplicate
  ([design/02](design/02-worlds-regions-persistence.md#cross-device-transfer-lan)).
  Version mismatch handling (payload `schema_version` newer/older than the
  receiving build) remains unspecified — decide before building M4; do not
  invent conflict-resolution UI or timestamp comparison beyond the
  replace-on-same-UUID rule.
- Android note: local-network permissions and broadcast behaviour differ per
  Android version — a real Android device is in the testing loop from M0,
  with deeper on-device LAN transfer testing in M4.

## Fog and state model

- Per-player fog as three-state per hex (Visible / Explored / Unexplored)
  plus last-seen snapshot for Explored (building, ghost squad marker).
- Visibility recomputed from sight sources (squads, buildings, HQ, Radar,
  hills bonus, skill modifiers) whenever units move or buildings change;
  concealment (forest/urban) applied as a detection filter on top.
- The strategic view renders **only the active player's** fog state;
  End Turn → pass-device screen → swap active player (skipped when fog is
  off). No other player's state is ever rendered.
- Movement pathing checks each entered hex for hidden enemy squads and
  stops with the Contact prompt.

## Combat and auto-resolve

- One **effective-stats** computation: unit base + weapon + attachments +
  armour + skill (flat modifiers, aura rule: highest accuracy aura only).
  Tactical battle, Deployment totals, force value, and auto-resolve all
  consume it.
- Auto-resolve per [design/09](design/09-auto-resolve.md): round-by-round,
  range order, expected-damage targeting, cover modifiers, conditional
  effects, break-off attacker 50% / defender 40% / fortified 50%
  (M2.1), indirect opening shot, ground-vs-air −50%/cap 2, HP carry-over.
- **Deterministic seeded RNG** for every simulation run: the Monte Carlo
  projection (~500 runs) and the one real attack run take explicit seeds,
  so any result is reproducible from (state, seed) for debugging and tests.
- Force value: loadout-adjusted Materials value × HP fraction, defender
  terrain/fortification bonus folded in; displayed as a bare number.

## Milestones

**Governing principle (locked 2026-12-23): every milestone ends with an
executable product increment on both Windows and Android, handed over for
user testing.** A milestone is not done when its code is written; it is done
when runnable Windows and Android builds exist that exercise that
milestone's scope. Each milestone below carries this as an explicit exit
criterion.

- **M0 — Skeleton:** Godot project, theme/components, all screens navigable
  with placeholder data, authored data files extracted from the mockup,
  save/load of factions and worlds. Navigation rules enforced. Windows +
  Android export presets working, with a real Android device in the
  testing loop from this milestone on (pulled forward from M5/M4,
  confirmed 2026-12-23 — see note below).
  *Exit criterion:* executable Windows + Android builds for user testing —
  the navigable skeleton running on both platforms, the Android build
  verified on a real device.
- **M1 — Strategic loop:** hex board rendering (region map + tinted hexes),
  ownership, construction, recruitment with all gates, Materials economy
  (per-turn upkeep at 5% of unit cost, negative balance blocking Materials
  purchases until paid off, disbanding squads), squad movement, End
  Turn/pass-device, fog of war, HQ-capture elimination / last-HQ-standing
  victory, region ownership flip, Game Results + Gold award (paid at a
  player's elimination or at game end, whichever comes first).
  *Exit criterion:* executable Windows + Android builds for user testing —
  a full strategic game playable start to finish on both platforms.
- **M2 — Combat stats & balance:** effective-stats model, loadout editing
  with costs/tradeoffs, tech tree purchasing, auto-resolve simulation +
  projection pop-up, balance harness (below).
  *Exit criterion:* executable Windows + Android builds for user testing —
  loadouts, tech purchasing, and auto-resolve playable on both platforms.
- **M3 — Tactical battle + Deployment:** square-grid battle (2 AP, cover,
  overwatch, indirect-fire rules), Deployment step (attacker-only unit
  selection), HP carry-over to the hex map.
  *Exit criterion:* executable Windows + Android builds for user testing —
  tactical battles playable on both platforms.
- **M4 — Persistence & transfer:** multiple worlds/factions polish, LAN
  discovery + transfer for factions and worlds, deeper on-device LAN
  transfer testing (initial Android device testing moved to M0).
  *Exit criterion:* executable Windows + Android builds for user testing —
  LAN transfer exercised between real devices on both platforms.
- **M5 — Polish & export:** Situation Room motion/imagery pass, performance
  pass for ultra-light targets, final export polish (export presets
  themselves set up in M0), credits screen, image-credit cleanup for any
  open-source release.
  *Exit criterion:* executable Windows + Android builds for user testing —
  the polished, release-shaped build on both platforms.

Order note: M2's auto-resolve before M3's tactical battle gives a playable
full loop earlier and a balance harness to tune numbers against.

> **Re-scope confirmed 2026-12-23:** executable Android builds from M0
> onward require working export presets and a real Android device in the
> loop from M0, so Windows/Android export-preset setup (was M5) and
> Android device testing (was M4) are pulled forward to M0. M4 keeps the
> deeper LAN transfer testing and M5 the final export polish, as scoped
> above.

## Testing and balance simulation

- **Headless logic tests** for the model layer: economy gates, recruitment
  rules, movement/transport exception, fog transitions, Gold formula, tech
  prerequisites, save/load round-trip.
- **Balance-simulation harness** reusing the auto-resolve code headlessly:
  batch squad-vs-squad matchups across loadouts to find dominated options
  and outliers before playtesting.
- **Accuracy-stack audit script:** enumerate every unit/weapon/attachment/
  skill/aura combination **per target type** (infantry/armour/air) and
  assert max achievable accuracy ≤ 90%. (The 2026-12-22 Fighter vs-ground
  92% stack is exactly the bug this catches; the audit must cover all target
  types, not just the obvious one.)
- Similar static audits: every attachment has a tradeoff + cost; every tech
  unlocks exactly one thing; starting faction can recruit starting units;
  region bonuses within normalised band.
- Deterministic seeds make every simulated result reproducible in tests.

## Asset pipeline

- Photos: subject-only, subject-accurate images for units/weapons/
  attachments ([design/10](design/10-visual-design.md#imagery-rules));
  keep the credits file beside the assets and generate the in-game credits
  from it. **Flagged web product shots must be checked/replaced before any
  open-source release.**
- Maps: satellite-graded region maps with borders/city labels; hex terrain
  derived from geography — author terrain data per region alongside the map
  image, with a visual check that tint matches geography.
- Drawn symbology: building pictograms, 24 squad emblems, APP-6-style
  markers, attachment "None" symbol — vector/source files kept in repo,
  exported at needed resolutions.
- **Fonts:** Barlow Condensed / Barlow / IBM Plex Mono — verify licences
  permit embedding/redistribution in exported builds and any open-source
  release before shipping.
- Keep texture sizes modest for ultra-light targets and Android package
  size; compress photos, use mipmaps where scaled.

## Risks and open decisions

Design-open items that block or shape implementation are collected in
[design/13-open-questions.md](design/13-open-questions.md). The ones with
the largest implementation impact:

- **Turn limit / concession** — shapes M1 game setup and end-of-game flow.
  (HQ capture itself is settled: losing your HQ is immediate elimination
  with all units and buildings removed, and the game ends when only one HQ
  remains.)
- **Gold formula numbers** — still a draft proposal, never explicitly
  approved; shapes economy code and data, so keep the formula data-driven.
  (Upkeep is settled: 5% of unit cost per turn in Materials, negative
  balance blocks Materials purchases until paid off, squads can be
  disbanded; Gold is paid at elimination or game end, whichever first.)
- **LAN transfer** — collision handling is settled (UUIDs; same UUID
  replaces, no merge/duplicate); remaining M4 risks are Android
  local-network behaviour and version-mismatch handling (unspecified);
  prototype discovery early if transfer is a priority.
- **Image credits** — release risk only, not a build blocker; tracked in
  the credits file.
- Solo/Godot-experience unknown — milestone sizing assumes learning time may
  be needed; M0 is deliberately a thin vertical slice of navigation + data.
