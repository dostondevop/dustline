class_name Army
## Dustline's own armies: countries, doctrines, units, buildings, upgrades and powers. Data.gd adds these tables to its own.
## Unit traits: builder, haul (boxes), carry (seats), ports (seats shoot), stealth (always/still), detect (m), heal, fix, capture, hero (one at a time),
## crush, jam (m), guard (stops rockets, m), addons, abil, needs (building), mix (how often the computer buys it).
## What makes a country special: link (USA: stronger near scouts and drones), robot (China), dug (Nordic Union: stronger after standing), steppe (Uzbekistan: stronger on the move).

const COUNTRIES := {
	"usa": {"name": "USA", "about": "Linked army: near scouts and drones everybody shoots faster. Few, expensive, precise"},
	"china": {"name": "China", "about": "Assembly lines: every further vehicle of the same type costs less. Robots and drone carriers"},
	"nordic": {"name": "Nordic Union", "about": "Patient army: who stands still digs in and takes less damage. Cheap field works, mines, ambushes"},
	"uz": {"name": "Uzbekistan", "about": "Riders of the steppe: moving makes them stronger, towns make them rich, camps go with the army"},
}
## Army = country, or one of its doctrines: what it loses, gains and pays differently.
const ARMIES := {
	"usa": {"of": "usa", "name": "USA", "about": "The regular army"},
	"usa_cav": {"of": "usa", "name": "USA  Air Cavalry", "about": "Helicopters cost 15 % less and are tougher. No Abrams", "mul": {"air": {"cost": 0.85, "hp": 1.1}}, "less": ["us_abrams"]},
	"usa_fires": {"of": "usa", "name": "USA  Long Range Fires", "about": "Rocket artillery reaches further and costs less. Tanks cost more", "extra": {"us_himars": {"cost": 0.8, "range": 1.15}, "us_hyper": {"cost": 0.75}}, "mul": {"heavy": {"cost": 1.12}}},
	"usa_marine": {"of": "usa", "name": "USA  Expeditionary Force", "about": "Soldiers start as veterans, ships cost less. No jets", "mul": {"infantry": {"level": 1}, "ship": {"cost": 0.75}}, "less": ["us_f35"]},
	"china": {"of": "china", "name": "China", "about": "The regular army"},
	"china_steel": {"of": "china", "name": "China  Steel River", "about": "Tanks are tougher and built cheaper. No robots", "mul": {"heavy": {"cost": 0.95, "hp": 1.05}}, "less": ["cn_dog", "cn_mother"]},
	"china_robot": {"of": "china", "name": "China  Machine Brigade", "about": "Robots and drones are cheap and quick to reload. Weaker tanks", "extra": {"cn_dog": {"cost": 0.75}, "cn_mother": {"cost": 0.75}, "droneop": {"cost": 0.7}}, "mul": {"heavy": {"hp": 0.88}}, "flag": ["fast_drones"]},
	"china_guns": {"of": "china", "name": "China  Thunder Artillery", "about": "Howitzers and rockets cost less and hit harder. Aircraft cost more", "extra": {"cn_spg": {"cost": 0.85, "dmg": 1.1}, "cn_mlrs": {"cost": 0.85, "dmg": 1.1}}, "mul": {"air": {"cost": 1.25}}},
	"nordic": {"of": "nordic", "name": "Nordic Union", "about": "The regular army"},
	"nordic_winter": {"of": "nordic", "name": "Nordic Union  Winter War", "about": "Soldiers move faster and see further. Tanks cost more", "mul": {"infantry": {"speed": 1.15, "sight": 1.15}, "heavy": {"cost": 1.15}}},
	"nordic_wall": {"of": "nordic", "name": "Nordic Union  Granite Wall", "about": "Defences are cheaper and tougher. Vehicles are slower", "extra": {"nu_rock": {"cost": 0.75, "hp": 1.3}, "bunker": {"cost": 0.7}, "sam": {"cost": 0.85}}, "mul": {"vehicle": {"speed": 0.9}}},
	"nordic_coast": {"of": "nordic", "name": "Nordic Union  Coast Rangers", "about": "Archers and jets hit harder, soldiers and boats cost less. No Leopards", "extra": {"nu_archer": {"dmg": 1.15, "cost": 0.88}, "nu_gripen": {"dmg": 1.15}}, "mul": {"ship": {"cost": 0.7}, "infantry": {"cost": 0.9}}, "less": ["nu_leopard"]},
	"uz": {"of": "uz", "name": "Uzbekistan", "about": "The regular army of Uzbekistan"},
	"uz_temur": {"of": "uz", "name": "Uzbekistan  Temur's Shield", "about": "Siege army: Alpomish and To'fon cost less, tanks are tougher. Few aircraft", "mul": {"air": {"cost": 1.25}, "heavy": {"hp": 1.10}}, "extra": {"uz_alp": {"cost": 0.85}, "arty": {"cost": 0.8, "range": 1.1}, "uz_burj": {"hp": 1.3}}, "less": ["uz_semurgh"]},
	"uz_sky": {"of": "uz", "name": "Uzbekistan  Ulugbek's Eye", "about": "Drones and stars: cheaper drones and aircraft, sees further. No Alpomish", "mul": {"air": {"cost": 0.85}, "all": {"sight": 1.15}}, "extra": {"droneop": {"cost": 0.7}, "uz_semurgh": {"hp": 1.3, "dmg": 1.15}}, "less": ["uz_alp"], "flag": ["fast_drones"]},
	"uz_rider": {"of": "uz", "name": "Uzbekistan  Jaloliddin's Riders", "about": "Everything on wheels and tracks is faster and hits harder on the move. Thin armour", "mul": {"vehicle": {"speed": 1.2, "hp": 0.92}}, "extra": {"gun": {"cost": 0.8}, "uz_qoplon": {"cost": 0.85}}, "less": ["uz_alp"], "flag": ["wind"]},
}

const BASE := {
	"man": {"count": 1, "hp": 60.0, "armor": "infantry", "speed": 4.4, "turn": 9.0, "r": 0.55, "sight": 52.0, "inf": true, "from": "barracks", "time": 7.0},
	"car": {"hp": 300.0, "armor": "light", "speed": 11.0, "turn": 2.5, "r": 2.3, "sight": 56.0, "from": "factory", "time": 9.0},
	"tank": {"hp": 700.0, "armor": "heavy", "speed": 7.4, "turn": 1.5, "r": 3.1, "sight": 55.0, "from": "factory", "time": 12.0, "crush": true},
	"heli": {"hp": 380.0, "armor": "air", "layer": "air", "alt": 15.0, "speed": 17.0, "turn": 2.4, "r": 3.2, "sight": 62.0, "from": "airfield", "time": 17.0},
	"jet": {"hp": 300.0, "armor": "air", "layer": "air", "alt": 32.0, "speed": 58.0, "turn": 1.5, "r": 4.0, "sight": 60.0, "from": "airfield", "time": 18.0, "jet": true},
}

