# Strategy game — design decisions log (consolidated 2026-12-03, updated 2026-12-04)

Draft consolidation for Tyler's Godot turn-based strategy game. This is a
decisions log, not the full design plan and not final game data. The full v1
plan was presented in chat on 2026-12-03 04:32 UTC and was not saved as a
file before this log. Tyler reviewed design sections 5–9 on 2026-12-04 and
they look good; the only remaining item he raised was origin (see Dec 4
additions below). Do not scaffold from the v1 chat plan alone; check
this log first.

## Locked decisions (Dec 2 evening answers + Dec 3 revisions)

- Hex map, 2D top-down, touch-first on phone/tablet/PC; Windows and Android; Godot.
- Two currencies (revised 2026-12-04, superseding "one resource: funds"
  below and the Dec 3 funds-persistence revision): Gold (persistent, won
  only, spent on tech outside a game) and Materials (in-game only, resets
  every game). See Dec 4 additions. Configurable map size, game length, and fog of war;
  battle mode (turn-based or auto-resolve) chosen before a game starts.
- Unlimited recruitment, limited only by economy.
- Maps are real-world regions (several per continent, divided by geographic
  features) inside a larger persistent world; winning a region flips its
  ownership on the world map.
- Factions entirely customizable but grounded in reality, persistent between
  games, customizable outside an active game.
- Cross-device transfer by portable save-file export/import, no account/server.
- Persistence (revised 2026-12-03, partly superseded 2026-12-04): regional
  ownership plus faction tech/unlocks/veteran roster carry between games.
  Units and buildings reset each regional game. The Dec 3 "funds carry"
  revision is superseded by Gold + Materials: Gold (the meta balance)
  persists, Materials resets every game. See Dec 4 additions.
- One profile = one faction.
- Tactical battles: capped (6v6/8v8 range agreed, exact cap not chosen;
  6v6 was the proposed default), reinforcements from a reserve pool,
  XCOM-style 2 action points, cover, overwatch.
- Every specific unit has its own movement value; researchable movement
  upgrades can be applied in the unit's loadout (2026-12-03).
- Battles: the player chooses the initial units and which units come in as
  reinforcements, and in what order, from the reserve pool (2026-12-03).
- Elimination is the only victory condition (2026-12-03; supersedes the v1
  turn-limit / highest-score alternative).
- Tech trees are loadouts (weapons and armor for infantry and vehicles),
  units, and buildings. Strategic resources are specific special buildings,
  not generic resource types (2026-12-03).
- Research Lab dropped (2026-12-03). Research runs from HQ instead, with
  speed bonuses only from special buildings unless Tyler says otherwise in
  his sections 5–9 review.
- No AI; 2–4 players, hotseat only.
- V1 unit roster approved: infantry squad, recon, anti-tank, mortar, IFV,
  tank, artillery, attack helicopter, fighter, drone.
- Buildings approved: HQ, Barracks, Vehicle Factory, Airfield, Supply Depot,
  Radar, Fortification.
- Light, realistic RPG elements: one specific weapon per unit (e.g. M-16 vs
  AK-47) plus one special-training skill per unit.

## Dec 4 additions — origin, currencies, mockup (2026-12-04, Tyler's words in chat)

- Origin unrestricted (2026-12-04): no faction is limited to any real-world
  origin; e.g. a Russian tank unit and a Chinese jet in the same faction is
  fine. Origin is descriptive info on a unit/weapon only, not a restriction.
  What gates a unit/weapon is research, tier, cost, and the recruiting
  building (e.g. Vehicle Factory for tanks, Airfield for jets). Drop the
  arsenal-origin choice from the Faction Editor; start from the tier 1 pool
  regardless of origin. The catalogs do not need redoing — their origin
  column stops being a lock. This supersedes the origin-gating proposal in
  the weapons-attachments catalog's loadout slot model.
- Two currencies, replacing the single Funds currency throughout (2026-12-04):
  Gold — persistent meta currency, NOT collected during a game, awarded for
  winning a game (+100 in the mockup draft; mockup balance shown 320), spent
  only on tech outside a game. Materials — in-game-only currency, resets
  every game (500 at game start in the mockup draft), earned each turn, spent
  on purchasing units and buildings during a game. This supersedes the
  Dec 3 funds-persistence revision (funds persisting between games) for the
  in-game currency; Gold is the persistent balance.
