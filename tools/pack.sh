#!/bin/bash
# The whole project as a folder for a Windows computer: project with models and git history, Godot, templates, double-click files.
# tools/pack.sh OUTDIR GODOT_WIN64_ZIP     -> OUTDIR/Dustline-laptop-1.zip (project) and -2.zip (models, Godot). Commit and push first.
cd "$(dirname "$0")/.." || exit 1; H=$PWD; O=${1:?folder}; Z=$(readlink -f "${2:?Godot_v4.8-stable_win64.exe.zip}"); mkdir -p "$O"; O=$(cd "$O" && pwd); D=$O/Dustline
[ -z "$(git status --porcelain)" ] || { echo "commit first"; exit 1; }
[ -e "$D" ] && { echo "$D exists already"; exit 1; }
U=$(git remote get-url origin); case $U in *@*) echo "the address of the repository holds a name or key"; exit 1 ;; esac
mkdir -p "$D/godot/editor_data/export_templates/4.8.stable" "$D/app"
git clone -q --single-branch -b master "$U" "$D/project" || exit 1
[ "$(git rev-parse HEAD)" = "$(git -C "$D/project" rev-parse HEAD)" ] || { echo "push first: GitHub is not at the same commit"; exit 1; }
g() { git -C "$D/project" config "$@"; }; g core.autocrlf false; g core.filemode false; g core.symlinks false; g core.ignorecase true; g pull.rebase true
for l in green desert winter; do cp -r "models/$l" "$D/project/models/"; done
godot --headless --path "$D/project" --import >/dev/null 2>&1; rm -rf "$D/project/.godot/editor" "$D/project/.godot/shader_cache"
unzip -q "$Z" -d "$D/godot"; touch "$D/godot/._sc_"       # ._sc_: Godot keeps its settings and templates in its own folder
cp ~/.local/share/godot/export_templates/4.8.stable/{version.txt,windows_release_x86_64.exe,windows_debug_x86_64.exe} "$D/godot/editor_data/export_templates/4.8.stable/"
cp "$H"/tools/win/pack/* "$D/"; cp docs/HOW-TO-PLAY.txt "$D/"; printf 'The game app goes here: "1 Set up" does it.\r\n' > "$D/app/README.txt"
cd "$O" && rm -f Dustline-laptop-?.zip; M="Dustline/project/models/green/* Dustline/project/models/desert/* Dustline/project/models/winter/* Dustline/godot/*"
set -f; zip -q -r -6 Dustline-laptop-1.zip Dustline -x $M & zip -q -r -6 Dustline-laptop-2.zip Dustline -i $M & wait; ls -la "$O"
