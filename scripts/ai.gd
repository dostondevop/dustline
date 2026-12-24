class_name AI
extends RefCounted
## Computer player. Uses the same orders, costs and fog as you. Easy earns 20 % less, Hard 25 % more, Brutal 50 % more.
var w: World
var p: P
var diff := 1
var t := 0.0
var wave_at := 200.0
var waves := 0
var yard_fail := 0
var attackers: Array[Unit] = []
var goal := Vector2.INF
var home := Vector2.ZERO
var build_yaw := 0.0
var enemy := Vector2.ZERO      # start of the nearest living enemy
const PLAN := ["generator", "depot", "barracks", "factory", "tower", "trench", "generator", "dronepost", "sam", "depot", "generator", "airfield", "bunker", "tower", "factory", "barracks", "generator", "yard", "tower", "sam", "generator"]

func setup(world: World, pl: P, d: int) -> void:
	w = world; p = pl; diff = d; home = pl.home; t = pl.id * 0.13; build_yaw = PI; pl.income_mul = [0.8, 1.0, 1.25, 1.5][d]; wave_at = [300.0, 215.0, 160.0, 125.0][d]

func mine(k := "") -> Array:
	var o := []
	for e in w.ents: if e.team == p.id and (k == "" or e.kind == k): o.append(e)
	return o

func tick(dt: float) -> void:
	t -= dt
	if t > 0.0: return
	t = 1.0; _enemy(); _build(); _train(); _towns(); _shelter(); _army(); _powers()

func _enemy() -> void:
	var bd := 1e9
	for q in w.players: if q.on and not q.out and w.foe(p.id, q.id) and q.home.distance_to(home) < bd: bd = q.home.distance_to(home); enemy = q.home

func _build() -> void:
	var idle: Array[Unit] = []; var sites := []
	for e in w.ents:
		if e.team != p.id: continue
		if e.kind == "digger" and e.order == "idle": idle.append(e)
		if e is Building and (not e.done or e.hp < e.maxhp * 0.6): sites.append(e)
	if idle.is_empty(): return
	for s in sites:
		var busy := false
		for d in mine("digger"): if d.job is Building and is_instance_valid(d.job) and d.job == s: busy = true
		if not busy: idle[0].give("build" if not s.done else "repair", s.edge(idle[0].p2), s); return
	var have := {}
	for e in mine(): if e.is_b: have[e.kind] = have.get(e.kind, 0) + 1
	var need := {}; var k := "hq" if not have.has("hq") and p.money > 2600 else ""
	if k == "":
		if p.used + 1 > p.made and have.get("generator", 0) < 7 and sites.is_empty(): k = "generator"
		else:
			for n in PLAN:
				if n == "yard" and (not w.land.has_sea or yard_fail > 5): continue
				if diff == 0 and Data.BUILDINGS[n].has("field"): continue      # Easy does not dig in
				need[n] = need.get(n, 0) + 1
				if have.get(n, 0) < need[n]: k = n; break
	if k == "" or p.money < Data.BUILDINGS[k].cost: return
	var ctr := home; var rmin := 20.0
	if k == "depot":
		for d in w.dumps: if d.left > 20 and d.p.distance_to(home) < 80.0 and (have.get("depot", 0) == 0 or d.p.distance_to(home) > 45.0): ctr = d.p; rmin = 16.0; break
	if k == "tower": ctr = home + (enemy - home).normalized().rotated(randf_range(-0.9, 0.9)) * 34.0; rmin = 0.0
	if k == "yard":
		var sh := w.land.cell_mid(w.land.free_cell(w.land.cell(home), w.land.sea)); if sh.distance_to(home) > 115.0: yard_fail = 9; return
		ctr = sh; rmin = 6.0; yard_fail += 1
	var yaw := build_yaw
	if k == "trench" or k == "bunker":
		var d := (enemy - home).normalized().rotated(randf_range(-0.7, 0.7)); ctr = home + d * 44.0; rmin = 0.0; yaw = atan2(-d.x, -d.y)
	for i in (26 if k != "yard" else 60):
		var a := randf() * TAU; var q := ctr + Vector2(cos(a), sin(a)) * (rmin + i * (1.1 if k != "yard" else 0.4))
		if w.near(q, Data.BUILDINGS[k].size.length() * 0.5 + 4.5).any(func(e): return e.is_b): continue   # leave room to drive
		if w.can_place(k, q, yaw, p.id):
			if w.place(k, q, yaw, idle[0]): return

func _train() -> void:
	var trucks := mine("truck").size(); var diggers := mine("digger").size(); var reserve := 0
	if not w.has(p.id, "factory"): reserve = 1500 if w.has(p.id, "barracks") else 600
	for b in mine():
		if not (b is Building) or not b.done or b.queue.size() > 0: continue
		match b.kind:
			"hq": if diggers < 2 + int(w.time > 300): w.train(b, "digger"); diggers += 1
			"depot": if trucks < 5 + int(w.time > 240) * 2: w.train(b, "truck"); trucks += 1
			"barracks":
				if p.money > 300 + reserve and p.units < cap() + (900 if army().size() > 26 else 0):
					var k := "rifle"; var x := randf()
					if x < 0.35: k = "rpg"
					elif x < 0.6 and w.has(p.id, "dronepost") and mine("droneop").size() < 3 + diff: k = "droneop"
					w.train(b, k)
			"factory": if p.money > 700: if p.units < cap(): var z := randf(); w.train(b, "tank" if z < 0.48 else ("gun" if z < 0.7 else ("arty" if z < 0.88 else "aa")))
			"airfield": if p.money > 2400 and mine("heli").size() + mine("jet").size() < 2 + diff * 2: w.train(b, "heli" if randf() < 0.55 else "jet")
			"yard": if p.money > 1800 and mine("boat").size() + mine("ship").size() < 2 + diff: w.train(b, "boat" if randf() < 0.6 or p.money < 3200 else "ship")

