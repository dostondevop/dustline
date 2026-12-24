class_name Unit
extends Ent
var order := "idle"            # idle move amove attack build repair gather salvage
var dest := Vector2.ZERO
var path := PackedVector2Array()
var pi := 0
var want_path := false
var speed := 0.0
var arrived := true
var stuck := 0.0
var squad := 0
var job: Variant = null        # building, dump, wreck
var inf := false
var up := Vector3.UP
var pitch := 0.0
var pitch_v := 0.0
var bank := 0.0
var bank_v := 0.0
var roll_n := 0.0
var run_n := 0.0
var crouch := 0.0
var track_d := 0.0
var load_n := 0
var act_t := 0.0
var phase := ""
var drone_cd := 4.0
var auto_drone := true
var drone: Drone
var boom := 0.0

func setup(world: World, k: String, t: int, p: Vector2, yaw := 0.0) -> void:
	data = Data.UNITS[k]; hp = data.hp; maxhp = hp; armor = data.armor; r = data.r; sight = data.sight; inf = data.has("inf")
	if data.has("weapon"): weap = Data.WEAPONS[data.weapon]
	init_ent(world, k, t, p); rotation.y = yaw; dest = p

func fwd() -> Vector2: return Vector2(-sin(rotation.y), -cos(rotation.y))

func go(p: Vector2) -> void:
	dest = p; want_path = true; arrived = false; stuck = 0.0

func halt() -> void:
	path.clear(); arrived = true; want_path = false; dest = p2

func give(o: String, p := Vector2.INF, j: Variant = null) -> void:
	order = o; job = j; forced = false; phase = ""; act_t = 0.0
	if o == "attack": target = j; forced = true
	elif o != "idle": target = null if o == "move" else target
	if o == "idle": halt()
	elif p != Vector2.INF: go(p)

func tick(dt: float) -> void:
	if not is_instance_valid(drone): drone = null
	scan -= dt
	match order:
		"attack":
			if not can_hit(target): give("idle")
			elif in_range(target) and (turret == null or arrived or gap_to(target) < weap.range * 0.85):
				if not arrived: halt()
			elif arrived or scan <= 0.0:
				if gap_to(target) < weap.get("min", 0.0): go(p2 + (p2 - target.p2).normalized() * 20.0)
				elif not in_range(target): go(target.p2)
		"build", "repair": _work(dt)
		"gather": _gather(dt)
		"salvage": _salvage(dt)
		"move": if arrived: order = "idle"
		"amove":
			if target == null and arrived:
				if p2.distance_to(job) < 9.0: order = "idle"
				else: go(job)
			elif target and in_range(target) and not arrived: halt()
	if scan <= 0.0:
		scan = 0.35 + randf() * 0.15
		if not weap.is_empty() and not forced and (target == null or not in_range(target) or (target.armor != "drone" and randf() < 0.3)):
			var t := find_target(weap.range)
			if t: target = t
		if kind == "truck" and order == "idle": w.send_truck(self)
	if kind == "droneop": _operator(dt)
	var moving := _move(dt)
	var fighting := false
	if turret or not moving: fighting = fight(dt)
	else: cool -= dt
	_pose(dt, moving, fighting)

func _operator(dt: float) -> void:
	drone_cd -= dt
	if not is_instance_valid(drone) or drone.dead: drone = null
	if drone_cd <= 0.0 and auto_drone and drone == null and scan > 0.33:
		var best: Ent = null; var bs := 0.0
		for e: Ent in w.near(p2, Data.DRONE.range):
			if e.team == team or e.team == 2 or e.armor == "drone" or not w.land.visible_to(team, e.p2): continue
			var s: float = 0.15 if e.armor == "infantry" else (e.data.get("cost", 300) / 1000.0 + (0.4 if not e.is_b else 0.0))
			if s > bs: bs = s; best = e
		if best and bs > 0.2: launch(best)

func launch(t: Ent) -> Drone:
	drone_cd = Data.DRONE.reload; drone = w.spawn_drone(team, position + Vector3(0, 1.6, 0) - basis.z * 1.5, t, self); w.snd("drone", p2); return drone

func _work(dt: float) -> void:
	var b: Building = job if is_instance_valid(job) else null
	if b == null or b.dead or (order == "build" and b.done) or (order == "repair" and b.done and b.hp >= b.maxhp):
		give("idle")
		for e: Ent in w.near(p2, 45.0):                       # carry on with the next site
			if e is Building and e.team == team and not e.done: give("build", e.edge(p2), e); return
		return
	if gap_box(b) > 5.0:
		if arrived: act_t += dt; if act_t > 0.5: act_t = 0.0; go(b.edge(p2))
		return
	if not arrived: halt()
	var to := b.p2 - p2; turret.rotation.y = rotate_toward(turret.rotation.y, wrapf(atan2(-to.x, -to.y) - rotation.y, -PI, PI), dt * 1.5)
	barrel.rotation.x = sin(w.time * 1.7) * 0.25 - 0.05
	if not b.done: b.build(dt)
	elif w.players[team].pay(b.data.cost * 0.25 * dt / 20.0): b.hp = minf(b.maxhp, b.hp + b.maxhp * dt / 20.0)
	if randf() < dt * 5.0: w.fx.puff(position + Vector3(to.x, 0, to.y).normalized() * 4.0 + w.fx.rnd(1.0), Vector3(0, 1.2, 0), 0.6, 2.2, 1.2, Color(w.fx.dust, 0.4))

