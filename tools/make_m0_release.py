#!/usr/bin/env python3
"""Create the M0 GitHub Release and upload Windows/Android builds."""
import json
import sys
import urllib.error
import urllib.request

sys.path.insert(0, "/opt/muse/skills/custom-connector-setup/bin")
from dynamic_credentials import add_surrogate_to_request, read_json_response

BODY = """Milestone M0 — navigable skeleton. Not gameplay yet: hex strategy is M1, combat mechanics M2/M3.

**What's in it**
- All 14 screens navigable (Main Menu, Worlds, World + New Game pop-up, Strategic shell + overlays, Deployment, Tactical Battle shell, Factions, Faction Editor, Squads, Unit Catalog, Unit Details, Technology, Loadouts, Game Results) in the Situation Room design language.
- Real faction/world create/edit/delete with save/load persistence (seeded with the mockup examples on first run), Add Faction to world with confirmation, region-owner lock in the New Game pop-up.
- Authored data extracted from the mockup: 11 units, 24 weapons, 32 attachments, 17 skills, 62 techs, 10 regions. Technology purchasing and loadout selection persist; combat/economy mechanics are later milestones.
- Navigation rules enforced (Technology only from Faction Editor, Loadouts only from a squad unit, Receive buttons on list screens — LAN transfer itself is M4, buttons disabled).

**Please test**
- Windows: unzip, run `Wartime.exe` (keep `Wartime.pck` beside it). Walk every screen; create/edit/delete a faction and a world; quit and relaunch to check persistence.
- Android: sideload `Wartime.apk` (arm64, debug-signed). Same walk-through; check touch targets, text legibility, and layout on your device.

**Known stubs/limits**
- Strategic/Tactical/Deployment are framed shells — no hex gameplay, movement, economy, fog, or battle mechanics yet.
- Settings, Send/Receive over LAN: disabled (M4/M5).
- Draft balance numbers throughout.

SHA-256:
- `Wartime.apk` ac44f23f8ed6ace305b5aab53028c57abae511d978e630ae30b4f70ead26f483
- `Wartime-windows.zip` d6671c991911b9aa314779070ed7bc464bb829462387f0176b89b9137a5baf19
"""


def call(url, payload=None, host="api.github.com"):
    data = json.dumps(payload).encode() if payload is not None else None
    req = urllib.request.Request(url, data=data, headers={
        "Content-Type": "application/json",
        "Accept": "application/vnd.github+json"})
    add_surrogate_to_request(req, "custom.github", allowed_hosts=[host])
    with urllib.request.build_opener().open(req, timeout=120) as resp:
        return resp.status, read_json_response(resp)


def main():
    try:
        _, rel = call("https://api.github.com/repos/TylerCollison/Wartime/releases/tags/m0-2026-12-23")
        print("release exists", rel["id"], rel["html_url"])
    except urllib.error.HTTPError as e:
        if e.code != 404:
            raise
        status, rel = call("https://api.github.com/repos/TylerCollison/Wartime/releases", {
            "tag_name": "m0-2026-12-23",
            "name": "M0 — Skeleton (2026-12-23)",
            "body": BODY,
            "prerelease": True,
            "target_commitish": "main"})
        print("release", status, rel["id"], rel["html_url"])
    base = rel["upload_url"].split("{")[0]
    existing = {a["name"] for a in rel.get("assets", [])}
    for path, name, ctype in [
            ("/home/hatch/workspace/wartime-repo/game/build/Wartime.apk",
             "Wartime.apk", "application/vnd.android.package-archive"),
            ("/home/hatch/workspace/wartime-repo/game/build/Wartime-windows.zip",
             "Wartime-windows.zip", "application/zip")]:
        if name in existing:
            print(name, "already present")
            continue
        data = open(path, "rb").read()
        req = urllib.request.Request(f"{base}?name={name}", data=data, method="POST",
                                     headers={"Content-Type": ctype,
                                              "Accept": "application/vnd.github+json"})
        add_surrogate_to_request(req, "custom.github", allowed_hosts=["uploads.github.com"])
        with urllib.request.build_opener().open(req, timeout=900) as resp:
            d = read_json_response(resp)
            print(name, resp.status, d.get("size"), d.get("state"),
                  d.get("browser_download_url"))
    _, rel = call("https://api.github.com/repos/TylerCollison/Wartime/releases/tags/m0-2026-12-23")
    for a in rel["assets"]:
        print("asset", a["name"], a["size"], a["state"], a["browser_download_url"])


if __name__ == "__main__":
    main()
