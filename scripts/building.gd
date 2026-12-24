class_name Building
extends Ent
var done := false
var prog := 0.0
var queue: Array[String] = []
var qt := 0.0
var rally := Vector2.INF
var civ := false
var known := false
var smoke_t := 0.0
var holds: Array = []           # soldiers inside

func setup(world: World, k: String, t: int, p: Vector2, yaw := 0.0, ready := false) -> void:
	is_b = true; armor = "building"; civ = not Data.BUILDINGS.has(k)
	if civ:
		var big := k.begins_with("block"); var wk := k.begins_with("works"); data = {"name": ["Warehouse", "Factory hall", "Fuel tanks", "Works office"][int(k.right(1))] if wk else ("Apartments" if big else "House"), "cost": 0, "size": Maps.house_size(k), "power": 0, "sight": 0.0, "hp": 1900.0 if big else ((500.0 if k == "works2" else 1500.0) if wk else 700.0)}
	else: data = Data.BUILDINGS[k]
	maxhp = data.hp; hp = maxhp; sight = data.sight; r = data.size.length() * 0.36
	init_ent(world, k, t, p); rotation.y = yaw; position.y = w.land.ground(p.x, p.y) - 0.1
	if data.has("open"):
		if ready: finish()
		else: hp = maxhp * 0.1; body.scale.y = 0.06
		return
	w.land.block_rect(p, data.size, yaw, true, 0.6 if civ else 0.8)
	var sb := StaticBody3D.new(); sb.collision_layer = 1; sb.collision_mask = 0; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(data.size.x * 0.9, 3.4, data.size.y * 0.9); cs.shape = bx; cs.position.y = 1.7; sb.add_child(cs); add_child(sb)
	if ready: finish()
	else: hp = maxhp * 0.1; body.scale.y = 0.06

func every() -> int: return 30 if civ else (1 if target else 4)
func puppet_tick(dt: float) -> void:
	if civ: return
	if not is_instance_valid(target): target = null
	if target and turret: aim_gun(dt)
	if not done: body.scale.y = clampf(0.06 + prog * 0.94, 0.06, 1.0)
	elif not queue.is_empty(): qt = minf(qt + dt * w.players[team].rate(), Data.UNITS[queue[0]].time)
	_smoke(dt)

func edge(from: Vector2) -> Vector2:
	var l := (from - p2).rotated(rotation.y); var h := Vector2(data.size) * 0.5 + Vector2(3.4, 3.4)
	var k := maxf(absf(l.x) / h.x, absf(l.y) / h.y)
	return p2 + (l / maxf(k, 0.01)).rotated(-rotation.y)

func build(dt: float) -> void:
	var a: float = dt / data.time; prog += a; hp = minf(maxhp, hp + maxhp * 0.9 * a); body.scale.y = clampf(0.06 + prog * 0.94, 0.06, 1.0)
	if prog >= 1.0 and not done: finish(); w.ev(["done", id]); w.ring_bell(team, "ready"); w.say(team, "%s finished" % data.name, p2)

func finish() -> void:
	done = true; prog = 1.0; body.scale.y = 1.0
	if data.has("weapon"): weap = Data.WEAPONS[data.weapon]
	if data.has("open"): w.land.dig(p2, data.size, rotation.y)
	if not civ: w.players[team].recount(w)

func height_top() -> float: return {"hq": 8.0, "airfield": 5.0, "sam": 4.0, "yard": 7.0, "factory": 7.0, "tower": 7.0, "dronepost": 5.0, "trench": 0.9, "bunker": 3.4}.get(kind, 5.0) if not civ else {"b": 14.0, "w": 8.0}.get(kind[0], 6.0)

func tick(dt: float) -> void:
	if civ:
		return
	if not done: return
	var pl: P = w.players[team]
	if data.has("weapon"):
		scan -= dt
		if pl.rate() < 1.0: target = null                    # no power, no turrets
		elif scan <= 0.0:
			scan = 0.4
			if target == null or (target.armor != "drone" and target.armor != "air"): var t := find_target(weap.range); if t: target = t
		fight(dt)
	if not queue.is_empty():
		var u: Dictionary = Data.UNITS[queue[0]]; qt += dt * pl.rate()
		if qt >= u.time: qt = 0.0; var k: String = queue.pop_front(); w.deploy(self, k)
	_smoke(dt)

func _smoke(dt: float) -> void:
	if done and hp < maxhp * 0.5:
		smoke_t -= dt
		if smoke_t < 0.0 and w.eye(p2):
			smoke_t = 0.16; var q := position + Vector3(sin(id * 1.7) * data.size.x * 0.25, 3.0, cos(id * 2.3) * data.size.y * 0.25)
			w.fx.puff(q, Vector3(0.6, 3.0, 0.2), 0.8, 4.2, 3.2, Color(0.12, 0.11, 0.11, 0.65), 0, 0.2)
			if hp < maxhp * 0.3: w.fx.puff(q, Vector3(0, 2.2, 0), 0.9, 0.5, 0.6, Color(1.0, 0.42, 0.1, 0.9), 3.0)
