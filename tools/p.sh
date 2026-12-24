#!/bin/bash
# p.sh args : pictures without disturbing anyone. Window far off the screen, never takes focus, no sound, low priority.
cd /d/zero-hour/game; printf '[display]\nwindow/size/no_focus=true\nwindow/size/initial_position_type=0\nwindow/size/initial_position=Vector2i(9000, 200)\nwindow/size/borderless=true\n' > override.cfg; trap 'rm -f override.cfg' EXIT
nice -n 10 bash ../run.sh ${T:-70} --path . --windowed --position 9000,200 --resolution ${RES:-1920x1080} --audio-driver Dummy --disable-vsync ${R:+--rendering-method $R} -- "$@"
