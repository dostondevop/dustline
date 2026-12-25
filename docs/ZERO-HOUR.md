# Command & Conquer Generals: Zero Hour, the game Dustline is inspired by
Collected 25 December 2026. Sources at the end. "From EA's files" means: read directly from the files EA published.
How its rules work inside (economy, combat, pathfinding, computer player), read from EA's source code: `findings.md`.

## Facts
| | |
|---|---|
| What | Real-time strategy: gather supplies, build a base, train an army, destroy the enemy. Expansion of *C&C Generals* (2003) |
| Developer, publisher | EA Pacific by the Steam page, EA Los Angeles by Wikipedia; Electronic Arts |
| First release | 22 September 2003 (Windows, North America); Mac 2005 |
| On Steam | Since 7 March 2024, app 2732960, inside The Ultimate Collection (12 items). Single-player, Steam Workshop, cloud saves, level editor included, 9 languages |
| Reviews on 25 Dec 2026 | Very positive: 91 % of 4,050 English reviews |
| Engine | SAGE. The rules run 30 steps a second (from EA's code) |

Steam's own description: it "brings you closer to the enemy than ever before", with battles at hot spots around the globe against
"the new masterminds of modern war".

## Ways to play
- **Three campaigns** of five missions each, in story order USA, GLA, China. Live-action news reports introduce the missions.
- **Generals' Challenge**: fight the enemy generals one after another, each on their own map, at the end the boss General Leang.
- **Skirmish** against the computer and **multiplayer**.

## Sides
Three factions, each with three specialist generals, so twelve armies to choose from.

| General | Side | Speciality | How the army differs |
|---|---|---|---|
| Granger | USA | Air force | Cheaper aircraft with laser point defence, stealth fighters from the start; no battle tanks |
| Alexander | USA | Superweapons | Much cheaper particle cannon, better power, EMP Patriots; vehicles cost more, no battle tanks |
| Townes | USA | Lasers | Laser tank and laser turret, cheaper Avengers; no Tomahawk |
| Fai (Shin Fai) | China | Infantry | Infantry starts as veterans, mini-gunners, bigger horde bonus; no Battlemaster or Overlord |
| Tao | China | Nuclear | Uranium shells and faster tanks from the start, better reactors, nuclear MiGs |
| Kwai | China | Tanks | Tanks are cheaper and start as veterans, Emperor tank; aircraft cost more, no heavy artillery |
| Dr. Thrax | GLA | Toxins | Toxin weapons everywhere and stronger; almost no camouflage |
| Juhziz | GLA | Demolition | Cheaper bomb trucks, stronger bombs, units can blow themselves up; no toxins or stealth |
| Kassad | GLA | Stealth | Every building can be camouflaged, hijackers from the start; no tanks, no SCUD launcher |

## Units and buildings (names from EA's files)
| | USA | China | GLA |
|---|---|---|---|
| Infantry | Ranger, Missile Defender, Pathfinder, Pilot, **Colonel Burton** | Red Guard, Tank Hunter, Hacker, **Black Lotus** | Worker, Rebel, RPG soldier (Tunnel Defender), Terrorist, Angry Mob, Hijacker, Saboteur, **Jarmen Kell** |
| Vehicles | Dozer, Humvee, Ambulance, Crusader, Paladin, Tomahawk, Avenger, Microwave tank, Sentry drone | Dozer, Supply truck, Battlemaster, Dragon tank, Gattling tank, Overlord, Troop crawler, ECM tank, Listening outpost, Inferno cannon, Nuke cannon | Technical, Scorpion, Marauder, Quad cannon, Rocket buggy, Radar van, Toxin tractor, Bomb truck, Battle bus, Combat bike, SCUD launcher |
| Aircraft | Chinook, Comanche, Raptor, Stealth fighter, Aurora; called in: A-10, B-52, Spectre gunship | MiG, Helix | none |
| Buildings | Command center, Barracks, War factory, Airfield, Supply center, Power plant, Strategy center, Supply drop zone, Patriot, Fire base, Detention camp | Command center, Barracks, War factory, Airfield, Supply center, Power plant, Propaganda center, Internet center, Speaker tower, Bunker, Gattling cannon | Command center, Barracks, Arms dealer, Supply stash, Palace, Black market, Tunnel network, Stinger site, Demo trap |
| Superweapon | Particle cannon | Nuclear missile | SCUD storm |

Bold = hero. Anyone can capture on the map (from EA's files): oil derrick, oil refinery, hospital, repair bay, artillery platform,
reinforcement pad. GLA buildings leave a hole behind and rebuild themselves from it.
Prices are not listed: EA's published files do not contain the table of prices, and the fan sites that list them could not be read.

## Skirmish and multiplayer maps
From EA's files, folder `Zero Hour/Maps/official`; the number of players was counted from the start positions in each map file.
The folder may include a few that the finished game does not show in its menu.

- **2 players (22):** Alpine Assault, Barren Badlands, Bitter Winter, Bombardment Beach, Desert Fury, Dust Devil, Final Crusade, Flash Fire, Forgotten Forest, Heartland Shield, Killing Fields, Leipzig Lowlands, North America, Sand Serpent, Seaside Mutiny, Silent River, The Frontline, Tournament Desert, Tournament Plains, Wasteland Warlords, Winding River, Winter Wolf
- **3 (1):** Cairo Commandos
- **4 (25):** Bear Town Beatdown, Dark Mountain, Dark Night, Dogs of War, Eastern Everglades, El Scorcho, Fallen Empire, Flooded Plains, Golden Oasis, Homeland Alliance, Lights Out, Lone Eagle, Manic Aggression, Mountain Fox, Overland, Rocky Rampage, Rogue Agent, Tournament A, Tournament B, Tournament Continent, Tournament Island, Tournament Lake, Tournament Tundra, Tournament Urban, Victory Valley
- **5 (1):** Mountain Guns
- **6 (6):** Defcon 6, Free Fire Zone, Green Pastures, Hostile Dawn, Red Rock, Tournament City
- **8 (6):** Death Valley, Destruction Station, Fortress Avalanche, Iron Dragon, Twilight Flame, Whiteout

## What EA has published, and what may be used
| Where | What is in it | Licence |
|---|---|---|
| github.com/electronicarts/CnC_Generals_Zero_Hour | Program code. No maps, pictures, models, sounds or voices | GPL v3 with extra terms |
| github.com/electronicarts/CnC_Modding_Support | **The map files** of Generals and Zero Hour (official, internal, obsolete) and shaders. With small preview pictures and map scripts; no models, ground textures, sounds or voices | GPL v3 with extra terms |
| github.com/TheSuperHackers/GeneralsGameCode | Community project that repairs the program; needs a bought copy of the game | GPL v3 |

- **Correction:** on 24 and 25 December the player was told that the original maps are not freely available. That was wrong. They
  are not in the code repository, but they are in CnC_Modding_Support.
- The licence allows using and changing the map files, also privately. If a game containing them is ever given to somebody else, the
  GPL applies to it: licence text and notice included, source offered, changes marked, no EA trademarks. Name them in CREDITS.md.
- Models, textures, sounds, voices, unit designs and characters are **not** covered by any of these and stay out of Dustline.

### Format of a `.map` file (learned while counting players)
Most start with `EAR\0`, 4 bytes of length, then RefPack-compressed data (the well-known EA compression). Unpacked they begin with
`CkMp`: a list of names, then blocks. The program code that reads them is in the code repository (search `HeightMapData`,
`WorldHeightMap`, `DataChunk`). Useful for an importer: height map, start positions (`Player_1_Start` and so on), supply
warehouses, tech buildings, roads, bridges, trees and civil buildings with place and angle.

## Dustline compared with Zero Hour
| | Zero Hour | Dustline v5 |
|---|---|---|
| Armies | 3 sides, 12 armies | 4 countries, 12 sub-armies plus the 4 plain ones, all of our own design |
| Units | About 55 in the table above | 64 different, 19 or 20 for each country |
| Maps | 61 in the files | the same 61 converted, 27 of our own and a map generator |
| Heroes, superweapons, commander powers, research | yes | yes, own ones |
| Capturing buildings, garrisons | yes | yes, also trenches and natural cover |
| Tunnels, hijacking, stealth army | yes | hiding units only |
| Neutral tech buildings (oil, hospital, repair) | yes | towns that pay; no tech buildings yet |
| Campaign, challenge mode | yes | **no** |
| Saving a battle, replays | yes | **no** |
| Night, seasons, weather with effects on the rules | fixed for each map | on every map |
| FPV drones you fly yourself, medics with bleeding time | no | yes |
| Ships | only in missions | patrol boat, destroyer |
| Multiplayer | online and LAN, up to 8 | LAN, up to 8 |

## Sources
- Steam page: https://store.steampowered.com/app/2732960/Command__Conquer_Generals_Zero_Hour/
- Wikipedia: https://en.wikipedia.org/wiki/Command_%26_Conquer:_Generals_%E2%80%93_Zero_Hour
- The generals: https://cncnz.com/games/zero-hour/the-generals/
- EA's map and shader files: https://github.com/electronicarts/CnC_Modding_Support
- EA's program code: https://github.com/electronicarts/CnC_Generals_Zero_Hour
- Community project: https://github.com/TheSuperHackers/GeneralsGameCode
- Not readable from the cloud: StrategyWiki and most C&C Labs pages.
