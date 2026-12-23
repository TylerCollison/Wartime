# Wartime — design documentation

The complete design record for Wartime as of **2026-12-22**: design and
interactive mockup complete, implementation not started.

## How to read these docs

Every rule and number is labelled by state:

- **Locked decision** — decided; build to it.
- **Draft / current mockup value** — present in the mockup, expected to change
  with tuning or playtesting. Almost every number in these docs is draft.
- **Open** — explicitly undecided. Collected in
  [13-open-questions.md](13-open-questions.md); do not fill with a default.

Where a later decision superseded an earlier one, the superseded version is
mentioned only to prevent it being rebuilt by accident.

## Contents

1. [Overview](01-overview.md) — what the game is, core loop, players, victory,
   game configuration.
2. [Worlds, regions & persistence](02-worlds-regions-persistence.md) —
   persistent worlds, the 10 draft North America regions, region bonuses,
   supply lines, LAN transfer.
3. [Factions](03-factions.md) — customisation, flags, Gold and record.
4. [Squads, units & loadouts](04-squads-units-loadouts.md) — squad building,
   the unit roster, weapons, attachments, armour, skills.
5. [Technology & economy](05-technology-economy.md) — the 68-tech tree, Gold,
   Materials.
6. [Strategic hex layer](06-strategic-layer.md) — the hex board, buildings,
   special buildings, construction, recruitment, movement.
7. [Fog of war](07-fog-of-war.md) — visibility states, sight ranges,
   concealment, pass-device hand-off.
8. [Tactical battles & Deployment](08-tactical-battles-deployment.md) — the
   XCOM-like battle layer and the Deployment step.
9. [Auto-resolve simulation](09-auto-resolve.md) — the approved simulation
   design (noted only; not in the mockup).
10. [Visual design — "Situation Room"](10-visual-design.md) — design language
    and imagery rules.
11. [Balance state](11-balance.md) — the 2026-12-22 balance pass and its
    principles.
12. [Screens & flow](12-screens-flow.md) — screen inventory and navigation
    rules from the mockup.
13. [Open questions](13-open-questions.md) — everything explicitly undecided.

Implementation planning lives in
[../implementation-plan.md](../implementation-plan.md).
