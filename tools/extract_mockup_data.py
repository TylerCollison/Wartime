#!/usr/bin/env python3
"""Extract Wartime authored game data from mockup/index.html into game/data/*.json.

Method
------
The mockup keeps its authored data in plain JS `var NAME = <literal>;`
structures inside one big IIFE mixed with DOM code. Rather than retyping
numbers (or regex-scraping them), this script:

1. Locates each named data structure in the HTML and slices out its source
   text with a bracket/string-aware scanner.
2. Evaluates ONLY those slices with Node (they are pure data literals plus
   two pure helper functions, buildingEffect/buildingSight) and reads the
   result back as JSON. UNIT_CATALOG references INF_WEAPONS, so slices are
   evaluated in dependency order in one Node process.
3. Normalises the raw structures into the versioned game/data schema:
   stable snake_case ids, cross-references by id, weapon damage/accuracy
   split by target type (parsed from the authored weapon labels, which are
   the only place the split values exist), attachment conditional effects,
   skill numeric effects (parsed from the authored effect text), and tech
   unlocks derived by inverting every unit/weapon/attachment/building
   tech gate (each non-starting tech must invert to exactly one unlock).

Representation choices / assumptions (also see tools/audit_data.py):
- Attachment identity is the option key (e.g. "thermal", "lrf"), not
  slot+option: the same option can be offered in several slots
  (thermal in optic+atsight, lrf in atsight+mfire+firecontrol) and one
  tech unlocks it, so it is ONE attachment with a `slots` list. The
  "none"/baseline option of each slot is not an attachment.
- Weapons whose label says "dmg N vs ground" deal N to both infantry and
  armour (the mockup never splits ground damage further); "cannot target
  air" becomes damage.air = null. Ground direct-fire labels instead say
  "air: -50% acc, dmg capped 2" (M2.2): damage.air stays null in data and
  the derived air shot is computed in GameModel.effective_stats from
  game_rules.json, so authored air damage remains distinguishable. The
  Stinger label ("dmg 4 vs air, cannot target ground") parses to air-only. Accuracy is stored per target type;
  a single authored accuracy applies to every targetable type, the
  Fighter AIM-120 split (71 vs air / 69 vs ground) is parsed as authored.
- A weapon with no tech gate on a tech-gated unit (e.g. the Tank's APFSDS)
  is that unit's default weapon: tech_gate = null, starting = false,
  default_for_units lists the unit(s). Only M4, AT4 and the Stinger are `starting` (the four starting units' weapons).
- Armour has no tech gate in the mockup; per Tyler 2026-12-23 armour is
  locked behind techs, so tools/authored_overlay.json (authored data not
  in the mockup) gates the medium/heavy tier of each category behind one
  new tech each (light/standard tier stays starting) and is merged on
  every extraction run. Skills remain ungated. The overlay also carries
  the HQ override (Tyler 2026-12-23: HQ produces +100 Materials/turn
  draft income; one HQ per player per region, losing it eliminates).
- Special buildings: the four pre-placed Midwest facilities in the mockup
  (HEX_BUILDINGS + buildingEffect) plus the 41 further facilities Tyler
  approved 2026-12-23 from the research catalog (45 North America total;
  Fort Knox KY and Oak Ridge TN placed in the Midwest), authored in
  tools/authored_overlay.json and merged on every run. The mockup four keep
  their authored effect_text; the overlay's special_building_overrides add
  their location and structured effects fields.
- Unit sight is not a per-unit stat in the mockup; squad sight is 3 if the
  squad contains a Recon Scout or Drone, else 2 (recruitment code). That
  is recorded as stats.squad_sight with its basis, not invented per unit.

Run:  python3 tools/extract_mockup_data.py
Requires: node on PATH. Writes game/data/*.json (schema_version 1 each).
"""

