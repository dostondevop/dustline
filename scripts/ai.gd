class_name AI
extends RefCounted
## Computer player for every army. Uses the same orders, costs and fog as you. Easy earns 20 % less, Hard 25 % more, Brutal 50 % more.
var w: World
var p: P
var diff := 1
var t := 0.0
var n_tick := 0
var wave_at := 200.0
var waves := 0
var yard_fail := 0
var attackers: Array[Unit] = []
var goal := Vector2.INF
var home := Vector2.ZERO
var build_yaw := 0.0
var enemy := Vector2.ZERO      # start of the nearest living enemy
var plan := []
var mix := {}                  # building -> [[unit, weight]…]
var seen := {}                 # kind of armour -> worth of the enemy units met lately
var own := {}                  # kind -> list of living things, made once a second
const PLAN := ["generator", "depot", "barracks", "factory", "GUN", "trench", "generator", "dronepost", "TECH", "medtent", "depot", "generator", "airfield", "GUN", "bunker", "MONEY", "nest", "factory", "generator", "yard", "GUN", "wire", "SUPER", "generator", "GUN", "MONEY"]

func setup(world: World, pl: P, d: int) -> void:
	w = world; p = pl; diff = d; home = pl.home; t = pl.id * 0.13; build_yaw = PI; pl.income_mul = [0.8, 1.0, 1.25, 1.5][d]; wave_at = [300.0, 215.0, 160.0, 125.0][d]
	var b: Dictionary = pl.d.buildings; var role := {"GUN": "", "TECH": "", "MONEY": "", "SUPER": ""}
	for k in b:
		if Army.FIELD.has(k): continue
		if b[k].has("tech"): role.TECH = k
		elif b[k].has("super"): role.SUPER = k
		elif b[k].has("income"): role.MONEY = k
		elif b[k].has("weapon") and role.GUN == "" and k != "sam": role.GUN = k
	for n in PLAN: var k: String = role.get(n, n); if b.has(k): plan.append(k)
	if b.has("sam"): plan.insert(mini(9, plan.size()), "sam")
	for k in pl.d.units: var u: Dictionary = pl.d.units[k]; if u.has("mix"): var l: Array = mix.get_or_add(u.from, []); l.append([k, u.mix * randf_range(0.7, 1.3)])

func mine(k: String) -> Array: return own.get(k, []).filter(func(e): return is_instance_valid(e) and not e.dead)
func with(tr: String) -> Array:
	var o := []
	for k in own: if (Data.UNITS.has(k) and Data.UNITS[k].has(tr)): o.append_array(mine(k))
	return o

func tick(dt: float) -> void:
	t -= dt
	if t > 0.0: return
	t = 1.0; n_tick += 1; own.clear()
	for e in w.ents: if e.team == p.id: own.get_or_add(e.kind, []).append(e)
	_enemy(); _learn(); _build(); _train(); _towns(); _shelter(); _army(); _powers(); _skills(); _back_off(); _supers()

func _enemy() -> void:
	var bd := 1e9
	for q in w.players: if q.on and not q.out and w.foe(p.id, q.id) and q.home.distance_to(home) < bd: bd = q.home.distance_to(home); enemy = q.home

## Remember what the enemy brings, and prefer the units that hurt it.
func _learn() -> void:
	if diff == 0 or n_tick % 4 != 0: return
	for k in seen: seen[k] *= 0.97
	for e in w.ents: if e is Unit and not e.dead and w.foe(p.id, e.team) and e.team < 8 and e.armor != "drone" and w.land.visible_to(p.id, e.p2): seen[e.armor] = seen.get(e.armor, 0.0) + float(e.data.cost) / e.data.get("count", 1) * 0.03
func _worth(k: String) -> float:
	var d: Dictionary = p.d.units[k]; var q: Dictionary = Data.WEAPONS.get(d.get("weapon", ""), {}); if q.is_empty() or seen.is_empty() or not Data.ARMOR.has(q.type): return 1.0
	var sum := 0.0; var good := 0.0; var best := 0.01; var own_a := 0.0
	for a in seen:
		if a == "air" and not (q.has("aa") or q.get("only", "") == "air"): sum += seen[a]; continue
		sum += seen[a]; good += seen[a] * Data.ARMOR[q.type].get(a, 0.5)
	for a in Data.ARMOR[q.type]: best = maxf(best, Data.ARMOR[q.type][a])
	return 0.45 + 1.1 * good / maxf(sum, 0.01) / minf(best, 1.3)

