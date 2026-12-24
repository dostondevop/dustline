class_name Drone
extends Ent
## FPV bomb. Flies itself to a target, or the player flies it.
var vel := Vector3.ZERO
var pilot := false
var op: Unit
var life := 45.0
var yaw := 0.0
var tilt := -0.1
var throttle := 0.6
var age := 0.0

func setup(world: World, t: int, p: Vector3, tg: Ent, o: Unit) -> void:
	data = {"name": "FPV drone", "cost": 100}; hp = Data.DRONE.hp; maxhp = hp; armor = "drone"; r = 0.7; sight = 34.0; kind = "drone"; op = o; target = tg
	init_ent(world, "drone", t, Vector2(p.x, p.z)); position = p; vel = Vector3(0, 5, 0)
	if tg: var d := tg.position - p; yaw = atan2(-d.x, -d.z)
	set_lod(0)

func mid() -> Vector3: return position

func steer(m: Vector2) -> void:
	yaw -= m.x * 0.0022; tilt = clampf(tilt - m.y * 0.0022, -1.45, 0.9)

func signal_q() -> float:
	if not is_instance_valid(op) or op.dead: return clampf(1.0 - age / 60.0, 0.0, 0.7)
	var d := position.distance_to(op.position); return clampf(1.15 - d / 190.0 - (0.12 if position.y - w.land.ground(p2.x, p2.y) < 2.0 else 0.0), 0.0, 1.0)

func tick(dt: float) -> void:
	age += dt; life -= dt
	if not is_instance_valid(op): op = null
	var g := w.land.ground(p2.x, p2.y); var want: Vector3
	if pilot:
		var f := Basis.from_euler(Vector3(tilt, yaw, 0)) * Vector3.FORWARD; want = f * lerpf(9.0, 34.0, throttle)
		if signal_q() <= 0.02: want = Vector3(vel.x, -9, vel.z)
	else:
		if target == null or not is_instance_valid(target) or target.dead:
			target = null
			for e: Ent in w.near(p2, 45.0):
				if e.team != team and e.team != 2 and e.armor != "drone" and w.land.visible_to(team, e.p2): target = e; break
			if target == null: want = Vector3(0, -6, 0) if age > 2.0 else Vector3.ZERO
		if target:
			var to := target.mid() - position; var h := Vector2(to.x, to.z).length()
			if h > 15.0: want = Vector3(to.x, 0, to.z).normalized() * Data.DRONE.speed + Vector3(0, clampf(g + 12.0 - position.y, -6, 6), 0)
			else: want = to.normalized() * Data.DRONE.speed * 1.15
	vel = vel.lerp(want, 1.0 - exp(-dt * (3.2 if pilot else 11.0)))
	position += vel * dt; p2 = Vector2(position.x, position.z)
	if maxf(absf(p2.x), absf(p2.y)) > 175.0: life = minf(life, 0.0)
	if not pilot and vel.length() > 1: yaw = lerp_angle(yaw, atan2(-vel.x, -vel.z), dt * 6.0)
	rotation = Vector3(tilt * 0.6 if pilot else clampf(-vel.length() * 0.018 + vel.y * 0.02, -0.7, 0.3), yaw, 0)
	if life <= 0.0 or position.y < w.land.height(p2.x, p2.y) + 0.35: burst_now(); return
	for e: Ent in w.near(p2, 16.0):
		if e == self or e.dead or e == op or e.armor == "drone": continue
		if e.is_b:
			var l := (p2 - e.p2).rotated(e.rotation.y).abs()
			if l.x < e.data.size.x * 0.5 and l.y < e.data.size.y * 0.5 and position.y < e.position.y + e.height_top() * e.body.scale.y: burst_now(e); return
		elif e.team != team and position.distance_to(e.mid()) < e.r * 0.75 + 0.9: burst_now(e); return
	if pilot:
		for t in w.land.trees_near(p2, 0.45): if position.y < w.land.ground(p2.x, p2.y) + 6.0: burst_now(); return

func burst_now(e: Ent = null) -> void:
	if dead: return
	if e == null:                                           # a near miss right beside the hull still counts
		for x: Ent in w.near(p2, 3.0): if x is Unit and x.team != team and position.distance_to(x.mid()) < x.r + 1.3: e = x; break
	dead = true
	if e: w.hurt(e, Data.DRONE.dmg, Data.DRONE.type, team, op, e.p2 - p2)
	w.blast(position, Data.DRONE.splash, 90.0, "blast", team, op, 1.5, e); w.gone(self)
