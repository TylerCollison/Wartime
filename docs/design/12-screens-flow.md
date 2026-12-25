# Screens & flow

Screen inventory and navigation rules from the interactive mockup
(`mockup/`), which is the visual reference. The Situation Room language
([10](10-visual-design.md)) runs across all screens and overlays, and UI
text is functional-only.

## Screens

| Screen | Purpose / notes |
| --- | --- |
| **Main Menu** | HQ briefing wall: status strip with Zulu clock, theatre map, ISR inset, briefing panel, ticker with real campaign state. Buttons only: **Worlds** (brass primary), **Factions**, **Settings** (disabled in mockup). |
| **Worlds** | List of persistent worlds + Create New World. **Receive-world button lives here**, not on the individual World screen. |
| **World** | One persistent world: ownership-tinted real-geography map, summary of all players in the world (no Gold), Add Faction (with confirmation), region selection from the map only, Continue/Start game, Last Game Results. |
| **New Game pop-up** | A pop-up over the World screen, not a standalone screen. Players selected from the world's joined factions; map size (coarser/finer hex detail — no game-length setting), fog On/Off, battle mode Fight / Auto-Resolve. Back button: "Back to World". |
| **Strategic** | The hex board: full-screen region map, hexes, action buttons, Materials counter, End Turn. Overlays: Construction, Destroy Building confirmation, Recruit Squad, Hex Details (Inspect), turn-economy, pass-device, Contact prompt, auto-resolve confirmation. |
| **Deployment** | Attacker-only unit selection manifest before a tactical battle ([08](08-tactical-battles-deployment.md#deployment)). Absent in Auto-Resolve games. |
| **Tactical Battle** | Square-grid (draft) squad battle: 2 AP, cover, overwatch, photographic unit counters on aerial terrain. |
| **Factions** | List of factions (name + motto cards) + Create New Faction. **Receive Faction button lives here**, not in the Faction Editor. |
| **Faction Editor** | Edit name/motto/flag (two free colours, no player #). Gateway to Squads and Technology. |
| **Squads** | Create/manage unlimited squads; Squad Editor sets units and emblem. Reached from the Faction Editor. |
| **Unit Catalog** | Opens from the Squad Editor Add button. Cards show stats, no per-unit description. |
| **Unit Details** | Selecting a unit in the Catalog: all stats, picture, real-world description, every skill's numeric effect, Add to Squad. |
| **Technology** | Prerequisite tree of 68 techs; buy with Gold. **Only from the Faction Editor.** |
| **Loadouts** | Per-squad-unit weapon/armour/skill/attachments with graphical Resulting Unit. **Only from the Squad Editor, by selecting a unit in a squad.** |
| **Game Results** | Per-player Gold breakdown (placement/territory/destruction/special buildings), totals, balances. Reached via "Last Game Results" on the World screen. No "How Gold is earned" section. |

## Navigation rules

**Locked:**

- Main Menu: **Factions / Worlds / Settings** only.
- **Technology only from the Faction Editor** — not from the main menu or
  top nav.
- **Loadouts only from the Squad Editor unit** — edits apply to that unit
  instance in that squad only.
- **Squads** accessible from the Faction Editor.
- **Faction Editor** reachable only by selecting a faction on the Factions
  screen.
- **Unit Catalog** opens from the Squad Editor Add button; selecting a unit
  opens **Unit Details**.
- **Game Setup / New Game** reachable only from the World screen, as a
  pop-up over it; region selectable from the map only, no list.
- **Receive buttons on list screens:** Receive Faction on Factions,
  receive-world on Worlds — not inside the editors/individual world.
- Add Faction to a world requires a confirmation step.

M2.3: Settings is functional (Text Size); confirmations before deleting a squad, recruiting, and ending a turn; next-player pop-up at every turn change.