const KITS := ["era", "cage", "rcws", "mast"]
const UNITS := {
	# everybody
	"medic": {"base": "man", "name": "Medic", "cost": 250, "time": 6.0, "heal": 14.0, "medic": true, "speed": 5.0, "desc": "Saves wounded soldiers and heals everyone close by", "mix": 0.10},
	"bearer": {"base": "man", "name": "Stretcher team", "cost": 150, "hp": 130.0, "speed": 5.2, "r": 0.9, "sight": 24.0, "cross": true, "ward": 1, "desc": "Two men from the medical tent. They fetch the wounded by themselves"},
	"ambulance": {"base": "car", "name": "Ambulance", "cost": 400, "hp": 520.0, "speed": 9.0, "turn": 1.9, "r": 2.9, "sight": 34.0, "cross": true, "ward": 4, "belt": true, "desc": "Belongs to the medical tent. Fetches up to four wounded men at a time and lays smoke in front of them. Nobody gives it orders"},
	# --- USA
	"us_dozer": {"base": "car", "name": "Armoured dozer", "cost": 500, "hp": 440.0, "speed": 7.2, "turn": 1.9, "r": 2.7, "sight": 45.0, "from": "hq", "builder": true, "desc": "Builds and repairs"},
	"us_truck": {"base": "car", "name": "Cargo truck", "cost": 450, "time": 7.0, "hp": 300.0, "speed": 9.5, "turn": 2.0, "r": 2.8, "sight": 38.0, "from": "depot", "haul": 5, "desc": "Eight wheels. Collects supplies by itself"},
	"us_rifles": {"base": "man", "name": "Rifle squad", "cost": 350, "count": 4, "hp": 65.0, "weapon": "rifle", "capture": true, "takes": true, "link": true, "abil": ["stun", "smoke"], "desc": "Four riflemen. Take towns, capture buildings, stun people inside houses", "mix": 1.0},
	"us_javelin": {"base": "man", "name": "Javelin team", "cost": 400, "count": 2, "weapon": "topattack", "speed": 4.1, "link": true, "abil": ["smoke"], "desc": "Missiles that dive on the roof of a tank", "mix": 0.7},
	"us_recon": {"base": "man", "name": "Recon team", "cost": 500, "time": 9.0, "count": 2, "weapon": "sniper", "sight": 78.0, "stealth": "still", "detect": 40.0, "aura": "link", "abil": ["mark"], "desc": "Hidden while they stand. Everybody near them shoots faster", "mix": 0.3},
	"us_raven": {"base": "man", "name": "Captain Raven", "cost": 1500, "time": 20.0, "hp": 210.0, "weapon": "carbine", "stealth": "still", "sight": 75.0, "speed": 5.4, "hero": true, "needs": "us_ops", "aura": "link", "abil": ["callair", "smoke"], "desc": "Hero. Air controller: calls a jet onto any target in view", "mix": 0.1},
	"us_ltv": {"base": "car", "name": "Light patrol truck", "cost": 600, "hp": 290.0, "speed": 13.0, "weapon": "mg", "carry": 4, "link": true, "addons": ["cage", "mast"], "desc": "Fast, carries four soldiers", "mix": 0.5},
	"us_stryker": {"base": "car", "name": "Stryker", "cost": 850, "time": 10.0, "hp": 430.0, "speed": 11.0, "r": 3.0, "weapon": "autocannon", "carry": 8, "link": true, "addons": ["era", "cage", "mast"], "desc": "Eight wheels, autocannon, eight soldiers", "mix": 0.7},
	"us_abrams": {"base": "tank", "name": "Abrams", "cost": 1200, "time": 14.0, "hp": 900.0, "speed": 7.4, "r": 3.3, "weapon": "cannon", "link": true, "addons": KITS, "desc": "Heavy battle tank. Expensive and hard to stop", "mix": 1.0},
	"us_himars": {"base": "car", "name": "Rocket truck", "cost": 1300, "time": 15.0, "hp": 270.0, "speed": 10.0, "r": 2.9, "sight": 42.0, "weapon": "guided", "needs": "us_ops", "desc": "Six guided rockets that land where they should", "mix": 0.35},
	"us_shorad": {"base": "car", "name": "Air defence Stryker", "cost": 1000, "hp": 400.0, "speed": 11.0, "r": 3.0, "sight": 72.0, "weapon": "sam", "weapon2": "autogun", "jam": 30.0, "desc": "Missiles and a cannon against aircraft and drones", "mix": 0.25},
	"us_medevac": {"base": "heli", "name": "Rescue helicopter", "cost": 900, "hp": 400.0, "speed": 18.0, "r": 3.6, "carry": 8, "heal": 22.0, "medic": true, "desc": "Lands beside wounded soldiers and brings them back. Carries eight", "mix": 0.08},
	"us_apache": {"base": "heli", "name": "Apache", "cost": 1500, "hp": 430.0, "weapon": "heli", "weapon2": "autogun", "link": true, "desc": "Attack helicopter with cannon and missiles", "mix": 1.0},
	"us_f35": {"base": "jet", "name": "F-35", "cost": 1600, "weapon": "glide", "stealth": "always", "desc": "Hard to see until it strikes. Two guided bombs", "mix": 0.8},
	"us_reaper": {"base": "heli", "name": "Reaper", "cost": 1200, "time": 15.0, "hp": 200.0, "alt": 27.0, "speed": 19.0, "turn": 1.2, "r": 3.8, "sight": 88.0, "weapon": "semurgh", "plane": true, "aura": "link", "desc": "Circles for as long as you like. Links everybody below it", "mix": 0.5},
	# --- China
	"cn_dozer": {"base": "car", "name": "Pioneer vehicle", "cost": 475, "hp": 420.0, "speed": 7.0, "turn": 1.8, "r": 2.7, "sight": 45.0, "from": "hq", "builder": true, "desc": "Builds and repairs"},
	"cn_truck": {"base": "car", "name": "Supply truck", "cost": 400, "time": 6.5, "hp": 280.0, "speed": 9.5, "turn": 2.2, "sight": 38.0, "from": "depot", "haul": 4, "desc": "Collects supplies by itself"},
	"cn_rifles": {"base": "man", "name": "Rifle section", "cost": 400, "time": 6.5, "count": 5, "hp": 52.0, "weapon": "rifle", "capture": true, "takes": true, "abil": ["smoke"], "desc": "Five riflemen. Take towns and capture buildings", "mix": 1.1},
	"cn_at": {"base": "man", "name": "Red Arrow team", "cost": 350, "count": 2, "weapon": "topattack", "speed": 4.2, "abil": ["smoke"], "desc": "Guided missiles against vehicles", "mix": 0.8},
	"cn_dog": {"base": "man", "name": "Robot dogs", "cost": 450, "time": 7.0, "count": 3, "hp": 80.0, "speed": 7.2, "r": 0.6, "weapon": "dogmg", "robot": true, "needs": "dronepost", "desc": "Three walking robots with machine guns. Fast, never tired, never wounded", "mix": 0.7},
	"cn_lin": {"base": "man", "name": "Engineer Lin", "cost": 1500, "time": 20.0, "hp": 200.0, "weapon": "carbine", "speed": 5.2, "hero": true, "needs": "cn_robotics", "fix": 22.0, "aura": "robot", "abil": ["pulse", "smoke"], "desc": "Hero. Repairs everything around her, robots near her fight faster, her pulse stops vehicles", "mix": 0.1},
	"cn_light": {"base": "tank", "name": "Type 15 light tank", "cost": 850, "time": 9.5, "hp": 455.0, "speed": 9.2, "r": 2.9, "weapon": "light_gun", "addons": KITS, "desc": "Quick and cheap", "mix": 1.0},
	"cn_type99": {"base": "tank", "name": "Type 99 tank", "cost": 1100, "time": 12.0, "hp": 780.0, "speed": 7.6, "r": 3.2, "weapon": "cannon", "needs": "cn_robotics", "addons": KITS, "desc": "Main battle tank", "mix": 1.2},
	"cn_ifv": {"base": "car", "name": "Dragon scale carrier", "cost": 850, "hp": 420.0, "speed": 10.0, "r": 2.9, "weapon": "autocannon", "carry": 7, "belt": true, "addons": ["era", "cage"], "desc": "Tracked carrier for seven soldiers", "mix": 0.7},
	"cn_spg": {"base": "tank", "name": "Self-propelled howitzer", "cost": 1100, "time": 13.0, "hp": 430.0, "speed": 6.4, "turn": 1.3, "r": 3.2, "sight": 42.0, "weapon": "howitzer", "desc": "Heavy shells from far away", "mix": 0.4},
	"cn_mlrs": {"base": "car", "name": "Heavy rocket launcher", "cost": 1500, "time": 17.0, "hp": 300.0, "speed": 7.5, "turn": 1.4, "r": 3.4, "sight": 42.0, "weapon": "bigrockets", "needs": "cn_robotics", "desc": "Four big rockets with fire", "mix": 0.3},
	"cn_flak": {"base": "car", "name": "Twin flak vehicle", "cost": 850, "hp": 380.0, "speed": 9.5, "r": 2.8, "sight": 66.0, "weapon": "flak", "belt": true, "desc": "Two fast cannons against aircraft, drones and soldiers", "mix": 0.4},
	"cn_hpm": {"base": "car", "name": "Microwave truck", "cost": 900, "hp": 300.0, "speed": 8.5, "r": 3.0, "sight": 60.0, "jam": 58.0, "guard": 26.0, "desc": "Burns the electronics of every drone and missile around it. No gun", "mix": 0.15},
	"cn_mother": {"base": "car", "name": "Drone carrier", "cost": 1300, "time": 14.0, "hp": 320.0, "speed": 8.5, "r": 3.1, "sight": 60.0, "hive": 3, "needs": "dronepost", "desc": "Sends three attack drones at a time by itself", "mix": 0.4},
	"cn_z10": {"base": "heli", "name": "Z-10 helicopter", "cost": 1350, "hp": 380.0, "weapon": "heli", "desc": "Attack helicopter", "mix": 0.9},
	"cn_j20": {"base": "jet", "name": "J-20", "cost": 1450, "speed": 64.0, "weapon": "jetmissile", "desc": "Fast jet with four missiles", "mix": 0.9},
	# --- Nordic Union
	"nu_dozer": {"base": "car", "name": "Engineer vehicle", "cost": 500, "hp": 440.0, "speed": 7.4, "turn": 1.9, "r": 2.7, "sight": 45.0, "from": "hq", "builder": true, "desc": "Builds and repairs. Field works go up quickly"},
	"nu_truck": {"base": "car", "name": "Timber truck", "cost": 425, "time": 7.0, "hp": 300.0, "speed": 9.5, "turn": 2.1, "sight": 38.0, "from": "depot", "haul": 4, "desc": "Collects supplies by itself"},
	"nu_jaeger": {"base": "man", "name": "Jaegers", "cost": 375, "count": 4, "hp": 60.0, "weapon": "rifle", "stealth": "still", "capture": true, "takes": true, "dug": true, "abil": ["smoke"], "desc": "Hidden while they stand and do not shoot. Take towns, capture buildings", "mix": 1.0},
	"nu_at": {"base": "man", "name": "Recoilless team", "cost": 325, "count": 2, "weapon": "rpg", "speed": 4.4, "dug": true, "abil": ["smoke"], "desc": "Shoulder guns against vehicles", "mix": 0.8},
	"nu_marksman": {"base": "man", "name": "Marksman", "cost": 500, "time": 9.0, "weapon": "sniper", "sight": 80.0, "stealth": "still", "dug": true, "abil": ["mark"], "desc": "One shot, one soldier", "mix": 0.2},
	"nu_eira": {"base": "man", "name": "Major Eira Holm", "cost": 1500, "time": 20.0, "hp": 210.0, "weapon": "tomaris", "sight": 78.0, "stealth": "still", "speed": 5.4, "hero": true, "needs": "nu_station", "aura": "dug", "abil": ["layline", "smoke"], "desc": "Hero. Everybody near her is dug in at once. Lays a line of mines", "mix": 0.1},
	"nu_patrol": {"base": "car", "name": "Patrol car", "cost": 600, "hp": 270.0, "speed": 13.5, "weapon": "mg", "carry": 4, "dug": true, "addons": ["cage", "mast"], "desc": "Fast scout car", "mix": 0.5},
	"nu_cv90": {"base": "tank", "name": "CV90", "cost": 950, "time": 10.0, "hp": 520.0, "speed": 8.8, "r": 3.0, "weapon": "autocannon", "carry": 6, "dug": true, "addons": KITS, "desc": "Fighting vehicle with a strong autocannon and six soldiers", "mix": 0.9},
	"nu_leopard": {"base": "tank", "name": "Leopard 2", "cost": 1150, "time": 13.0, "hp": 800.0, "speed": 7.8, "r": 3.2, "weapon": "cannon", "dug": true, "addons": KITS, "desc": "Accurate battle tank", "mix": 1.0},
	"nu_archer": {"base": "car", "name": "Archer", "cost": 1200, "time": 14.0, "hp": 300.0, "speed": 10.0, "turn": 1.7, "r": 3.3, "sight": 42.0, "weapon": "salvo", "needs": "nu_station", "desc": "Howitzer on wheels: three quick shells, then drive away", "mix": 0.4},
	"nu_lynx": {"base": "car", "name": "Lynx air defence", "cost": 900, "hp": 340.0, "speed": 10.0, "sight": 74.0, "weapon": "sam", "jam": 34.0, "dug": true, "desc": "Missiles against aircraft and drones", "mix": 0.25},
	"nu_layer": {"base": "car", "name": "Mine layer", "cost": 700, "hp": 340.0, "speed": 9.0, "abil": ["layline"], "desc": "Lays a line of mines anywhere", "mix": 0.08},
	"nu_rescue": {"base": "heli", "name": "Rescue helicopter", "cost": 850, "hp": 400.0, "speed": 17.0, "r": 3.8, "carry": 8, "heal": 20.0, "medic": true, "desc": "Brings wounded soldiers back. Carries eight", "mix": 0.08},
	"nu_tiger": {"base": "heli", "name": "Tiger helicopter", "cost": 1400, "hp": 390.0, "weapon": "heli", "desc": "Attack helicopter", "mix": 0.8},
	"nu_gripen": {"base": "jet", "name": "Gripen", "cost": 1350, "weapon": "jetmissile", "quick": true, "desc": "Reloads twice as fast as other jets", "mix": 0.9},
	# --- Uzbekistan (its basic units keep the short names: rifle, rpg, tank, gun, arty, aa, heli, jet, truck, digger)
	"uz_tomaris": {"base": "man", "name": "To'maris", "cost": 1500, "time": 20.0, "hp": 230.0, "weapon": "tomaris", "speed": 5.6, "sight": 78.0, "detect": 35.0, "hero": true, "needs": "uz_observatory", "steppe": true, "aura": "wind", "abil": ["mark", "smoke"], "desc": "Hero. Everyone near her fights as if on the move. Marks targets", "mix": 0.1},
	"uz_qoplon": {"base": "car", "name": "Qoplon carrier", "cost": 800, "time": 8.5, "hp": 440.0, "speed": 10.5, "r": 2.9, "weapon": "autocannon", "carry": 6, "ports": true, "steppe": true, "desc": "Infantry fighting vehicle. Six soldiers fire from inside", "mix": 0.7},
	"uz_otov": {"base": "car", "name": "O'tov camp", "cost": 900, "time": 12.0, "hp": 450.0, "speed": 8.5, "r": 3.2, "heal": 16.0, "fix": 14.0, "medic": true, "camp": true, "desc": "Travelling camp. When it stands it heals, repairs and reloads drones around it", "mix": 0.1},
	"uz_alp": {"base": "tank", "name": "Alpomish", "cost": 1800, "time": 22.0, "hp": 1250.0, "speed": 5.6, "turn": 1.1, "r": 3.9, "weapon": "siege", "weapon2": "mg", "needs": "uz_observatory", "aura": "shield", "steppe": true, "desc": "Assault tank. Its shields cover everyone around it", "mix": 0.5},
	"uz_semurgh": {"base": "heli", "name": "Semurgh drone", "cost": 1300, "time": 15.0, "hp": 220.0, "alt": 26.0, "speed": 20.0, "turn": 1.3, "r": 3.6, "sight": 85.0, "detect": 40.0, "weapon": "semurgh", "plane": true, "desc": "Big drone that circles over the battle with guided missiles", "mix": 0.6},
}