import json
import re
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
MOCKUP = REPO / "mockup" / "index.html"
OUT_DIR = REPO / "game" / "data"
PHOTOS = REPO / "mockup" / "assets" / "photos"
MAPS = REPO / "mockup" / "assets" / "maps"

# Data structures to lift out of the mockup, in evaluation order.
VARS = [
    "worldRegions", "REGION_BONUSES", "REGION_ADJ", "REGION_MAPS",
    "BUILD_MENU", "BUILDING_EFFECTS", "BUILDING_PHOTOS", "HEX_BUILDINGS",
    "TECHS", "INF_WEAPONS", "UNIT_CATALOG", "UNIT_DESCS", "SKILL_DESCS",
    "SKILL_STAT_EFFECTS", "SKILL_COSTS", "ARM_COSTS", "ATTACHMENT_DEFS",
    "ATTACH_TYPES_BY_CAT", "ATTACH_TYPES_BY_UNIT", "ARM_LABELS",
    "SKILL_PHOTOS",
]
FUNCS = ["buildingEffect", "buildingSight"]


def slice_js(html: str, pattern: str) -> str:
    """Return source text starting at `pattern` up to the terminating ';'
    at bracket depth 0 (string- and comment-aware)."""
    m = re.search(pattern, html)
    if not m:
        raise SystemExit(f"could not find {pattern!r} in mockup")
    i = m.start()
    depth = 0
    seen_brace = False
    quote = None
    while i < len(html):
        c = html[i]
        if quote:
            if c == "\\":
                i += 2
                continue
            if c == quote:
                quote = None
        elif c in "'\"`":
            quote = c
        elif c == "/" and html[i + 1:i + 2] == "/":
            i = html.index("\n", i)
            continue
        elif c in "[{(":
            depth += 1
            if c == "{":
                seen_brace = True
        elif c in "]})":
            depth -= 1
            if depth == 0 and seen_brace and pattern.startswith("function"):
                return html[m.start():i + 1]
        elif c == ";" and depth == 0:
            return html[m.start():i + 1]
        i += 1
    raise SystemExit(f"unterminated slice for {pattern!r}")


def load_mockup_data(html: str) -> dict:
    slices = [slice_js(html, rf"var {name}\s*=") for name in VARS]
    slices += [slice_js(html, rf"function {name}\s*\(") for name in FUNCS]
    # buildingEffect returns per-name strings; call it for every building and
    # special-building name the mockup knows, plus buildingSight per name.
    harness = "\n".join(slices) + """
const __names = Object.keys(BUILDING_EFFECTS).concat(
  Object.values(HEX_BUILDINGS).map(b => b.name));
const __effects = {}, __sight = {};
for (const n of __names) { __effects[n] = buildingEffect(n); __sight[n] = buildingSight({name: n}); }
const __out = {__effects, __sight};
for (const n of %s) __out[n] = eval(n);
process.stdout.write(JSON.stringify(__out));
""" % json.dumps(VARS)
    proc = subprocess.run(["node", "-e", harness], capture_output=True, text=True)
    if proc.returncode != 0:
        raise SystemExit(f"node evaluation of mockup data failed:\n{proc.stderr}")
    return json.loads(proc.stdout)


def snake(name: str) -> str:
    s = re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")
    return s


def split_label(label: str):
    """'Name — effect · effect' -> (name, effect_text)."""
    if " — " in label:
        name, rest = label.split(" — ", 1)
        return name.strip(), rest.strip()
    return label.strip(), ""


