# Tactical battles & Deployment

Applies to games in **Fight** battle mode. In **Auto-Resolve** games there
is no Deployment screen and no tactical battle — see
[09](09-auto-resolve.md).

## Tactical battle

**Locked decisions:**

- Battles are fought **one squad at a time**. The units of each player's
  squad are the units controlled at the battle level.
- **2 action points** per unit per turn, XCOM-style.
- **Cover** and **overwatch** are core mechanics.
- Unit characteristics in battle come from unit stats **including all
  loadout customisation** — the same effective stats the auto-resolve
  simulation uses. One stat model.
- Each unit's **Battle Move** (tactical-grid movement) is a separate stat
  from its Hex Move ([04](04-squads-units-loadouts.md#units)). Armour
  modifies it (light +1 / medium +0 / heavy −1, draft).
- **Indirect fire** (Mortarman, Artillery) is balanced with: a **minimum
  range**, **half the cover penalty** applied to its shots, **no firing
  after moving**, and an **opening shot** in round 1 before direct fire
  and before shorter-ranged attackers close (M2.1). Mortar output is
  capped below artillery.
- **Ground vs air:** ground direct-fire weapons without authored air
  damage target air at −50% accuracy, damage vs air capped at 2;
  authored anti-air weapons (Stinger, IFV 25mm) keep their values;
  indirect fire cannot target air (M2.1, [11](11-balance.md)). The Stabilizer
  attachment's "no penalty for firing after moving" carries an explicit
  **indirect-fire carve-out** — it does not override the indirect-fire ban
  (fixed 2026-12-22, [11](11-balance.md)).
- Conditional effects (smoke screens, active protection, flares, Medic
  healing, auras) behave as written on the attachment/skill; the same
  definitions feed auto-resolve.

**Draft / current mockup:**

- The tactical grid is a **square grid** in the mockup. (Grid shape was a
  mockup choice, not separately locked.)
- Cover values by terrain/fortification are draft; the auto-resolve design
  records the current draft set ([09](09-auto-resolve.md#hit-chance)).
- The tactical board uses aerial terrain tiles with photographic unit
  counters ([10](10-visual-design.md)).

**Open:** reinforcement/reserve-pool mechanics from early design discussion
were never confirmed into the current design and are not in the mockup flow;
treat as undecided, not as a feature. Battle-level detail beyond the above
(initiative order, exact overwatch triggers, retreat rules in Fight mode) is
implementation design still to be done — the auto-resolve design in
[09](09-auto-resolve.md) is the most detailed combat model currently
approved and should be kept consistent with Fight mode.

## Deployment

**Locked (confirmed by the designer 2026-12-23):**

- **Deployment is a separate step before the tactical battle**, in which
  units are selected for the battle. It is presented as a unit manifest.
- Deployment is shown **only to the attacker** — the attacker selects which
  units to commit. The defender fights with the squad as it stands and goes
  straight to the battle.
- Flat-stat loadout effects fold into Deployment totals.
