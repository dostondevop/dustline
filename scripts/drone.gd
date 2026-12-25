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
	lit = world.dark > 0.3; init_ent(world, "drone", t, Vector2(p.x, p.z)); position = p; vel = Vector3(0, 5, 0)
	if tg: var d := tg.position - p; yaw = atan2(-d.x, -d.z)
	set_lod(0)

func mid() -> Vector3: return position
func puppet_tick(dt: float) -> void:
	age += dt; life -= dt
	if not is_instance_valid(op): op = null
	if pilot and team == w.me:                               # our own drone answers at once; the host only corrects it
		_steer(dt); var e := Vector3(net_p.x, net_y, net_p.y) - position; position += e * (0.04 if e.length() < 9.0 else 0.4); p2 = Vector2(position.x, position.z); rotation = Vector3(tilt * 0.6, yaw, 0); return
	var o := position; p2 = p2.move_toward(net_p, net_v * dt); position = Vector3(p2.x, lerpf(position.y, net_y, 1.0 - exp(-dt * 12.0)), p2.y); vel = (position - o) / dt; yaw = lerp_angle(yaw, net_yaw, 0.35)
	rotation = Vector3(clampf(-vel.length() * 0.018 + vel.y * 0.02, -0.7, 0.3), yaw, 0)

func _steer(dt: float) -> void:
	var f := Basis.from_euler(Vector3(tilt, yaw, 0)) * Vector3.FORWARD; var want := f * lerpf(9.0, 34.0, throttle)
	if signal_q() <= 0.02: want = Vector3(vel.x, -9, vel.z)
	vel = vel.lerp(want, 1.0 - exp(-dt * 3.2)); position += vel * dt

func steer(m: Vector2) -> void:
	yaw -= m.x * 0.0022; tilt = clampf(tilt - m.y * 0.0022, -1.45, 0.9)

func signal_q() -> float:
	if not is_instance_valid(op) or op.dead: return clampf(1.0 - age / 60.0, 0.0, 0.7)
	var d := position.distance_to(op.position); return clampf(1.15 - d / (190.0 if w.land.season != "autumn" else 135.0) - (0.12 if position.y - w.land.ground(p2.x, p2.y) < 2.0 else 0.0), 0.0, 1.0)

func tick(dt: float) -> void:
	age += dt; life -= dt
	if not is_instance_valid(op): op = null
	var g := w.land.ground(p2.x, p2.y); var want: Vector3
	if pilot: _steer(dt)
	else:
		if target == null or not is_instance_valid(target) or target.dead:
			target = null
			for e in w.foes_near(team, p2, 45.0, 1):
				if e.armor != "drone" and e.armor != "air": target = e; break
			if target == null: want = Vector3(0, -6, 0) if age > 2.0 else Vector3.ZERO
		if target:
			var to := target.mid() - position; var h := Vector2(to.x, to.z).length()
			if h > 15.0: want = Vector3(to.x, 0, to.z).normalized() * Data.DRONE.speed + Vector3(0, clampf(g + 12.0 - position.y, -6, 6), 0)
			else: want = to.normalized() * Data.DRONE.speed * 1.15
	if not pilot: vel = vel.lerp(want, 1.0 - exp(-dt * 11.0)); position += vel * dt
	p2 = Vector2(position.x, position.z)
	if maxf(absf(p2.x), absf(p2.y)) > Terrain.HALF + 15.0: life = minf(life, 0.0)
	if not pilot and vel.length() > 1: yaw = lerp_angle(yaw, atan2(-vel.x, -vel.z), dt * 6.0)
	rotation = Vector3(tilt * 0.6 if pilot else clampf(-vel.length() * 0.018 + vel.y * 0.02, -0.7, 0.3), yaw, 0)
	if life <= 0.0 or position.y < w.land.height(p2.x, p2.y) + 0.35: burst_now(); return
	for e: Ent in w.near(p2, 16.0):
		if e == self or e.dead or e == op or e.armor == "drone" or (e is Air and e.parked): continue
		if e.is_b:
			var l := (p2 - e.p2).rotated(e.rotation.y).abs()
			if not pilot and e != target and position.y < e.position.y + e.height_top() + 3.0 and vel.dot(e.position - position) > 0.0 and (target == null or target.p2.distance_to(p2) > 16.0): vel.y = maxf(vel.y, 13.0)     # climb over it
			if l.x < e.data.size.x * 0.5 and l.y < e.data.size.y * 0.5 and position.y < e.position.y + e.height_top() * e.body.scale.y: burst_now(e); return
		elif w.foe(team, e.team) and position.distance_to(e.mid()) < e.r * 0.75 + 0.9: burst_now(e); return
	if pilot:
		for t in w.land.trees_near(p2, 0.45): if position.y < w.land.ground(p2.x, p2.y) + 6.0: burst_now(); return

func burst_now(e: Ent = null) -> void:
	if dead: return
	if e == null:                                           # a near miss right beside the hull still counts
		for x: Ent in w.near(p2, 3.0): if x is Unit and w.foe(team, x.team) and position.distance_to(x.mid()) < x.r + 1.3: e = x; break
	dead = true
	if e: w.hurt(e, Data.DRONE.dmg, Data.DRONE.type, team, op, e.p2 - p2, true)     # drones dive on the roof
	w.blast(position, Data.DRONE.splash, 90.0, "blast", team, op, 1.5, e); w.gone(self)
