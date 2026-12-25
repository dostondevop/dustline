#!/bin/bash
# Builds the Windows app and the zip for the player.  tools/release.sh OUTDIR VERSION
# The virtual screen and the forward_plus renderer are needed: only so are the ready-made shaders put into the app.
cd "$(dirname "$0")/.." || exit 1; O=${1:?folder}; V=${2:?version}; mkdir -p "$O"; O=$(cd "$O" && pwd)
for d in green desert winter; do [ -n "$(ls models/$d 2>/dev/null)" ] || { echo "models/$d is empty: run tools/setup.sh first"; exit 1; }; done
xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-method forward_plus --audio-driver Dummy --export-release Windows "$O/Dustline.exe" > "$O/export.log" 2>&1
[ -s "$O/Dustline.exe" ] || { echo "no app, see $O/export.log"; exit 1; }
mkdir -p "$O/voices"; cp docs/VOICES-README.txt "$O/voices/README.txt"; cp docs/HOW-TO-PLAY.txt "$O/"; cp docs/ARMIES.md "$O/ARMIES.txt"; cp CREDITS.md "$O/CREDITS.txt"; cp maps/ZERO-HOUR-LICENSE.md "$O/MAPS-LICENSE.txt"
rm -f "$O/Dustline-$V.zip"; L="Dustline.exe HOW-TO-PLAY.txt ARMIES.txt CREDITS.txt MAPS-LICENSE.txt voices/README.txt"
(cd "$O" && if command -v zip >/dev/null; then zip -q "Dustline-$V.zip" $L; else /c/Windows/System32/tar.exe -a -cf "Dustline-$V.zip" $L; fi)      # Windows has no zip, but its tar makes one
ls -la "$O"
