# State: older notes and measurements
**Start with HANDOVER.md; where the two differ, HANDOVER.md is right.**
Updated 2026-12-24.
- Route B: new game, original code and models, Godot 4.8. Working title Dustline. User's answers: REQUEST.md. Spec: GAME-SPEC.md. Plan: PLAN.md.
- Open: does the user own Zero Hour? The installed copy is a repack. Its .exe and .big files were never opened.
- The work now happens on branch `master`, in the cloud and on the player's PC. The `release` branch holds the older app.
- Version 4 (24 Dec 2026): four countries with three sub-armies each, all original (army.gd, skills.gd; list in ARMIES.md made by `godot --headless --path . -s tools/guide.gd`). EA's factions are not copied: user was told. English only for now; Russian and Uzbek texts stay in words.gd for later.
- New in version 4: medics and bleeding (unit.gd `_bleed`, `rise`), field works (trenches, bunkers, wire, mines, nets), FPV and scout drones with jammers, tactical pause on Space, soldiers from real motion recordings (men.gd, tools/men), frame-rate keeper (steady.gd), wheels and tracks that follow the ground, grass and trees that react to weight, rotors and blasts.
- Balance check: 24 computer matches of 20 minutes between the countries, most even; sub-armies are not measured one by one. Tool: `test=match a=usa b=uz`.
- Ultra can be drawn (slowly) in the cloud with the software Vulkan driver (`apt-get install mesa-vulkan-drivers`): `R=forward_plus`. That shows the look, not the speed.
- Version 3: shelter.gd (houses, bunkers, trenches, cover), mapgen.gd (invented maps), lang.gd + words.gd (three languages), radio.gd (soldiers' answers), walls stop direct fire (`World.stopped`), Brutal computer, table after the battle.
- Voices: robotic test voices made with espeak-ng (`python3 tools/snd/voices.py`). Real recordings can replace them, same names, in `audio/voice/<en|ru|uz>/<name><number>.wav`, names and texts in radio.gd; the radio sound is added by the game.
- Natural voices: `python3 tools/snd/gemini_voices.py WHO en,ru,uz --put` (Google key is a network secret of the cloud environment). Done in all three languages: tank, droneop, heli, hq, jet, gun, rpg. English is complete (25 December). Missing in Russian: truck, arty, aa, sea, field; in Uzbek also digger. The user liked the tank voice and asked for a clearer radio sound (done).
- Better voices, licence pages read 24 Dec 2026, nothing downloaded yet, user must agree first: English Kokoro-82M (Apache-2.0). Russian Piper `denis` and `dmitri` (CC0 recordings); not `ruslan` (non-commercial) or `irina` (licence unknown). Uzbek UAzimov/Uzbek-tts-chatterbox (MIT, data CC-BY/CC0/Apache-2.0, needs ResembleAI/chatterbox, MIT). Not usable: Meta MMS Uzbek (non-commercial), Navoiy TTS (needs an NVIDIA card).
- Original Generals voices: refused, they belong to EA.
- Videos KnxPCF4h_a4 and zFFvsmZCkvU: NOT watched or heard. YouTube asks for a sign-in ("not a bot") from the cloud. Only descriptions, chapters and cover pictures were read.
- Ideas from those: map view with coloured areas, front line, town names and unit signs; supply drops; forward outposts; medics; research; bases with tents, arched metal sheds, sandbag yards, dishes, and wheel tracks on dirt roads.
- Not tested: High/Ultra on a real gaming card, network play between two real PCs, how the sounds feel to a listener.

## Commands (old, on the Windows PC in D:\zero-hour, Git Bash)
- `bash c.sh` compile check. `bash t.sh "test=stress mins=1 map=front" "test=match seed=3 mins=8"` rules + given runs in parallel.
- `LEAVER=3 bash lan.sh 8 25 100 front` eight separate copies on this PC, player 3 leaves.
- `LINES_MAX=300 T=60 bash p.sh test=input` real clicks and keys, off the screen. run.sh cuts output after LINES_MAX (45) lines and that ends the game.
- `bash p.sh test=shots list=base,town,fight,fpv,air,sea,menu map= season= time= q=0..3` (`R=forward_plus` for High/Ultra). `test=big n=60 q=0` drawn 8-army battle.
- After changing a model: for each look (green_summer desert_summer green_winter) run `tools/cloud.sh models LOOK` and then `tools/cloud.sh icons LOOK`. The files in models/green, models/desert and models/winter are not kept in git (180 MB): make them once after cloning and before building the app. After changing map generation: `bash bake.sh <maps>`. Sounds: `python -I tools_snd/sounds.py guns cannons booms launches engines small`.

- Cloud (Linux): `tools/cloud.sh` has check, test, lan, pic and models. Click test: `T=130 LINES_MAX=120 tools/cloud.sh pic OUT test=input`. Texts: `test=lang lang=ru`. Invented maps: `test=gen part=0/4 count=48`.

## Lessons
- Speed (25 Dec 2026): SSAO, SSR and SSIL need the normal buffer, so the whole scene is shaded twice; FSR2 adds a motion pass for everything. Measured with `--gpu-profile` (tests/perf.gd). High and lean Ultra use none of them: FSR1, SMAA, two shadow splits, no light_angular_distance. The frame cost in software fell from 3565 to 1755 ms while the picture went from 77 % to full size.
- tests/perf.gd (frame cost, `try=1` hides things one by one), tests/where.gd (parts of a game step), tests/hitch.gd (models fetched after loading, must be 0), tests/page.gd (picture of a menu page).
- Release build: `xvfb-run -a godot --path . --rendering-method forward_plus --audio-driver Dummy --export-release Windows OUT`: only so are the ready-made shaders (shader_baker) put in.
- More maps: scripts/map_plans.gd, check with `test=gen maps=all`, write with `test=bake maps=a,b`.
- Version 4.0 crashed on Windows at start: `*.bin` and `*.json` were missing in include_filter. The self-check ran inside the project folder and read them from there. Always check the real .exe from an empty folder: Wine (`apt-get install wine64 wine`, `mkdir -p /run/user/0`, WINEDLLOVERRIDES="dinput8,dinput="), `Dustline.exe -- selfcheck`.
- New text for the player: add a line to words.gd in all three languages; test=lang finds what is missing.
- Two events with the same name in `World.apply`: only the first one runs.
- A one-line `if a: if b: c` followed by `elif` or `else` binds to the inner `if`. `tmp/trap.py` finds it.
- Do not change Engine.time_scale without raising physics_ticks_per_second equally.
- Tests must never move the real mouse, take focus or make sound: the user works on this PC.
