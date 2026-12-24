class_name Data
## All rules in one place. Times in seconds, distances in metres.

const ARMOR := {
	#            infantry light heavy building drone
	"bullet": {"infantry": 1.0, "light": 0.35, "heavy": 0.04, "building": 0.06, "drone": 1.0},
	"rocket": {"infantry": 0.3, "light": 1.1, "heavy": 1.0, "building": 0.7, "drone": 0.2},
	"shell": {"infantry": 0.55, "light": 1.2, "heavy": 1.0, "building": 0.9, "drone": 0.2},
	"blast": {"infantry": 1.2, "light": 0.8, "heavy": 0.45, "building": 1.1, "drone": 0.5},
}
const VET := [{"name": "", "need": 0, "dmg": 1.0, "rof": 1.0, "hp": 1.0},
	{"name": "Veteran", "need": 1, "dmg": 1.1, "rof": 1.1, "hp": 1.15},
	{"name": "Elite", "need": 3, "dmg": 1.2, "rof": 1.25, "hp": 1.3},
	{"name": "Hero", "need": 6, "dmg": 1.35, "rof": 1.45, "hp": 1.5}]

const WEAPONS := {
	"rifle": {"dmg": 7.0, "type": "bullet", "range": 40.0, "gap": 1.5, "burst": 4, "bgap": 0.1, "speed": 240.0, "acc": 0.75, "snd": "rifle"},
	"rpg": {"dmg": 95.0, "type": "rocket", "range": 48.0, "gap": 5.0, "speed": 62.0, "splash": 3.0, "snd": "rocket", "trail": true},
	"mg": {"dmg": 11.0, "type": "bullet", "range": 50.0, "gap": 0.9, "burst": 6, "bgap": 0.08, "speed": 260.0, "acc": 0.65, "snd": "mg"},
	"cannon": {"dmg": 130.0, "type": "shell", "range": 62.0, "gap": 4.2, "speed": 150.0, "splash": 3.2, "snd": "cannon", "recoil": 1.0},
	"howitzer": {"dmg": 170.0, "type": "blast", "range": 135.0, "min": 35.0, "gap": 8.0, "speed": 55.0, "splash": 8.0, "snd": "cannon", "recoil": 1.3, "arc": true, "spread": 5.0},
	"tower": {"dmg": 14.0, "type": "bullet", "range": 58.0, "gap": 0.7, "burst": 5, "bgap": 0.08, "speed": 260.0, "acc": 0.7, "snd": "mg"},
}
const DRONE := {"dmg": 420.0, "type": "rocket", "splash": 4.5, "range": 120.0, "reload": 22.0, "speed": 24.0, "hp": 12.0}