func gap_box(b: Building) -> float:
	var l := (p2 - b.p2).rotated(b.rotation.y).abs() - Vector2(b.data.size) * 0.5
	return Vector2(maxf(l.x, 0), maxf(l.y, 0)).length() - r

func _gather(dt: float) -> void:
	if job == null or (phase == "" and job.left <= 0):
		w.send_truck(self); return
	match phase:
		"":
			if p2.distance_to(job.p) < 9.5:
				if not arrived: halt()
				act_t += dt
				if act_t > 1.3: act_t = 0.0; load_n += 1; w.take_box(job)
				if load_n >= Data.LOAD_BOXES or job.left <= 0: phase = "home"; act_t = 0.0; _home()
			elif arrived: act_t += dt; if act_t > 0.8: act_t = 0.0; go(job.p + (p2 - job.p).normalized() * 7.0)
		"home":
			var d: Building = w.best_depot(team, p2)
			if d == null: act_t += dt; if act_t > 3.0: act_t = 0.0; return
			if d == null: return
			if gap_box(d) < 4.5:
				if not arrived: halt()
				act_t += dt
				if act_t > 0.6:
					act_t = 0.0; load_n -= 1; w.players[team].earn(Data.BOX_VALUE)
					if load_n <= 0: load_n = 0; phase = ""; w.send_truck(self)
			elif arrived: act_t += dt; if act_t > 0.8: act_t = 0.0; _home()

func _home() -> void:
	var d: Building = w.best_depot(team, p2)
	if d: go(d.edge(p2))

func _salvage(dt: float) -> void:
	if job == null or not w.wrecks.has(job): give("idle"); return
	if p2.distance_to(job.p) > 6.5:
		if arrived: act_t += dt; if act_t > 0.5: act_t = 0.0; go(job.p)
		return
	if not arrived: halt()
	act_t += dt; barrel.rotation.x = sin(w.time * 2.0) * 0.25
	if act_t > 3.0: w.players[team].earn(job.value); if team == 0: w.say("+$%d from the wreck" % job.value, p2, false)
	if act_t > 3.0: w.drop_wreck(job); give("idle")

func _move(dt: float) -> bool:
	if want_path and w.paths_left > 0:
		w.paths_left -= 1; want_path = false; path = w.land.path(p2, dest); pi = 0
		if path.is_empty(): arrived = true
	var maxs: float = data.speed; var tgt := 0.0; var moving := false
	if pi < path.size():
		moving = true
		var wp := path[pi]; var to := wp - p2; var d := to.length(); var last := pi == path.size() - 1
		if d < (0.5 if last else maxf(1.0, r * 0.7)):
			pi += 1
			if last: path.clear(); arrived = true; moving = false
		else:
			var yaw := atan2(-to.x, -to.y); var err := angle_difference(rotation.y, yaw)
			rotation.y += clampf(err, -data.turn * dt, data.turn * dt)
			var al := cos(err)
			tgt = maxs * (clampf(al, 0.25, 1.0) if inf else (clampf((al - 0.35) / 0.6, 0.0, 1.0)))
			if last: tgt = minf(tgt, maxf(d * 1.8, 1.0))
			if not inf and absf(err) > 0.5 and d < 4.0 and tgt < 0.5: tgt = 1.2
			if w.wet(p2): tgt *= 0.55
	elif arrived and not want_path: arrived = true
	var old := speed; speed = move_toward(speed, tgt, maxs * (4.0 if inf else (0.9 if tgt > speed else 2.0)) * dt)
	pitch_v += (speed - old) * 0.108
	var np := p2 + fwd() * speed * dt; var push := Vector2.ZERO
	for e: Ent in w.near(p2, r + 3.6):
		if e == self or e.is_b or e.armor == "drone": continue
		var dv := p2 - e.p2; var dd := dv.length(); var mn := r + e.r
		if dd < mn:
			if inf and not e.inf and e.team != team and absf(e.speed) > 3.0 and e.armor == "heavy" and dd < e.r * 0.8: w.hurt(self, 999.0, "blast", e.team, e, dv); return false
			if dd < 0.05: dv = Vector2(randf() - 0.5, randf() - 0.5); dd = maxf(dv.length(), 0.01)
			var share := 0.5 if inf == e.inf else (1.0 if inf else 0.0)
			if arrived and not e.arrived: share *= 1.5
			push += dv / dd * (mn - dd) * share
	np += push.limit_length(maxs * 1.2 * dt)
	if np != p2:
		if w.land.nav.is_point_solid(w.land.cell(np)) and not w.land.nav.is_point_solid(w.land.cell(p2)):
			var a := Vector2(np.x, p2.y); var b := Vector2(p2.x, np.y)
			if not w.land.nav.is_point_solid(w.land.cell(a)): np = a
			elif not w.land.nav.is_point_solid(w.land.cell(b)): np = b
			else: np = p2
		if moving and np.distance_to(p2) < tgt * dt * 0.3 + 0.004:
			stuck += dt
			if stuck > 0.9:
				stuck = 0.0
				if p2.distance_to(dest) < 5.0 + r * 1.5: path.clear(); arrived = true
				else: want_path = true
		else: stuck = maxf(0.0, stuck - dt * 0.5)
		track_d += np.distance_to(p2); p2 = np
	return moving

