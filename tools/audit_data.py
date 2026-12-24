#!/usr/bin/env python3
"""Audit game/data/*.json (extracted by tools/extract_mockup_data.py).

Asserts the balance/design invariants the data must keep:
- counts: 12 units, 25 weapons, 17 skills, 68 techs, 10 regions, 45 special
  buildings with region counts 4/4/3/4/6/4/6/4/6/4 (Tyler approved the
  list 2026-12-23, Fort Knox KY + Oak Ridge TN in the Midwest)
- special buildings: location + structured effects + numeric effect
  text, pre-placed and indestructible, pictogram file exists; accuracy
  bonuses are auras under the highest-accuracy-aura-only rule and are
  included in the max-accuracy stack below
- every cross-reference resolves (weapons/skills/armour/buildings/tech
  gates/unlock targets/region adjacency/special buildings), and tech
  unlocks are consistent in both directions with the gated item
- every tech unlocks exactly one thing, except the starting Combined
  Arms Doctrine, which unlocks Barracks + the 4 starting units
  (Rifleman/Recon Scout/Anti-Tank Gunner/Anti-Air Gunner, Tyler
  2026-12-24) + their starting weapons (M4/AT4/Stinger)
- prerequisite graph: targets exist, acyclic, starting tech has none,
  every tech reachable from the starting doctrine, prerequisites never in a
  later layout column (mockup columns are staged, not strict depth:
  e.g. buildings sit in column 2 off doctrine, GBU-12 shares column 4
  with its Fast Jets prerequisite), no item unlocked by two techs
- mockup fidelity (audited 2026-12-23): the 62 mockup techs match
  mockup/index.html exactly (name/category/cost/prerequisites/column/
  description/unlocks/why/icon/image) and every unit/weapon/attachment/
  building tech gate matches the mockup; the only extra techs are the
  6 approved armour techs with their approved costs/prerequisites
- gating coverage: ungated weapons are only starting M4/AT4/Stinger or the
  default weapon of a tech-gated unit; ungated buildings only the HQ
- armour: light/standard tier of each category is starting (ungated),
  medium/heavy tiers are tech-gated (Tyler 2026-12-23); skills ungated
- HQ: +100 Materials/turn income (draft), singular elimination text
- every attachment has a tradeoff (a negative flat modifier OR a
  conditional downside) and a Materials cost > 0, and is tech-gated
  (no attachments at game start)
- maximum achievable accuracy <= 90% for every unit/weapon/target type,
  including derived ground-vs-air shots (-35% accuracy, damage cap 2;
  M2.1) for ground direct-fire weapons without authored air damage
- starting units are recruitable at data level: starting doctrine
  includes Barracks and the 4 starting units with their starting
  weapons; each starting unit requires Barracks and its starting
  weapon is among its options

Accuracy stack model (replicating the mockup's balance comment at
UNIT_CATALOG, which is the authored statement of the stack rules):
  base weapon accuracy for the target type
  + unit inherent accuracy modifier (Special Forces +3, else 0)
  + best attachment in EACH of the unit's slots (one per slot type;
    "none" = 0 is always available, so a slot never forces a penalty;
    conditional-accuracy attachments such as Laser Rangefinder /
    Target Tracker count at their favourable +6, since the audit is
    for the maximum achievable)
  + best single skill the unit can take, for that target type
    (flat accuracy_modifier; accuracy_vs_armour/air/ground only
    against that type -- CAS Specialist vs ground, Anti-Armour
    Specialist vs armour, Interceptor vs air; aura/heal/hex-map
    skills contribute 0 to the shooter's own accuracy)
  + highest single accuracy aura from ANOTHER unit (auras never stack):
    Spotter +6 / Commander +4 / Forward Observer +8 (indirect only) /
    Laser Designator mark +8 (indirect only)
    => +6 for direct fire, +8 for indirect fire.
  Special-building accuracy bonuses (+4 draft) are auras under the same
  highest-aura-only rule: the stack takes max(skill aura, best applicable
  special-building aura), never their sum.
Assumptions: the aura source is present and its condition met; the
target is of the stated type and (for conditional attachments) in the
favourable condition; cover/terrain/fortification penalties are not
part of "maximum achievable". There is no accuracy cap rule -- 90 must
fall out of the numbers.

Warnings (reported, not failures): unit upkeep vs the locked
5%-of-unit-cost rule; these are draft numbers for the designer to tune.

Run:  python3 tools/audit_data.py   (exit 1 on any failure)
"""