- Mockup built and iterated 2026-12-04 (interactive space, not fully
  functional): 8 screens — Main Menu (added as the opening screen, with
  faction snapshot, in-progress game, Continue/Start Game, Faction Editor,
  Persistent World, Tech & Loadouts entry points), Persistent World,
  Midwest strategic hex map, Battle, Faction Editor, Tech Research,
  Loadouts, Game Setup. Tech Research and Loadouts are separate screens,
  reachable ONLY from the Faction Editor (off the main menu and top nav).
  Main Menu has back-to-menu loops from Faction Editor and Game Setup.
  NOTE — further Dec 4 mockup refinements recorded in MEMORY.md during this
  run, from messages after this run's 21:29 UTC snapshot (not read in this
  run; verify in chat before building): Game Setup reachable only from the
  Persistent World screen (removed from Main Menu); region selectable from
  the map only, with no list; a selected region shows its info plus Continue
  Game if in progress, else Start New Game; the 'what persists' block was
  removed from the mockup. The Main Menu description above may therefore be
  partly superseded — check the live mockup/chat before relying on it.
- Transfer split (2026-12-04): faction transfer lives in the Faction
  screen (export/import faction file carrying identity, Gold, tech,
  loadouts, veterans; replace-same-ID rule); persistent-world transfer lives
  in the Persistent World screen (world file carrying region ownership and
  in-progress games; overwrite-not-merge rule). The combined Transfer
  button was removed from the Main Menu. Each card points to the other.
- Mockup verification status (do not claim live-verified): all Dec 4
  mockup checks were in code / tag-balance parse only, NOT live tap-through
  on Tyler's phone. Unverified on phone: End Turn button below the fold and
  pass-device fog overlay; main-menu buttons; Faction Editor to Tech and
  Loadouts path; both transfer cards. Tyler was asked to check each on his
  phone and report — his report is pending; wait for it before iterating
  further on those spots.
- Next step (Tyler, 2026-12-04): refine fine details in the mockup, THEN
  create a detailed final design and implementation plan. The earlier
  save/scaffold question is superseded by this mockup-first sequence; do
  not scaffold yet.

## Superseded v1 items — do not build these

- Research Lab building.
- Turn-limit / highest-score victory condition.
- Funds resetting each regional game.
- A single Funds currency (replaced 2026-12-04 by Gold + Materials; see above).
- Origin gating / arsenal-origin choice in the Faction Editor (removed 2026-12-04).
- Combined Transfer button on the Main Menu (split 2026-12-04).
- Tech Research and Loadouts on one combined screen, or reachable from the
  Main Menu (separated 2026-12-04, Faction Editor only).
- Generic strategic-resource types (oil, minerals, port/industrial center).
- Class-level movement values (e.g. infantry 3, wheeled 5) — replaced by
  per-unit movement values. V1 numbers were proposed defaults only.

## Research catalogs delivered 2026-12-03 (research, not final game data)

All three are in `~/workspace/strategy-game-research/`:

- `units-catalog.md` — 110 real units across 15 categories, with origin,
  armament, and suggested tier/movement hint. Flags non-US squad rifles,
  Russian/Chinese performance claims, and limited-fielding units like the
  T-14 as unverified. No final damage, range, or cost numbers yet.
- `weapons-attachments-catalog.md` — 177 rows (~100 infantry systems,
  38 vehicle weapons, 35 attachments), proposed loadout slot model with
  origin gating. Verified from search results rather than full pages, with
  items needing a second pass listed inside. No final numbers yet.
- `special-buildings-catalog.md` — 60 verified facilities (45 across the
  10 North American regions, including Wright-Patterson, Rock Island
  Arsenal, Scott, and Whiteman in the Midwest, plus 15 starter examples
  across other continents), each with real location, function,
  recognizability, and a function-grounded bonus mechanism (no numbers
  yet). Borderline placements flagged for Tyler to confirm once map
  boundaries are drawn: Bullion Depository (Fort Knox) and Oak Ridge
  between Midwest and Southeast, Itaipu Dam, Suez Canal.
- One consistent balance pass is still needed before any catalog numbers
  become game data.

## Still open — do not fill with defaults

- What map-size small/medium/large means: same region at coarser/finer hex
  detail, or a smaller slice of it.
- Final tactical cap: 6v6 vs 8v8.
- Upkeep on/off (v1 proposed upkeep as the economy limiter; unconfirmed).
- Veteran roster cap (v1 proposed cap 12, up to 3 deployable; unconfirmed)
  and whether a veteran that dies is gone forever (model B assumed yes;
  not re-confirmed after the Dec 3 revisions).
- Whether Tyler is building solo and how much Godot 4 experience he has.
- Tyler's review of design sections 5–9: DONE 2026-12-04 (looked good;
  origin was the only item raised). No longer pending.
- Save the plan, scaffold the project, or both (asked 2026-12-03 04:32 UTC;
  unanswered — revisions came instead, then the mockup-first sequence on
  2026-12-04 superseded it for now).

## Next step

Mockup refinement is in progress in chat; Tyler is checking the latest
screens on his phone. Wait for his report, fold in his fine-detail
changes, then create the detailed final design and implementation plan.
No build work has been started from this log.