const WEAPONS := {
	"topattack": {"dmg": 130.0, "type": "rocket", "range": 56.0, "gap": 6.0, "speed": 62.0, "splash": 2.5, "snd": "missile", "trail": true, "dive": true},
	"carbine": {"dmg": 15.0, "type": "bullet", "range": 50.0, "gap": 0.9, "burst": 5, "bgap": 0.08, "speed": 260.0, "acc": 0.95, "snd": "rifle", "aa": true},
	"dogmg": {"dmg": 10.0, "type": "bullet", "range": 44.0, "gap": 1.0, "burst": 5, "bgap": 0.08, "speed": 260.0, "acc": 0.65, "snd": "mg", "aa": true},
	"guided": {"dmg": 150.0, "type": "blast", "range": 160.0, "min": 40.0, "gap": 15.0, "burst": 6, "bgap": 0.5, "speed": 75.0, "splash": 6.0, "snd": "missile", "arc": true, "trail": true, "spread": 2.5},
	"glide": {"dmg": 330.0, "type": "blast", "range": 70.0, "gap": 1.0, "burst": 2, "bgap": 0.3, "speed": 110.0, "splash": 6.0, "snd": "missile", "trail": true},
	"light_gun": {"dmg": 76.0, "type": "shell", "range": 57.0, "gap": 3.6, "speed": 150.0, "splash": 2.8, "snd": "cannon", "recoil": 0.8},
	"jetmissile": {"dmg": 165.0, "type": "rocket", "range": 78.0, "gap": 1.0, "burst": 4, "bgap": 0.35, "speed": 125.0, "splash": 3.5, "snd": "missile", "trail": true, "aa": true},
	"flak": {"dmg": 14.0, "type": "bullet", "range": 60.0, "gap": 0.8, "burst": 6, "bgap": 0.06, "speed": 270.0, "acc": 0.72, "snd": "autocannon", "aa": true},
	"bigrockets": {"dmg": 230.0, "type": "blast", "range": 170.0, "min": 45.0, "gap": 18.0, "burst": 4, "bgap": 0.6, "speed": 62.0, "splash": 9.0, "snd": "rocket", "arc": true, "trail": true, "spread": 6.0, "field": ["fire", 5.0, 7.0, 10.0], "big": 1.6},
	"salvo": {"dmg": 125.0, "type": "blast", "range": 140.0, "min": 30.0, "gap": 11.0, "burst": 3, "bgap": 0.5, "speed": 58.0, "splash": 6.0, "snd": "cannon", "recoil": 1.2, "arc": true, "spread": 4.0},
	"dome": {"dmg": 60.0, "type": "laser", "range": 66.0, "gap": 1.2, "speed": 900.0, "snd": "laser", "beam": Color(0.55, 1.0, 0.75), "aa": true},
	"interceptor": {"dmg": 130.0, "type": "rocket", "range": 82.0, "gap": 3.6, "burst": 3, "bgap": 0.35, "speed": 100.0, "splash": 3.5, "snd": "missile", "trail": true, "aa": true},
	"rockgun": {"dmg": 150.0, "type": "shell", "range": 78.0, "gap": 4.2, "speed": 160.0, "splash": 3.8, "snd": "cannon", "recoil": 1.0},
	"sniper": {"dmg": 130.0, "type": "sniper", "range": 80.0, "gap": 3.6, "speed": 420.0, "acc": 1.25, "snd": "rifle"},
	"autogun": {"dmg": 14.0, "type": "bullet", "range": 52.0, "gap": 1.0, "burst": 5, "bgap": 0.09, "speed": 260.0, "acc": 0.7, "snd": "autocannon", "aa": true},
	"mark": {"dmg": 1.0, "type": "bullet", "range": 60.0, "gap": 2.0, "speed": 300.0, "snd": "rifle"},
	"tomaris": {"dmg": 95.0, "type": "sniper", "range": 70.0, "gap": 1.9, "speed": 400.0, "acc": 1.2, "snd": "rifle"},
	"autocannon": {"dmg": 24.0, "type": "auto", "range": 56.0, "gap": 1.5, "burst": 4, "bgap": 0.14, "speed": 230.0, "acc": 0.8, "snd": "autocannon", "aa": true},
	"rockets": {"dmg": 90.0, "type": "blast", "range": 140.0, "min": 38.0, "gap": 13.0, "burst": 8, "bgap": 0.28, "speed": 70.0, "splash": 6.0, "snd": "rocket", "arc": true, "trail": true, "spread": 9.0},
	"siege": {"dmg": 260.0, "type": "blast", "range": 58.0, "gap": 6.2, "speed": 110.0, "splash": 6.5, "snd": "cannon", "recoil": 1.5, "bust": true, "big": 1.5},
	"semurgh": {"dmg": 150.0, "type": "rocket", "range": 72.0, "gap": 8.0, "burst": 2, "bgap": 0.6, "speed": 95.0, "splash": 3.5, "snd": "missile", "trail": true},
	"towergun": {"dmg": 26.0, "type": "auto", "range": 62.0, "gap": 1.2, "burst": 5, "bgap": 0.10, "speed": 250.0, "acc": 0.75, "snd": "autocannon", "aa": true},
	"mgnest": {"dmg": 12.0, "type": "bullet", "range": 56.0, "gap": 0.8, "burst": 7, "bgap": 0.08, "speed": 260.0, "acc": 0.7, "snd": "mg", "aa": true},
}

