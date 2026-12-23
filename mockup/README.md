# Mockup

Interactive design mockup for Wartime (Godot turn-based strategy game):
a clickable reference for implementation, not the game itself. All
numbers in it are draft balance, Tyler's to tune.

## How to view

Open `index.html` directly in a browser, or serve this folder:

```sh
cd mockup
python3 -m http.server
```

then open <http://localhost:8000/>. The mockup is standalone: CSS and
JS are inline in `index.html`, and all imagery is local under
`assets/`. The only external reference is Google Fonts, with local
font fallbacks if offline.

## Contents

- `index.html` — the whole mockup (354,765 bytes).
- `assets/photos/` — 122 subject photos (`.webp`): 11 `unit-*`,
  24 `wpn-*`, 32 `att-*`, 9 `arm-*`, 6 `bld-*`, 17 `skill-*`,
  16 `tech-*`, 7 `terrain-*`; plus `CREDITS.txt` (per-image credits).
- `assets/maps/` — 10 region maps (`.webp`): alaska, western-canada,
  eastern-canada, pacific-northwest, great-plains, midwest, northeast,
  california-southwest, southeast, mexico-central-america.
- `assets/theatre-map.png` — theatre / North America map.
- `assets/isr-midwest.webp` — aerial/ISR image used in the mockup.

See [`../assets/README.md`](../assets/README.md) for the asset index
and credits/licence summary.

## Screens (brief inventory)

Main menu / faction setup, theatre (North America) and region maps,
hex board with terrain-tinted hexes over a satellite-graded region
map, unit catalog, Unit Details, Loadout (weapons/attachments/armour/
skills), tech tree, Deployment, Tactical Battle, and Game Results
(Gold breakdown). Visual design: "Situation Room" — gritty real-war-room
inspiration with restrained near-future flair.