import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
DATA = REPO / "game" / "data"
TARGETS = ("infantry", "armour", "air")

failures = []
warnings = []


def check(cond, msg):
    if not cond:
        failures.append(msg)


def load(name):
    payload = json.loads((DATA / f"{name}.json").read_text(encoding="utf-8"))
    check(payload.get("schema_version") == 1, f"{name}.json schema_version != 1")
    return payload[name]


def main() -> int:
    units = load("units")
    weapons = load("weapons")
    attachments = load("attachments")
    armour = load("armour")
    skills = load("skills")
    techs = load("techs")
    buildings = load("buildings")
    regions = load("regions")
    specials = load("special_buildings")

    by_id = {}
    for name, items in (("units", units), ("weapons", weapons),
                        ("attachments", attachments), ("armour", armour),
                        ("skills", skills), ("techs", techs),
                        ("buildings", buildings), ("regions", regions),
                        ("special_buildings", specials)):
        ids = [i["id"] for i in items]
        check(len(ids) == len(set(ids)), f"{name}: duplicate ids")
        by_id[name] = {i["id"]: i for i in items}
        print(f"{name}: {len(items)}")

    # ---- counts
    check(len(units) == 12, f"units count {len(units)} != 12")
    check(len(weapons) == 25, f"weapons count {len(weapons)} != 25")
    check(len(skills) == 17, f"skills count {len(skills)} != 17")
    check(len(techs) == 68, f"techs count {len(techs)} != 68")
    check(len(regions) == 10, f"regions count {len(regions)} != 10")
    check(len(specials) == 45, f"special buildings count {len(specials)} != 45")
    expected_region_counts = {"alaska": 4, "western_canada": 4,
                              "eastern_canada": 3, "pacific_northwest": 4,
                              "california_southwest": 6, "great_plains": 4,
                              "midwest": 6, "northeast": 4, "southeast": 6,
                              "mexico_central_america": 4}
    for r in regions:
        check(len(r["special_buildings"]) == expected_region_counts[r["id"]],
              f"region {r['id']}: {len(r['special_buildings'])} special "
              f"buildings != {expected_region_counts[r['id']]}")
    for sb in specials:
        check(bool(sb.get("location")), f"special {sb['id']}: no location")
        check(bool(sb.get("effects")), f"special {sb['id']}: no structured effects")
        check(any(c.isdigit() for c in sb["effect_text"]),
              f"special {sb['id']}: effect_text states no number")
        check(sb["pre_placed"] and not sb["destructible"],
              f"special {sb['id']}: must be pre-placed and indestructible")
        pic = REPO / "game" / "assets" / "pictograms" / f"{sb['pictogram']}.svg"
        check(pic.exists(), f"special {sb['id']}: pictogram {pic.name} missing")
        for fx in sb.get("effects", []):
            if fx["type"] == "accuracy_aura":
                check(fx.get("aura_rule") == "highest_accuracy_aura_only",
                      f"special {sb['id']}: accuracy bonus is not an "
                      f"highest-aura-only aura")

    # ---- cross-references
    for u in units:
        for w in u["weapon_options"]:
            check(w in by_id["weapons"], f"unit {u['id']}: unknown weapon {w}")
            if w in by_id["weapons"]:
                check(u["id"] in by_id["weapons"][w]["units"],
                      f"weapon {w} does not list unit {u['id']}")
        for s in u["skill_options"]:
            check(s in by_id["skills"], f"unit {u['id']}: unknown skill {s}")
        for a in u["armour_options"]:
            check(a in by_id["armour"], f"unit {u['id']}: unknown armour {a}")
            if a in by_id["armour"]:
                check(by_id["armour"][a]["unit_category"] == u["category_code"],
                      f"unit {u['id']}: armour {a} category mismatch")
        check(u["required_building"] in by_id["buildings"],
              f"unit {u['id']}: unknown required_building {u['required_building']}")
        check(u["tech_gate"] is None or u["tech_gate"] in by_id["techs"],
              f"unit {u['id']}: unknown tech_gate {u['tech_gate']}")
        check(u["starting"] == (u["tech_gate"] is None),
              f"unit {u['id']}: starting flag inconsistent with tech_gate")
    for kind, items in (("weapons", weapons), ("attachments", attachments),
                        ("armour", armour), ("buildings", buildings)):
        for item in items:
            gate = item.get("tech_gate")
            check(gate is None or gate in by_id["techs"],
                  f"{kind[:-1]} {item['id']}: unknown tech_gate {gate}")
    for w in weapons:
        for uid in w["units"] + w["default_for_units"]:
            check(uid in by_id["units"], f"weapon {w['id']}: unknown unit {uid}")
    for a in attachments:
        for uid in a["units"]:
            check(uid in by_id["units"], f"attachment {a['id']}: unknown unit {uid}")
    for s in skills:
        for uid in s["units"]:
            check(uid in by_id["units"], f"skill {s['id']}: unknown unit {uid}")
        check(bool(s["effects"]), f"skill {s['id']}: no numeric effects")
    for r in regions:
        for adj in r["adjacency"]:
            check(adj in by_id["regions"], f"region {r['id']}: unknown adjacency {adj}")
            if adj in by_id["regions"]:
                check(r["id"] in by_id["regions"][adj]["adjacency"],
                      f"region adjacency {r['id']}->{adj} is not symmetric")
        for sb in r["special_buildings"]:
            check(sb in by_id["special_buildings"],
                  f"region {r['id']}: unknown special building {sb}")
            if sb in by_id["special_buildings"]:
                check(by_id["special_buildings"][sb]["region"] == r["id"],
                      f"special building {sb} region mismatch")
    for sb in specials:
        check(sb["region"] in by_id["regions"],
              f"special building {sb['id']}: unknown region {sb['region']}")

    # ---- techs: one unlock each (doctrine excepted), prereq graph
    kind_to_items = {"unit": by_id["units"], "weapon": by_id["weapons"],
                      "attachment": by_id["attachments"],
                      "armour": by_id["armour"],
                      "building": by_id["buildings"]}
    starting_techs = [t for t in techs if t["starting"]]
    check(len(starting_techs) == 1, f"{len(starting_techs)} starting techs != 1")
    for t in techs:
        for p in t["prerequisites"]:
            check(p in by_id["techs"], f"tech {t['id']}: unknown prerequisite {p}")
        if t["starting"]:
            check(t["prerequisites"] == [], "starting tech has prerequisites")
            check(t["gold_cost"] == 0, "starting tech gold_cost != 0")
            continue
        check(t["gold_cost"] > 0, f"tech {t['id']}: gold_cost not > 0")
        check(len(t["unlocks"]) == 1,
              f"tech {t['id']}: unlocks {len(t['unlocks'])} things != 1")
        check(t["unlock"] == (t["unlocks"][0] if t["unlocks"] else None),
              f"tech {t['id']}: unlock != unlocks[0]")
        if t["unlock"]:
            kind, target = t["unlock"]["kind"], t["unlock"]["id"]
            check(target in kind_to_items.get(kind, {}),
                  f"tech {t['id']}: unlock target {kind}/{target} does not exist")
            if target in kind_to_items.get(kind, {}):
                check(kind_to_items[kind][target].get("tech_gate") == t["id"],
                      f"tech {t['id']}: {kind} {target} tech_gate is "
                      f"{kind_to_items[kind][target].get('tech_gate')}")
    # every gated item is unlocked by its gate tech (reverse direction)
    for kind, items in kind_to_items.items():
        for item in items.values():
            gate = item.get("tech_gate")
            if gate and gate in by_id["techs"]:
                check({"kind": kind, "id": item["id"]} in by_id["techs"][gate]["unlocks"],
                      f"{kind} {item['id']}: gate tech {gate} does not unlock it")
    # acyclicity (DFS)
    state = {}

    def visit(tid, stack):
        state[tid] = 1
        for p in by_id["techs"][tid]["prerequisites"]:
            if p not in by_id["techs"]:
                continue
            if state.get(p) == 1:
                failures.append(f"tech prerequisite cycle: {' -> '.join(stack + [p])}")
            elif state.get(p, 0) == 0:
                visit(p, stack + [p])
        state[tid] = 2

    for t in techs:
        if state.get(t["id"], 0) == 0:
            visit(t["id"], [t["id"]])

    # ---- progression shape: reachability, columns, duplicate unlocks
    reachable = {"doctrine"}
    grew = True
    while grew:
        grew = False
        for t in techs:
            if t["id"] not in reachable and all(
                    p in reachable for p in t["prerequisites"]):
                reachable.add(t["id"])
                grew = True
    check(reachable == set(by_id["techs"]),
          f"techs unreachable from doctrine: "
          f"{sorted(set(by_id['techs']) - reachable)}")
    for t in techs:
        for p in t["prerequisites"]:
            if p in by_id["techs"]:
                check(by_id["techs"][p]["column"] <= t["column"],
                      f"tech {t['id']}: prerequisite {p} not in an "
                      f"later column")
    seen_unlocks = {}
    for t in techs:
        for u in t["unlocks"]:
            key = (u["kind"], u["id"])
            check(key not in seen_unlocks,
                  f"{key} unlocked by both {seen_unlocks.get(key)} "
                  f"and {t['id']}")
            seen_unlocks[key] = t["id"]
    doctrine_set = {(u["kind"], u["id"]) for u in
                    by_id["techs"]["doctrine"]["unlocks"]}
    check(doctrine_set == {("building", "barracks"), ("unit", "infantry"),
                           ("unit", "recon"), ("unit", "antitank"),
                           ("unit", "antiair"),
                           ("weapon", "m4"), ("weapon", "at4"),
                           ("weapon", "stinger")},
          f"doctrine unlocks {sorted(doctrine_set)} != Barracks + "
          f"4 starting units + M4/AT4/Stinger")
    for w in weapons:
        if w["tech_gate"] is None and not w["starting"]:
            check(any(by_id["units"][uid]["tech_gate"] is not None
                      for uid in w["default_for_units"]),
                  f"weapon {w['id']}: ungated but not starting and not "
                  f"the default weapon of a tech-gated unit")
    for b in buildings:
        check(b["tech_gate"] is not None or b["id"] == "hq",
              f"building {b['id']}: ungated (only HQ may be)")

    # ---- mockup fidelity: 62 mockup techs + gates match exactly;
    # ---- only extras are the 6 approved armour techs (Tyler 2026-12-23)
    html = (REPO / "mockup" / "index.html").read_text(encoding="utf-8")
    mockup_techs = {}
    for line in html.splitlines():
        s_ = line.strip()
        if s_.startswith("{id:'") and ",col:" in s_:
            def fld(k, s_=s_):
                m = re.search(k + r":'((?:[^'\\]|\\.)*)'", s_)
                return m.group(1) if m else None
            pr = re.search(r"prereq:\[([^\]]*)\]", s_)
            mockup_techs[fld("id")] = {
                "name": fld("name"), "category": fld("cat"),
                "gold_cost": int(re.search(r"cost:(\d+)", s_).group(1)),
                "column": int(re.search(r"col:(\d+)", s_).group(1)),
                "prerequisites": re.findall(r"'([^']*)'", pr.group(1))
                if pr else [],
                "description": fld("desc"), "unlocks_text": fld("unlocks"),
                "why_text": fld("why"), "icon": fld("icon"),
                "image": (fld("img") or "") + ".webp"}
    check(len(mockup_techs) == 62,
          f"parsed {len(mockup_techs)} mockup techs != 62")
    armour_techs = {
        "bodyarmour": (40, ["doctrine"], "inf_med"),
        "heavybodyarmour": (70, ["bodyarmour"], "inf_heavy"),
        "uparmour": (50, ["vehfactory"], "veh_med"),
        "heavyveharmour": (90, ["uparmour"], "veh_heavy"),
        "counterfit": (50, ["airfield"], "air_med"),
        "armouredfit": (90, ["counterfit"], "air_heavy")}
    check(set(by_id["techs"]) - set(mockup_techs) == set(armour_techs),
          f"non-mockup techs {sorted(set(by_id['techs']) - set(mockup_techs))}"
          f" != the 6 approved armour techs")
    for tid, exp in mockup_techs.items():
        t = by_id["techs"].get(tid)
        check(t is not None, f"mockup tech {tid} missing from data")
        if t:
            for k, v in exp.items():
                check(t[k] == v,
                      f"tech {tid}: {k} {t[k]!r} != mockup {v!r}")
    for tid, (cost, prereq, armour_id) in armour_techs.items():
        t = by_id["techs"].get(tid, {})
        check(t.get("gold_cost") == cost and t.get("prerequisites") == prereq
              and t.get("unlock") == {"kind": "armour", "id": armour_id},
              f"armour tech {tid}: cost/prereq/unlock drifted from the "
              f"approved 2026-12-23 values")
    catalog = html[html.index("var INF_WEAPONS"):html.index("var UNIT_BY_ID")]
    for line in catalog.splitlines():
        m = re.search(r"\{id:'(\w+)',name:", line)
        if m:
            tr = re.search(r"techReq:'(\w+)'", line)
            check(by_id["units"][m.group(1)]["tech_gate"]
                  == (tr.group(1) if tr else None),
                  f"unit {m.group(1)}: tech gate != mockup")
    for v, gate in re.findall(r"\{v:'(\w+)'(?:,tech:'(\w+)')?", catalog):
        check(by_id["weapons"][v]["tech_gate"] == (gate or None),
              f"weapon {v}: tech gate != mockup")
    att_region = html[html.index("var ATTACHMENT_DEFS"):
                      html.index("var ATTACH_TYPES_BY_CAT")]
    for key, gate in re.findall(r"(\w+):\{tech:'(\w+)'", att_region):
        check(by_id["attachments"][key]["tech_gate"] == gate,
              f"attachment {key}: tech gate != mockup")
    build_menu = re.search(r"var BUILD_MENU=\[(.*?)\];", html).group(1)
    name_to_building = {b["name"]: b for b in buildings}
    for name, cost, _pic, _photo, gate in re.findall(
            r"\['([^']+)',(\d+),'([^']+)','([^']+)','(\w+)'\]", build_menu):
        b = name_to_building[name]
        check(b["tech_gate"] == gate and b["materials_cost"] == int(cost),
              f"building {name}: gate/cost != mockup BUILD_MENU")

    # ---- armour gating + skills ungated + HQ income (Tyler 2026-12-23)
    for a in armour:
        if a["tier"] == "light":
            check(a["tech_gate"] is None,
                  f"armour {a['id']}: starting tier must be ungated")
        else:
            check(a["tech_gate"] is not None,
                  f"armour {a['id']}: {a['tier']} tier must be tech-gated")
    for s_ in skills:
        check(s_["tech_gate"] is None, f"skill {s_['id']}: skills stay ungated")
    hq = by_id["buildings"]["hq"]
    check(hq.get("materials_income_per_turn") == 100,
          "HQ materials_income_per_turn != 100 (draft)")
    check("all their HQs" not in hq["effect_text"],
          "HQ effect_text still says 'all their HQs' (one HQ per region)")
    check("+100 Materials/turn" in hq["effect_text"],
          "HQ effect_text missing +100 Materials/turn income")

    # ---- attachments: tradeoff + cost + gated
    for a in attachments:
        negative = [k for k, v in a["modifiers"].items() if v < 0]
        check(bool(negative) or bool(a["conditional_downside"]),
              f"attachment {a['id']}: no tradeoff (no negative modifier, "
              f"no conditional downside)")
        check(a["materials_cost"] > 0,
              f"attachment {a['id']}: materials_cost {a['materials_cost']} not > 0")
        check(a["tech_gate"] is not None,
              f"attachment {a['id']}: not tech-gated (attachments must not "
              f"be available at start)")

    # ---- starting state recruitable at data level
    doctrine = starting_techs[0] if starting_techs else {"unlocks": []}
    doctrine_unlocks = {(u["kind"], u["id"]) for u in doctrine["unlocks"]}
    starting_units = [u for u in units if u["starting"]]
    check({u["id"] for u in starting_units} == {"infantry", "recon", "antitank", "antiair"},
          f"starting units are {[u['id'] for u in starting_units]}")
    check(("building", "barracks") in doctrine_unlocks,
          "starting doctrine does not unlock Barracks")
    check(by_id["buildings"]["barracks"]["can_recruit_squads"],
          "Barracks cannot recruit squads")
    for u in starting_units:
        check(("unit", u["id"]) in doctrine_unlocks,
              f"starting doctrine does not unlock unit {u['id']}")
        check(u["required_building"] == "barracks",
              f"starting unit {u['id']} requires {u['required_building']}, not Barracks")
        starting_weapons = [w for w in u["weapon_options"]
                            if by_id["weapons"][w]["starting"]]
        check(len(starting_weapons) == 1,
              f"starting unit {u['id']} has {len(starting_weapons)} starting weapons")
        for w in starting_weapons:
            check(("weapon", w) in doctrine_unlocks,
                  f"starting doctrine does not unlock weapon {w}")
            check(by_id["weapons"][w]["tech_gate"] is None,
                  f"starting weapon {w} is tech-gated")
    expected_starting_weapons = {"m4", "at4", "stinger"}
    actual_starting_weapons = {w["id"] for w in weapons if w["starting"]}
    check(actual_starting_weapons == expected_starting_weapons,
          f"starting weapons are {actual_starting_weapons}, expected M4/AT4/Stinger")

    # ---- maximum achievable accuracy per unit/weapon/target type
    def attachment_acc(a):
        cond = a["conditional_accuracy"]["accuracy"] if a["conditional_accuracy"] else 0
        return max(a["modifiers"]["accuracy"], cond)

    def skill_acc(skill, target):
        fx = skill["effects"]
        acc = fx.get("accuracy_modifier", 0)
        acc += fx.get(f"accuracy_vs_{target}", 0)
        if target in ("infantry", "armour"):
            acc += fx.get("accuracy_vs_ground", 0)
        return acc

    # Special-building accuracy bonuses are auras (highest aura only), so
    # the stack takes max(skill aura, best applicable special aura) --
    # they never add on top of Spotter/Forward Observer.
    def special_aura_applies(scope, u):
        return {
            "all_units": True,
            "fighter": u["id"] == "fighter",
            "aircraft": u["category_code"] == "air",
            "infantry": u["category_code"] == "inf",
            "infantry_armour": u["category_code"] in ("inf", "veh"),
            "artillery_missile": u["id"] in ("artillery", "antitank", "antiair", "mortar"),
        }.get(scope, False)

    def best_special_aura(u):
        return max([0] + [fx["accuracy"] for sb in specials
                          for fx in sb.get("effects", [])
                          if fx["type"] == "accuracy_aura"
                          and special_aura_applies(fx["scope"], u)])

    max_by_target = {t: (0, None) for t in TARGETS}
    rows = []
    for u in units:
        # best attachment accuracy per slot (none = 0 always available)
        slot_best = {}
        for slot in u["attachment_types"]:
            slot_best[slot] = max([0] + [attachment_acc(a) for a in attachments
                                         if slot in a["slots"]
                                         and u["id"] in a["units"]])
        attach_total = sum(slot_best.values())
        for wid in u["weapon_options"]:
            w = by_id["weapons"][wid]
            if w["unarmed"]:
                continue
            aura = max(8 if w["indirect"] else 6, best_special_aura(u))
            for target in TARGETS:
                derived_air = (
                    target == "air" and w["damage"][target] is None
                    and u["category"] in ("infantry", "vehicle")
                    and not w["indirect"] and not w["unarmed"]
                    and (w["damage"]["infantry"] is not None
                         or w["damage"]["armour"] is not None))
                if w["damage"][target] is None and not derived_air:
                    continue
                if derived_air:
                    ground_acc = w["accuracy"]["infantry"]
                    if ground_acc is None:
                        ground_acc = w["accuracy"]["armour"]
                    base = ground_acc - 35
                else:
                    base = w["accuracy"][target]
                check(base is not None,
                      f"weapon {wid}: damage vs {target} but no accuracy")
                best_skill = max([0] + [skill_acc(by_id["skills"][s], target)
                                        for s in u["skill_options"]])
                total = (base + u["stats"]["inherent_accuracy_modifier"]
                         + attach_total + best_skill + aura)
                rows.append((total, u["id"], wid, target, base,
                             u["stats"]["inherent_accuracy_modifier"],
                             attach_total, best_skill, aura))
                if total > max_by_target[target][0]:
                    max_by_target[target] = (total, f"{u['id']}/{wid}")
                check(total <= 90,
                      f"max accuracy {total}% > 90: {u['id']} with {wid} vs "
                      f"{target} (base {base} + inherent "
                      f"{u['stats']['inherent_accuracy_modifier']} + attachments "
                      f"{attach_total} + skill {best_skill} + aura {aura})")
    print("\nmaximum achievable accuracy by target type:")
    for target in TARGETS:
        total, who = max_by_target[target]
        print(f"  vs {target}: {total}% ({who})")
    print("top stacks:")
    for total, uid, wid, target, base, inh, att, sk, aura in sorted(rows, reverse=True)[:8]:
        print(f"  {total}%  {uid}/{wid} vs {target} "
              f"(base {base} + inherent {inh} + attachments {att} "
              f"+ skill {sk} + aura {aura})")

    # ---- warnings: upkeep vs locked 5% of unit cost
    for u in units:
        expected = u["stats"]["materials_cost"] * 0.05
        if abs(u["stats"]["upkeep"] - expected) > 0.51:
            warnings.append(
                f"unit {u['id']}: upkeep {u['stats']['upkeep']} != 5% of "
                f"materials_cost {u['stats']['materials_cost']} ({expected:g})")

    for w in warnings:
        print(f"WARNING: {w}")
    if failures:
        print(f"\nAUDIT FAILED ({len(failures)} failures):")
        for f in failures:
            print(f"  FAIL: {f}")
        return 1
    print(f"\nAUDIT PASSED ({len(warnings)} warnings)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
