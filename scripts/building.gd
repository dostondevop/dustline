class_name Building
extends Ent
var done := false
var crew: Array = []             # stretcher teams of a medical tent
var crew_t := 0.0
var van: Unit                    # its ambulance
var van_t := 0.0
var prog := 0.0
var queue: Array[String] = []
var qt := 0.0
var rally := Vector2.INF
var civ := false
var known := false
var smoke_t := 0.0
var cap := 0.0                 # how far somebody is with taking it over
var cap_t := -9.0
var cap_by := 0
var charge := 0.0              # superweapon: seconds loaded
var pay_t := 0.0
var mines_left := 0
var cut := false               # trench: the ground is open
var ja := Vector2.ZERO         # its two ends, where it meets others
var jb := Vector2.ZERO
var links := []
var look_key := ""
var lay_at := Vector2.INF
var dig_mesh := []

func setup(world: World, k: String, t: int, p: Vector2, yaw := 0.0, ready := false) -> void:
	is_b = true; armor = "building"; civ = not Data.BUILDINGS.has(k)
	if civ:
		var big := k.begins_with("block"); var wk := k.begins_with("works"); data = {"name": ["Warehouse", "Factory hall", "Fuel tanks", "Works office"][int(k.right(1))] if wk else ("Apartments" if big else "House"), "cost": 0, "size": Maps.house_size(k), "power": 0, "sight": 0.0, "hp": 1900.0 if big else ((500.0 if k == "works2" else 1500.0) if wk else 700.0)}
	else: data = world.players[t].eff(k); if data.is_empty(): data = Data.BUILDINGS[k]
	maxhp = data.hp; hp = maxhp; sight = data.sight; r = data.size.length() * 0.36
	mdl = Models.look_of(k, world.players[t].d.of) if t < 8 else k
	init_ent(world, k, t, p); rotation.y = yaw; position.y = w.land.ground(p.x, p.y) - 0.1
	if data.has("dig") and not w.headless: hull.material_override = Art.drape; hull.visible = false
	if data.has("open"):
		if ready: finish()
		else: hp = maxhp * 0.1; body.scale.y = 0.06
		return
	if not civ: w.land.level(p, data.size, yaw)
	w.land.block_rect(p, data.size, yaw, true, 0.6 if civ else 0.8)
	if not civ: w.land.pave(p, data.size, yaw)
	var sb := StaticBody3D.new(); sb.collision_layer = 1; sb.collision_mask = 0; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); var tall := 3.4 if not data.has("low") else 1.0; bx.size = Vector3(data.size.x * 0.9, tall, data.size.y * 0.9); cs.shape = bx; cs.position.y = tall * 0.5; sb.add_child(cs); add_child(sb)
	if ready: finish()
	else: hp = maxhp * 0.1; body.scale.y = 0.06

func every() -> int: return 30 if civ else (1 if target or not extra.is_empty() else 4)
func puppet_tick(dt: float) -> void:
	if civ: return
	if not is_instance_valid(target): target = null
	if target and turret: aim_gun(dt)
	if not done: _grow()
	elif not queue.is_empty(): qt = minf(qt + dt * w.players[team].rate(), w.players[team].item(queue[0]).time)
	_smoke(dt)

func edge(from: Vector2) -> Vector2:
	var l := (from - p2).rotated(rotation.y); var h := Vector2(data.size) * 0.5 + Vector2(3.4, 3.4)
	var k := maxf(absf(l.x) / h.x, absf(l.y) / h.y)
	return p2 + (l / maxf(k, 0.01)).rotated(-rotation.y)

func build(dt: float) -> void:
	var a: float = dt / data.time; prog += a; hp = minf(maxhp, hp + maxhp * 0.9 * a); _grow()
	if prog >= 1.0 and not done: finish(); w.ev(["done", id]); w.ring_bell(team, "ready"); w.say(team, "%s finished" % data.name, p2)

func _grow() -> void:
	body.scale.y = clampf(0.06 + prog * 0.94, 0.06, 1.0)
	if not cut and prog > 0.12 and holes(): cut = true; Dig.refresh(w)
func holes() -> bool: return data.has("dig") or data.has("holes")
func set_lod(l: int) -> void:
	super(l); if not dig_mesh.is_empty(): hull.mesh = dig_mesh[lod]

