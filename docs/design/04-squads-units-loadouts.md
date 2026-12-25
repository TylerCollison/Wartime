# Squads, units & loadouts

## Squads

**Locked decisions:**

- Squads are the element deployed during a game. Battles are fought **one
  squad at a time**; the units of each player's squad are the units
  controlled at the battle level.
- A squad holds **up to 6 units**. Any researched unit may be included.
- Each unit has a **squad cost** directly related to its overall strength,
  and a squad must stay under a **maximum total squad cost** — forcing the
  tradeoff between a few high-power units and many weaker ones.
  **Draft:** the cap is **20**.
- A squad's in-game recruitment cost in Materials is the **total cost of all
  units in the squad**, including loadout costs
  ([11](11-balance.md#loadout-costs)).
- A squad can be recruited during a game only if **all** units in it can be
  fielded — e.g. a squad containing a tank requires a Vehicle Factory first.
  Recruitment gates are detailed in
  [06](06-strategic-layer.md#recruitment).
- A player may create **as many squads as they want**. Squads are designed
  outside a game, in the Squad Editor (reached from the Faction Editor).
- Each squad has its own **emblem**, selectable in the editor from 24 drawn
  emblems, identifying it on the hex grid
  ([10](10-visual-design.md#squad-emblems)).
- Squad hex movement is covered in
  [06](06-strategic-layer.md#squad-movement-on-the-hex-map).

## Units

**Locked:** each unit in a squad represents **a single person or a single
machine** — not a team or formation. (The original roster's "infantry squad"
etc. were renamed accordingly on 2026-12-21.)

The current roster is **12 unit types** (Anti-Air Gunner added as a fourth starting unit, Tyler 2026-12-24):

| Unit | Notes |
| --- | --- |
| Rifleman | Starting unit. |
| Recon Scout | Starting unit. |
| Anti-Tank Gunner | Starting unit. **Anti-tank weapons only** (draft list: Javelin, Carl Gustaf M4, AT4). |
| Anti-Air Gunner | Starting unit. **Anti-air weapons only** (FIM-92 Stinger MANPADS, air-only damage; Sight/Warhead attachments like the Anti-Tank Gunner). |
| Mortarman | Indirect fire; attachments are Fire Control and Ammunition types. |
| Special Forces Operator | Elite infantry. |
| IFV | Infantry fighting vehicle; transports infantry (draft: carries 3). |
| Tank | |
| Artillery | Indirect fire. |
| Attack Helicopter | Air unit. |
| Fighter | Air unit. |
| Drone | Draft: sensor pod fit is unarmed. |

- Every unit has **two separate movement stats**: squad-level movement (hex
  grid) and battle-level movement (tactical grid). There is no movement
  upgrade element in loadouts (removed 2026-12-06); the "Mobility Kits" tech
  was likewise removed ([05](05-technology-economy.md)).
- Unit stats, **including all loadout customisation**, determine unit
  characteristics in squad battles and in auto-resolve simulation alike.
  There is one stat model, not two.
- Each unit's description **describes the actual real-world unit**.
- **Origin is unrestricted** ([03](03-factions.md#faction-model)): origin is
  descriptive metadata only.
- Damage is stated **against target type** (infantry / armour / air) on every
  weapon, and anti-air capability is explicit. Ground direct-fire weapons
  without authored air damage can target air at **−50% accuracy with damage
  vs air capped at 2** (M2.2 tuning, Tyler 2026-12-24; M2.1 −35% still overcorrected; the approved package said
  −25%, second sim pass moved it — see [11](11-balance.md)); weapons with
  authored air damage (Stinger, IFV 25mm, Hydra, AMRAAM) keep theirs, and
  indirect fire cannot target air.
- **Air units cannot capture or hold hexes** — a hex is captured when a
  non-air unit moves into it (locked 2026-12-23,
  [06](06-strategic-layer.md#squad-movement-on-the-hex-map)).

The research catalogs in `research/` (110 candidate units) are background
research, not the roster and not final data.

## Loadouts

**Locked decisions:**

- Loadouts are edited **per squad-unit instance**: from the Squad Editor,
  selecting a unit in a squad. Edits apply only to that unit instance in that
  squad, so the same unit type can have different loadouts in different
  squads.
- A loadout is: **one specific weapon**, **armour**, **one skill**, and
  **attachments**.
- Weapons support **more than one attachment, but only one of each attachment
  type**. Available attachment types depend on the unit (e.g. the Anti-Tank
  Gunner takes Sight and Warhead attachments; the Mortarman takes Fire
  Control and Ammunition).
- **Every attachment option states its actual numeric/conditional in-game
  effect.** No vague text ("can pop a cover screen, no stat change" was the
  example that prompted the audit). Example, draft: smoke launcher — once per
  battle, 1 AP, this unit and adjacent friendly units cannot be targeted by
  direct fire until your next turn.
- **Every attachment has a stat tradeoff** — a benefit paired with a cost in
  another stat — plus a Materials cost (sometimes upkeep), folded into
  loadout/squad totals. Armour and skill choices also cost Materials. There
  are no free strictly-better options. See
  [11](11-balance.md#attachment-tradeoffs).
- Attachment "None" is shown as a drawn slashed-socket symbol, not an empty
  rail photo.
- The Loadout screen's "Resulting Unit" is graphical: weapon, armour, skill,
  and attachment images with the resulting stats. Flat-stat effects fold into
  these totals (and into Deployment totals).

### Flat modifiers, not conditional ones

**Locked direction (2026-12-21):** flat, legible modifiers over conditional
ones. Concretely:

- **Bipod has no "when stationary" qualifier** — it is a flat accuracy
  modifier (with a tradeoff since the balance pass).
- **Optics and the Marksman skill affect range and accuracy as flat stats**,
  not accuracy at a specific range. Draft values before the balance pass:
  ACOG/Advanced/Thermal +1 range with +5/+5/+4% accuracy; Red Dot /
  Close-Range Sight −1 range with +8% accuracy; Marksman +1 range and +5%
  accuracy. (The balance pass added tradeoffs; treat exact numbers as draft
  and superseded where they conflict — [11](11-balance.md).)
- **Light armour gives +1 Battle Move** (medium +0, heavy −1, draft).

## Skills

- **17 skills.** Each unit takes one special-training skill in its loadout.
- **Every skill states its concrete numeric effect** on the Unit Details
  screen and, from the same source, on Loadout skill cards. This is the one
  place explanatory text is wanted in the UI
  ([10](10-visual-design.md#functional-only-ui-text)).
- Examples (draft numbers): Medic spends 1 AP to restore 3 HP to an adjacent
  friendly infantry unit; Scout gives its squad +1 hex-map sight and detects
  concealed squads within 2 hexes; Pathfinder makes forest cost 1 movement
  instead of 2; Reactive Armour Crew takes 2 less damage from anti-armour
  hits.
- Heal-type skills have limits (Medic / Driver-Mechanic) since the balance
  pass; exact values draft.

> **Gap:** the full list of 17 skill names and their exact draft numbers
> lives in the mockup data, not in the design record these docs were written
> from. Extracting it into a data table is part of implementation
> ([implementation plan](../implementation-plan.md#data-models)); it is not
> invented here.

## Armour

- Armour is a loadout choice per unit, with tiers (9 armour images in the
  mockup at the imagery stage).
- Armour trades protection against mobility: lightest +1 Battle Move, medium
  +0, heavy −1 (draft).
- Armour choices cost Materials, folded into squad totals.
- **Armour is tech-gated** (locked 2026-12-23): light/standard tier per
  category is starting; medium and heavy tiers each require their armour
  tech ([05](05-technology-economy.md#starting-state)). Locked tiers show
  disabled in Loadouts with the tech name and Gold cost.

M2.3: squad names are editable after creation in the Squad Editor; deleting a squad asks for confirmation; Squad Editor scroll position is preserved across changes; Add to Squad sits at the top of Unit Details; whole catalog cards are tap targets; skill Materials/upkeep costs are included in every displayed squad/unit total (root cause was Squad Editor totals using base unit cost).

M2.4: one cost computation (`GameModel.cost_breakdown`) prices base + weapon + armour + skill + attachments for Materials and upkeep; blank weapon/armour entries resolve to the unit's defaults everywhere (stats and cost alike — previously a blank entry fought in light armour but was priced without its −20 Materials / −1 upkeep, and catalog/Unit Details showed bare base cost while the Squad Editor charged the default-loadout price). Catalog and Unit Details now show the default-loadout cost; Unit Details option rows state component costs and list armour options.
