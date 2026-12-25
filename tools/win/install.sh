#!/bin/bash
# Sets the whole project up on a Windows computer, in Git Bash. Start it inside a fresh clone that lies in a folder of its own:
#   mkdir -p /d/Dustline && cd /d/Dustline && git clone -c core.autocrlf=false -b master https://github.com/dostondevop/dustline project && project/tools/win/install.sh
# Result next to the clone: godot (engine), app (the game), the double-click files. Safe to repeat: what is there already is kept.
# Dustline-laptop-2.zip and Dustline-v*.zip in Downloads save time, but are not needed.
P=$(cd "$(dirname "$0")/../.." && pwd); R=$(dirname "$P"); L=${DOWNLOADS:-$(cygpath "$USERPROFILE" 2>/dev/null)/Downloads}; V=4.8; N=Godot_v$V-stable_win64
B=https://github.com/godotengine/godot/releases/download/$V-stable; export PATH="$P/tools/win:$PATH"; cd "$R" || exit 1
say() { echo; echo "== $*"; }; stop() { echo "STOPPED: $*"; exit 1; }
[ "$(basename "$P")" = project ] || stop "the clone must be called 'project' and lie in a folder of its own, for example D:/Dustline/project"
have() { ls "$P/models/green" "$P/models/desert" "$P/models/winter" >/dev/null 2>&1 && [ "$(ls "$P/models/winter" | wc -l)" -gt 250 ]; }
say "1 of 6: Git settings of this folder"; for k in "core.autocrlf false" "core.filemode false" "core.symlinks false" "pull.rebase true"; do git -C "$P" config $k; done
say "2 of 6: Godot $V"
if [ ! -f "godot/${N}_console.exe" ] || ! have; then [ -f "$L/Dustline-laptop-2.zip" ] && { echo "from $L/Dustline-laptop-2.zip"; unzip -q -n "$L/Dustline-laptop-2.zip" "Dustline/*" -d .tmp_pack && cp -rn .tmp_pack/Dustline/* . ; rm -rf .tmp_pack; }; fi
if [ ! -f "godot/${N}_console.exe" ]; then mkdir -p godot; curl -fL --retry 3 -o "godot/$N.exe.zip" "$B/$N.exe.zip" && curl -fsSL --retry 3 -o godot/sums.txt "$B/SHA512-SUMS.txt" || stop "download of Godot failed"
	(cd godot && grep " $N.exe.zip\$" sums.txt | sha512sum -c -) || stop "the download of Godot is damaged"; unzip -q -o "godot/$N.exe.zip" -d godot; rm -f "godot/$N.exe.zip" godot/sums.txt; fi
touch godot/._sc_; godot --version || stop "Godot does not start"
say "3 of 6: models (up to 15 minutes, only the first time)"; godot --headless --path "$P" --import >/dev/null 2>&1; have || "$P/tools/setup.sh" || stop "models"
have || stop "models are missing"; echo ok
say "4 of 6: double-click files"; cp "$P"/tools/win/pack/* "$P/docs/HOW-TO-PLAY.txt" .; mkdir -p app; echo ok
say "5 of 6: the game app"; Z=$(ls -t "$L"/Dustline-v*.zip 2>/dev/null | head -1)
if [ -f app/Dustline.exe ]; then echo "is there"; elif [ -n "$Z" ]; then unzip -q -o "$Z" -d app && echo "from $Z"
else echo "no Dustline-v*.zip in $L: '2 Play Dustline' starts the game from the project. To build the app: export templates, then tools/release.sh"; fi
say "6 of 6: check"; "$P/tools/cloud.sh" check || stop "the project does not compile"; git -C "$P" status --short | head -5
say "READY in $R"; ls "$R"
