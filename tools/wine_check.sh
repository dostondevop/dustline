#!/bin/bash
# Starts the real Windows app under Wine from an EMPTY folder and lets it check itself (menu, then a battle).
# tools/wine_check.sh Dustline.exe     Needs: apt-get install -y wine64 wine xvfb mesa-vulkan-drivers
# The tiny window is needed: everything is drawn in software. R=forward_plus checks High and Ultra (several minutes).
# An empty folder matters: inside the project the app finds loose files that a player does not have (version 4.0 crashed because of that).
A=$(readlink -f "${1:?path of Dustline.exe}"); D=$(mktemp -d); mkdir -p /run/user/0; cp "$A" "$D/"; cd "$D" || exit 1
case $(uname) in MINGW*|MSYS*) timeout "${T:-400}" ./Dustline.exe --rendering-method "${R:-gl_compatibility}" --windowed --position 9000,200 --resolution 320x180 --disable-vsync --audio-driver Dummy -- selfcheck > run.log 2>&1; C=$?      # on Windows: no Wine needed
	grep -E "SELFCHECK|ERROR" run.log | head; echo "exit $C  (a line 'SELFCHECK ok' must stand above)"; cd / && rm -rf "$D"; exit $C ;; esac
export WINEPREFIX=${WINEPREFIX:-$D/wine} WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml,dinput8,dinput="
W=$(command -v wine64 || echo /usr/lib/wine/wine64)
N=$((90 + RANDOM % 800)); Xvfb ":$N" -screen 0 1280x720x24 >/dev/null 2>&1 & X=$!; export DISPLAY=":$N"; sleep 1      # one screen for both steps
timeout 120 "$W" wineboot -i >/dev/null 2>&1      # the first start of Wine is slow
timeout "${T:-400}" "$W" Dustline.exe --rendering-method "${R:-gl_compatibility}" --windowed --resolution 320x180 --disable-vsync --audio-driver Dummy -- selfcheck > run.log 2>&1; C=$?
kill $X
grep -E "SELFCHECK|ERROR|error" run.log | grep -v ALSA | head -20
echo "exit $C  (a line 'SELFCHECK ok' must stand above)"; [ $C = 0 ] && rm -rf "$D" || echo "kept for a look: $D"