func cap() -> int: return [50, 80, 120, 150][diff]
func army() -> Array[Unit]:
	var o: Array[Unit] = []
	for e in w.ents: if e is Unit and e.team == p.id and e.kind != "jet" and (not e.weap.is_empty() or e.kind == "droneop"): o.append(e)
	return o

func _towns() -> void:
	if int(w.time) % 12 != 0: return
	for tn in w.towns:
		if tn.owner < 8 and not w.foe(p.id, tn.owner): continue
		var near_us: bool = tn.p.distance_to(home) < tn.p.distance_to(enemy)
		if not near_us and w.time < 330: continue
		var squad := []
		for u in army(): if u.kind == "rifle" and u.order == "idle" and not attackers.has(u) and u.inside == null: squad.append(u)
		if squad.size() >= 3: w.order_move(squad.slice(0, 4), tn.p, true); return

## Riflemen and rocket teams with nothing to do hold the trenches, bunkers and the houses of our towns.
func _shelter() -> void:
	if diff == 0 or int(w.time) % 5 != 0: return
	var men := army().filter(func(u): return u.kind in ["rifle", "rpg"] and u.order == "idle" and u.inside == null and not attackers.has(u)); if men.is_empty(): return
	var kept := 0; for u in army(): kept += int(u.inside != null)
	if kept >= [0, 12, 18, 24][diff]: return
	for e in w.ents:
		if not e.is_b or not Shelter.may_enter(w, e, p.id): continue
		if e.civ:
			if e.p2.distance_to(home) > 130.0 or not w.towns.any(func(t): return t.owner == p.id and t.p.distance_to(e.p2) < 26.0) or Shelter.people(e).size() >= 3: continue
		elif e.team != p.id: continue
		if Shelter.places(w, e) < 1: continue
		var l := men.filter(func(u): return u.p2.distance_to(e.p2) < 60.0); if l.is_empty(): continue
		l.sort_custom(func(a, b): return a.p2.distance_squared_to(e.p2) < b.p2.distance_squared_to(e.p2)); Shelter.send(w, l.slice(0, mini(4, Shelter.places(w, e))), e); return

func _army() -> void:
	attackers = attackers.filter(func(u): return is_instance_valid(u) and not u.dead)
	var free: Array[Unit] = []; var hurt: Ent = null
	for u in army(): if not attackers.has(u) and u.order == "idle" and u.inside == null: free.append(u)
	for e in w.ents: if e.team == p.id and (e.is_b or e.kind == "truck") and w.time - e.last_hit < 3.0: hurt = e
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
		if e.is_b and w.foe(p.id, e.team):
			var d := e.p2.distance_to(c) * randf_range(0.8, 1.2); if d < bd: bd = d; best = e.p2
	return best

func _advance(list: Array) -> void:
	var c := Vector2.ZERO
	for u in list: c += u.p2
	c /= list.size(); var to := goal - c; var stop := goal - to.normalized() * minf(26.0, to.length() * 0.5)
	if to.length() > 110.0: stop = c + to.normalized() * 75.0; stop = w.land.cell_mid(w.land.free_cell(w.land.cell(stop)))
	w.order_move(list, stop, true)

func _jets() -> void:
	var l := mine("jet").filter(func(j): return j.parked and j.ammo and j.order == "idle"); if l.is_empty(): return
	var best: Ent = null; var bs := 0.0
	for e in w.ents:
		if not w.foe(p.id, e.team) or e.armor == "drone" or not w.land.visible_to(p.id, e.p2) or not l[0].can_hit(e): continue
		var s: float = e.data.cost * Data.ARMOR.rocket[e.armor] * randf_range(0.7, 1.0); if s > bs: bs = s; best = e
	if best and bs > 350.0: l[0].give("attack", Vector2.INF, best)

func _powers() -> void:
	_jets()
	for n in ["strike", "swarm", "drop"]: if not p.powers.has(n) and p.buy(n): break
	for n in p.powers:
		if p.powers[n] > 0.0: continue
		if n == "drop": w.use_power(p.id, n, home + (enemy - home).normalized() * 22.0); continue
		var best := Vector2.INF; var bs := 1500.0
		for e in w.ents:
			if not w.foe(p.id, e.team) or e.armor == "drone" or e.armor == "air" or not w.land.visible_to(p.id, e.p2): continue
			var s := 0.0
			for o in w.near(e.p2, 11.0): if o.team == e.team: s += o.data.cost / float(o.data.get("count", 1))
			if s > bs: bs = s; best = e.p2
		if best != Vector2.INF: w.use_power(p.id, n, best); return