var wish := ""                 # the building it wants next, and since when
var wish_t := 0.0
## Money put aside for that building once the army is big enough to hold.
func _aside() -> int:
	if wish == "" or w.time - wish_t < 25.0 or not Data.BUILDINGS.has(wish) or Army.FIELD.has(wish): return 0
	if army().size() < mini(12 + int(w.time / 60.0), 24): return 0
	return int(p.eff(wish).cost * clampf((w.time - wish_t - 25.0) / 40.0, 0.3, 1.0))

func _build() -> void:
	var men := with("builder"); var idle := men.filter(func(e): return e.order == "idle" or (e.order == "gather" and p.d.of != "x" and e.data.has("haul"))); var sites := []; var have := {}
	for k in own:
		if not Data.BUILDINGS.has(k): continue
		var l := mine(k); have[k] = l.size()
		for e in l: if not e.done or e.hp < e.maxhp * 0.6: sites.append(e)
	if idle.is_empty(): return
	for s in sites:
		if not men.any(func(d): return is_instance_valid(d.job) and d.job == s): idle[0].give("build" if not s.done else "repair", s.edge(idle[0].p2), s); return
	var need := {}; var k := "hq" if not have.has("hq") and p.money > 2600 else ""
	if k == "":
		if p.used + 1 > p.made and have.get("generator", 0) < 8 and sites.is_empty() and p.d.buildings.has("generator"): k = "generator"
		else:
			for n in plan:
				if n == "yard" and (not w.land.has_sea or yard_fail > 5): continue
				if diff == 0 and Data.BUILDINGS[n].has("field"): continue      # Easy does not dig in
				if diff < 2 and Data.BUILDINGS[n].has("super") and w.time < 900.0: continue
				need[n] = need.get(n, 0) + 1
				if have.get(n, 0) < need[n]: k = n; break
	if k != wish: wish = k; wish_t = w.time
	if k == "" or p.money < p.eff(k).cost: return
	var ctr := home; var rmin := 20.0; var field: bool = Army.FIELD.has(k)
	if k == "depot":
		for d in w.dumps: if d.left > 20 and d.p.distance_to(home) < 80.0 and (have.get("depot", 0) == 0 or d.p.distance_to(home) > 45.0): ctr = d.p; rmin = 16.0; break
	if Data.BUILDINGS[k].has("weapon") and not field: ctr = home + (enemy - home).normalized().rotated(randf_range(-0.9, 0.9)) * 34.0; rmin = 0.0
	if k == "yard":
		var sh := w.land.cell_mid(w.land.free_cell(w.land.cell(home), w.land.sea)); if sh.distance_to(home) > 115.0: yard_fail = 9; return
		ctr = sh; rmin = 6.0; yard_fail += 1
	var yaw := build_yaw
	if field or k == "bunker":
		var d := (enemy - home).normalized().rotated(randf_range(-0.7, 0.7)); ctr = home + d * 44.0; rmin = 0.0; yaw = atan2(-d.x, -d.y)
	if k == "depot" and ctr != home:                       # the depot goes where the trucks have the shortest way
		var best := 1e9; var at := Vector2.INF; var turn := yaw; var sz: Vector2 = Data.BUILDINGS[k].size * 0.5
		for i in 72:
			var a := TAU * (i % 24) / 24.0; var y: float = build_yaw + (0.0 if i % 2 == 0 else PI * 0.5); var q := ctr + Vector2(cos(a), sin(a)) * (20.0 + (i / 24) * 2.5); var l := (ctr - q).rotated(y).abs() - sz; var gp := Vector2(maxf(l.x, 0.0), maxf(l.y, 0.0)).length()
			var sc := absf(gp - 13.0) + q.distance_to(home) * 0.05
			if sc < best and not w.near(q, sz.length() + 2.5).any(func(e): return e.is_b) and w.can_place(k, q, y, p.id): best = sc; at = q; turn = y
		if at != Vector2.INF and w.place(k, at, turn, idle[0]): return
	var wide: bool = Data.BUILDINGS[k].size.length() > 30.0; if wide: rmin = 34.0
	for i in (26 if k != "yard" and not wide else 60):
		var a := randf() * TAU; var q := ctr + Vector2(cos(a), sin(a)) * (rmin + i * (1.1 if k != "yard" else 0.4)); if wide: yaw = build_yaw + (i % 4) * PI * 0.5
		if w.near(q, Data.BUILDINGS[k].size.length() * 0.5 + 4.5).any(func(e): return e.is_b): continue   # leave room to drive
		if k == "trench":                                      # a line of bays across the way of the enemy
			var f := Vector2(-sin(yaw), -cos(yaw)); var j := Dig.face_out(Dig.lay(k, q - f.orthogonal() * 9.0, q + f.orthogonal() * 9.0, 0), home); if p.money < p.eff(k).cost * (j.size() - 1): return
			if range(j.size() - 1).all(func(n): var d := j[n + 1] - j[n]; return w.can_place(k, (j[n] + j[n + 1]) * 0.5, atan2(-d.y, d.x), p.id)) and w.line(k, j, idle[0], p.id): return
			continue
		if w.can_place(k, q, yaw, p.id):
			if w.place(k, q, yaw, idle[0]): return

