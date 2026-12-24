# DUSTLINE (working title): game spec

**Idea.** A modern-war base-building strategy game. The strategy follows the classic Zero Hour pattern: gather supplies, build a
base, manage power, counter the enemy's units, rank up and call in support powers. The presentation aims for the look of Defilade:
tilted near-isometric camera, low sun, long shadows, weathered detail, heavy smoke and dirt, craters. You can also fly FPV drones yourself.

**Route B** (new game, Godot 4.8, original code and art). Reasons: a different look and physics cannot be reached by editing the 2003
engine, and original art means the game can be shared. No Zero Hour or Defilade files are used.

## Player loop
Digger builds -> trucks bring supplies -> train army -> take towns -> destroy every enemy building. Lose all your buildings and you lose.

## Buildings
| | Cost | Power | Purpose |
|---|---|---|---|
| Command post | 2000 | +2 | Trains diggers |
| Generator | 600 | +6 | Power; a shortage slows production and stops turrets |
| Supply depot | 1200 | -1 | Trucks; drop-off point |
| Barracks | 500 | -1 | Infantry |
| Vehicle factory | 1500 | -3 | Vehicles |
| Drone post | 1000 | -2 | Unlocks drone operators |
| Gun tower | 700 | -2 | Defence |
| Missile site | 900 | | Air defence |
| Airfield | 1800 | | Helicopters and jets |
| Shipyard | see data.gd | | Boats and ships, needs deep water |

## Units
| | Cost | Strong against | Weak against |
|---|---|---|---|
| Rifle team (4) | 300 | infantry | vehicles, blasts |
| Rocket team (2) | 350 | vehicles | infantry |
| Drone operator | 450 | single vehicles, buildings | anything close |
| Digger, supply truck | 500, 400 | - | everything |
| Gun truck | 650 | infantry | rockets, tanks |
| Tank | 1100 | vehicles | rockets, drones |
| Howitzer | 1400 | buildings, groups | anything close |
| Air defence | 900 | aircraft, drones | everything on the ground |
| Attack helicopter | 1600 | vehicles | air defence |
| Strike jet | 1900 | buildings, one strike per flight | air defence |
| Patrol boat | 900 | infantry, light targets, aircraft | rockets |
| Destroyer | 2600 | everything near the coast | aircraft |

## Systems
- Economy: trucks, finite supply dumps, two capturable towns that pay income.
- Damage types against armour types; units gain ranks from kills.
- Support powers, bought with rank points: supply drop, airstrike, drone swarm.
- Physics: shells fly real arcs, vehicles rock on suspension and recoil, blasts throw debris and people, tank turrets blow off, trees fall,
  buildings collapse, craters change the ground itself.
- FPV: select a drone operator, press F, fly it with the mouse. The picture gets worse with distance and turns to static on impact.
- Computer player with a build list, waves, drones and three difficulty levels.
- Fog of war.

## Look and speed
Two levels of model detail: full when close, simple when far. Zoom goes from the whole front to one soldier.
Quality settings: Low, Medium (any PC), High, Ultra (gaming graphics card). Development target: a steady picture on Intel UHD 630 at Low/Medium.

## Mods as options (Settings > Mods)
Rebuilt equivalents of the add-ons installed with the user's game; their files belong to their authors and are not used.
| Installed add-on | Option here |
|---|---|
| Control Bar Pro | Compact control bar |
| Leikeze hotkeys | Hotkey letters on buttons |
| Leikeze indicators | Weapon range rings |
| Decals | Ground insignia under selected units |
| EdgeScroller | Scroll at the screen edge |
| GenTool | Match info panel (FPS, army, income) |
| Custom maps | Seven original maps, four seasons, day, evening, night, changing |

## Version 2
LAN battles for up to 8 people (host decides everything, others show it), 7 maps, 4 seasons with rules, night with lamps, aircraft, ships.

## Not done
Campaign, trenches and tunnels, garrisons, medics, more factions, voices, Russian text, saving a battle, rejoining a network battle.

## How we know it works
Automatic rule tests; a computer-against-computer match that ends; screenshots looked at; frame rate measured on this PC.
