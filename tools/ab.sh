#!/bin/bash
# Frame cost of an older version against this one, side by side, two cores each (software drawing: compare, do not read as fps).
# git worktree add --detach /tmp/old HEAD~1; cp -r .godot models /tmp/old/; tools/ab.sh /tmp/old n=10 map=cross secs=40 at=4 dist=50 season=autumn
# Differences below 5 % are noise. Run again with SWAP=1 (other cores) before believing one.
N=$(cd "$(dirname "$0")/.." && pwd); V=${1:?folder of the old version}; shift; O=$(mktemp -d); a=0,1; b=2,3; [ -n "$SWAP" ] && { a=2,3; b=0,1; }
r() { cd "$1" || exit 1; taskset -c "$2" timeout 190 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-method forward_plus --windowed --resolution 320x180 --audio-driver Dummy --disable-vsync -- test=perf q=3 "${@:4}" > "$O/$3" 2>&1; }
r "$V" $a old "$@" & r "$N" $b new "$@" & wait
for k in old new; do echo "$k: $(grep -h "^PERF" "$O/$k")"; grep -h "^TRY\|^draws" "$O/$k"; done; rm -rf "$O"