func _pose(dt: float, moving: bool, fighting: bool) -> void:
	var y := w.land.height(p2.x, p2.y)
	position = Vector3(p2.x, maxf(y, position.y - 12.0 * dt), p2.y)
	if inf:
		roll_n += speed * dt * 2.1; run_n = move_toward(run_n, clampf(speed / 3.0, 0, 1), dt * 5.0); crouch = move_toward(crouch, 1.0 if (fighting and not moving) or (kind == "droneop" and drone) else 0.0, dt * 3.5)
		if track_d > 3.0: track_d = 0.0; if randf() < 0.3: w.fx.puff(position, Vector3(0, 0.4, 0), 0.2, 0.9, 0.8, Color(w.fx.dust, 0.25))
		return
	# vehicles lean on the ground under them and rock on springs
	up = up.lerp(w.land.normal(p2.x, p2.y, r * 0.75), 1.0 - exp(-dt * 7.0)).normalized()
	dt = minf(dt, 0.04); pitch_v += (-pitch * 70.0 - pitch_v * 6.0) * dt; pitch += pitch_v * dt; bank_v += (-bank * 60.0 - bank_v * 5.0) * dt; bank += bank_v * dt
	var l := up * Basis(Vector3.UP, rotation.y)
	body.rotation = Vector3(atan2(l.z, l.y) + clampf(pitch, -0.2, 0.2), 0, -atan2(l.x, l.y) + clampf(bank, -0.2, 0.2))
	roll_n += speed * dt / 0.42
	if track_d > 1.5:
		track_d = 0.0
		if w.eye(p2):
			var side := fwd().orthogonal() * (1.4 if armor == "heavy" or kind == "arty" else 0.95)
			for s in [-1.0, 1.0]: w.land.paint(p2 + side * s, 0.75, 0, 0.30 if armor == "heavy" else 0.18)
			if speed > 2.0 and not w.land.on_bridge(p2.x, p2.y):
				if w.wet(p2):
					for i in 3: w.fx.puff(position + w.fx.rnd(1.2), Vector3(0, 2.5, 0) + w.fx.rnd(1.5), 0.4, 1.6, 0.7, Color(0.8, 0.88, 0.9, 0.5), 0, -7.0)
				else: for s in [-1.0, 1.0]: w.fx.puff(position - Vector3(fwd().x, 0, fwd().y) * r * 0.9 + Vector3(side.x * s, 0.2, side.y * s), Vector3(-fwd().x, 0.7, -fwd().y), 0.6, 2.8, randf_range(1.3, 2.4), Color(w.fx.dust, 0.34))
		if speed > 2.0:
			for t in w.land.trees_near(p2 + fwd() * r * 0.6, r * 0.75): w.fell(t, Vector3(fwd().x, 0, fwd().y))
	if hp < maxhp * 0.4 and randf() < dt * 7.0 and w.eye(p2): w.fx.puff(position + Vector3(0, 1.6, 0) + w.fx.rnd(0.4), Vector3(0.4, 1.8, 0), 0.4, 2.4, 2.2, Color(0.13, 0.12, 0.12, 0.6), 0, 0.2)

func _process(_dt: float) -> void:
	if dead or not visible or lod > 0 and not inf: return
	hull.set_instance_shader_parameter("roll", roll_n)
	if inf: hull.set_instance_shader_parameter("pose", Vector4(run_n, crouch, 0, 0))

## Shove from an explosion.
func rock(from: Vector2, f: float) -> void:
	if inf: return
	var d := (p2 - from).normalized().rotated(rotation.y); pitch_v += d.y * f * (0.5 if armor == "heavy" else 1.2); bank_v -= d.x * f * (0.5 if armor == "heavy" else 1.2)
