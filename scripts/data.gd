class_name Data
## All rules in one place. Times in seconds, distances in metres.

const ARMOR := {
	"bullet": {"infantry": 1.0, "light": 0.35, "heavy": 0.04, "building": 0.06, "drone": 1.0, "air": 0.35, "ship": 0.08},
	"rocket": {"infantry": 0.3, "light": 1.1, "heavy": 1.0, "building": 0.7, "drone": 0.2, "air": 0.8, "ship": 0.8},
	"shell": {"infantry": 0.55, "light": 1.2, "heavy": 1.0, "building": 0.9, "drone": 0.2, "air": 0.0, "ship": 0.9},
	"blast": {"infantry": 1.2, "light": 0.8, "heavy": 0.45, "building": 1.1, "drone": 0.5, "air": 0.2, "ship": 0.8},
	"missile": {"infantry": 0.1, "light": 0.2, "heavy": 0.1, "building": 0.1, "drone": 1.0, "air": 1.0, "ship": 0.1},
	"auto": {"infantry": 0.8, "light": 0.75, "heavy": 0.20, "building": 0.15, "drone": 1.0, "air": 0.5, "ship": 0.2},
	"fire": {"infantry": 1.3, "light": 0.55, "heavy": 0.22, "building": 0.6, "drone": 0.4, "air": 0.0, "ship": 0.2},
	"toxin": {"infantry": 1.4, "light": 0.18, "heavy": 0.06, "building": 0.03, "drone": 0.0, "air": 0.0, "ship": 0.05},
	"rad": {"infantry": 1.2, "light": 0.4, "heavy": 0.25, "building": 0.05, "drone": 0.2, "air": 0.0, "ship": 0.1},
	"laser": {"infantry": 0.5, "light": 1.1, "heavy": 1.05, "building": 0.55, "drone": 2.0, "air": 1.0, "ship": 0.6},
	"sniper": {"infantry": 1.0, "light": 0.03, "heavy": 0.0, "building": 0.0, "drone": 0.5, "air": 0.0, "ship": 0.0},
	"drone": {"infantry": 0.3, "light": 1.1, "heavy": 1.0, "building": 0.7, "drone": 0.2, "air": 0.8, "ship": 0.8},
	"micro": {"infantry": 1.0, "light": 0.0, "heavy": 0.0, "building": 0.001, "drone": 1.0, "air": 0.0, "ship": 0.0},
}
## Direct hits count less on the front and more on the side and back: [front, side, back].
const FACING := {"heavy": [0.8, 1.25, 1.8], "light": [0.95, 1.1, 1.3]}
const AIMED := ["bullet", "auto", "rocket", "shell", "laser"]      # bombs, howitzers and diving missiles fall from above, so the side does not matter
const REVERSE := 0.55           # speed when driving backwards
const VET := [{"name": "", "need": 0, "dmg": 1.0, "rof": 1.0, "hp": 1.0},
	{"name": "Veteran", "need": 1, "dmg": 1.1, "rof": 1.1, "hp": 1.15},
	{"name": "Elite", "need": 3, "dmg": 1.2, "rof": 1.25, "hp": 1.3},
	{"name": "Hero", "need": 6, "dmg": 1.35, "rof": 1.45, "hp": 1.5}]

