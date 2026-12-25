#!/bin/bash
# Starts the real Windows app under Wine from an EMPTY folder and lets it check itself (menu, then a battle).
# tools/wine_check.sh Dustline.exe     Needs: apt-get install -y wine64 wine xvfb mesa-vulkan-drivers
# An empty folder matters: inside the project the app finds loose files that a player does not have (version 4.0 crashed because of that).
A=$(readlink -f "${1:?path of Dustline.exe}"); D=$(mktemp -d); mkdir -p /run/user/0; cp "$A" "$D/"; cd "$D" || exit 1
export WINEPREFIX=${WINEPREFIX:-$D/wine} WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml,dinput8,dinput="
W=$(command -v wine64 || echo /usr/lib/wine/wine64)
timeout "${T:-400}" xvfb-run -a -s "-screen 0 1280x720x24" "$W" Dustline.exe -- selfcheck 2>&1 | grep -E "SELFCHECK|ERROR|error" | head -20
echo "exit ${PIPESTATUS[0]}  (a line 'SELFCHECK ok' must stand above)"; rm -rf "$D"