const BUILDINGS := {
	"medtent": {"name": "Medical tent", "cost": 600, "time": 9.0, "hp": 600.0, "power": 0, "size": Vector2(9, 7), "sight": 32.0, "needs": "barracks", "heal": 20.0, "ward": 6, "teams": 2, "van": true, "desc": "Heals soldiers around it. Two stretcher teams and an ambulance fetch the wounded. Right click on the ground: the ambulance waits there"},
	# USA
	"us_ops": {"name": "Operations center", "cost": 2000, "time": 24.0, "hp": 1800.0, "power": -2, "size": Vector2(16, 13), "sight": 60.0, "needs": "factory", "tech": true, "aura": "link", "desc": "High technology. Links everybody around it"},
	"us_hub": {"name": "Logistics hub", "cost": 2000, "time": 19.0, "hp": 1200.0, "power": -2, "size": Vector2(15, 13), "sight": 32.0, "needs": "us_ops", "income": [58, 5.0], "desc": "Earns $700 a minute"},
	"us_shield": {"name": "Interceptor battery", "cost": 1050, "time": 13.0, "hp": 850.0, "power": -3, "size": Vector2(7, 7), "sight": 74.0, "weapon": "interceptor", "needs": "barracks", "desc": "Missiles against ground and air"},
	"us_hyper": {"name": "Hypersonic battery", "cost": 5000, "time": 45.0, "hp": 2200.0, "power": -7, "size": Vector2(16, 16), "sight": 40.0, "needs": "us_ops", "super": ["hyper", 250.0], "desc": "Three missiles too fast to see. Very exact"},
	# China
	"cn_robotics": {"name": "Robotics institute", "cost": 2000, "time": 24.0, "hp": 1800.0, "power": -2, "size": Vector2(16, 13), "sight": 50.0, "needs": "factory", "tech": true, "desc": "High technology"},
	"cn_port": {"name": "Container terminal", "cost": 2000, "time": 19.0, "hp": 1300.0, "power": -2, "size": Vector2(16, 13), "sight": 32.0, "needs": "cn_robotics", "income": [58, 5.0], "desc": "Earns $700 a minute"},
	"cn_dome": {"name": "Laser dome", "cost": 1100, "time": 13.0, "hp": 950.0, "power": -4, "size": Vector2(6, 6), "sight": 68.0, "weapon": "dome", "guard": 40.0, "needs": "barracks", "desc": "Green laser. Burns rockets, drones and soldiers"},
	"cn_hive": {"name": "Sky hive", "cost": 5000, "time": 45.0, "hp": 2400.0, "power": -7, "size": Vector2(17, 15), "sight": 40.0, "needs": "cn_robotics", "super": ["hive", 270.0], "desc": "Forty drones rise at once and fall on one place"},
	# Nordic Union
	"nu_station": {"name": "Polar station", "cost": 2000, "time": 24.0, "hp": 1800.0, "power": -1, "size": Vector2(16, 13), "sight": 70.0, "needs": "factory", "tech": true, "detect": 60.0, "desc": "High technology. Finds hidden enemies"},
	"nu_geo": {"name": "Geothermal plant", "cost": 2000, "time": 20.0, "hp": 1300.0, "power": 8, "size": Vector2(15, 12), "sight": 32.0, "needs": "nu_station", "income": [46, 5.0], "desc": "Power, and $550 a minute"},
	"nu_rock": {"name": "Rock turret", "cost": 1000, "time": 14.0, "hp": 1700.0, "power": -1, "size": Vector2(7, 7), "sight": 66.0, "weapon": "rockgun", "needs": "barracks", "hold": 4, "desc": "Gun in solid granite. Four soldiers can defend it"},
	"nu_thunder": {"name": "Thunder battery", "cost": 5000, "time": 45.0, "hp": 2300.0, "power": -5, "size": Vector2(16, 15), "sight": 40.0, "needs": "nu_station", "super": ["thunder", 260.0], "desc": "Twelve cruise missiles walk along a line"},
	# Uzbekistan
	"uz_bozor": {"name": "Bozor", "cost": 1800, "time": 18.0, "hp": 1300.0, "power": -1, "size": Vector2(16, 13), "sight": 34.0, "needs": "depot", "income": [15, 5.0], "per_town": 12, "desc": "Market under blue domes. Earns more for every town you hold"},
	"uz_observatory": {"name": "Ulugbek observatory", "cost": 2000, "time": 24.0, "hp": 1800.0, "power": -2, "size": Vector2(15, 15), "sight": 80.0, "needs": "factory", "tech": true, "detect": 70.0, "desc": "High technology. Sees far and finds hidden enemies"},
	"uz_burj": {"name": "Burj tower", "cost": 950, "time": 13.0, "hp": 1300.0, "power": -2, "size": Vector2(6, 6), "sight": 74.0, "weapon": "towergun", "needs": "barracks", "hold": 3, "desc": "Autocannon on a brick tower. Three soldiers can stand inside"},
	"uz_sun": {"name": "Sun furnace", "cost": 5000, "time": 45.0, "hp": 2000.0, "power": -6, "size": Vector2(18, 15), "sight": 40.0, "needs": "uz_observatory", "super": ["sun", 250.0], "desc": "Mirrors throw the heat of the sun on one place: it burns and blinds"},
	# field works for everybody
	"sap": {"name": "Foxholes", "cost": 60, "time": 4.0, "hp": 250.0, "power": 0, "size": Vector2(7, 3), "sight": 24.0, "hold": 3, "open": true, "field": true, "line": true, "holes": true, "desc": "Three quick holes for three soldiers"},
	"comm": {"name": "Communication trench", "cost": 35, "time": 1.8, "hp": 380.0, "power": 0, "size": Vector2(6, 2.4), "sight": 14.0, "hold": 1, "open": true, "field": true, "line": true, "dig": 0.58, "cover": 0.7, "desc": "Narrow way between trenches. Cheap and hard to hit. Soldiers walk through it under cover, one can stand in every piece"},
	"pit": {"name": "Tank pit", "cost": 150, "time": 7.0, "hp": 600.0, "power": 0, "size": Vector2(8, 11), "sight": 20.0, "open": true, "field": true, "pit": true, "desc": "A vehicle inside takes almost half the damage"},
	"net": {"name": "Camouflage net", "cost": 150, "time": 4.0, "hp": 200.0, "power": 0, "size": Vector2(15, 7), "sight": 10.0, "open": true, "field": true, "net": true, "needs": "barracks", "desc": "Hides who stands below while they do not shoot. Stops drones"},
	"wire": {"name": "Barbed wire", "cost": 30, "time": 2.5, "hp": 200.0, "power": 0, "size": Vector2(10, 2), "sight": 6.0, "open": true, "field": true, "line": true, "wire": true, "desc": "Slows soldiers down. Tanks flatten it"},
	"mines": {"name": "Minefield", "cost": 200, "time": 6.0, "hp": 300.0, "power": 0, "size": Vector2(12, 6), "sight": 6.0, "open": true, "field": true, "line": true, "stealth": "always", "mines": 6, "needs": "barracks", "desc": "Six hidden mines"},
	"traps": {"name": "Tank traps", "cost": 80, "time": 4.0, "hp": 1400.0, "power": 0, "size": Vector2(10, 2.4), "sight": 6.0, "field": true, "line": true, "low": true, "desc": "Concrete teeth and steel. Vehicles cannot pass"},
	"nest": {"name": "Machine-gun nest", "cost": 350, "time": 7.0, "hp": 500.0, "power": 0, "size": Vector2(4.5, 4), "sight": 58.0, "weapon": "mgnest", "field": true, "needs": "barracks", "desc": "Sandbags and a heavy machine gun"},
}