# ---------------------------------------------------------------- weapons
def parse_weapon(v: str, label: str, s: list, tech, unit_ids: list) -> dict:
    name, effect = split_label(label)
    dmg, rng, acc, mat, up = s
    damage = {"infantry": None, "armour": None, "air": None}
    for amount, target in re.findall(r"dmg (\d+) vs (infantry|armour|air|ground)", effect):
        amount = int(amount)
        if target == "ground":
            damage["infantry"] = amount
            damage["armour"] = amount
        else:
            damage[target] = amount
    unarmed = "unarmed" in effect
    if unarmed:
        damage = {"infantry": None, "armour": None, "air": None}
    # Accuracy: split form "acc 71% vs air · acc 69% vs ground" or single.
    accuracy = {"infantry": None, "armour": None, "air": None}
    split_acc = re.findall(r"acc (\d+)% vs (air|ground)", effect)
    if split_acc:
        for amount, target in split_acc:
            if target == "ground":
                accuracy["infantry"] = int(amount)
                accuracy["armour"] = int(amount)
            else:
                accuracy[target] = int(amount)
    elif not unarmed:
        for target in damage:
            if damage[target] is not None:
                accuracy[target] = acc
    min_range = None
    m = re.search(r"min rng (\d+)", effect)
    if m:
        min_range = int(m.group(1))
    # Sanity: label numbers must agree with the s[] stat array.
    label_rng = re.search(r"rng (\d+)", effect)
    if label_rng and int(label_rng.group(1)) != rng:
        raise SystemExit(f"weapon {v}: label rng {label_rng.group(1)} != s rng {rng}")
    if not unarmed and acc not in [a for a in accuracy.values() if a is not None]:
        raise SystemExit(f"weapon {v}: s acc {acc} not in parsed accuracy {accuracy}")
    if not unarmed and dmg not in [d for d in damage.values() if d is not None]:
        raise SystemExit(f"weapon {v}: s dmg {dmg} not in parsed damage {damage}")
    return {
        "id": v,
        "name": name,
        "units": unit_ids,
        "damage": damage,
        "range": rng,
        "min_range": min_range,
        "accuracy": accuracy,
        "indirect": "indirect fire" in effect,
        "anti_air": damage["air"] is not None,
        "unarmed": unarmed,
        "materials_modifier": mat,
        "upkeep_modifier": up,
        "effect_text": effect,
        "image": f"wpn-{v}.webp",
        "tech_gate": tech,
        "starting": False,  # set by caller for M4/AT4
        "default_for_units": [],
    }


