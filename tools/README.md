# Tools

Development tooling for Wartime. See
[`docs/development-environment.md`](../docs/development-environment.md) for
the full environment setup this assumes.

## `screenshot.sh` — UI screenshot harness

Renders a Godot project under Xvfb with Mesa software OpenGL (Compatibility
renderer) and captures PNGs, so UI layout can be verified visually without a
display or a device.

```sh
tools/screenshot.sh <project_dir> <output_dir> [WxH ...]
# default resolutions: 1280x720 (phone landscape) and 1920x1080 (desktop)
tools/screenshot.sh . screenshots 1280x720 1920x1080
```

The project must implement the capture hook: when a user arg
`--shot=<absolute-path>` is present (args after `--`), wait a few frames for
layout/rendering to settle, save the viewport texture as a PNG, and quit.
Extra user args can be injected with `SHOT_ARGS`, e.g. to open a specific
screen:

```sh
SHOT_ARGS="--screen=technology" tools/screenshot.sh . screenshots
```

Reference hook (GDScript, in the main scene or an autoload):

```gdscript
func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			_capture(arg.trim_prefix("--shot="))

func _capture(path: String) -> void:
	for i in 5:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var err := get_viewport().get_texture().get_image().save_png(path)
	get_tree().quit(0 if err == OK else 1)
```

`GODOT` env var overrides the Godot binary path
(default `~/workspace/toolchain/godot/godot`).


## Other tools

- `extract_mockup_data.py` — extracts authored game data from
  `mockup/index.html` into `game/data/*.json` (single source of truth),
  merging `authored_overlay.json` (decisions not in the mockup: armour
  tech gates/techs, the HQ income override, and the 41 approved special
  buildings beyond the mockup's four, Tyler 2026-12-23) so
  re-extraction never wipes them.
- `audit_data.py` — static audits over `game/data/`: counts, tech graph,
  attachment tradeoffs/costs, max accuracy ≤90% per target type.
- `generate_region_masks.py` — cleans baked region fills/hatching out
  of `game/assets/theatre-map.png` into `theatre-map-clean.png` and
  generates per-region land masks + outlines in
  `game/assets/region-masks/` so World-screen region sections align
  tightly with the geography.
- `upload_wartime.py` — publishes the staging tree to
  TylerCollison/Wartime via the Git Data API (modes preserved, unchanged
  blobs reused, `EXPECT_BASE` base assertion, `--verify --full` read-back).
- Balance harness — `godot --headless --path game -- --balance`
  (`game/tests/balance_harness.gd`): cost-effectiveness per unit and
  seeded squad-vs-squad matchup matrix reusing the M2 simulation.
- `generate_hex_terrain.py` — generates `game/data/hex_terrain.json`:
  Small 14×9 / Medium 20×11 / Large 28×17 all sample the mockup's
  authored per-region geography table at their hex density.