func _can(k: String) -> bool: var d := p.eff(k); return p.d.units.has(k) and p.money >= d.cost and p.lacks(d, w) == ""

func _train() -> void:
	var trucks := with("haul").size(); var diggers := with("builder").size(); var reserve := 0; var bl := p.role("builder"); var hl := p.role("haul")
	if not w.has(p.id, "factory"): reserve = 1500 if w.has(p.id, "barracks") else 600
	reserve = maxi(reserve, _aside())
	var hurt := with("inf").filter(func(u): return u.down > 0.0).size()
	for k in own:
		if not Data.BUILDINGS.has(k): continue
		for b in mine(k):
			if not b.done or b.queue.size() > 0: continue
			if p.money > 2600 + reserve and w.time > 260.0 and _research(b): return
			if k == p.eff(bl).from and diggers < 2 + int(w.time > 300): w.train(b, bl); diggers += 1; continue
			if k == p.eff(hl).from and trucks < 5 + int(w.time > 240) * 2 and bl != hl: w.train(b, hl); trucks += 1; continue
			if not mix.has(k) or p.units >= cap(): continue
			if p.money < 300 + reserve + (900 if k == "barracks" and army().size() > 26 else 0) or (k == "airfield" and (p.money < 2200 or with("jet").size() + mine_air() > 2 + diff * 2)): continue
			if k == "yard" and p.money > 1800 and mine("boat").size() + mine("ship").size() < 2 + diff: w.train(b, "boat" if randf() < 0.6 or p.money < 3200 else "ship")
			if k == "yard": continue
			if hurt > 2 and k == "barracks" and mine("medic").size() < 2 and _can("medic"): w.train(b, "medic"); hurt = 0; continue
			var l: Array = mix[k].filter(func(x): return _can(x[0]) and not (x[0] == "medic" and mine("medic").size() > 1) and not (x[0] == "droneop" and mine("droneop").size() > 2 + diff)); var sum := 0.0; var ws := l.map(func(x): return x[1] * _worth(x[0]))
			for x in ws: sum += x
			var z := randf() * sum
			for i in l.size():
				z -= ws[i]; if z <= 0.0: w.train(b, l[i][0]); break

func mine_air() -> int: return with("alt").filter(func(u): return not u.data.has("jet")).size()
func _research(b: Building) -> bool:
	if diff == 0: return false
	for n in p.d.ups: if p.d.ups[n].at == b.kind and not p.ups.has(n) and p.money > p.d.ups[n].cost + 900 and w.train(b, "+" + n): return true
	return false

func cap() -> int: return [50, 80, 120, 150][diff]
var _arm: Array[Unit] = []
var _arm_t := -1
func army() -> Array[Unit]:
	if _arm_t == n_tick: return _arm.filter(func(u): return is_instance_valid(u) and not u.dead)
	_arm_t = n_tick; _arm = []
	for k in own: if Data.UNITS.has(k): for e in mine(k): if e is Unit and e.down <= 0.0 and not e.data.has("jet") and (not e.weap.is_empty() or e.kind == "droneop" or e.data.has("mix")): _arm.append(e)
	return _arm

