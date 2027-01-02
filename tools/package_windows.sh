#!/bin/bash
# Builds the Windows game and the optional webcam add-on on Linux.
# Usage: tools/package_windows.sh [cache dir]   With KEEP=0.18.0 the parts 2 and 3 of that version are used again: only for a change of the game alone.   Needs: godot 4.7.2 + export templates, python3 with pip, curl, unzip, zip
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); C=${1:-$R/build/cache}; O=$R/build/MAZINDI; PY=3.12.10
mkdir -p "$C/wheels" "$O"; touch "$R/build/.gdignore"
godot --headless --path "$R/game" --import >/dev/null 2>&1 || true
godot --headless --path "$R/game" --export-release Windows "$O/MAZINDI.exe" >"$C/export.log" 2>&1
# people and cars that are not part of the public source go into a pack of their own beside the game (docs/GUESTS.md)
rm -f "$O/people.pck"; if compgen -G "$R/game/assets/guests/*.glb" >/dev/null; then
L=$(cd "$R/game" && find assets/guests -name '*.glb' | sort | sed 's#.*#"res://&"#' | paste -sd,); cp "$R/game/export_presets.cfg" "$C/presets.keep"; sed -i "s#^export_files=PackedStringArray()#export_files=PackedStringArray($L)#" "$R/game/export_presets.cfg"
godot --headless --path "$R/game" --export-pack People "$O/people.pck" >>"$C/export.log" 2>&1 || true; cp "$C/presets.keep" "$R/game/export_presets.cfg"; [ -s "$O/people.pck" ]; fi
# the voice helper: zig (pip install ziglang) as a Windows compiler, once into the cache
[ -f "$C/MAZINDI-voice.exe" ] || "${ZIG:-zig}" c++ -target x86_64-windows-gnu -O2 -s -Wl,--subsystem,windows "$R/tools/voice_helper/main.cpp" -o "$C/MAZINDI-voice.exe" -lole32 -luuid
cp "$C/MAZINDI-voice.exe" "$O/"
cp "$R/docs/PLAY.txt" "$O/PLAY.txt"; printf '@echo off\r\ncd /d "%%~dp0"\r\nstart "" MAZINDI.exe --rendering-method forward_plus -- --premium\r\n' >"$O/Play PREMIUM (graphics card).bat"; cp "$R/LICENSE" "$R/THIRD_PARTY.md" "$R/tools/Measure FPS.bat" "$O/"
if [ -z "${KEEP:-}" ]; then
# --- webcam add-on: a private Python that touches nothing else on the PC
[ -f "$C/python.zip" ] || curl -fsSL -o "$C/python.zip" "https://api.nuget.org/v3-flatcontainer/python/$PY/python.$PY.nupkg"
mkdir -p "$C/wheels"; find "$C/wheels" -name "*.whl" -delete; python3 -m pip download -q --only-binary=:all: --platform win_amd64 --python-version 3.12 -d "$C/wheels" -r "$R/vision-ai/requirements.txt"
V=$O/vision-ai; mkdir -p "$V"; T=$(mktemp -d); unzip -q "$C/python.zip" 'tools/*' -d "$T"
for d in Lib/test Lib/idlelib Lib/tkinter Lib/turtledemo Lib/ensurepip Lib/lib2to3 Lib/site-packages include libs Scripts; do rm -rf "${T:?}/tools/$d"; done
mkdir -p "$T/tools/Lib/site-packages"
for w in "$C"/wheels/*.whl; do unzip -q -o "$w" -d "$T/tools/Lib/site-packages"; done
[ ! -d "$V/runtime" ] || rm -r "$V/runtime"      # nothing of an older version may stay
find "$T/tools/Lib/site-packages/PIL" -name "_avif*" -delete; mkdir -p "$V/runtime"; cp -r "$T/tools/." "$V/runtime/"
(cd "$R/vision-ai" && cp -r main.py README.md requirements.txt camera tracking gestures calibration communication models "$V/"); find "$V" -name __pycache__ -type d -prune -exec rm -r {} +
# --- World Maker add-on: its own private Python with the map tools
mkdir -p "$C/wheels_wm"; find "$C/wheels_wm" -name "*.whl" -delete; python3 -m pip download -q --only-binary=:all: --platform win_amd64 --python-version 3.12 -d "$C/wheels_wm" numpy scipy shapely pillow pyarrow
M=$O/world_maker; mkdir -p "$M/python"; T2=$(mktemp -d); unzip -q "$C/python.zip" 'tools/*' -d "$T2"
for d in Lib/test Lib/idlelib Lib/tkinter Lib/turtledemo Lib/ensurepip Lib/lib2to3 Lib/site-packages include libs Scripts; do rm -rf "${T2:?}/tools/$d"; done
mkdir -p "$T2/tools/Lib/site-packages"; for w in "$C"/wheels_wm/*.whl; do unzip -q -o "$w" -d "$T2/tools/Lib/site-packages"; done
find "$T2/tools/Lib/site-packages" -type d \( -name tests -o -name include \) -prune -exec rm -r {} +; find "$T2/tools" \( -name '*.lib' -o -name '*.pyi' \) -delete
find "$T2/tools/Lib/site-packages" \( -name '_avif*' -o -name '*flight*' \) -delete
[ ! -d "$M/python" ] || rm -r "$M/python"
mkdir -p "$M/python"; cp -r "$T2/tools/." "$M/python/"; (cd "$R/tools/places" && cp maker.py bake.py names.py overture.py shore.py contact.py states.json places.json map_index.json "$M/"); find "$M" -name __pycache__ -type d -prune -exec rm -r {} +
mkdir -p "$O/places"; cp "$R"/places_more/*.place "$R"/places_more/*.occ "$R"/places_more/*.sea "$O/places/"
fi
cd "$R/build"; N=$(sed -n 's/^config\/version="\(.*\)"/\1/p' "$R/game/project.godot"); mkdir -p send; rm -f send/MAZINDI-"$N"-part1.zip send/MAZINDI-"$N"-part2.zip send/MAZINDI-"$N"-part3.zip send/MAZINDI-"$N"-part4.zip
zip -q -r -9 "send/MAZINDI-$N-part1.zip" MAZINDI -x 'MAZINDI/people.pck' 'MAZINDI/vision-ai/*' 'MAZINDI/world_maker/*' 'MAZINDI/places/*' &
if [ -n "${KEEP:-}" ]; then ln -f "send/MAZINDI-$KEEP-part2.zip" "send/MAZINDI-$N-part2.zip"; ln -f "send/MAZINDI-$KEEP-part3.zip" "send/MAZINDI-$N-part3.zip"; else zip -q -r -9 "send/MAZINDI-$N-part2.zip" MAZINDI/vision-ai MAZINDI/world_maker & zip -q -r -9 "send/MAZINDI-$N-part3.zip" MAZINDI/places & fi; wait
# part 4: the towns that are not in part 3, and the World Maker's own new lists; it is unpacked last
P4=$R/build/part4; mkdir -p "$P4/MAZINDI/places" "$P4/MAZINDI/world_maker"; find "$P4/MAZINDI" -type f -delete; unzip -Z1 "send/MAZINDI-$N-part3.zip" | sed 's#.*/##' | sort >"$P4/have.txt"
for f in "$R"/places_more/*.place "$R"/places_more/*.occ "$R"/places_more/*.sea; do b=${f##*/}; grep -qxF "$b" "$P4/have.txt" || cp "$f" "$P4/MAZINDI/places/"; done
(cd "$R/tools/places" && cp maker.py bake.py names.py overture.py shore.py contact.py states.json places.json map_index.json "$P4/MAZINDI/world_maker/")
[ ! -f "$O/people.pck" ] || cp "$O/people.pck" "$P4/MAZINDI/"
(cd "$P4" && zip -q -r -9 "$R/build/send/MAZINDI-$N-part4.zip" MAZINDI); LAST4=$(cd "$P4/MAZINDI/places" && ls *.place | tail -1)
z() { stat -c %s "$1"; }
sed "s/@VER@/$N/g; s/@S1@/$(z "send/MAZINDI-$N-part1.zip")/; s/@S2@/$(z "send/MAZINDI-$N-part2.zip")/; s/@S3@/$(z "send/MAZINDI-$N-part3.zip")/; s/@S4@/$(z "send/MAZINDI-$N-part4.zip")/; s/@LAST4@/$LAST4/; s/@SX@/$(z MAZINDI/MAZINDI.exe)/; s/\r*$/\r/" "$R/tools/install.bat" >send/MAZINDI-FIX.bat
ls -la send
