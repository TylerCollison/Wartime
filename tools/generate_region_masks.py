#!/usr/bin/env python3
"""Generate World-screen region masks from the theatre basemap.

The mockup's region polygons were crude octagons floating over the
map (Tyler, 2026-12-23: overlays must align tightly, looking like
sections of the map). Instead: clean the baked-in region fills /
hatching / brass box out of theatre-map.png, derive a land mask from
the cleaned basemap colours, assign land pixels to regions by
geographic boundary polygons (720x520 view coords), and emit one
alpha mask + outline per region. The game tints the masks with owner
colours, so region sections follow coastlines, the Great Lakes and
Hudson Bay exactly.

Outputs:
  game/assets/theatre-map-clean.png
  game/assets/region-masks/<region>.png
  game/assets/region-masks/<region>-outline.png
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..")
SRC = os.path.join(ROOT, "game/assets/theatre-map.png")
OUT_DIR = os.path.join(ROOT, "game/assets/region-masks")
CLEAN = os.path.join(ROOT, "game/assets/theatre-map-clean.png")

# Geographic boundary polygons in 720x520 view coordinates. Coast
# alignment comes from the land mask; these lines only divide land
# between neighbouring regions (state/province lines, rivers,
# mountain fronts, the US/Canada and US/Mexico borders).
REGIONS = {
    "alaska": [(0,0),(192,0),(192,150),(205,185),(228,222),(245,252),
               (215,262),(150,250),(60,230),(0,200)],
    "western_canada": [(192,0),(438,0),(438,120),(430,200),(425,267),
                       (330,267),(270,262),(245,252),(228,222),(205,185),(192,150)],
    "eastern_canada": [(438,0),(720,0),(720,300),(640,300),(590,285),
                       (540,292),(515,282),(470,272),(425,267),(430,200),(438,120)],
    "pacific_northwest": [(245,252),(270,262),(330,267),(338,300),
                          (332,342),(262,342),(255,300)],
    "great_plains": [(330,267),(425,267),(425,452),(398,452),(372,430),
                     (350,405),(338,380),(332,342),(338,300)],
    "midwest": [(425,267),(470,272),(515,282),(515,388),(470,392),(425,388)],
    "northeast": [(515,282),(540,292),(590,285),(640,300),(640,372),
                  (575,378),(515,388)],
    "california_southwest": [(255,300),(262,342),(332,342),(338,380),
                             (350,405),(372,430),(398,452),(330,458),
                             (285,440),(262,390)],
    "southeast": [(425,388),(470,392),(515,388),(575,378),(600,400),
                  (585,452),(560,488),(535,468),(500,455),(455,440),(425,452)],
    "mexico_central_america": [(285,440),(330,458),(398,452),(425,452),
                               (455,440),(500,455),(505,485),(470,520),
                               (330,520),(300,485)],
}

BAKED = {(60,72,40),(67,79,43),(85,45,32),(41,65,74)}  # flat region fills
LAND = (38,46,34)

def main():
    im = Image.open(SRC).convert("RGB")
    w, h = im.size
    scale = w / 720.0
    arr = np.array(im).astype(int)
    r, g, b = arr[:,:,0], arr[:,:,1], arr[:,:,2]
    baked = np.zeros((h, w), bool)
    for col in BAKED:  # exact + near (antialiased variants, e.g. Maine)
        baked |= (np.abs(r-col[0]) < 6) & (np.abs(g-col[1]) < 6) & (np.abs(b-col[2]) < 6)
    hatch = (r > 55) & (g > 55) & (b < 50) & (np.abs(r - g) < 12)
    hatch[:, :int(410 * scale)] = False
    hatch[int(280 * scale):, :] = False
    brass = (r > 150) & (g > 100) & (b < 110) & (r > g + 25)
    # Baked fills sit on land -> neutral land colour. Hatch/brass sit
    # on land and water -> inpaint from a blurred copy so no fake
    # land stripes appear in Hudson Bay / the lakes.
    clean = arr.copy()
    clean[baked] = LAND
    blurred = np.array(Image.fromarray(clean.astype("uint8"))
                       .filter(ImageFilter.GaussianBlur(14))).astype(int)
    inpaint = hatch | brass
    clean[inpaint] = blurred[inpaint]
    clean_im = Image.fromarray(clean.astype("uint8"))
    clean_im.save(CLEAN)

    # Land mask from cleaned colours: land is olive (b < g), water
    # is blue (b > g). Labels are bright and excluded by r < 100.
    cr, cg, cb = clean[:,:,0], clean[:,:,1], clean[:,:,2]
    land = (cb < cg - 2) & (cg > cr - 5) & (cr < 100)
    land_im = Image.fromarray((land * 255).astype("uint8"))
    land_im = land_im.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))
    land = np.array(land_im) > 0

    os.makedirs(OUT_DIR, exist_ok=True)
    for region_id, pts in REGIONS.items():
        poly = Image.new("L", (w, h), 0)
        ImageDraw.Draw(poly).polygon(
            [(x * scale, y * scale) for x, y in pts], fill=255)
        mask = np.where(land, np.array(poly), 0).astype("uint8")
        mask_im = Image.fromarray(mask)
        # White RGB, alpha = mask, so Godot modulate tints it.
        rgba = np.zeros((h, w, 4), "uint8")
        rgba[:,:,:3] = 255
        rgba[:,:,3] = mask
        Image.fromarray(rgba).save(os.path.join(OUT_DIR, region_id + ".png"))
        # Outline: mask edge (dilate minus erode), ~2px at 1440 wide.
        dil = np.array(mask_im.filter(ImageFilter.MaxFilter(3))) > 0
        ero = np.array(mask_im.filter(ImageFilter.MinFilter(3))) > 0
        edge = (dil & ~ero)
        rgba2 = np.zeros((h, w, 4), "uint8")
        rgba2[:,:,:3] = 255
        rgba2[:,:,3] = edge * 255
        Image.fromarray(rgba2).save(
            os.path.join(OUT_DIR, region_id + "-outline.png"))
        print(region_id, int((mask > 0).sum()))
    print("wrote", CLEAN, "and", len(REGIONS), "masks to", OUT_DIR)

if __name__ == "__main__":
    main()
