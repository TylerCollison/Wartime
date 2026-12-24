#!/usr/bin/env python3
"""Generate game/data/hex_terrain.json.

The mockup's authored REGION_TERRAIN (7x4) is the geography table: each
cell's terrain read off the geography under it on the region basemap
(Lake Michigan water, Milwaukee/Chicago/Peoria urban, etc.). Map size
is hex density over the same region (locked 2026-12-23; sizes
quadrupled then doubled in area 2026-12-23 per Tyler
M1/M1.2 feedback), so Small (14x9), Medium (20x11) and Large (28x17) all sample the authored table at the hex
centre's normalised position (nearest authored cell). That keeps all
three densities registered to the same geography instead of inventing
three separate maps.
"""
import json
from pathlib import Path

# Mockup REGION_TERRAIN, in REGION_MAPS order.
MEDIUM = {
    "alaska": ["ohhhooo", "offffff", "wfhhhhf", "wffhwww"],
    "western_canada": ["fhfffff", "hfffooo", "hhoouoo", "hhuoooo"],
    "eastern_canada": ["fffffff", "fffffff", "fufhfuf", "wfufuff"],
    "pacific_northwest": ["ffuhooo", "fffooof", "wfffoof", "fufoooo"],
    "great_plains": ["hhoooou", "oooooou", "oooooou", "ooooohu"],
    "midwest": ["ofoouwf", "ooouwfo", "oooouoo", "fouoooo"],
    "northeast": ["ffhffff", "offfffw", "fhuuuuw", "fuuuuww"],
    "california_southwest": ["hhooooh", "hoouooo", "woooooo", "uuoooou"],
    "southeast": ["ohhhhfh", "hoouooo", "woooooo", "uuoooou"],
    "mexico_central_america": ["hhoohoo", "fhhuhfw", "wfuhhff", "wffufff"],
}
SIZES = {"small": (14, 9), "medium": (20, 11), "large": (28, 17)}


def sample(rows, cols, nrows):
    out = []
    for r in range(nrows):
        line = ""
        for c in range(cols):
            # Hex centre in normalised region coordinates (odd rows offset).
            x = (c + 0.5 + (0.5 if r % 2 else 0.0)) / (cols + 0.5)
            y = (r + 0.5) / nrows
            mc = min(6, int(x * 7))
            mr = min(3, int(y * 4))
            line += rows[mr][mc]
        out.append(line)
    return out


def main():
    data = {}
    for region, rows in MEDIUM.items():
        data[region] = {}
        for size, (cols, nrows) in SIZES.items():
            data[region][size] = sample(rows, cols, nrows)
    out = Path(__file__).resolve().parent.parent / "game" / "data" / "hex_terrain.json"
    out.write_text(json.dumps(data, indent=1) + "\n")
    print("wrote", out)


if __name__ == "__main__":
    main()