## fx: multipliers dmg rof hp speed range sight arm (damage taken), or traits to add.
const UPGRADES := {
	# USA
	"datalink": {"name": "Wide data link", "cost": 1500, "time": 30.0, "at": "us_ops", "who": ["usa"], "desc": "The link reaches twice as far", "fx": {"flag": "widelink"}},
	"plates": {"name": "New armour plates", "cost": 1800, "time": 35.0, "at": "us_ops", "who": ["usa"], "desc": "Tanks and Strykers last a fifth longer", "fx": {"for": ["us_abrams", "us_stryker", "us_shorad"], "hp": 1.2}},
	"missilebox": {"name": "Missile box", "cost": 1000, "time": 25.0, "at": "factory", "who": ["usa"], "desc": "Strykers also fire missiles at tanks", "fx": {"for": ["us_stryker"], "weapon2": "topattack"}},
	"carriers": {"name": "Plate carriers", "cost": 900, "time": 25.0, "at": "barracks", "who": ["usa"], "desc": "Soldiers last a quarter longer", "fx": {"tag": "infantry", "hp": 1.25}},
	"seekers": {"name": "Better seekers", "cost": 1500, "time": 30.0, "at": "airfield", "who": ["usa"], "desc": "Aircraft do a fifth more damage", "fx": {"tag": "air", "dmg": 1.2}},
	# China
	"lines": {"name": "Second assembly line", "cost": 1500, "time": 30.0, "at": "cn_robotics", "who": ["china"], "desc": "Series discount goes up to 25 %", "fx": {"flag": "lines"}},
	"loaders": {"name": "Automatic loaders", "cost": 1800, "time": 35.0, "at": "cn_robotics", "who": ["china"], "desc": "Tanks fire a fifth faster", "fx": {"for": ["cn_light", "cn_type99"], "rof": 1.2}},
	"swarmsoft": {"name": "Swarm software", "cost": 1200, "time": 30.0, "at": "dronepost", "who": ["china"], "desc": "Drones reload faster", "fx": {"flag": "fast_drones"}},
	"dogarmor": {"name": "Robot armour", "cost": 900, "time": 25.0, "at": "barracks", "who": ["china"], "desc": "Robot dogs last almost half as long again", "fx": {"for": ["cn_dog"], "hp": 1.45}},
	"charges": {"name": "Heavier charges", "cost": 1500, "time": 30.0, "at": "factory", "who": ["china"], "desc": "Artillery does a fifth more damage", "fx": {"for": ["cn_spg", "cn_mlrs"], "dmg": 1.2}},
	# Nordic Union
	"ghost": {"name": "Heat blankets", "cost": 1500, "time": 30.0, "at": "nu_station", "who": ["nordic"], "desc": "Vehicles that stand still are hidden too", "fx": {"for": ["nu_patrol", "nu_cv90", "nu_leopard", "nu_lynx"], "stealth": "still"}},
	"optics2": {"name": "Long barrels", "cost": 1600, "time": 35.0, "at": "nu_station", "who": ["nordic"], "desc": "Vehicle guns reach 12 % further", "fx": {"tag": "vehicle", "range": 1.12}},
	"concrete": {"name": "Frost-proof concrete", "cost": 900, "time": 25.0, "at": "hq", "who": ["nordic"], "desc": "Buildings and field works last a third longer", "fx": {"tag": "building", "hp": 1.33}},
	"skis": {"name": "Light equipment", "cost": 700, "time": 20.0, "at": "barracks", "who": ["nordic"], "desc": "Soldiers are a fifth faster", "fx": {"tag": "infantry", "speed": 1.2}},
	"heatpump": {"name": "Heat exchangers", "cost": 700, "time": 20.0, "at": "generator", "who": ["nordic"], "desc": "Generators give half as much power again", "fx": {"flag": "rods"}},
	# Uzbekistan
	"wind": {"name": "Steppe engines", "cost": 1200, "time": 30.0, "at": "factory", "who": ["uz"], "desc": "Vehicles drive 15 % faster", "fx": {"tag": "vehicle", "speed": 1.15}},
	"steel": {"name": "Khwarezm steel", "cost": 1800, "time": 35.0, "at": "uz_observatory", "who": ["uz"], "desc": "Vehicles last a fifth longer", "fx": {"tag": "vehicle", "hp": 1.2}},
	"optics": {"name": "Star optics", "cost": 1500, "time": 30.0, "at": "uz_observatory", "who": ["uz"], "desc": "All guns reach 10 % further", "fx": {"tag": "all", "range": 1.1}},
	"silk": {"name": "Silk road", "cost": 1000, "time": 25.0, "at": "uz_bozor", "who": ["uz"], "desc": "Towns pay half as much again", "fx": {"flag": "silk"}},
	"atlas": {"name": "Adras nets", "cost": 1200, "time": 30.0, "at": "uz_observatory", "who": ["uz"], "desc": "Riflemen, spear teams and Burj towers hide while they do not shoot", "fx": {"for": ["rifle", "rpg", "uz_burj"], "stealth": "still"}},
	"batteries": {"name": "Sun batteries", "cost": 700, "time": 20.0, "at": "generator", "who": ["uz"], "desc": "Solar fields give half as much power again", "fx": {"flag": "rods"}},
}