func finish() -> void:
	done = true; prog = 1.0; body.scale.y = 1.0
	if data.has("weapon"): weap = Data.WEAPONS[data.weapon]
	if data.has("pit"): w.land.dig(p2, data.size - Vector2(2.6, 3.0), rotation.y, 0.7)
	if holes(): cut = true; if kind == "sap" and not w.headless: hull.material_override = Art.drape; hull.custom_aabb = AABB(Vector3(-6, -5, -4), Vector3(12, 10, 8))
	mines_left = data.get("mines", 0); w.works_changed(); if data.has("super"): w.announce(self)
	if not civ: w.players[team].recount(w)

func height_top() -> float: return {"hq": 8.0, "airfield": 5.0, "sam": 4.0, "yard": 7.0, "factory": 7.0, "tower": 7.0, "dronepost": 5.0, "trench": 0.7, "comm": 0.5, "bunker": 3.4, "traps": 1.1, "wire": 0.8, "mines": 0.1, "net": 2.6, "pit": 0.8, "sap": 0.6, "nest": 1.4, "medtent": 3.4, "us_hyper": 8.0, "cn_hive": 8.0, "nu_thunder": 6.0, "uz_sun": 11.0, "uz_burj": 11.0, "us_ops": 7.0, "cn_robotics": 9.0, "nu_station": 8.0, "nu_geo": 8.0, "nu_rock": 5.0, "cn_dome": 6.0, "us_shield": 4.0, "us_hub": 6.0, "cn_port": 8.0, "uz_bozor": 8.0, "uz_observatory": 9.0}.get(kind, 5.0) if not civ else {"b": 14.0, "w": 8.0}.get(kind[0], 6.0)

func tick(dt: float) -> void:
	if civ:
		return
	if not done: return
	var pl: P = w.players[team]
	if w.time - cap_t > 2.0: cap = maxf(0.0, cap - dt * 0.2)
	if data.has("mines") or data.has("wire"): _wait_for(dt); return
	if stun > w.time: _smoke(dt); return
	if data.has("income"):
		pay_t += dt * pl.rate()
		if pay_t >= data.income[1]: pay_t = 0.0; pl.earn(data.income[0] + data.get("per_town", 0) * w.towns.filter(func(x): return x.owner == team).size())
	if data.has("super"): charge = minf(charge + dt * (1.0 if pl.rate() >= 1.0 else 0.0), data.super[1])
	if data.has("self_fix"): hp = minf(maxhp, hp + maxhp * dt * 0.004)
	if data.has("teams"): Care.tent(w, self)
	if data.has("weapon"):
		scan -= dt
		if pl.rate() < 1.0: target = null                    # no power, no turrets
		elif scan <= 0.0:
			scan = 0.4
			if target == null or (target.armor != "drone" and target.armor != "air"): var t := find_target(reach()); if t: target = t
		fight(dt)
	if not queue.is_empty():
		var u: Dictionary = pl.item(queue[0]); qt += dt * pl.rate()
		if qt >= u.time:
			qt = 0.0; var k: String = queue.pop_front()
			if k.begins_with("+"): w.learned(self, k.substr(1))
			else: w.deploy(self, k)
	_smoke(dt)

## Mines, demo traps and wire wait for somebody to touch them.
func _wait_for(dt: float) -> void:
	scan -= dt; if scan > 0.0: return
	scan = 0.25; var big: float = data.size.length() * 0.5
	for e in w.near(p2, big + 3.0):
		if not (e is Unit) or e.layer != "" or e.armor == "drone" or not w.foe(team, e.team) or e.hid or e.down > 0.0: continue
		var l: Vector2 = (e.p2 - p2).rotated(rotation.y).abs(); var inside_it: bool = l.x < data.size.x * 0.5 + e.r * 0.5 and l.y < data.size.y * 0.5 + e.r * 0.5
		if data.has("wire"):
			if inside_it and e.armor != "infantry": w.hurt(self, 60.0 if e.armor == "light" else 400.0, "blast", e.team, e)
		else:
			if inside_it and (e.armor != "infantry" or randf() < 0.12) and absf(e.speed) > 0.3:
				mines_left -= 1; w.blast(w.land.pos3(e.p2), 3.6, 230.0, "blast", team, null, 1.1); if mines_left <= 0: w.kill(self, -1, null)
				return

func _smoke(dt: float) -> void:
	if done and hp < maxhp * 0.5:
		smoke_t -= dt
		if smoke_t < 0.0 and w.eye(p2):
			smoke_t = 0.22; var q := position + Vector3(sin(id * 1.7) * data.size.x * 0.25, 3.0, cos(id * 2.3) * data.size.y * 0.25)
			w.fx.burn(q, 1.25, float(hp < maxhp * 0.3), Vector3(cos(id), 0, sin(id)))
