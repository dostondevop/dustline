# State
Updated 2026-12-24.
- Route B: new game, original code and models, Godot 4.8. Working title Dustline. User's answers: REQUEST.md. Spec: GAME-SPEC.md. Plan: PLAN.md.
- Version 2 is in `game/` (git, local only). Release: `release/Dustline.exe`.
- Open: does the user own Zero Hour? The installed copy is a repack. Its .exe and .big files were never opened.
- Not tested: High/Ultra on a real gaming card, network play between two real PCs, how the sounds feel to a listener.

## Commands (from D:\zero-hour, Git Bash)
- `bash c.sh` compile check. `bash t.sh "test=stress mins=1 map=front" "test=match seed=3 mins=8"` rules + given runs in parallel.
- `LEAVER=3 bash lan.sh 8 25 100 front` eight separate copies on this PC, player 3 leaves.
- `LINES_MAX=300 T=60 bash p.sh test=input` real clicks and keys, off the screen. run.sh cuts output after LINES_MAX (45) lines and that ends the game.
- `bash p.sh test=shots list=base,town,fight,fpv,air,sea,menu map= season= time= q=0..3` (`R=forward_plus` for High/Ultra). `test=big n=60 q=0` drawn 8-army battle.
- After changing a model: `bash models.sh`. After changing map generation: `bash bake.sh <maps>`. Sounds: `python -I tools_snd/sounds.py guns cannons booms launches engines small`.

## Lessons
- A one-line `if a: if b: c` followed by `elif` or `else` binds to the inner `if`. `tmp/trap.py` finds it.
- Do not change Engine.time_scale without raising physics_ticks_per_second equally.
- Tests must never move the real mouse, take focus or make sound: the user works on this PC.
