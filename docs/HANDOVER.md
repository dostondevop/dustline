# Dustline: handover
Everything a new session needs to continue. Written 25 December 2026, kept up to date since (now version 6.6). Short start: section 1. Keep this file true.

Other documents: `NEW-SESSION.md` (first page for a new session), `VIDEO-NOTES.md` (what 16 videos teach and what we lack), `ZERO-HOUR.md` (the original game: units, generals, maps, what may be used), `ARMIES.md` (every unit, price,
power; generated), `HOW-TO-PLAY.txt` (for the player), `REQUEST.md` (what the player asked, in their words and summarised),
`findings.md` (how Zero Hour's rules work, from its code), `STATE.md` (older notes and measurements), `VOICE-SHEET.html` (every
radio line with directions), `GAME-SPEC.md` and `PLAN.md` (first design of versions 1 and 2, partly out of date), `../CREDITS.md`.

## 1. Start here
1. Repository `dostondevop/dustline`, branch **`master`**: the only one to pull from and push to, for every session (the player's decision, 25 December). `master-2j11ju` is merged into it and no longer used; `local-tactics` was moved over by hand (see "After version 5"); `release` holds an old app.
2. **On the player's laptop (where the work goes on now):** see "On a Windows computer" in section 6; one script sets everything up. In the cloud: Godot **4.8 stable** as `godot`, its Windows export templates, `xvfb`; the environment "dustline" installs Godot by itself.
3. `tools/setup.sh` once: builds the models (about 180 MB, not in git) and the button pictures. About 6 minutes.
4. `tools/cloud.sh check` (compiles everything, must say bad=0), `tools/cloud.sh test` (rule tests, all bad=0).
5. Look at it: `tools/cloud.sh pic OUT test=shots list=base,fight map=river q=1`.
6. Read sections 3 (rules) and 9 (traps), then take the next task from section 10.

### Two sessions at once: who is working on what
All sessions work on `master`. `git pull --rebase origin master` before you start and again before you push, commit small, never force-push. Write here what you are changing; remove it when pushed.
- Cloud session, 25 December: 6.6 is finished and pushed (ambulance, fields, patchy snow); nothing half done. The project also lives on the player's laptop now (see "On a Windows computer"): the player wants the work to go on there. Next: drones (`drone.gd`, their part of `unit.gd` and `hud.gd`), when the player has sent the pictures of video 06.

## 2. What the game is
Dustline (working title) is a real-time strategy game about a modern war: collect supplies, build a base, train an army, take
towns, destroy the enemy. It is a new game with its own code, models and maps, made in Godot. The way it plays follows *C&C
Generals: Zero Hour*; the look aims at *Defilade*: tilted camera, low sun, long shadows, smoke, dirt, craters.

- 4 countries (USA, China, Nordic Union, Uzbekistan), each plain or as one of 3 sub-armies. Own units, hero, special buildings,
  research, commander powers, one big weapon each. About 19 units a country. All in `ARMIES.md`.
- 27 own maps, the 61 original Zero Hour maps (converted, names `zh_...`) and a map generator, 2 to 8 players. 4 seasons and day, evening, night on every map, with effects on the rules.
- Alone against the computer (Easy, Normal, Hard, Brutal) or up to 8 people on a local network.
- FPV drones that you fly yourself, scouts, jammers, nets; wounded soldiers, medics, medical tent, rescue helicopter; trenches,
  bunkers, wire, mines, tank traps; soldiers in houses and natural cover; capturing buildings; ships; aircraft; smoke.
- Graphics Low and Medium (OpenGL, no gaming card needed), High and Ultra (Vulkan).
- English. Russian and Uzbek texts exist in part and are switched off until later.

Maps: 2 players river, valley, oasis, ravine, quarry, orchard, twins, oldtown, fords, heights; 3 triangle; 4 cross, pass, coast,
saltsea, works, delta, border, silk, pines; 6 sixwinds, longvalley; 8 front, ring, metropolis, steppe, crossrivers.

## 3. What the player wants, and the rules
**Goals, most important first**
1. **Ultra must run with good fps, no lag and no freezes, on i5 10th gen, 16 GB, NVMe, GTX 1650**, and look stunning when zoomed in.
2. Low must run without a gaming card. Quick start, no long intros.
3. Realistic physics: wheels and tracks follow the ground, recoil, wrecks, falling trees, craters.
4. Many maps, with the feel of the original ones. Detailed buildings.
5. LAN for 8 people with very many units: no freezes, nobody thrown out.
6. Good sound: units close to the view are heard over the rest. No music in battle.
7. "Game ready so only voices will be left."

**Rules agreed with the player**
- The game is for the player's own private use. If that changes (sharing, selling), they should first ask a lawyer.
- Own code, models and maps. Nothing copied from Defilade, World of Tanks or War Thunder. From EA only what EA itself published under
  the GPL (see `ZERO-HOUR.md`); not its units, characters, models, sounds or voices. The player's installed copy is a repack: do not open its files.
- The player may put own voice files into a `voices` folder beside the app; the game plays them, they are not part of the game.
- Real vehicle types, modelled by ourselves, are fine.
- Outside material only with a free licence, and listed in `CREDITS.md`.
- English only for now. The radio sound of the voices was accepted ("Clear enough"): leave it as it is.
- Ask before accounts, payments, publishing or anything new sent to outside services. Never turn on billing.
- Never ask for a key in the chat and never print or store one.
- Work on the player's computer must never move the real mouse, take the focus or make sound.
- Commit to `master`. No pull request unless asked.
- Short, plain answers. Say honestly what was and was not tested. The player usually tests on a real PC and reports back.

## 4. What was done
| Version | Content |
|---|---|
| 1 | One playable battle: rules, terrain, models, computer player, HUD, FPV drones, menus |
| 2 | 8 players, LAN, seasons, night, aircraft, ships, sounds, camouflage |
| 3 | Houses, bunkers, trenches, cover, map generator, walls stop fire, three languages, radio voices, Brutal computer |
| 4 | Four countries with twelve sub-armies, medics and bleeding, field works, drones and jammers, capture, big weapons, soldiers with recorded movements, 39 new vehicles, national buildings, frame-rate keeper |
| 4.1 | Fixed: version 4 closed itself at start on Windows (files missing in the package) |
| 5 | 20 more maps, large graphics speed-up, all models read behind the loading screen, speed log |
| 6, 6.1 | The 61 original maps, reverse, facing, vision view; all English voices natural |
| 6.2 | Trenches as lines (`dig.gd`): dragged with the mouse, four shapes, joined at any angle, walked inside; communication trench; round foxholes; new boulders; green maps covered in grass that changes between green and yellow |
| 6.3 | Golden sand with wind ripples, clean snow, wheel ruts and footprints that stay the whole battle (`tracks.gd`: one picture of the map, 4096 dots wide on High and Ultra, 2048 below; about 128 MB of video memory on High), wheels press grass down |
| 6.4 | Buildings: tiled roofs in seven colours with moss, tarred felt on flat roofs, red brick flats, soot that melts into the wall, dishes and rain pipes. Ruins of houses and flats show rooms with coloured walls and hanging floors (`Models.ruin_home`). Fenced vegetable gardens, sheds, playgrounds (`Terrain._yards`, models junk5 to junk8, placed from the map name so every player has the same). Explosions in layers with a lumpy fireball and white smoke lines (`FX.explosion`, `FX.trail`), black columns with two flames over wrecks (`FX.burn`). Autumn light is brighter. Same speed as 6.3 in a side by side run without a graphics card |
| 6.5 | Wounded and rescue (`care.gd`): crawling into cover with a trail, smoke, dragging, treating, limping, stretcher teams, new medical tent with six beds, right click on a wounded man sends help, short words over the men. Eight new soldier movements (`tools/men/more.py`). Wooden houses with carved white window frames, shutters, attic windows, wood piles, icicles. Same speed as 6.4 in a side by side run |
| 6.6 | Ambulance of the medical tent (`Care.van`). Farm land: ploughed strips and crops in rows with trees along them on all green maps, the original ones too (`Maps.farm`). Snow blown thin in patches, brown reeds and brush, furrows through snow. Dirt lanes with a grass strip in the middle, crumbly rims round shell holes, deeper autumn colours. Same speed as 6.5 in a side by side run |

**What the player reported:** 4.1 opens. On it they complained about lag and too few maps; version 5 answers both. Newer versions up to 6.6 were sent on
25 December. They like the voices. **No report yet on how fast 5 to 6.6 run on a real PC: ask.** The game writes a line starting with `SPEED` to
`%APPDATA%\Dustline\logs` after 20 seconds and then every minute; on the laptop read it there, otherwise ask for that line.

**Moved over from `local-tactics` (in the app since version 6):** reverse (R), final direction by dragging the right button, vision view (hold W) and
front, side and back armour (`Data.FACING`) come from that branch, which was made on the player's PC on top
of version 2. The computer backs badly hit vehicles away. Left out on purpose: that branch's smoke and pause, because version 5 has
its own. `VER` in `net.gd` is now `dustline-12`: everyone in a network game needs the same new app. Tests: `test=rules part=6`, `test=input`, `test=shots list=tactics`.

**Trenches (6.2), how they work:** every piece is a `Building` with `dig` (half width) in its numbers, 6 m long. `Dig.refresh` (called by
`World.works_changed`) finds which ends lie within 1.7 m, moves them to a common joint, makes the model of each piece on other processor cores and
stores it by shape. The hole is not in the height map: `Terrain.stamp` draws the distance to the nearest wall into a picture (`dig_tex`, 0.5 m a pixel),
squares of ground with a trench get `terrain_dug.gdshader`, which leaves the hole out. The model is laid over hills by `drape` in
`surface.gdshader`. `Terrain.foot` is the height of a soldier's boots, `height` and `drive` ignore the hole, so vehicles cross. `cuts`/`dig()` in
terrain is now only for the tank pit. The holes appear when all walls are ready (`show_pit`).

**Wounded (6.5), how it works:** everything is in `care.gd`, only the host decides. A man who would die by bullets often falls instead (`Unit.fall`, `down` counts the
seconds left, `Data.DOWN_TIME` 60) and stands in `World.lying`. `Care.lie` lets him crawl (`haven` finds the place: trench, building, natural cover away from `foe_at`),
`Care.help` runs the helper (order `help`, `phase`: empty while he comes, then drag, treat), `Care.bear` the stretcher teams (unit `bearer`, `cross` in its numbers: nobody aims at it, selects it or
counts it), `Care.tent` sends them out again. Joined PCs see it through `load_n` (1 treats, 2 drags, 3 bandages himself, 10 to 110 = how far he is saved) and the events `up`
and `tk` (words). Blood is the blue channel of the tracks picture. Pictures: `test=shots list=care` and `list=drag`.

**Ambulance (6.6):** unit `ambulance` (`ward` = 4 men, `cross`: nobody aims at it or selects it). `Care._garage` keeps one per medical tent (a new one 50 s after a loss),
`Care.van` drives it: `phase` empty, out, load, home, unload. It waits at the tent's `rally` (right click with the tent selected; `VAN_REACH` 95 m round that point),
picks men a stretcher team would need longer for (`_fare`), lays two smokes (`_screen`), and its men heal on board. The computer moves the point behind its attack.
The ramp is the part `turret`; joined PCs see ramp and medic through `load_n` 2 and 3.

**Farm land (6.6):** `Maps.farm` runs when a green map is loaded, not when it is baked, and always gives the same result for a map. It writes the fourth
channel of `s1`: 255 ploughed, 130 crop. `row_phase` in `meadow.gdshaderinc` gives the rows for the ground and for the plants in them; `thaw` gives the bare
places in the snow for both. Autumn leaves are stored models: after a change of colour in `plants.gd` run `tools/cloud.sh models green_autumn leaf0,leaf1,leaf2`.

**Engine question** (Unity or something else?): answered "stay with Godot". The lag came from how the scene was drawn, not from the
engine. If battles of many hundred units become slow, move the hot parts of the rules (`World.step`, target search, paths) to C++.

## 5. How the code is built
About 10,000 lines in `scripts/`. One host runs the rules at 30 steps a second; every other PC only shows them. Alone, your PC is the host.

| Files | Job |
|---|---|
| `main` | Start, loading, switching between menu and battle, `selfcheck`, starts `tests/NAME.gd` for `test=NAME` |
| `world` | One battle: rules, shooting, damage, towns, fog, orders (`do_cmd`), events to the others (`ev`, `apply`) |
| `ent` > `unit`, `building`, `drone`; `unit` > `air` | Everything with health |
| `data`, `army` | All numbers: units, buildings, weapons, powers, countries, sub-armies. **Change balance here** |
| `player`, `ai` | Money, power, rank, research; the computer player |
| `dig` | Trenches: laying out a line, joints, model, way along the bottom |
| `skills`, `shelter` | Special abilities, powers and big weapons; houses, trenches and cover |
| `care` | Wounded men, comrades, medics, stretcher teams, beds |
| `maps`, `map_plans`, `mapgen`, `terrain` | Map plans, the 20 newer plans, invented maps, the ground with water, paths and fog |
| `models`, `models2`, `machines`, `armory`, `forts`, `bases`, `men`, `plants`, `meshkit` | Every model, built by code |
| `art`, `icons` | Textures, materials, storing and loading models (`Art.warm`), button pictures |
| `look`, `seasons`, `lamps`, `fx`, `steady`, `shaders/` | Light and sky, seasons, night lamps, smoke and fire, frame-rate keeper |
| `play`, `hud`, `ui`, `menu`, `settings_ui`, `camera_rig` | What the player sees and clicks |
| `net` | LAN: port 47771 for the game, 47772 to find games, 10 reports a second. Raise `VER` when the rules or messages change |
| `snd`, `radio`, `lang`, `words` | Sounds, voices, texts |
| `cfg` | Settings, choice of the renderer (the game restarts itself once to switch) |

Data files: `maps/*.map` and `*.pre` (made from the plans), `models/` (made by tools), `art/`, `audio/`, `audio/voice/`.

**How to add things**
- *Unit*: a row in `army.gd` (stats, price, description), its model in `armory.gd` or `men.gd`, then models and icons for the three
  looks, rule tests, `godot --headless --path . -s tools/guide.gd` for the new list.
- *Map*: a plan in `map_plans.gd` (one share, it is turned around the centre so every start is equal), check `test=gen maps=NAME`, write
  it with `godot --headless --path . -- test=bake maps=NAME`.
- *Original maps*: `tools/zh_read.py` reads EA's file, `tools/zh_maps.py EA_FOLDER OUT` converts (`PART=i/4`), `test=zh_bake from=OUT part=i/4` writes
  `maps/zh_*`, `test=zh_bake from=OUT list=1` writes `scripts/map_zero.gd`. All 61 take about a minute. Do not edit the results by hand. EA's files come from
  github.com/electronicarts/CnC_Modding_Support. Longest side fits into 560 m, so the 16 biggest are drawn smaller (scale 0.64 to 0.99). A
  bridge may have its own height `y`; high ones block their sides, because our ground has one level only: nobody passes under a bridge.
- *Soldier movement*: recorded ones come from `tools/men`, posed ones from `python3 tools/men/more.py art/moves.bin` (run again after a change; it replaces its own clips only).
- *Text*: write it in English in the code; `words.gd` holds the translations.

## 6. Commands (Linux, from the project folder)
| Command | Use |
|---|---|
| `tools/setup.sh` | Models and icons after cloning |
| `tools/cloud.sh check` | Does everything compile |
| `tools/cloud.sh test "test=stress mins=1 map=front"` | Rule tests plus any extra runs, side by side |
| `tools/cloud.sh lan 8 25 100 metropolis` | Eight copies in one network battle; "missing 0 extra 0" is good |
| `T=130 LINES_MAX=120 tools/cloud.sh pic OUT test=input` | Real clicks and keys on a hidden screen |
| `tools/cloud.sh pic OUT test=shots list=base,town,fight,fpv,air,sea,menu map= season= time= q=0..3` | Pictures |
| `tools/cloud.sh models LOOK [names]`, `tools/cloud.sh icons LOOK` | After changing a model; looks green_summer, desert_summer, green_winter |
| `godot --headless --path . -- test=match seed=3 mins=8 a=usa b=uz` | Computer against computer |
| `... test=gen maps=all`, `test=where`, `test=hitch`, `test=perf`, `test=tracks` | Maps fair, time of a rule step, late loading (must be 0), cost of a frame, marks of wheels and boots |
| `tools/release.sh OUT v6` | Windows app and zip |
| `tools/wine_check.sh OUT/Dustline.exe` | Starts the real app from an empty folder; `R=forward_plus T=1200` in front checks High and Ultra |

`tools/c.sh, t.sh, p.sh, run.sh, lan.sh, bake.sh, models.sh` are the older versions for a Windows PC with fixed `D:/` paths.
**More tools:** `tools/pic.sh OUT [ultra] list=... season=...` takes pictures in either renderer, `tools/grid.py OUT a.jpg b.jpg` puts them on one sheet,
`tools/ab.sh OLD_FOLDER ...` compares the frame cost of two versions (Linux only: it needs `taskset`), `tools/pack.sh OUT GODOT_ZIP` makes the laptop pack.

**On a Windows computer** (since 25 December the player wants the work done on their laptop, not in the cloud). The pack has the folders `app` (the game), `project`
(this repository, with the models that are not in git) and `godot` (engine, export templates in `godot/editor_data`; nothing is installed). In Git Bash, from `project`:
`export PATH="$PWD/tools/win:$PATH"`. Then `godot` is the Windows Godot, and `xvfb-run` opens windows far off the screen without focus, so `tools/cloud.sh`, `pic.sh`,
`setup.sh`, `release.sh` and `wine_check.sh` (there it starts the app directly) are used as described. To set up a computer from nothing but Git: make a folder of its own (for example `D:/Dustline`), in it
`git clone -c core.autocrlf=false -b master https://github.com/dostondevop/dustline project`, then `project/tools/win/install.sh`: it fetches Godot, builds the models, puts
the double-click files in place and checks the project; `Dustline-laptop-2.zip` and `Dustline-v*.zip` in Downloads are used if they are there. Only that zip holds the export
templates; without it unpack the two `windows_*_x86_64.exe` and `version.txt` of Godot's official export templates into `godot/editor_data/export_templates/4.8.stable`
before `release.sh`. Written in the cloud, **not yet run on a real Windows PC**: if a tool
fails, repair it there. The double-click files come from `tools/win/pack`. Line ends: `core.autocrlf` must stay `false`. A real graphics card is there: measure Ultra with
`test=perf` at last. The Google key for new voice lines exists only as a secret of the cloud environment; `tools/snd/voice.py` works without one.

Ultra in the cloud needs `apt-get install mesa-vulkan-drivers`; it draws in software: good for the look and for comparing, not for real fps.

## 7. Sending a new version
Commit > `tools/cloud.sh test` > raise the version in `HOW-TO-PLAY.txt` and `VER` in `net.gd` if needed > `tools/release.sh` >
`tools/wine_check.sh` must print `SELFCHECK ok` > send the zip (about 280 MB) with three or four lines: what is new, what was not
tested > push. Windows may warn about an unknown publisher, because the app is not signed; tell the player: More info > Run anyway.

## 8. What was tested
Checked on version 5, 25 December: all rule tests; 20 of 20 new maps; network battle of 8 copies on one machine; click test; full
armies on four large maps; the Windows app under Wine with both renderers. A rule step takes about 9 ms with 432 units (33 ms are
available). The frame cost in software fell from 3565 to 1755 ms, at full instead of 77 % resolution.

**Never tested:** a real GTX 1650 or any gaming card; two real PCs in a network; how sounds and voices feel to a listener; long
battles by a person; every sub-army for balance (only the four countries, in 24 computer matches).

This handover itself was tried on 25 December from a fresh copy: `setup.sh` (5.5 minutes, same models), `check` and all rule tests
bad=0, `release.sh` (half a minute), `wine_check.sh` (under 2 minutes) `SELFCHECK ok` with the OpenGL renderer.

Version 6 (original maps), 25 December: all 61 pass `test=gen` and the reach test (`test=rules part=30..33`); computer battles on 4 of them, full
armies on Whiteout and Tournament City (step 5 to 9 ms), a network battle of 4 copies on Golden Oasis, pictures of 5. **Not** looked at one by one
in the game: the other 56. Balance between start places is as in the original, not measured.

Version 6.5, 25 December: all rule tests, a network battle of 4 copies (missing 0), click test 59 of 59, late loading 0, two computer matches, full armies
of 8 players (800 things: about 27 ms a step on two cloud cores, 6.4 the same), frame cost as in 6.4 in a battle and above a town. Not tested: a real graphics card,
two real PCs, how often men survive in a long battle by a person.

Version 6.6, 25 December: all rule tests, a network battle of 4 copies (missing 0), click test 59 of 59, late loading 0, two computer matches of 5 minutes, full armies
of 8 players as fast as in 6.5, frame cost as in 6.5 (software drawing, plus or minus 5 %). Fields were laid out on 10 green maps and looked at from above on small
drawings; in the game itself only on Cross. Not tested: a real graphics card, two real PCs.

## 9. Traps
- One-line GDScript: `if X: a; b` puts `b` inside the `if`; `else` belongs to the innermost `if`. `tools/trap.py` finds some.
- Most files have CRLF line ends.
- New kinds of data files must be added to `include_filter` in `export_presets.cfg`, or the Windows app closes itself at start.
- Export with the forward_plus renderer and a screen (`release.sh` does), or the ready-made shaders are missing and the first battle stutters.
- SSAO, SSIL, SSR and FSR2 make the card draw the whole scene two or three times. Weak cards must not get them (`steady.gd`).
- Two events with the same name in `World.apply`: only the first runs.
- Do not change `Engine.time_scale` without raising `physics_ticks_per_second` equally.
- The renderer switch restarts the game; the variable `DUSTLINE_AGAIN` prevents an endless loop.
- Pictures and measurements in the cloud are drawn in software. Two runs differ by 5 % or more: repeat with swapped cores before believing a difference.
- `test=rules` parts 3 and 6 hold time checks ("each part is short", "digging does not stop the picture"). They can fail when everything runs at once; run them alone before looking for a bug.
- Check colours in both renderers: Forward+ (Ultra) washes out bright, light-coloured leaves and grass that look right in Compatibility.
- YouTube videos cannot be played from the cloud (sign-in). Say so; do not pretend to have watched them.
- Machine: 4 cores, 15 GB. Run tests side by side, but no more than about eight.

## 10. What is next
1. **First time on the laptop:** set it up (section 6), repair what does not work on Windows, run all checks, start the game, write here what was learned.
2. **Speed on a real graphics card.** Never measured, and the player's most important wish: Ultra smooth on a GTX 1650. If the laptop has a gaming card, measure
   `test=perf` and read the `SPEED` lines of a real battle, then tune the tables in `steady.gd`.
3. **Drones (video 06).** The player still has to send `video-06-part1`, `-part2`, `-part3` and `video-04` (zip files with screenshots). How the earlier ones were
   handled: unpack each into its own empty folder, look at everything on contact sheets, write what they teach into `VIDEO-NOTES.md` F, compare with our game at the same
   camera angle, build what is missing with our own designs, measure the cost against the last version, test, new version. Ideas already known for drones:
   a few per operator and more from a truck, signal weaker near jammers and far away, target outlined while flying, hold fire.
4. **Trench extras:** dugout under a board roof, machine gun nest, concrete bunker with trench arms, net over a trench that stops one drone and is then torn, ramp for a
   tank with a net, digger that scoops along the line.
5. **Looks still missing from the videos:** fences and telephone poles along fields, fences with missing boards and sheds with rusty roofs in winter villages, firs with snow on
   the branches, furniture in open rooms, big dust behind a rocket launcher, square outposts of earth-filled barriers with mast and flag, desert walls of pale stone blocks.
6. **Keys:** select the whole army, waypoints, hold fire (`VIDEO-NOTES.md` B7 to B9).
7. **Original maps:** ask how they feel. Later: tech buildings (oil, hospital, repair) to capture instead of towns.
8. From the comparison with the original: saving a battle, a challenge mode against sub-army commanders, missions, replays.
9. Balance of the twelve sub-armies one by one (`test=match`).
10. **Voices:** English is complete (114 lines) and accepted. New lines: add them to `radio.gd` and `VOICE-SHEET.html`, then `python3 tools/snd/gemini_voices.py WHO en --put`,
    one character at a time (small free daily allowance, needs the key of the cloud environment), or `tools/snd/voice.py` without a key.
11. Later: Russian and Uzbek, about 360 missing texts (`test=lang lang=ru`) and voices.
12. Open question to the player: may the old app in the `release` branch be deleted?

## 11. Message to start the new session with
> Continue my game Dustline on this laptop. First read CLAUDE.md and docs/HANDOVER.md completely, also "On a Windows computer".
> Run git pull --rebase origin master and the checks, tell me briefly what state the game is in, and continue with section 10.

`tools/onedoc.sh OUT.md` joins the start page, this handover and all other notes into one file that can be attached to a new session.