func _towns() -> void:
	if n_tick % 12 != 0: return
	for tn in w.towns:
		if tn.owner < 8 and not w.foe(p.id, tn.owner): continue
		if tn.p.distance_to(home) >= tn.p.distance_to(enemy) and w.time < 330: continue
		var squad := []
		for u in army(): if u.data.has("takes") and u.order == "idle" and not attackers.has(u) and u.inside == null: squad.append(u)
		if squad.size() >= 3: w.order_move(squad.slice(0, 4), tn.p, true); return

## Infantry with nothing to do holds the trenches, bunkers and the houses of our towns.
func _shelter() -> void:
	if diff == 0 or n_tick % 5 != 0: return
	var men := army().filter(func(u): return u.inf and not u.weap.is_empty() and not u.data.has("hero") and u.order == "idle" and u.inside == null and not attackers.has(u)); if men.is_empty(): return
	var kept := 0; for u in army(): kept += int(u.inside != null)
	if kept >= [0, 12, 18, 24][diff]: return
	for e in w.ents:
		if not e.is_b or not Shelter.may_enter(w, e, p.id): continue
		if e.civ:
			if e.p2.distance_to(home) > 130.0 or not w.towns.any(func(q): return q.owner == p.id and q.p.distance_to(e.p2) < 26.0) or Shelter.people(e).size() >= 3: continue
		elif e.team != p.id: continue
		if Shelter.places(w, e) < 1: continue
		var l := men.filter(func(u): return u.p2.distance_to(e.p2) < 60.0); if l.is_empty(): continue
		l.sort_custom(func(a, b): return a.p2.distance_squared_to(e.p2) < b.p2.distance_squared_to(e.p2)); Shelter.send(w, l.slice(0, mini(4, Shelter.places(w, e))), e); return

func _army() -> void:
	attackers = attackers.filter(func(u): return is_instance_valid(u) and not u.dead)
	var free: Array[Unit] = []; var hurt: Ent = null
	for u in army(): if not attackers.has(u) and u.order == "idle" and u.inside == null and not (u.data.has("medic") and u.data.has("camp")): free.append(u)
	for k in own: for e in own[k]: if is_instance_valid(e) and not e.dead and (e.is_b or e.data.has("haul")) and w.time - e.last_hit < 3.0: hurt = e
	if hurt:
		var go := free.filter(func(u): return u.p2.distance_to(hurt.p2) > 25.0 and u.p2.distance_to(hurt.p2) < 120.0)
		if not go.is_empty(): w.order_move(go, hurt.p2, true); return
	var size: int = mini(8 + waves * 4, 30)
	if w.time > wave_at and free.size() >= size:
		waves += 1; wave_at = w.time + [130.0, 85.0, 60.0, 42.0][diff]; attackers.append_array(free); goal = _pick(); _advance(free)
	elif not attackers.is_empty():
		var idle := attackers.filter(func(u): return u.order == "idle")
		if idle.size() > attackers.size() * 0.6: goal = _pick(); _advance(idle)

## Nearest enemy building we know the way to. The computer remembers where bases start.
func _pick() -> Vector2:
	var c := home; if not attackers.is_empty(): c = attackers[0].p2
	var best := enemy; var bd := 1e9
	for e in w.ents:
		if e.is_b and w.foe(p.id, e.team) and not e.cloaked:
			var d := e.p2.distance_to(c) * randf_range(0.8, 1.2) * (1.5 if e.data.has("field") else 1.0); if d < bd: bd = d; best = e.p2
	return best

func _advance(list: Array) -> void:
	var c := Vector2.ZERO
	for u in list: c += u.p2
	c /= list.size(); for b in mine("medtent"): b.rally = c + (home - c).limit_length(55.0) if diff > 0 else Vector2.INF        # the ambulance follows the army at a distance
	var to := goal - c; var stop := goal - to.normalized() * minf(26.0, to.length() * 0.5)
	if to.length() > 110.0: stop = c + to.normalized() * 75.0; stop = w.land.cell_mid(w.land.free_cell(w.land.cell(stop)))
	w.order_move(list, stop, true)

