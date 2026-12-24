# How Zero Hour works: overview

Read from the community source (`source`, commit `d49568d`, 23 Dec 2026). That version contains fixes made after the
original release, so it is not proof of how 1.04 or any particular .exe behaves.
Nothing here has been compared with a .exe yet.

Paths start at `source/GeneralsMD/Code/GameEngine/Source/`. `Core/` means `source/Core/GameEngine/`.
Real costs, damage and speeds are in the game's INI data, which has not been read yet.

## The heartbeat
- The simulation has a base rate of 30 steps per second. `Core/Include/Common/GameCommon.h:66-67`
- Drawing/input and simulation are separate: the client updates each frame, the simulation only when allowed. `Common/GameEngine.cpp:865-898`
- Each simulation step runs in this order: scripts, terrain, player commands, objects, AI, building, positions, removing the dead, weapons, movement types, victory check. `GameLogic/System/GameLogic.cpp:3748-3935`
- Objects can sleep until they next need work, which keeps large battles affordable. `GameLogic/System/GameLogic.cpp:3855-3904`

## Economy
- A gatherer takes one box at a time from a warehouse, up to its own limit. `GameLogic/Object/Update/AIUpdate/SupplyTruckAIUpdate.cpp:152-156`
- Warehouses hold a finite number of boxes, and some disappear when empty. `GameLogic/Object/Update/DockUpdate/SupplyWarehouseDockUpdate.cpp:88-117`
- At the supply centre all boxes become money at once: boxes x box value, plus any upgrade bonus. `GameLogic/Object/Update/DockUpdate/SupplyCenterDockUpdate.cpp:114-125`
- Some buildings pay a fixed amount on a timer, and can give a bonus when captured. `GameLogic/Object/Update/AutoDepositUpdate.cpp:123,147-168`

## Building and production
- A build order is refused for: a disabled factory, a unit limit, missing requirements, a full queue, or too little money. `Common/System/BuildAssistant.cpp:1364-1406`
- The full price is paid when the order is placed. Cancelling refunds it. `GameLogic/Object/Update/ProductionUpdate.cpp:401,1102`
- The queue holds 9 items unless the data says otherwise. `GameLogic/Object/Update/ProductionUpdate.cpp:108`
- Only the first queue item progresses. If the exit is blocked, the finished unit waits. `GameLogic/Object/Update/ProductionUpdate.cpp:569` onward
- A new building starts at 1 health. The builder adds progress and health together every step. `GameLogic/Object/Update/AIUpdate/DozerAIUpdate.cpp:534-545,1743-1747`
- Low power slows production, within a minimum and maximum speed set in data. `Core/Source/Common/Thing/ThingTemplate.cpp`, `calcTimeToBuild`
- Extra factories of the same type shorten build time, multiplying once per extra factory. Same function.
- Selling takes 3 seconds and returns a set percentage of the price. `Common/System/BuildAssistant.cpp:165,249-250`

## Combat
- Damage dealt = weapon damage x bonuses. `GameLogic/Object/Weapon.cpp:537-540`
- Damage taken = that amount x the armour's percentage for that damage type. This is the rock-paper-scissors of the game. `GameLogic/Object/Armor.cpp:67-80`
- An extra per-object modifier can then apply; "unresistable" damage skips both. `GameLogic/Object/Body/ActiveBody.cpp`, `attemptDamage`
- Explosions have two rings: full damage inside the first, a second fixed amount in the outer one. There is no gradual fade. `GameLogic/Object/Weapon.cpp`, `dealDamageInternal`
- The direct target is always hit. Bystanders are hit only if the weapon affects allies, enemies or neutrals. Same function.
- Weapons fire from a clip: a delay between shots, then a longer reload. A fire-rate bonus shortens both. `GameLogic/Object/Weapon.cpp:505-528`
- Health has four stages: healthy, damaged, badly damaged, destroyed. `GameLogic/Object/Body/ActiveBody.cpp:104-127`
- Units gain experience from kills and rise through regular, veteran, elite and hero, each with its own weapon bonus. `GameLogic/Object/ExperienceTracker.cpp:120-175`, `GameLogic/Object/Object.cpp:3199-3220`

## Movement
- The map is a grid of cells 10 units wide. A straight step costs 10, a diagonal 14. `Core/Include/GameLogic/Pathfinder/PathfindConstants.h:28,46-47`
- Path requests wait in a queue of 512. New searches stop starting once about 5,000 cells have been examined in a step. `Core/Source/GameLogic/AI/AIPathfind.cpp:2175-2226`
- Cells occupied by allied units cost more, so units prefer to go around. `Core/Source/GameLogic/AI/AIPathfind.cpp:2545-2570`
- Long routes can use a coarser search over larger zones. `Core/Source/GameLogic/AI/AIPathfind.cpp:3740`
- Groups have separate handling for infantry, vehicles and formations. `GameLogic/AI/AIGroup.cpp:719,1076,1184`

## Computer player
- Every step it checks: buildings, finished teams, queued teams, new teams, powers, bridge repairs. `GameLogic/AI/AIPlayer.cpp:3055-3071`
- It follows a prepared list of buildings and rebuilds lost ones after a delay, a limited number of times. `GameLogic/AI/AIPlayer.cpp:707-812`
- It attacks in teams. It takes the highest-priority teams it can build and picks one at random. `GameLogic/AI/AIPlayer.cpp:1688-1767`
- Its pace changes when it is poor or rich. `GameLogic/AI/AIPlayer.cpp:1761-1765`
- A finished team gathers first, and leaves after 60 seconds even if not everyone is ready. `GameLogic/AI/AIPlayer.cpp:2794-2829`

## Generals powers
- Kills give skill points, except for unfinished buildings. `Common/RTS/Player.cpp:2521-2534`
- Enough points raise the rank, and ranks grant purchase points. `Common/RTS/Player.cpp:2496-2517,2742-2753`
- A power costs purchase points and may require earlier powers. `Common/RTS/Science.cpp:230,274`, `Common/RTS/Player.cpp:2628-2638`
- A newly bought power is ready at once. `Common/RTS/Player.cpp:2593-2597`

## Winning
- By default a player is beaten when they have no units and no buildings left. `GameLogic/ScriptEngine/VictoryConditions.cpp:145,325-339`

## Data files
- `.big` archives start with `BIGF`, then a big-endian file count and a list of offset, size and name. `Core/Source/Common/System/BIGFileSystem.cpp:49-64,142-195`

## Not known yet
- Real unit numbers (INI data), and whether the user's .exe matches this source.
