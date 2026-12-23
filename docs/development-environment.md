# Wartime — development environment

How the Wartime toolchain is set up, how to reproduce it from scratch, and
how builds/tests/screenshots are produced. Proven end to end on 2026-12-23
with a minimal spike project (Windows + Android exports and the screenshot
harness all verified; see [Verification](#verification-2026-12-23-spike)).

This describes **Artemis's build environment** (the VM where implementation
work happens). Tyler's own machine only needs to run the exported builds for
testing; nothing here is required to play.

## Environment

- Ubuntu 24.04.5 LTS, x86_64, 4 CPUs, ~8 GB RAM, ~145 GB free disk.
- Xvfb + Mesa OpenGL preinstalled (used by the screenshot harness).
- No `/dev/kvm` (no Android emulator), no Windows/Wine.
- Everything installable lives under `~/workspace/toolchain/` so it persists
  across VM restarts/replacement. The two exceptions are Godot's export
  templates and editor settings, which Godot keeps in `~/.local/share/godot/`
  and `~/.config/godot/` — reinstall steps for both are below, and the
  downloads are retained in `~/workspace/toolchain/downloads/`.

## Tool versions (pinned)

| Tool | Version | Location |
| --- | --- | --- |
| Godot editor (Linux x86_64) | **4.8-stable** (`4.8.stable.official.6b1d9928d`) | `~/workspace/toolchain/godot/godot` (symlink to `Godot_v4.8-stable_linux.x86_64`) |
| Godot export templates | 4.8.stable (36 files, ~2.0 GB) | `~/.local/share/godot/export_templates/4.8.stable/` |
| OpenJDK (Eclipse Temurin) | **17.0.21.1+2** | `~/workspace/toolchain/jdk-17/` (`JAVA_HOME`) |
| Android cmdline-tools | 12.0 (build 11076708) | `~/workspace/toolchain/android-sdk/cmdline-tools/latest/` |
| Android platform-tools | 37.0.4 | `~/workspace/toolchain/android-sdk/platform-tools/` |
| Android build-tools | **36.1.0** (required by Godot 4.8) and 34.0.0 | `~/workspace/toolchain/android-sdk/build-tools/` |
| Android platform | **android-36** (required by Godot 4.8) and android-34 | `~/workspace/toolchain/android-sdk/platforms/` |
| Android debug keystore | alias `androiddebugkey`, RSA 2048 | `~/workspace/toolchain/debug.keystore` |

Godot 4.8's Android exporter refuses to run without build-tools 36.1.0 and
platform android-36 specifically — older Godot 4.x docs saying
build-tools 34 / platform 34 do not apply to 4.8. Both are installed; 36.x
is what exports use.

## Reproducing from scratch

```sh
mkdir -p ~/workspace/toolchain/downloads
cd ~/workspace/toolchain/downloads

# --- Godot 4.8 editor + export templates (SHA-512 verified) ---
curl -LO https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
curl -LO https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz
curl -LO https://github.com/godotengine/godot/releases/download/4.8-stable/SHA512-SUMS.txt
grep -E '  Godot_v4.8-stable_(linux.x86_64.zip|export_templates.tpz)$' SHA512-SUMS.txt | sha512sum -c -
mkdir -p ~/workspace/toolchain/godot
unzip -o Godot_v4.8-stable_linux.x86_64.zip -d ~/workspace/toolchain/godot
chmod +x ~/workspace/toolchain/godot/Godot_v4.8-stable_linux.x86_64
ln -sf Godot_v4.8-stable_linux.x86_64 ~/workspace/toolchain/godot/godot
dest="$HOME/.local/share/godot/export_templates/4.8.stable"
mkdir -p "$dest"
unzip -o -j Godot_v4.8-stable_export_templates.tpz -d "$dest"

# --- Temurin JDK 17 ---
curl -L -o temurin17-jdk-linux-x64.tar.gz \
  https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse
mkdir -p ~/workspace/toolchain/jdk-17
tar -xzf temurin17-jdk-linux-x64.tar.gz -C ~/workspace/toolchain/jdk-17 --strip-components=1

# --- Android SDK ---
curl -LO https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
mkdir -p ~/workspace/toolchain/android-sdk/cmdline-tools/latest
unzip -q commandlinetools-linux-11076708_latest.zip -d /tmp/cmdtools
cp -a /tmp/cmdtools/cmdline-tools/. ~/workspace/toolchain/android-sdk/cmdline-tools/latest/
```

### Android SDK packages: sdkmanager cannot reach the network here

`sdkmanager` fails on this VM: direct TCP from the Java binary is blocked by
network policy and Java cannot use the authenticated egress proxy that
curl/python use. Workaround (used for the current install): download the
exact package zips sdkmanager would fetch from
`https://dl.google.com/android/repository/`, verify SHA-1 against
`repository2-1.xml`, and unpack into the standard layout:

```sh
cd ~/workspace/toolchain/downloads
curl -LO https://dl.google.com/android/repository/repository2-1.xml
curl -LO https://dl.google.com/android/repository/platform-tools_r37.0.4-linux.zip
curl -LO https://dl.google.com/android/repository/build-tools_r36.1_linux.zip
curl -LO https://dl.google.com/android/repository/platform-36_r02.zip
# verify each zip's sha1sum against the <checksum> in repository2-1.xml

SDK=~/workspace/toolchain/android-sdk
unzip -q platform-tools_r37.0.4-linux.zip -d "$SDK"                 # -> platform-tools/
mkdir -p "$SDK/build-tools/36.1.0" "$SDK/platforms/android-36"
unzip -q build-tools_r36.1_linux.zip -d /tmp/bt && cp -a /tmp/bt/android-16/. "$SDK/build-tools/36.1.0/"
unzip -q platform-36_r02.zip -d /tmp/p36 && cp -a /tmp/p36/android-36/. "$SDK/platforms/android-36/"
```

Licence-acceptance hash files live in `$SDK/licenses/`
(`android-sdk-license`, `android-sdk-preview-license`), written directly
since the interactive `sdkmanager --licenses` flow needs network.
`sdkmanager --list_installed` recognises the result. If the VM's
direct-network policy is ever enabled, plain `sdkmanager` installs work too.

### Debug keystore

Debug signing only. A release keystore, if ever needed for store
distribution, is Tyler's to generate and hold — it must not live in this
repo or on this VM.

```sh
~/workspace/toolchain/jdk-17/bin/keytool -genkeypair \
  -keystore ~/workspace/toolchain/debug.keystore \
  -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass android -keypass android \
  -dname "CN=Android Debug,O=Android,C=US"
```

(Standard Android debug credentials; the keystore itself is not committed.)

### Godot editor settings

Headless Android export reads SDK/JDK/keystore paths from
`~/.config/godot/editor_settings-4.8.tres`. After first running the editor
(which creates the file), set:

```
export/android/debug_keystore = "/home/hatch/workspace/toolchain/debug.keystore"
export/android/debug_keystore_pass = "android"
export/android/java_sdk_path = "/home/hatch/workspace/toolchain/jdk-17"
export/android/android_sdk_path = "/home/hatch/workspace/toolchain/android-sdk"
```

A configured copy is backed up at
`~/workspace/toolchain/editor_settings-4.8.tres.bak`.

## Building exports (headless)

From the project directory, with export presets named `Windows Desktop` and
`Android` in `export_presets.cfg`:

```sh
GODOT=~/workspace/toolchain/godot/godot

# Windows (release; produces .exe + .pck side by side)
$GODOT --headless --path . --export-release "Windows Desktop" build/Wartime.exe

# Android (debug-signed APK; release export needs a release keystore)
export JAVA_HOME=$HOME/workspace/toolchain/jdk-17
export PATH=$JAVA_HOME/bin:$HOME/workspace/toolchain/android-sdk/platform-tools:$PATH
$GODOT --headless --path . --export-debug "Android" build/Wartime.apk
```

Notes:

- `$JAVA_HOME/bin` must be on `PATH`, not just `JAVA_HOME` set — the
  `apksigner` launcher execs bare `java`.
- Android export requires `rendering/textures/vram_compression/import_etc2_astc=true`
  in `project.godot`.
- `--export-release "Android"` fails without a release keystore configured
  in the preset. Until Tyler provides one, Android milestone builds are
  debug-signed (installable by sideload, not store-distributable).
- APK size is dominated by native libs per ABI. The spike exported all four
  ABIs (arm64-v8a, armeabi-v7a, x86, x86_64) at ~110 MB debug; the real game
  should export arm64-v8a only (plus armeabi-v7a if old devices matter) to
  stay ultra-light.
- Export artifacts are never committed to this repo. Milestone builds are
  handed over as files (or a GitHub Release, if Tyler wants one).

## Headless tests

Model-layer logic tests run without a display:

```sh
~/workspace/toolchain/godot/godot --headless --path . -- --smoke
# project prints PASS/FAIL and quits with exit code 0/1
```

The `--smoke` pattern (user args after `--`, assertion, `get_tree().quit(code)`)
is the seed for the M0+ test runner described in the
[implementation plan](implementation-plan.md#testing-and-balance-simulation).

## Screenshot harness

UI verification without a display: [`tools/screenshot.sh`](../tools/screenshot.sh)
runs the project under Xvfb with Mesa software OpenGL (Compatibility
renderer), and the project's `--shot=<path>` hook saves viewport PNGs.
See [`tools/README.md`](../tools/README.md) for usage and the reference hook.

```sh
tools/screenshot.sh <project_dir> <output_dir> 1280x720 1920x1080
```

Screenshots verify layout/flow correctness (overlap, clipping, legibility)
against the mockup. They say nothing about on-device performance or touch
feel — that is what Tyler's per-milestone device testing covers.

## Verification (2026-12-23 spike)

Minimal spike project (graphite title screen, "WARTIME", one button;
local only, not committed) at `~/workspace/wartime-spike/`:

| Check | Result |
| --- | --- |
| Headless smoke test | `SMOKE TEST: PASS`, exit 0 |
| Windows export | `WartimeSpike.exe` 104,406,528 B + `WartimeSpike.pck` 31,348 B; `file`: *PE32+ executable (GUI) x86-64, for MS Windows* |
| Android export | `WartimeSpike.apk` 110,118,513 B, debug-signed; `apksigner verify`: **Verifies** (v2+v3 schemes, CN=Android Debug); package `com.tylercollison.wartime.spike`, minSdk 24, targetSdk 36; native libs for arm64-v8a, armeabi-v7a, x86, x86_64 |
| Screenshots | 1280×720 (21,886 B) and 1920×1080 (42,862 B) PNGs captured under Xvfb/Mesa llvmpipe and visually checked: title legible, no overlap or clipping at either resolution |

## Known limitations

- **Windows builds cannot be run here** (no Windows/Wine). Export success +
  PE format + headless Linux runs are verified locally; running the `.exe`
  is Tyler's test step each milestone.
- **No Android emulator** (no KVM). APKs are sideloaded on Tyler's real
  device, per the implementation plan's M0 device-testing decision.
- **LAN transfer testing** (M4) needs two real devices on Tyler's network;
  protocol logic can be unit-tested headlessly, discovery/broadcast cannot.
- **Debug signing only** until Tyler provides a release keystore.
- Software rendering (llvmpipe) performance is not representative of any
  real device; screenshot runs are for correctness, not frame rate.
- `sdkmanager` network access is blocked (see above); new SDK packages are
  added by the curl-zip method.


## M0 game project (2026-12-23)

The Godot project lives in `game/` (repo root keeps docs/mockup/research
outside the import/export tree). From `game/`:

```sh
GODOT=~/workspace/toolchain/godot/godot
$GODOT --headless --path . --import                      # first run / new assets
$GODOT --headless --path . -- --test                     # headless logic tests
python3 ../tools/audit_data.py                           # authored-data audits
python3 ../tools/extract_mockup_data.py                  # re-extract data from mockup
SHOT_ARGS="--screen=technology" ../tools/screenshot.sh . /tmp/shots 1280x720 1920x1080
$GODOT --headless --path . --export-release "Windows Desktop" build/Wartime.exe
export JAVA_HOME=$HOME/workspace/toolchain/jdk-17
export PATH=$JAVA_HOME/bin:$HOME/workspace/toolchain/android-sdk/platform-tools:$PATH
$GODOT --headless --path . --export-debug "Android" build/Wartime.apk
```

- Android preset is **arm64-v8a only**, package `com.tylercollison.wartime`,
  debug-signed. M0 APK ~43 MB (mostly the Godot native lib), Windows
  `.pck` ~16 MB.
- Photo/map textures import **lossy** (`compress/mode=1`, quality 0.8 in
  their `.import` files): lossless import inflated the pack to ~97 MB.
  New photos/maps need the same setting.
- Publishing: `tools/upload_wartime.py` (Git Data API, modes preserved,
  unchanged blobs reused, `EXPECT_BASE=<sha>` asserts the base commit),
  then `--verify --full` read-back. Release assets upload to
  `uploads.github.com` (registered host since 2026-12-23).