func _jets() -> void:
	var l := with("jet").filter(func(j): return j.parked and j.ammo and j.order == "idle"); if l.is_empty(): return
	var best: Ent = null; var bs := 0.0; var ty: String = l[0].weap.get("type", "rocket")
	for e in w.ents:
		if not w.foe(p.id, e.team) or e.armor == "drone" or not w.land.visible_to(p.id, e.p2) or not l[0].can_hit(e): continue
		var s: float = e.data.cost * Data.ARMOR[ty][e.armor] * randf_range(0.7, 1.0); if s > bs: bs = s; best = e
	if best and bs > 350.0: l[0].give("attack", Vector2.INF, best)

## The best crowd of enemies we can see: [place, worth].
func _crowd(least: float) -> Vector2:
	var best := Vector2.INF; var bs := least; var look := 0
	for e in w.ents:
		if not w.foe(p.id, e.team) or e.armor == "drone" or e.armor == "air" or e.hid or e.hidden_from(w.side[p.id]) or not w.land.visible_to(p.id, e.p2): continue
		look += 1; if look > 60: break
		var s := 0.0
		for o in w.near(e.p2, 11.0): if o.team == e.team: s += o.data.cost / float(o.data.get("count", 1))
		if s > bs: bs = s; best = e.p2
	return best

const HELP := ["airdrop", "convoy", "parcel", "karvon"]
const FRIENDS := ["overdrive", "gur", "fixall"]
func _powers() -> void:
	_jets()
	if p.points > 0: for n in p.d.powers: if p.can_buy(n) and randf() < 0.5 and p.buy(n): break
	if n_tick % 3 != 0: return
	for n in p.powers:
		if p.powers[n] > 0.0 or not Army.POWERS[n].has("cool"): continue
		if n in HELP: w.use_power(p.id, n, home + (enemy - home).normalized() * 22.0); continue
		if n in FRIENDS:
			var f := attackers.filter(func(u): return is_instance_valid(u) and w.time - u.last_hit < 4.0); if f.size() > 4: w.use_power(p.id, n, f[f.size() / 2].p2); return
			continue
		var best := _crowd(1500.0 if n != "dig" else 99999.0)
		if best != Vector2.INF: w.use_power(p.id, n, best); return

func _skills() -> void:
	if diff == 0 or n_tick % 2 != 0: return
	for u in army():
		if not u.data.has("abil") or u.inside or u.order == "skill": continue
		for n in u.data.abil:
			if not Skills.ready(w, u, n) or randf() < 0.4: continue
			var a: Dictionary = Army.ABIL[n]
			if n == "smoke":
				if w.time - u.last_hit < 2.0 and u.hp < u.maxhp * 0.6 and is_instance_valid(u.target): Skills.order(w, u, n, u.p2.lerp(u.target.p2, 0.35), null); return
			elif is_instance_valid(u.target) and u.p2.distance_to(u.target.p2) < a.range + 8.0 and (n != "stun" or u.target.armor == "infantry" or not u.target.holds.is_empty()) and (n != "pulse" or u.target.armor in ["light", "heavy"]): Skills.order(w, u, n, u.target.p2, u.target if a.at == "ent" else null); return

## Badly hit vehicles back away with the front to the enemy, each at most once in 40 seconds.
var saves := {}
func _back_off() -> void:
	if diff == 0: return
	var n := 0
	for u in army():
		if n >= 3: return                                     # never the whole front at once
		if not u.can_reverse() or u.layer != "" or u.order == "skill" or u.back or u.hp > u.maxhp * 0.4 or w.time - u.last_hit > 2.0 or not is_instance_valid(u.target) or w.time < saves.get(u.id, 0.0) or u.p2.distance_to(home) < 45.0: continue
		var off := (u.p2 - u.target.p2).normalized(); if off.dot((home - u.p2).normalized()) < -0.2: continue
		saves[u.id] = w.time + 40.0; n += 1; w.order_move([u], u.p2 + (off + (home - u.p2).normalized()).normalized() * 30.0, false, true)

func _supers() -> void:
	for k in own:
		if not Data.BUILDINGS.has(k) or not Data.BUILDINGS[k].has("super"): continue
		for b in mine(k):
			if not b.done or b.charge < b.data.super[1]: continue
			var best := _crowd(2500.0); if best == Vector2.INF: best = _pick()
			Skills.launch(w, b, best); return
