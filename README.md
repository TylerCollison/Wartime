# Wartime

A modern-military, turn-based strategy game for **2–4 players, hotseat only,
no AI**, built with **Godot** for **Windows and Android** with ultra-light
system requirements. It plays like a digital board game: a Civilization-style
strategic layer on a hex map of a real-world region, with XCOM-like tactical
squad battles when squads clash — or an auto-resolve simulation, chosen per
game.

Factions and worlds persist between games. You customise a faction (flag,
squads, unit loadouts, researched technology), fight over real regions of a
persistent world, earn Gold from game results, and spend it on technology
between games. Regional control carries over; the units and buildings of a
single game do not.

## Status

- **Design + interactive mockup: complete as of 2026-12-22.** The mockup in
  [`mockup/`](mockup/) is a clickable HTML prototype of every screen, with the
  final visual design language applied. It is a design artefact, not the game.
- **Implementation: M1 complete (2026-12-23).** The Godot project in
  [`game/`](game/) plays a full hotseat strategic game start to finish
  (setup, hex board, economy, construction/recruitment, movement, fog,
  HQ-capture victory, Gold, region flip, save/resume) on top of the M0
  skeleton; combat resolution is a flagged draft force-value model
  pending M2 (auto-resolve simulation) and M3 (tactical battle); see
  [`docs/implementation-plan.md`](docs/implementation-plan.md). Milestone
  builds are published as GitHub Releases for device testing.
- Balance numbers throughout the design docs are **draft** — they come from a
  static balance audit and pass (2026-12-21/22), not from playtesting.

## Repository layout

| Path | Contents |
| --- | --- |
| `README.md` | This file. |
| [`docs/design/`](docs/design/) | The full design documentation — every locked decision, draft value, and open question. Start at [`docs/design/README.md`](docs/design/README.md). |
| [`docs/implementation-plan.md`](docs/implementation-plan.md) | Godot 4 architecture, milestones, testing and balance-simulation approach. |
| [`docs/development-environment.md`](docs/development-environment.md) | Toolchain setup (Godot, JDK, Android SDK), headless build/test/screenshot commands, verified export proof. |
| [`tools/`](tools/) | Development tooling, including the UI screenshot harness. |
| [`game/`](game/) | The Godot 4 project (in `game/` so docs/mockup/research stay outside the import/export tree). |
| `mockup/` | Interactive HTML design mockup (all screens and overlays). |
| `assets/` | Images used by the mockup, plus the image credits file. |
| `research/` | Background research catalogs (units, weapons/attachments, special buildings, visual design). Research, not final game data. |

## Opening the mockup

Serve the `mockup/` folder with any static file server and open it in a
browser, for example:

```sh
cd mockup
python3 -m http.server 8000
# then visit http://localhost:8000
```

Opening `mockup/index.html` directly from disk also works in most browsers,
but a local server is the reliable route (relative asset paths and fonts).

## Image credits — please read

> **Many images in this repository are Wikimedia Commons photographs under
> public-domain or Creative Commons licences, with attribution recorded in the
> credits file in `assets/`. Some images are web-sourced product shots that
> are explicitly flagged in that credits file: they must be checked, licensed,
> or replaced before anyone relies on them for an open-source release.**
>
> Wartime is a personal-use project. It may be open sourced; it will not be
> sold. The flagged images are the known gap between "fine for personal use"
> and "safe to redistribute" — see
> [open questions](docs/design/13-open-questions.md#image-credits-before-any-open-source-release).

## Design documentation

The design docs distinguish three states throughout:

- **Locked decision** — decided by the designer; build to it.
- **Draft / current mockup value** — a number or rule in the mockup that is
  expected to change with tuning or playtesting.
- **Open** — explicitly undecided; do not fill with a default.

Start with the [design index](docs/design/README.md), then
[overview](docs/design/01-overview.md).