const WEAPONS0 := {
	"rifle": {"dmg": 7.0, "type": "bullet", "range": 40.0, "gap": 1.5, "burst": 4, "bgap": 0.1, "speed": 240.0, "acc": 0.75, "snd": "rifle", "aa": true},
	"rpg": {"dmg": 95.0, "type": "rocket", "range": 48.0, "gap": 5.0, "speed": 62.0, "splash": 3.0, "snd": "rocket", "trail": true, "aa": true},
	"mg": {"dmg": 11.0, "type": "bullet", "range": 50.0, "gap": 0.9, "burst": 6, "bgap": 0.08, "speed": 260.0, "acc": 0.65, "snd": "mg", "aa": true},
	"cannon": {"dmg": 130.0, "type": "shell", "range": 62.0, "gap": 4.2, "speed": 150.0, "splash": 3.2, "snd": "cannon", "recoil": 1.0},
	"howitzer": {"dmg": 170.0, "type": "blast", "range": 135.0, "min": 35.0, "gap": 8.0, "speed": 55.0, "splash": 8.0, "snd": "cannon", "recoil": 1.3, "arc": true, "spread": 5.0},
	"tower": {"dmg": 14.0, "type": "bullet", "range": 58.0, "gap": 0.7, "burst": 5, "bgap": 0.08, "speed": 260.0, "acc": 0.7, "snd": "mg", "aa": true},
	"sam": {"dmg": 165.0, "type": "missile", "range": 88.0, "gap": 2.6, "burst": 2, "bgap": 0.45, "speed": 105.0, "splash": 3.0, "snd": "missile", "trail": true, "aa": true, "only_air": true},
	"heli": {"dmg": 78.0, "type": "rocket", "range": 58.0, "gap": 3.4, "burst": 4, "bgap": 0.22, "speed": 80.0, "splash": 3.0, "snd": "rocket", "trail": true},
	"jet": {"dmg": 260.0, "type": "rocket", "range": 75.0, "gap": 1.0, "burst": 2, "bgap": 0.3, "speed": 115.0, "splash": 5.0, "snd": "missile", "trail": true},
	"boat": {"dmg": 15.0, "type": "bullet", "range": 62.0, "gap": 0.8, "burst": 6, "bgap": 0.08, "speed": 260.0, "acc": 0.7, "snd": "autocannon", "aa": true},
	"naval": {"dmg": 210.0, "type": "blast", "range": 150.0, "min": 18.0, "gap": 6.5, "burst": 2, "bgap": 0.35, "speed": 80.0, "splash": 7.5, "snd": "cannon", "recoil": 1.2, "arc": true, "spread": 4.0},
}
const RECON := {"life": 70.0, "sight": 62.0, "detect": 45.0, "cool": 30.0, "range": 150.0}
const DRONE := {"dmg": 420.0, "type": "drone", "splash": 4.5, "range": 120.0, "reload": 22.0, "speed": 24.0, "hp": 12.0}

