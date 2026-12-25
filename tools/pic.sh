#!/bin/bash
# Pictures for looking at a change.  tools/pic.sh OUT [ultra] list=spot,fast map=cross season=winter "at=85,160,60;0,-110,150"
# Without `ultra`: Compatibility at 1280x720 (about a minute). With it: Forward+, quality 3, what the player sees. One at a time in the cloud.
cd "$(dirname "$0")/.." || exit 1; O=${1:?folder}; shift; mkdir -p "$O"; O=$(cd "$O" && pwd); Q=2; X="--resolution 1280x720"
[ "$1" = ultra ] && { shift; Q=3; X="--rendering-method forward_plus --resolution 960x540"; }
case " $* " in *" q="*) ;; *) set -- "$@" q=$Q ;; esac
timeout "${T:-170}" xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --windowed $X --audio-driver Dummy --disable-vsync -- test=shots "$@" out="$O/" > "$O/log" 2>&1
grep -iE "SCRIPT ERROR|shader.*error" "$O/log" | head -5; ls "$O" | grep jpg