## Kits bolted onto one vehicle.
const ADDONS := {
	"era": {"name": "Reactive armour", "cost": 250, "desc": "Rockets and shells do a quarter less damage", "era": 0.75},
	"cage": {"name": "Drone cage", "cost": 150, "desc": "Drones do less than half the damage", "cage": 0.4},
	"rcws": {"name": "Roof machine gun", "cost": 250, "desc": "A second gun against soldiers and drones", "weapon2": "mg"},
	"mast": {"name": "Camera mast", "cost": 200, "desc": "Sees further and finds hidden enemies", "sight": 1.35, "detect": 45.0},
}

## at: "ent" somebody or something, "ground" a place, "" at once.
const ABIL := {
	"stun": {"name": "Stun grenade", "at": "ground", "range": 34.0, "cool": 18.0, "desc": "Stops soldiers for a moment, also inside houses"},
	"smoke": {"name": "Smoke", "at": "ground", "range": 36.0, "cool": 40.0, "desc": "Nobody can aim through it"},
	"mark": {"name": "Mark target", "at": "ent", "range": 90.0, "cool": 25.0, "desc": "The target takes 40 % more damage for 15 seconds"},
	"callair": {"name": "Call a jet", "at": "ground", "range": 85.0, "cool": 75.0, "desc": "Two bombs on a place she can see"},
	"pulse": {"name": "Pulse", "at": "ground", "range": 55.0, "cool": 45.0, "desc": "Vehicles and drones there stop for ten seconds"},
	"layline": {"name": "Lay mines", "at": "ground", "range": 40.0, "cool": 50.0, "desc": "A line of six hidden mines"},
}