# ------------------------------------------------------------------ skills
def parse_skill_effects(name: str, text: str, stat_effects: dict) -> dict:
    """Numeric effect fields parsed from the authored effect text.
    Every skill must yield at least one numeric field; the full text is
    always kept in effect_text so nothing is lost in parsing."""
    fx = {}
    flat = stat_effects.get(name, {})
    if "acc" in flat:
        fx["accuracy_modifier"] = flat["acc"]
    if "rng" in flat:
        fx["range_modifier"] = flat["rng"]
    if "dmg" in flat:
        fx["damage_modifier"] = flat["dmg"]
    m = re.search(r"\+(\d+) damage and \+(\d+)% accuracy against vehicles", text)
    if m:  # Anti-Armour Specialist
        fx["damage_vs_armour"] = int(m.group(1))
        fx["accuracy_vs_armour"] = int(m.group(2))
    m = re.search(r"\+(\d+) damage and \+(\d+)% accuracy against ground targets", text)
    if m:  # CAS Specialist
        fx["damage_vs_ground"] = int(m.group(1))
        fx["accuracy_vs_ground"] = int(m.group(2))
    m = re.search(r"\+(\d+) damage and \+(\d+)% accuracy against aircraft", text)
    if m:  # Interceptor
        fx["damage_vs_air"] = int(m.group(1))
        fx["accuracy_vs_air"] = int(m.group(2))
    m = re.search(r"friendly units get \+(\d+)% accuracy", text)
    if m:  # Spotter aura
        fx["aura_accuracy"] = int(m.group(1))
        fx["aura_applies_to"] = "friendly units shooting at enemies this unit can see"
    m = re.search(r"indirect fire .*? gets \+(\d+)% accuracy", text)
    if m:  # Forward Observer aura
        fx["aura_accuracy"] = int(m.group(1))
        fx["aura_applies_to"] = "friendly indirect fire against targets this unit can see"
    m = re.search(r"within (\d+) tiles in battle get \+(\d+)% accuracy", text)
    if m:  # Commander aura
        fx["aura_accuracy"] = int(m.group(2))
        fx["aura_radius_tiles"] = int(m.group(1))
        fx["aura_applies_to"] = "friendly units within radius"
    m = re.search(r"restore (\d+) HP", text)
    if m:  # Medic
        fx["heal_hp"] = int(m.group(1))
    m = re.search(r"Restores (\d+) HP .*? at most (\d+) times", text)
    if m:  # Driver-Mechanic
        fx["self_repair_hp"] = int(m.group(1))
        fx["self_repair_max_uses"] = int(m.group(2))
    m = re.search(r"\+(\d+) sight for its squad", text)
    if m:  # Scout / Sensor Operator
        fx["squad_sight_modifier"] = int(m.group(1))
    m = re.search(r"detects concealed .*? within (\d+) hexes", text)
    if m:
        fx["concealed_detection_hexes"] = int(m.group(1))
    m = re.search(r"pays (\d+) movement to enter forest hexes instead of (\d+)", text)
    if m:  # Pathfinder
        fx["forest_move_cost"] = int(m.group(1))
    m = re.search(r"\+(\d+) damage to targets in cover", text)
    if m:  # Breacher
        fx["damage_vs_covered_targets"] = int(m.group(1))
        fx["cover_penalty_multiplier"] = 0.5
    m = re.search(r"Takes (\d+) less damage from anti-armour hits", text)
    if m:  # Reactive Armour
        fx["anti_armour_damage_reduction"] = int(m.group(1))
    m = re.search(r"within (\d+) tiles in battle suffer [−-](\d+)% accuracy", text)
    if m:  # EW Operator
        fx["enemy_accuracy_modifier"] = -int(m.group(2))
        fx["enemy_accuracy_radius_tiles"] = int(m.group(1))
    if not fx:
        raise SystemExit(f"skill {name!r}: no numeric effect parsed from {text!r}")
    return fx


# -------------------------------------------------------------- attachments
# Conditional downsides that are not flat stat modifiers, as authored in the
# attachment labels. An attachment's tradeoff is a negative flat modifier
# OR one of these conditional downsides (see audit_data.py).
DOWNSIDE_PATTERNS = [
    r"enemies get \+\d+% acc against this unit[^·]*",
    r"[−-]\d+ dmg against armour",
    r"[−-]\d+% acc against (?:closer|stationary) targets",
]


def parse_attachment(key: str, opt: dict) -> dict:
    name, effect = split_label(opt["label"])
    modifiers = {
        "damage": opt.get("dmg", 0),
        "accuracy": opt.get("acc", 0),
        "range": opt.get("rng", 0),
        "battle_move": opt.get("mov", 0),
    }
    conditional_accuracy = None
    m = re.search(r"\+(\d+)% acc against ([^·]+?) · [−-](\d+)% acc against ([^·]+)", effect)
    if m:  # Laser Rangefinder / Target Tracker
        conditional_accuracy = {
            "accuracy": int(m.group(1)),
            "condition": m.group(2).strip(),
            "else_accuracy": -int(m.group(3)),
            "else_condition": m.group(4).strip(),
        }
    downside = None
    for pat in DOWNSIDE_PATTERNS:
        m = re.search(pat, effect)
        if m:
            downside = m.group(0).strip()
            break
    return {
        "id": key,
        "name": name,
        "slots": [],
        "slot_labels": [],
        "unit_categories": [],
        "units": [],
        "modifiers": modifiers,
        "conditional_accuracy": conditional_accuracy,
        "conditional_downside": downside,
        "conditional_effect_text": effect,
        "materials_cost": opt.get("mat", 0),
        "upkeep_cost": opt.get("up", 0),
        "image": f"att-{key}.webp",
        "tech_gate": opt.get("tech"),
    }


