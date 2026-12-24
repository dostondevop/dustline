#!/bin/bash
# usage: run.sh <timeout> args...   runs the game and keeps only useful output
cd /d/zero-hour/game; T=$1; shift
timeout $T /d/tools/godot/Godot_v4.8-stable_win64_console.exe "$@" 2>&1 | grep -v -e '^Godot Engine' -e '^OpenGL' -e '^$' | awk '!s[$0]++' | head -${LINES_MAX:-45}