const UNITS0 := {
	"digger": {"name": "Muhandis digger", "cost": 500, "time": 9.0, "hp": 420.0, "armor": "light", "speed": 6.5, "turn": 1.8, "r": 2.6, "sight": 45.0, "from": "hq", "key": "D", "desc": "Builds and repairs", "builder": true},
	"rifle": {"name": "Sarboz squad", "cost": 300, "time": 6.5, "count": 4, "hp": 64.0, "armor": "infantry", "speed": 4.6, "turn": 9.0, "r": 0.55, "sight": 52.0, "weapon": "rifle", "inf": true, "from": "barracks", "key": "R", "desc": "Four riflemen. Take towns, capture buildings", "capture": true, "takes": true, "steppe": true, "abil": ["smoke"], "mix": 1.0},
	"rpg": {"name": "Nayza team", "cost": 300, "time": 8.0, "count": 2, "hp": 60.0, "armor": "infantry", "speed": 4.2, "turn": 9.0, "r": 0.55, "sight": 52.0, "weapon": "rpg", "inf": true, "from": "barracks", "key": "T", "desc": "Two launchers. Strong against vehicles", "steppe": true, "abil": ["smoke"], "mix": 0.8},
	"droneop": {"name": "Drone operator", "cost": 450, "time": 11.0, "hp": 55.0, "armor": "infantry", "speed": 4.2, "turn": 9.0, "r": 0.55, "sight": 60.0, "inf": true, "from": "barracks", "needs": "dronepost", "key": "F", "desc": "Launches FPV bombs. F flies one yourself, R sends a scout. Reloads fast near supplies", "mix": 0.25},
	"truck": {"name": "Karvon truck", "cost": 400, "time": 7.0, "hp": 260.0, "armor": "light", "speed": 9.5, "turn": 2.2, "r": 2.3, "sight": 38.0, "from": "depot", "key": "S", "desc": "Collects supplies by itself", "haul": 4},
	"gun": {"name": "Chopar gun truck", "cost": 550, "time": 7.0, "hp": 310.0, "armor": "light", "speed": 12.0, "turn": 2.6, "r": 2.2, "sight": 58.0, "weapon": "mg", "from": "factory", "key": "G", "desc": "Fast. Strong against infantry, stronger on the move", "steppe": true, "mix": 0.8},
	"tank": {"name": "Arslon tank", "cost": 1050, "time": 11.0, "hp": 800.0, "armor": "heavy", "speed": 7.2, "turn": 1.5, "r": 3.2, "sight": 55.0, "weapon": "cannon", "from": "factory", "key": "T", "desc": "Heavy armour and a big gun", "steppe": true, "crush": true, "mix": 1.2},
	"arty": {"name": "To'fon rockets", "cost": 1400, "time": 16.0, "hp": 340.0, "armor": "light", "speed": 5.8, "turn": 1.2, "r": 3.2, "sight": 40.0, "weapon": "rockets", "from": "factory", "key": "H", "desc": "Eight rockets over a wide area, far away", "mix": 0.4},
	"aa": {"name": "Qalqon air defence", "cost": 900, "time": 10.0, "hp": 420.0, "armor": "light", "speed": 8.5, "turn": 1.9, "r": 2.8, "sight": 72.0, "weapon": "sam", "from": "factory", "key": "A", "desc": "Missiles against aircraft and drones. Jams drones around it", "jam": 38.0, "mix": 0.25},
	"heli": {"name": "Burgut helicopter", "cost": 1450, "time": 17.0, "hp": 380.0, "armor": "air", "layer": "air", "alt": 15.0, "speed": 17.0, "turn": 2.4, "r": 3.2, "sight": 62.0, "weapon": "heli", "from": "airfield", "key": "H", "desc": "Fires rocket salvos. Fears air defence", "mix": 0.9},
	"jet": {"name": "Humo jet", "cost": 1600, "time": 20.0, "hp": 300.0, "armor": "air", "layer": "air", "alt": 32.0, "speed": 58.0, "turn": 1.5, "r": 4.0, "sight": 60.0, "weapon": "jet", "from": "airfield", "key": "J", "desc": "Hits one target hard, then flies home to rearm", "jet": true, "mix": 0.8},
	"boat": {"name": "Patrol boat", "cost": 900, "time": 11.0, "hp": 480.0, "armor": "ship", "layer": "sea", "speed": 13.0, "turn": 1.3, "r": 4.2, "sight": 68.0, "weapon": "boat", "from": "yard", "key": "P", "desc": "Fast. Guns down infantry, drones and aircraft"},
	"ship": {"name": "Destroyer", "cost": 2600, "time": 28.0, "hp": 1700.0, "armor": "ship", "layer": "sea", "speed": 6.0, "turn": 0.5, "r": 8.0, "sight": 75.0, "weapon": "naval", "from": "yard", "key": "D", "desc": "Heavy guns that reach deep inland"},
}
const BUILDINGS0 := {
	"hq": {"name": "Command post", "cost": 2000, "time": 40.0, "hp": 3200.0, "power": 2, "size": Vector2(18, 14), "sight": 55.0, "key": "Q", "desc": "Trains diggers"},
	"generator": {"name": "Generator", "cost": 600, "time": 10.0, "hp": 750.0, "power": 6, "size": Vector2(10, 8), "sight": 30.0, "key": "E", "desc": "Gives 6 power"},
	"depot": {"name": "Supply depot", "cost": 1200, "time": 16.0, "hp": 1300.0, "power": -1, "size": Vector2(14, 12), "sight": 35.0, "key": "S", "desc": "Trucks deliver here"},
	"barracks": {"name": "Barracks", "cost": 500, "time": 12.0, "hp": 1000.0, "power": -1, "size": Vector2(14, 9), "sight": 40.0, "key": "B", "desc": "Trains infantry"},
	"factory": {"name": "Vehicle factory", "cost": 1500, "time": 22.0, "hp": 1700.0, "power": -3, "size": Vector2(18, 14), "sight": 40.0, "needs": "depot", "key": "V", "desc": "Builds vehicles"},
	"dronepost": {"name": "Drone post", "cost": 1000, "time": 16.0, "hp": 800.0, "power": -2, "size": Vector2(10, 9), "sight": 70.0, "needs": "barracks", "key": "R", "desc": "Unlocks drone operators"},
	"tower": {"name": "Gun tower", "cost": 700, "time": 12.0, "hp": 900.0, "power": -2, "size": Vector2(5, 5), "sight": 62.0, "weapon": "tower", "needs": "barracks", "key": "T", "desc": "Shoots nearby enemies"},
	"sam": {"name": "Missile site", "cost": 900, "time": 13.0, "hp": 700.0, "power": -2, "size": Vector2(7, 7), "sight": 80.0, "weapon": "sam", "needs": "barracks", "key": "M", "desc": "Shoots down aircraft and drones"},
	"trench": {"name": "Fire trench", "cost": 75, "time": 2.8, "hp": 420.0, "power": 0, "size": Vector2(6, 3), "sight": 30.0, "key": "G", "hold": 3, "open": true, "field": true, "dig": 0.85, "desc": "Drag to draw a line, Tab changes its shape. Three soldiers fight from every piece, well covered. Vehicles can cross"},
	"bunker": {"name": "Bunker", "cost": 600, "time": 13.0, "hp": 2200.0, "power": 0, "size": Vector2(8, 7), "sight": 45.0, "needs": "barracks", "key": "F", "hold": 6, "field": true, "desc": "Six soldiers fire from inside thick concrete"},
	"airfield": {"name": "Airfield", "cost": 1800, "time": 24.0, "hp": 1300.0, "power": -3, "size": Vector2(39, 32), "sight": 50.0, "needs": "factory", "key": "A", "desc": "Helicopters and jets"},
	"yard": {"name": "Shipyard", "cost": 1600, "time": 22.0, "hp": 1500.0, "power": -2, "size": Vector2(16, 14), "sight": 55.0, "needs": "depot", "key": "N", "desc": "Boats and ships. Must stand at deep water"},
}
const SEASONS := ["spring", "summer", "autumn", "winter"]
const BAYS := 6                # jets an airfield can hold
const MAX_UNITS := 150          # per player, so that eight big armies stay smooth
const RANKS := [0, 1200, 3200, 6500, 11000]
const DOWN_TIME := 60.0        # a wounded soldier bleeds this long