def main() -> int:
    html = MOCKUP.read_text(encoding="utf-8")
    raw = load_mockup_data(html)
    warnings = []

    catalog = raw["UNIT_CATALOG"]
    attach_by_cat = raw["ATTACH_TYPES_BY_CAT"]
    attach_by_unit = raw["ATTACH_TYPES_BY_UNIT"]

    def unit_attach_types(u):
        return attach_by_unit.get(u["id"]) or attach_by_cat[u["cat"]]

    # ---- weapons (dedupe shared infantry weapons; collect owning units)
    weapons = {}
    for u in catalog:
        for w in u["weapons"]:
            if w["v"] in weapons:
                existing = weapons[w["v"]]
                if existing["effect_text"] != split_label(w["label"])[1]:
                    raise SystemExit(f"weapon {w['v']} defined inconsistently")
                if u["id"] not in existing["units"]:
                    existing["units"].append(u["id"])
                continue
            weapons[w["v"]] = parse_weapon(w["v"], w["label"], w["s"],
                                           w.get("tech"), [u["id"]])
    # Default weapon per unit = first weapon with no tech gate (mockup
    # defaultLo rule); starting weapons belong to starting units.
    for u in catalog:
        default = next((w for w in u["weapons"] if not w.get("tech")), u["weapons"][0])
        weapons[default["v"]]["default_for_units"].append(u["id"])
        if not u.get("techReq"):
            weapons[default["v"]]["starting"] = True

    # ---- attachments (merge same option across slots; verify identical)
    attachments = {}
    for slot, slot_def in raw["ATTACHMENT_DEFS"].items():
        for key, opt in slot_def["options"].items():
            if key == "none":
                continue
            parsed = parse_attachment(key, opt)
            if key in attachments:
                prev = attachments[key]
                for field in ("name", "modifiers", "conditional_effect_text",
                              "materials_cost", "upkeep_cost", "tech_gate"):
                    if prev[field] != parsed[field]:
                        raise SystemExit(
                            f"attachment {key} differs between slots on {field}")
            else:
                attachments[key] = parsed
            attachments[key]["slots"].append(slot)
            attachments[key]["slot_labels"].append(slot_def["label"])
    for att in attachments.values():
        units = [u for u in catalog
                 if set(unit_attach_types(u)) & set(att["slots"])]
        att["units"] = [u["id"] for u in units]
        att["unit_categories"] = sorted({u["cat"] for u in units})

    # ---- skills
    skills = []
    for name, text in raw["SKILL_DESCS"].items():
        units = [u for u in catalog if name in u["skills"]]
        mat, up = raw["SKILL_COSTS"][name]
        skills.append({
            "id": snake(name),
            "name": name,
            "unit_categories": sorted({u["cat"] for u in units}),
            "units": [u["id"] for u in units],
            "effects": parse_skill_effects(name, text, raw["SKILL_STAT_EFFECTS"]),
            "effect_text": text,
            "materials_cost": mat,
            "upkeep_cost": up,
            "image": raw["SKILL_PHOTOS"][name] + ".webp",
            "tech_gate": None,
        })
    skill_id = {s["name"]: s["id"] for s in skills}

    # ---- armour (category x tier)
    armour = []
    tiers = ["light", "med", "heavy"]
    for cat, labels in raw["ARM_LABELS"].items():
        for tier, label in zip(tiers, labels):
            name, effect = split_label(label)
            hp_m = re.search(r"\+(\d+) HP", effect)
            mov_m = re.search(r"Battle Move ([+−-])(\d+)", effect)
            mat, up = raw["ARM_COSTS"][tier]
            armour.append({
                "id": f"{cat}_{tier}",
                "name": name,
                "unit_category": cat,
                "tier": tier,
                "hp_modifier": int(hp_m.group(1)) if hp_m else 0,
                "battle_move_modifier": (int(mov_m.group(2)) if mov_m and mov_m.group(1) == "+"
                                         else -int(mov_m.group(2)) if mov_m else 0),
                "materials_modifier": mat,
                "upkeep_modifier": up,
                "effect_text": effect,
                "image": f"arm-{cat}-{tier}.webp",
                "tech_gate": None,
            })

    # ---- authored overlay (decisions not in the mockup; see file header)
    overlay = json.loads((REPO / "tools" / "authored_overlay.json")
                         .read_text(encoding="utf-8"))
    for a in armour:
        a["tech_gate"] = overlay["armour_gates"].get(a["id"])

    # ---- buildings (BUILD_MENU + pre-placed HQ)
    buildings = []
    for name, cost, icon, photo, tech in raw["BUILD_MENU"]:
        buildings.append({
            "id": snake(name),
            "name": name,
            "materials_cost": cost,
            "effect_text": raw["BUILDING_EFFECTS"][name],
            "sight": raw["__sight"][name],
            "tech_gate": tech,
            "can_recruit_squads": name == "Barracks",
            "enables_unit_categories": (["inf"] if name == "Barracks" else
                                        ["veh"] if name == "Vehicle Factory" else
                                        ["air"] if name == "Airfield" else []),
            "destructible": True,
            "pre_placed": False,
            "pictogram": icon,
            "image": photo + ".webp",
        })
    buildings.append({
        "id": "hq",
        "name": "HQ",
        "materials_cost": None,
        "effect_text": raw["BUILDING_EFFECTS"]["HQ"],
        "sight": raw["__sight"]["HQ"],
        "tech_gate": None,
        "can_recruit_squads": True,
        "enables_unit_categories": [],
        "destructible": False,
        "pre_placed": True,
        "pictogram": "hq",
        "image": raw["BUILDING_PHOTOS"]["HQ"] + ".webp",
    })
    for b in buildings:
        b["materials_income_per_turn"] = 0
        b.update(overlay["building_overrides"].get(b["id"], {}))
    building_id = {b["name"]: b["id"] for b in buildings}

    # ---- special buildings (mockup's four Midwest facilities)
    specials = []
    for hex_idx, b in sorted(raw["HEX_BUILDINGS"].items(), key=lambda kv: int(kv[0])):
        if "special building" not in b["name"]:
            continue
        name = b["name"].split(" — ")[0]
        specials.append({
            "id": snake(name),
            "name": name,
            "region": "midwest",
            "effect_text": raw["__effects"][b["name"]],
            "destructible": False,
            "pre_placed": True,
            "image": None,
            "pictogram": b["icon"],
            "pictogram_note": "Brass drawn pictogram on the hex board; no photo asset in the mockup.",
        })
    for s in specials:
        s.update(overlay["special_building_overrides"].get(s["id"], {}))
    specials += overlay["special_buildings"]

    # ---- regions
    regions = []
    for i, r in enumerate(raw["worldRegions"]):
        bonus_name, bonus_effect = split_label(raw["REGION_BONUSES"][i])
        regions.append({
            "id": snake(raw["REGION_MAPS"][i]),
            "name": r["name"],
            "bonus": {"name": bonus_name, "effect_text": bonus_effect},
            "adjacency": [snake(raw["REGION_MAPS"][j]) for j in raw["REGION_ADJ"][i]],
            "map_image": f"maps/{raw['REGION_MAPS'][i]}.webp",
            "special_buildings": [s["id"] for s in specials
                                  if s["region"] == snake(raw["REGION_MAPS"][i])],
        })

    # ---- units
    units = []
    for u in catalog:
        units.append({
            "id": u["id"],
            "name": u["name"],
            "category": {"inf": "infantry", "veh": "vehicle", "air": "aircraft"}[u["cat"]],
            "category_code": u["cat"],
            "description": raw["UNIT_DESCS"][u["id"]],
            "strength_text": u["strength"],
            "stats": {
                "hp": u["hp"],
                "hex_move": u["hexMove"],
                "battle_move": u["battleMove"],
                "squad_cost": u["squadCost"],
                "materials_cost": u["materials"],
                "upkeep": u["upkeep"],
                "squad_sight": 3 if u["id"] in ("recon", "drone") else 2,
                "inherent_accuracy_modifier": u.get("accMod", 0),
            },
            "required_building": building_id[u["reqBuilding"]],
            "weapon_options": [w["v"] for w in u["weapons"]],
            "attachment_types": unit_attach_types(u),
            "skill_options": [skill_id[s] for s in u["skills"]],
            "armour_options": [a["id"] for a in armour
                               if a["unit_category"] == u["cat"]],
            "transport": {
                "carried_by_transport": bool(u.get("carriedByTransport")),
                "is_transport": bool(u.get("isTransport")),
                "transport_capacity": u.get("transportCap"),
            },
            "image": f"unit-{u['id']}.webp",
            "tech_gate": u.get("techReq"),
            "starting": not u.get("techReq"),
        })

    # ---- techs: unlocks derived by inverting all tech gates
    unlock_by_tech = {}
    for kind, items in (("unit", units), ("weapon", list(weapons.values())),
                        ("attachment", list(attachments.values())),
                        ("armour", armour),
                        ("building", buildings)):
        for item in items:
            gate = item.get("tech_gate")
            if gate:
                unlock_by_tech.setdefault(gate, []).append(
                    {"kind": kind, "id": item["id"]})
    techs = []
    raw_techs = list(raw["TECHS"]) + [
        {**t, "cat": t["category"], "desc": t["description"],
         "prereq": t["prerequisites"], "cost": t["gold_cost"],
         "unlocks": t["unlocks_text"], "why": t["why_text"],
         "col": t["column"], "img": t["image"].removesuffix(".webp")}
        for t in overlay["armour_techs"]]
    for t in raw_techs:
        starting = t["id"] == "doctrine"
        if starting:
            unlocks = (
                [{"kind": "building", "id": "barracks"}]
                + [{"kind": "unit", "id": u["id"]} for u in units if u["starting"]]
                + [{"kind": "weapon", "id": w["id"]}
                   for w in weapons.values() if w["starting"]]
            )
        else:
            unlocks = unlock_by_tech.get(t["id"], [])
            if len(unlocks) != 1:
                raise SystemExit(
                    f"tech {t['id']} inverts to {len(unlocks)} unlocks: {unlocks}")
        techs.append({
            "id": t["id"],
            "name": t["name"],
            "category": t["cat"],
            "description": t["desc"],
            "prerequisites": t.get("prereq", []),
            "gold_cost": t["cost"],
            "unlock": unlocks[0] if not starting else None,
            "unlocks": unlocks,
            "unlocks_text": t.get("unlocks", ""),
            "why_text": t.get("why", ""),
            "column": t["col"],
            "icon": t["icon"],
            "image": t["img"] + ".webp",
            "starting": starting,
        })

    datasets = {
        "units": units,
        "weapons": list(weapons.values()),
        "attachments": list(attachments.values()),
        "armour": armour,
        "skills": skills,
        "techs": techs,
        "buildings": buildings,
        "regions": regions,
        "special_buildings": specials,
    }

    # Image existence check (warn, do not fail: assets may move in M0).
    for key, items in datasets.items():
        for item in items:
            img = item.get("image") or item.get("map_image")
            if not img:
                continue
            path = (MAPS / Path(img).name) if img.startswith("maps/") else (PHOTOS / img)
            if not path.exists():
                warnings.append(f"{key}/{item['id']}: image {img} not found in mockup assets")

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for key, items in datasets.items():
        payload = {"schema_version": 1, key: items}
        (OUT_DIR / f"{key}.json").write_text(
            json.dumps(payload, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8")
        print(f"game/data/{key}.json: {len(items)} entries")
    for w in warnings:
        print(f"WARNING: {w}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