const UNITS := {
	"digger": {"name": "Digger", "cost": 500, "time": 9.0, "hp": 420.0, "armor": "light", "speed": 6.5, "turn": 1.8, "r": 2.6, "sight": 45.0, "from": "hq", "key": "D", "desc": "Builds and repairs"},
	"rifle": {"name": "Rifle team", "cost": 300, "time": 7.0, "count": 4, "hp": 60.0, "armor": "infantry", "speed": 4.6, "turn": 9.0, "r": 0.55, "sight": 52.0, "weapon": "rifle", "inf": true, "from": "barracks", "key": "R", "desc": "Four soldiers. Can take towns"},
	"rpg": {"name": "Rocket team", "cost": 350, "time": 8.0, "count": 2, "hp": 60.0, "armor": "infantry", "speed": 4.2, "turn": 9.0, "r": 0.55, "sight": 52.0, "weapon": "rpg", "inf": true, "from": "barracks", "key": "T", "desc": "Two soldiers. Strong against vehicles"},
	"droneop": {"name": "Drone operator", "cost": 450, "time": 11.0, "hp": 55.0, "armor": "infantry", "speed": 4.2, "turn": 9.0, "r": 0.55, "sight": 60.0, "inf": true, "from": "barracks", "needs": "dronepost", "key": "F", "desc": "Launches FPV bombs. Press F to fly one yourself"},
	"truck": {"name": "Supply truck", "cost": 400, "time": 7.0, "hp": 260.0, "armor": "light", "speed": 9.5, "turn": 2.2, "r": 2.3, "sight": 38.0, "from": "depot", "key": "S", "desc": "Collects supplies by itself"},
	"gun": {"name": "Gun truck", "cost": 650, "time": 8.0, "hp": 290.0, "armor": "light", "speed": 12.0, "turn": 2.6, "r": 2.2, "sight": 58.0, "weapon": "mg", "from": "factory", "key": "G", "desc": "Fast. Strong against infantry"},
	"tank": {"name": "Battle tank", "cost": 1100, "time": 13.0, "hp": 720.0, "armor": "heavy", "speed": 7.2, "turn": 1.5, "r": 3.2, "sight": 55.0, "weapon": "cannon", "from": "factory", "key": "T", "desc": "Heavy armour and a big gun"},
	"arty": {"name": "Howitzer", "cost": 1400, "time": 16.0, "hp": 340.0, "armor": "light", "speed": 5.8, "turn": 1.2, "r": 3.2, "sight": 40.0, "weapon": "howitzer", "from": "factory", "key": "H", "desc": "Shells targets far away"},
}
const BUILDINGS := {
	"hq": {"name": "Command post", "cost": 2000, "time": 40.0, "hp": 3200.0, "power": 2, "size": Vector2(18, 14), "sight": 55.0, "key": "Q", "desc": "Trains diggers"},
	"generator": {"name": "Generator", "cost": 600, "time": 10.0, "hp": 750.0, "power": 6, "size": Vector2(10, 8), "sight": 30.0, "key": "E", "desc": "Gives 6 power"},
	"depot": {"name": "Supply depot", "cost": 1200, "time": 16.0, "hp": 1300.0, "power": -1, "size": Vector2(14, 12), "sight": 35.0, "key": "S", "desc": "Trucks deliver here"},
	"barracks": {"name": "Barracks", "cost": 500, "time": 12.0, "hp": 1000.0, "power": -1, "size": Vector2(14, 9), "sight": 40.0, "key": "B", "desc": "Trains infantry"},
	"factory": {"name": "Vehicle factory", "cost": 1500, "time": 22.0, "hp": 1700.0, "power": -3, "size": Vector2(18, 14), "sight": 40.0, "needs": "depot", "key": "V", "desc": "Builds vehicles"},
	"dronepost": {"name": "Drone post", "cost": 1000, "time": 16.0, "hp": 800.0, "power": -2, "size": Vector2(10, 9), "sight": 70.0, "needs": "barracks", "key": "R", "desc": "Unlocks drone operators"},
	"tower": {"name": "Gun tower", "cost": 700, "time": 12.0, "hp": 900.0, "power": -2, "size": Vector2(5, 5), "sight": 62.0, "weapon": "tower", "needs": "barracks", "key": "T", "desc": "Shoots nearby enemies"},
}
const POWERS := {
	"drop": {"name": "Supply drop", "cost": 1, "cool": 150.0, "key": "Z", "desc": "Delivers $1500 of supplies"},
	"strike": {"name": "Airstrike", "cost": 1, "cool": 170.0, "key": "X", "desc": "A line of bombs"},
	"swarm": {"name": "Drone swarm", "cost": 2, "cool": 200.0, "key": "C", "desc": "Six drones attack an area"},
}
const RANKS := [0, 1500, 4000, 8000, 14000]
const START_MONEY := 5000
const LOAD_BOXES := 4
const BOX_VALUE := 50
const TOWN_INCOME := 25      # every TOWN_EVERY seconds
const TOWN_EVERY := 5.0

static func damage(amount: float, type: String, armor: String) -> float:
	return maxf(0.0, amount * ARMOR[type][armor])

static func vet_for(kills: float) -> int:
	var l := 0
	for i in VET.size():
		if kills >= VET[i].need: l = i
	return l

## 1.0 with enough power, never slower than 40 %.
static func power_rate(made: int, used: int) -> float:
	if used <= made: return 1.0
	return clampf(1.0 - (1.0 - float(made) / used) * 1.2, 0.4, 0.85)