const START_MONEY := 5000
const LOAD_BOXES := 4
const BOX_VALUE := 50
const TOWN_INCOME := 25      # every TOWN_EVERY seconds
const TOWN_EVERY := 5.0

static func damage(amount: float, type: String, armor: String) -> float:
	return maxf(0.0, amount * ARMOR[type][armor])

## 0 front, 1 side, 2 back. fwd is where the hull points, dir is where the shot flies.
static func hit_side(fwd: Vector2, dir: Vector2) -> int:
	var d := fwd.dot(-dir.normalized()); return 0 if d > 0.5 else (2 if d < -0.6 else 1)

static func facing(armor: String, type: String, fwd: Vector2, dir: Vector2) -> float:
	if dir == Vector2.ZERO or not FACING.has(armor) or not type in AIMED: return 1.0
	return FACING[armor][hit_side(fwd, dir)]

static func vet_for(kills: float) -> int:
	var l := 0
	for i in VET.size():
		if kills >= VET[i].need: l = i
	return l

## 1.0 with enough power, never slower than 40 %.
static func power_rate(made: int, used: int) -> float:
	if used <= made: return 1.0
	return clampf(1.0 - (1.0 - float(made) / used) * 1.2, 0.4, 0.85)

# --- everything together -------------------------------------------------------------------------------

