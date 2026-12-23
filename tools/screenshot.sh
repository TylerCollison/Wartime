#!/usr/bin/env bash
# Wartime screenshot harness: render a Godot project under Xvfb (Mesa
# software OpenGL, Compatibility renderer) and capture PNGs via the
# in-project --shot=<path> hook (see capture pattern in README).
#
# Usage: screenshot.sh <project_dir> <output_dir> [WxH ...]
# Default resolutions: phone landscape 1280x720, desktop 1920x1080.
# Extra user args for the game can be passed via SHOT_ARGS env var,
# e.g. SHOT_ARGS="--screen=technology" screenshot.sh . shots
set -euo pipefail

PROJECT="${1:?project dir required}"
OUT="${2:?output dir required}"
shift 2
RESOLUTIONS=("${@:-1280x720 1920x1080}")
# shellcheck disable=SC2206
RESOLUTIONS=(${RESOLUTIONS[*]})

GODOT="${GODOT:-$HOME/workspace/toolchain/godot/godot}"
mkdir -p "$OUT"
OUT_ABS="$(cd "$OUT" && pwd)"

for res in "${RESOLUTIONS[@]}"; do
  shot="$OUT_ABS/shot-$res.png"
  echo "Capturing $res -> $shot"
  # shellcheck disable=SC2086
  timeout 120 xvfb-run -a -s "-screen 0 2560x1600x24" \
    "$GODOT" --path "$PROJECT" --resolution "$res" --position 0,0 \
    -- --shot="$shot" ${SHOT_ARGS:-}
  test -s "$shot"
done
echo "Done: ${#RESOLUTIONS[@]} screenshot(s) in $OUT_ABS"
