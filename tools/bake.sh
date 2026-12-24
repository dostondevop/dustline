#!/bin/bash
# bake.sh map...  bakes maps side by side at low priority, stops at the first compile error
cd /d/zero-hour/game; G=/d/tools/godot/Godot_v4.8-stable_win64_console.exe
o=$(timeout 30 $G --headless --path . --check-only -s res://scripts/maps.gd 2>&1 | grep -A1 "SCRIPT ERROR"); [ -n "$o" ] && { echo "$o" | head -6; exit 1; }
for s in "$@"; do nice -n 10 timeout 100 $G --headless --path . -s res://tests/bake_tool.gd -- maps=$s 2>&1 | grep -vE '^Godot|^$' | awk '!s[$0]++' | head -8 & done; wait
