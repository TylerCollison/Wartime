# Factions

## Faction model

**Locked decisions:**

- A faction is **fully customisable but grounded in reality**: name, motto,
  flag, squads, unit loadouts, and researched technology. The hardware is
  real-world; the faction itself is the player's invention.
- Factions are **persistent between games** and are customised **outside** an
  active game. Everything that happens to a faction (Gold, tech, record)
  carries over.
- **Multiple factions can live on one device**, so several players can share
  a single device. (This superseded an earlier one-profile-one-faction rule
  as a device-level limit.)
- There is **no "player #" on a faction**. Player number is relevant to a
  world/game, not inherent to a faction.
- Each faction has a **UUID identity**. On LAN transfer, receiving a faction
  whose UUID matches an existing one replaces the existing copy (same rule
  for worlds) — see
  [02](02-worlds-regions-persistence.md#cross-device-transfer-lan).
- **Flag:** any **two player-chosen colours**, freely picked — no quick
  presets. The faction's primary colour identifies its territory on the hex
  board ([06](06-strategic-layer.md#ownership-display)).
- **Origin is unrestricted.** No faction is limited to any real-world origin:
  a Russian tank and a Chinese jet in the same faction is fine. Origin is
  descriptive metadata on units/weapons only; what gates anything is
  research and cost. There is no arsenal-origin choice in the Faction Editor.

## Gold and record

- A faction holds a **Gold** balance (the meta currency,
  [05](05-technology-economy.md#gold--the-meta-currency)). **New factions
  start at 0 Gold.**
- A faction carries a **win/loss record**; example factions in the mockup are
  kept consistent with their records (owned techs vs. games played) after the
  balance pass ([11](11-balance.md)).
- Gold is a faction stat, never a world stat — it does not appear in world
  summaries ([02](02-worlds-regions-persistence.md)).

**No catch-up mechanism (locked 2026-12-23):** there is no explicit
mechanism to bring a brand-new 0-Gold faction level with established
factions. New factions get stronger through superior tactics and by
fighting factions of similar strength. The starting-technology floor that
prevents a hard deadlock is in
[05](05-technology-economy.md#starting-state).

## Editing flow

- Faction Editor is reachable only by selecting a faction on the Factions
  screen.
- **Technology** is accessible only from the Faction Editor.
- **Squads** are managed from the Faction Editor; **Loadouts** only from the
  Squad Editor, by selecting a unit in a squad
  ([04](04-squads-units-loadouts.md#loadouts)).
- "Receive Faction" (LAN transfer) lives on the Factions screen, not in the
  Faction Editor.

Full navigation rules: [12](12-screens-flow.md).

M2.3 (Tyler 2026-12-24): new factions are created with five starting squads (Rifle, Recon, Anti-Armour, Air Defence, Combined Arms — starting units only, no attachments/skills); existing factions unchanged. Flag symbol is changeable in the Faction Editor (star default; chevrons, wings, shield, spearhead, anchor, gear, flame, falcon, compass, mountain, eye), persisted and rendered wherever the flag renders.