static var UNITS := {}
static var BUILDINGS := {}
static var WEAPONS := {}
static var WLIST := []
static var POWERS := Army.POWERS
static func _static_init() -> void:
	for k in WEAPONS0: WEAPONS[k] = WEAPONS0[k].duplicate()
	for k in Army.WEAPONS: WEAPONS[k] = Army.WEAPONS[k].duplicate()
	for k in WEAPONS: WEAPONS[k]["i"] = WLIST.size(); WEAPONS[k]["k"] = k; WLIST.append(WEAPONS[k])
	for k in UNITS0: UNITS[k] = UNITS0[k].duplicate()
	for k in Army.UNITS: var d: Dictionary = Army.BASE[Army.UNITS[k].base].duplicate(); d.merge(Army.UNITS[k], true); UNITS[k] = d
	for k in BUILDINGS0: BUILDINGS[k] = BUILDINGS0[k].duplicate()
	for k in Army.BUILDINGS: BUILDINGS[k] = Army.BUILDINGS[k].duplicate()
	for k in ["trench", "sap"]: BUILDINGS[k]["line"] = true

## The rules as one army sees them: names, prices and strengths of its doctrine.
static func for_army(a: String) -> Dictionary:
	var ar: Dictionary = Army.ARMIES.get(a, Army.ARMIES.uz); var kit: Dictionary = Army.KIT[ar.of]; var o := {"units": {}, "buildings": {}, "powers": {}, "ups": {}, "mul": {}, "flag": {}, "of": ar.of, "id": a}
	for f in ar.get("flag", []): o.flag[f] = true
	for k in kit.units + ar.get("more", []): if not ar.get("less", []).has(k): o.units[k] = UNITS[k].duplicate()
	for k in kit.buildings + Army.FIELD: o.buildings[k] = BUILDINGS[k].duplicate()
	for pass_b in [false, true]:
		var t: Dictionary = o.buildings if pass_b else o.units
		for k in t:
			var d: Dictionary = t[k]; d["mul"] = {}
			if Army.NAMES[ar.of].has(k): d["name"] = Army.NAMES[ar.of][k]
			if ar.get("names", {}).has(k): d["name"] = ar.names[k]
			if ar.get("swap", {}).has(k): d["weapon"] = ar.swap[k]
			if ar.of == "nordic" and pass_b and Army.FIELD.has(k): d["cost"] = snappedi(d.cost * 0.65, 5); d["time"] = d.time * 0.65
			for g in Army.tags(k, d, pass_b):
				for m in [ar.get("mul", {}).get(g, {}), ar.get("extra", {}).get(k, {}) if g == k else {}]:
					for x in m:
						match x:
							"cost": d["cost"] = snappedi(d.cost * m[x], 25)
							"level": d["level"] = m[x]
							"power": d["power"] = roundi(d.power * m[x])
							"hp", "speed", "sight": d[x] *= m[x]
							_: d.mul[x] = d.mul.get(x, 1.0) * m[x]
	var used := {}
	for k in o.units: o.units[k]["key"] = _key(o.units[k].name, used, o.units[k].from)
	used = {}
	for k in o.buildings: o.buildings[k]["key"] = _key(o.buildings[k].name, used, "f" if Army.FIELD.has(k) else "b")
	var pk := ["Z", "X", "C", "V", "B", "N", "M", "K", "L", "O", "I", "U"]
	for k in Army.POWERS: if Army.POWERS[k].who.has(ar.of): var d: Dictionary = Army.POWERS[k].duplicate(); d["key"] = pk[o.powers.size() % pk.size()]; o.powers[k] = d
	for k in Army.UPGRADES: if Army.UPGRADES[k].who.has(ar.of) and not ar.get("upless", []).has(k): o.ups[k] = Army.UPGRADES[k]
	return o

static func _key(n: String, used: Dictionary, group: String) -> String:
	for c in n.to_upper() + "QWERTYUIPDFGHJKLZXCVBNM":
		if c < "A" or c > "Z" or c in ["O"]: continue
		if not used.has(group + c): used[group + c] = true; return c
	return ""
