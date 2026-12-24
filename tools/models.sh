#!/bin/bash
# models.sh [look...] : bakes the models at low priority, five at a time
cd /d/zero-hour/game; bash ../c.sh | tee ../tmp/c.txt; grep -q "bad=0" ../tmp/c.txt || exit 1; G=/d/tools/godot/Godot_v4.8-stable_win64_console.exe; L=${@:-desert_summer green_summer green_winter desert_spring desert_autumn green_spring green_autumn desert_winter}
for l in $L; do n=1; case $l in desert_summer|green_summer|green_winter) n=4;; esac; for p in $(seq 0 $((n-1))); do echo "$l $p/$n"; done; done | xargs -P 5 -L 1 sh -c 'nice -n 10 timeout 110 '$G' --headless --path . -- test=model_tool look=$0 part=$1 2>&1 | grep -vE "^Godot|^$|BUG|unref|leaked|Paged|warn" | head -12'
du -sh models
