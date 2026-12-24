#!/bin/bash
# Compile check of every script inside the real project (autoloads present). Shows each parse error once.
cd /d/zero-hour/game; G=/d/tools/godot/Godot_v4.8-stable_win64_console.exe
timeout 60 $G --headless --path . --import >/dev/null 2>&1
timeout 60 $G --headless --path . -s res://tests/check.gd 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "^--" | paste - - | sed 's/SCRIPT ERROR: Parse Error: //;s/ *at: GDScript::reload//' | grep -v "Could not \(resolve\|parse global\)" | sort -u | head -${1:-50}
timeout 60 $G --headless --path . -s res://tests/check.gd 2>&1 | grep "checked"