## Command points. rank: first rank that can buy it. up: may be bought that many times, each stronger.
const POWERS := {
	# USA
	"eye": {"name": "High drone", "who": ["usa"], "rank": 1, "cool": 90.0, "r": 45.0, "desc": "Watches a place for 30 seconds and finds hidden units"},
	"airdrop": {"name": "Air delivery", "who": ["usa"], "rank": 1, "cool": 150.0, "r": 9.0, "desc": "Drops $1500 of supplies"},
	"para": {"name": "Paratroopers", "who": ["usa"], "rank": 2, "cool": 210.0, "up": 3, "r": 12.0, "desc": "Rifle squads jump from a plane"},
	"strike": {"name": "Airstrike", "who": ["usa", "nordic"], "rank": 2, "cool": 180.0, "up": 2, "r": 26.0, "desc": "A line of bombs"},
	"gunship": {"name": "Circling gunship", "who": ["usa"], "rank": 4, "cool": 280.0, "r": 24.0, "desc": "Fires down on a place for 20 seconds"},
	# China
	"convoy": {"name": "State convoy", "who": ["china"], "rank": 1, "cool": 150.0, "r": 9.0, "desc": "Brings $1500 of supplies"},
	"satellite": {"name": "Satellite pass", "who": ["china"], "rank": 1, "cool": 90.0, "r": 55.0, "desc": "Shows a large area for 25 seconds"},
	"barrage": {"name": "Artillery barrage", "who": ["china", "nordic"], "rank": 2, "cool": 220.0, "up": 3, "r": 22.0, "desc": "Shells rain down"},
	"overdrive": {"name": "Overdrive", "who": ["china"], "rank": 2, "cool": 180.0, "r": 25.0, "desc": "Your units there shoot much faster for 20 seconds"},
	"blackout": {"name": "Blackout", "who": ["china"], "rank": 4, "cool": 260.0, "r": 26.0, "desc": "Vehicles and buildings stop for 20 seconds"},
	# Nordic Union
	"aurora": {"name": "Weather balloon", "who": ["nordic"], "rank": 1, "cool": 90.0, "r": 45.0, "desc": "Watches a place for 30 seconds and finds hidden units"},
	"parcel": {"name": "Winter parcels", "who": ["nordic"], "rank": 1, "cool": 150.0, "r": 9.0, "desc": "Drops $1500 of supplies"},
	"scatter": {"name": "Scattered mines", "who": ["nordic"], "rank": 2, "cool": 180.0, "r": 14.0, "desc": "Hidden mines anywhere you can see"},
	"whiteout": {"name": "Whiteout", "who": ["nordic"], "rank": 4, "cool": 240.0, "r": 34.0, "desc": "Fog and snow: nobody inside can be aimed at from outside"},
	# Uzbekistan
	"karvon": {"name": "Caravan", "who": ["uz"], "rank": 1, "cool": 150.0, "r": 8.0, "desc": "Brings $1500 of supplies"},
	"falcon": {"name": "Falcon's eye", "who": ["uz"], "rank": 1, "cool": 90.0, "r": 45.0, "desc": "Watches a place for 30 seconds and finds hidden units"},
	"riders": {"name": "Steppe riders", "who": ["uz"], "rank": 3, "cool": 210.0, "up": 3, "r": 12.0, "desc": "Fast gun trucks arrive at the edge of the battle"},
	"dust": {"name": "Afghanets wind", "who": ["uz"], "rank": 3, "cool": 200.0, "r": 30.0, "desc": "Dust storm: enemies inside see and hit nothing"},
	"dig": {"name": "Night fortress", "who": ["uz"], "rank": 3, "cool": 200.0, "r": 14.0, "desc": "A finished strongpoint with trench, nests and wire"},
	"swarm": {"name": "Drone swarm", "who": ["uz"], "rank": 3, "cool": 210.0, "up": 2, "r": 32.0, "desc": "Drones attack an area"},
	"katyusha": {"name": "Rain of To'fon", "who": ["uz"], "rank": 5, "cool": 280.0, "r": 30.0, "desc": "Forty rockets from far away"},
	"gur": {"name": "Spirit of Alpomish", "who": ["uz"], "rank": 5, "cool": 260.0, "r": 28.0, "desc": "Your units there take half damage for 25 seconds"},
	# all
	"fixall": {"name": "Field repair", "who": ["usa", "china", "nordic", "uz"], "rank": 3, "cool": 180.0, "up": 2, "r": 22.0, "desc": "Repairs vehicles and heals soldiers at once"},
}
const SUPER := {
	"hyper": {"name": "Hypersonic missiles", "r": 14.0}, "hive": {"name": "Sky hive", "r": 34.0}, "thunder": {"name": "Thunder battery", "r": 30.0}, "sun": {"name": "Sun furnace", "r": 26.0},
}

