# Assets

Index of Wartime's visual assets. To avoid duplicating a large asset
tree (and to keep the mockup runnable standalone), the canonical asset
tree lives inside the mockup, under
[`../mockup/assets/`](../mockup/assets/). This `assets/` folder is an
index, not a second copy of the tree — the only file duplicated here
is [`CREDITS.txt`](CREDITS.txt) (24,399 bytes), copied from
`../mockup/assets/photos/CREDITS.txt` for visibility.

## Where things live

- `../mockup/assets/photos/` — 122 subject photos (`.webp`), plus
  `CREDITS.txt` with per-image credits.
- `../mockup/assets/maps/` — 10 region maps (`.webp`): alaska,
  western-canada, eastern-canada, pacific-northwest, great-plains,
  midwest, northeast, california-southwest, southeast,
  mexico-central-america.
- `../mockup/assets/theatre-map.png` — theatre / North America map.
- `../mockup/assets/isr-midwest.webp` — aerial/ISR image.
- `../game/assets/splash.png` — opening splash screen, Tyler-supplied
  art (2026-12-23); also the Godot boot-splash image. See CREDITS.txt.

## Categories (122 photos)

| Prefix | Category | Count |
|---|---|---:|
| `unit-*` | Units | 11 |
| `wpn-*` | Weapons | 24 |
| `att-*` | Attachments | 32 |
| `arm-*` | Armour | 9 |
| `bld-*` | Buildings | 6 |
| `skill-*` | Skills | 17 |
| `tech-*` | Techs | 16 |
| `terrain-*` | Terrain | 7 |

Plus 10 region maps, the theatre map, and the ISR image: 135 asset
files in total under `../mockup/assets/`.

## Credits and licence summary

- Most photos are Wikimedia Commons public-domain / Creative Commons
  images; per-image attributions are in
  [`CREDITS.txt`](CREDITS.txt) — keep that file with the images and
  honour each licence.
- Some web product shots are flagged in the credits as **to check
  before any open-source release** — do not assume they are cleared
  for redistribution.
- The Hellfire and cage-armour images are tight crops; the HEAT image
  is an M830A1 cutaway.

## Drawn symbology

Drawn artwork — 24 squad emblems, building pictograms, APP-6-style
markers, and faction flags — currently exists as inline SVG in the
mockup HTML (`../mockup/index.html`), to be extracted into standalone
assets during implementation.