## Who has what. Shared buildings first, then the country's own.
const KIT := {
	"usa": {"units": ["us_dozer", "us_truck", "us_rifles", "us_javelin", "medic", "droneop", "us_recon", "us_raven", "us_ltv", "us_stryker", "us_abrams", "us_shorad", "us_himars", "us_medevac", "us_apache", "us_reaper", "us_f35", "boat", "ship"],
		"buildings": ["hq", "generator", "barracks", "depot", "factory", "airfield", "us_ops", "us_shield", "bunker", "dronepost", "medtent", "us_hub", "yard", "us_hyper"]},
	"china": {"units": ["cn_dozer", "cn_truck", "cn_rifles", "cn_at", "medic", "droneop", "cn_dog", "cn_lin", "cn_light", "cn_type99", "cn_ifv", "cn_flak", "cn_spg", "cn_mlrs", "cn_hpm", "cn_mother", "cn_z10", "cn_j20", "boat", "ship"],
		"buildings": ["hq", "generator", "barracks", "depot", "factory", "airfield", "cn_robotics", "cn_dome", "bunker", "dronepost", "medtent", "cn_port", "yard", "cn_hive"]},
	"nordic": {"units": ["nu_dozer", "nu_truck", "nu_jaeger", "nu_at", "medic", "droneop", "nu_marksman", "nu_eira", "nu_patrol", "nu_cv90", "nu_leopard", "nu_lynx", "nu_archer", "nu_layer", "nu_rescue", "nu_tiger", "nu_gripen", "boat", "ship"],
		"buildings": ["hq", "generator", "barracks", "depot", "factory", "airfield", "nu_station", "nu_rock", "sam", "bunker", "dronepost", "medtent", "nu_geo", "yard", "nu_thunder"]},
	"uz": {"units": ["digger", "truck", "rifle", "rpg", "medic", "droneop", "uz_tomaris", "gun", "uz_qoplon", "tank", "aa", "arty", "uz_otov", "uz_alp", "heli", "uz_semurgh", "jet", "boat", "ship"],
		"buildings": ["hq", "generator", "barracks", "depot", "factory", "airfield", "uz_observatory", "uz_burj", "sam", "bunker", "dronepost", "medtent", "uz_bozor", "yard", "uz_sun"]},
}
const FIELD := ["sap", "trench", "comm", "pit", "net", "wire", "mines", "traps", "nest"]
## Names of shared buildings in each country.
const NAMES := {
	"usa": {"hq": "Headquarters", "generator": "Microreactor", "factory": "Motor pool", "depot": "Supply yard"},
	"china": {"hq": "Headquarters", "generator": "Power station", "factory": "Assembly hall", "depot": "Freight depot"},
	"nordic": {"hq": "Headquarters", "generator": "Wind and battery park", "factory": "Vehicle hall", "depot": "Timber depot"},
	"uz": {"hq": "Command post", "generator": "Solar field", "factory": "Vehicle works", "depot": "Caravanserai"},
}

static func country(a: String) -> String: return ARMIES[a].of if ARMIES.has(a) else "uz"
static func list() -> Array: return ARMIES.keys()

static func tags(k: String, d: Dictionary, building: bool) -> Array:
	var t := ["all", k]
	if building:
		t.append("building")
		return t
	t.append(d.armor)
	if d.armor in ["light", "heavy"]: t.append("vehicle")
	return t
