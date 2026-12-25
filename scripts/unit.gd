class_name Unit
extends Ent
var order := "idle"            # idle move amove attack build repair gather salvage
var dest := Vector2.ZERO
var path := PackedVector2Array()
var pi := 0
var want_path := false
var speed := 0.0               # below zero when driving backwards
var back := false              # this order is driven in reverse
var face := INF                # turn the hull this way after arriving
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
var act := []                 # soldiers: the recorded movement we play now, the one before, how far each is
var act_n := ""
var was := []
var at := 0.0
var was_at := 0.0
var melt := 0.0
var alert := 0.0
var kick := 0.0
var calm := 0.0
var track_d := 0.0
var mark_at := Vector2.INF         # where the last rut or footprint ended
var mark_s := Vector2.ZERO
var ticks_road := 0
var on_road := false
var load_n := 0
var act_t := 0.0
var phase := ""
var drone_cd := 4.0
var auto_drone := true
var drone: Drone
var boom := 0.0
var g: AStarGrid2D
var near_t := 0
var was_lit := false
var inside: Ent                  # house, bunker, trench or vehicle this soldier is in
var load_t := -9.0               # somebody wants to get into this helicopter
var run_t := 0.0                 # seconds driven fast without a stop
var still_t := 0.0
var todo: Array = []             # buildings to put up after this one
var air_y := 0.0                 # height above ground under a parachute
var silk: MeshInstance3D
var spot_n := 0
const BLADES := ["us_dozer", "nu_dozer"]      # push with the whole vehicle, no turning arm
var guards: Array[Vector2] = []  # directions with solid cover right beside us
var guard_t := 0.0
var aer := Vector2.ZERO          # how far the aerials lean, a loose spring of its own
var aer_v := Vector2.ZERO
var was_v := 0.0
var was_yaw := 0.0
var deep := false                # walks through a trench from one end to the other
var step_y := 0.0                # on the firing step of a trench
var gas := 0.0                   # how hard the engine works, 0 to 1: smoke and pitch of the sound
var fume_t := 0.0
# the wounded and those who save them (care.gd)
var post: Variant = null         # where he goes back to: a trench or a spot; the tent of a stretcher team
var helper: Unit                 # who is on the way to this wounded man
var litter: Unit                 # which stretcher team is
var crawl_to := Vector2.INF
var foe_at := Vector2.ZERO       # direction of whoever hit him last
var lay_t := 0.0
var aid_t := -9.0                # somebody holds the wound until then: no more bleeding
var by_medic := false
var park := Vector2.ZERO        # ambulance: where it waits
var tries := 0
var talk_t := -9.0
var low := false                 # the stretcher is put on the ground
var mate: MeshInstance3D         # the second man of a stretcher team, the stretcher, who lies on it
var bed: MeshInstance3D
var guest: MeshInstance3D

func setup(world: World, k: String, t: int, p: Vector2, yaw := 0.0) -> void:
	data = world.players[t].eff(k) if t < 8 else Data.UNITS[k]; if data.is_empty(): data = Data.UNITS[k]
	hp = data.hp; maxhp = hp; armor = data.armor; r = data.r; sight = data.sight; inf = data.has("inf"); layer = data.get("layer", ""); g = world.land.sea if layer == "sea" else world.land.nav
	if data.has("weapon"): weap = Data.WEAPONS[data.weapon]
	if data.has("mdl"): mdl = data.mdl
	elif data.has("cross") and not inf and t < 8: mdl = Models.look_of(k, world.players[t].d.of)
	init_ent(world, k, t, p); rotation.y = yaw; dest = p; scan = randf() * 0.45; if data.has("cross") and inf and not w.headless: _pair()
	if data.has("cross") and not inf and not w.headless: mate = MeshInstance3D.new(); mate.top_level = true; mate.visible = false; add_child(mate)
	if inf and not w.headless: body.scale = Vector3.ONE * (0.965 + 0.085 * fposmod(id * 0.618, 1.0)); _act(0.0, false, false)      # people differ in height

func fwd() -> Vector2: return Vector2(-sin(rotation.y), -cos(rotation.y))

func every() -> int:
	if down > 0.0: return 3 if crawl_to == Vector2.INF or not visible else 1
	if order == "idle" and arrived and speed == 0.0 and face == INF and extra.is_empty(): return 4 if target == null and drone == null else (2 if inf else 1)
	return 1 if (visible and lod == 0) or w.pace == 1 else w.pace

## On a joined PC: glide to where the host says we are.
func puppet_tick(dt: float) -> void:
	if air_y > 0.0: p2 = net_p; _fall(dt); return
	if down > 0.0:
		if inside: p2 = inside.p2 if is_instance_valid(inside) else p2; return
		var a := maxf(0.0, (load_n - 10) / 100.0); if a <= aid: down = maxf(0.01, down - dt)
		aid = a; lay_t += dt; var o2 := p2; p2 = p2.move_toward(net_p, net_v * dt); speed = p2.distance_to(o2) / dt; rotation.y = lerp_angle(rotation.y, net_yaw, 1.0 - exp(-dt * 8.0)); Care.show(w, self, dt); return
	if inside:
		if not is_instance_valid(inside): inside = null; hid = false
		elif hid: return
		else: net_p = Shelter.spot(inside, spot_n); net_v = 2.2
	var o := p2; p2 = p2.move_toward(net_p, net_v * dt); speed = p2.distance_to(o) / dt * (-1.0 if not inf and (p2 - o).dot(fwd()) < 0.0 else 1.0); track_d += p2.distance_to(o); rotation.y = lerp_angle(rotation.y, net_yaw, 1.0 - exp(-dt * 14.0))
	if not visible: position = Vector3(p2.x, w.land.height(p2.x, p2.y), p2.y); return
	recoil = move_toward(recoil, 0.0, dt * 1.3)
	if barrel: barrel.position.z = model.bp.z + recoil * 0.55
	if not is_instance_valid(target): target = null
	if target and turret and not weap.is_empty(): aim_gun(dt)
	elif turret and not data.has("builder"): turret.rotation.y = rotate_toward(turret.rotation.y, 0.0, dt * 0.8)
	elif turret: barrel.rotation.x = sin(w.time * 1.7) * 0.25 - 0.05 if net_fight else barrel.rotation.x
	_pose(dt, absf(speed) > 0.2, net_fight)

func go(p: Vector2) -> void:
	dest = p; want_path = true; arrived = false; stuck = 0.0

func can_reverse() -> bool: return not inf and layer != "air"

func halt() -> void:
	path.clear(); arrived = true; want_path = false; dest = p2

func give(o: String, p := Vector2.INF, j: Variant = null) -> void:
	if down > 0.0: return
	if inside and o != "idle" and o != "attack": Shelter.leave(w, self, p)
	if inf: load_n = 0
	deep = false; order = o; job = j if j != null or o != "amove" else p; forced = false; back = false; face = INF; phase = ""; act_t = 0.0
	if o == "attack": target = j; forced = true
	elif o != "idle": target = null if o == "move" else target
	if o == "idle": halt()
	elif p != Vector2.INF: go(p)

func tick(dt: float) -> void:
	if not is_instance_valid(drone): drone = null
	scan -= dt
	if air_y > 0.0: _fall(dt); return
	if down > 0.0: Care.lie(w, self, dt); return
	if inside: _inside(dt); return
	if stun > w.time and not inf: speed = move_toward(speed, 0.0, dt * 9.0); _pose(dt, false, false); return
	still_t = still_t + dt if absf(speed) < 0.3 else 0.0
	if data.has("dug"): dug = still_t > 5.0
	if data.has("steppe"):
		run_t = minf(run_t + dt, 1.5) if absf(speed) > data.speed * 0.55 else maxf(0.0, run_t - dt * 2.0)
		if run_t > 1.0: wind = w.time + 7.0
	match order:
		"capture": _capture(dt)
		"skill": Skills.step(w, self, dt); if dead: return
		"enter":
			if not is_instance_valid(job) or not Shelter.may_enter(w, job, team): give("idle")
			elif job is Unit: _board(dt)
			elif gap_box(job) < (3.8 if not Shelter.open(job) else 1.2):
				if not Shelter.enter(w, self, job): give("idle")
				return
			elif arrived: act_t += dt; if act_t > 0.6: act_t = 0.0; phase += "x"; go(job.edge(p2) if not Shelter.open(job) else Shelter.spot(job, id % maxi(1, Shelter.room(job)))); if phase.length() > 12: give("idle")
		"attack":
			if not can_hit(target): give("idle")
			elif in_range(target) and sees and (turret == null or arrived or gap_to(target) < weap.range * 0.85):
				if not arrived: halt()
			elif arrived or scan <= 0.0:
				if gap_to(target) < weap.get("min", 0.0): go(p2 + (p2 - target.p2).normalized() * 20.0)
				elif not in_range(target): go(target.p2)
				elif scan <= 0.0:                               # near enough, but something stands between us
					sees = clear_to(target)
					if not sees and (arrived or path.is_empty()): go(target.p2)
		"build", "repair": _work(dt)
		"gather": _gather(dt)
		"salvage": _salvage(dt)
		"move": if arrived: order = "idle"
		"help": Care.help(w, self, dt)
		"bear":
			if inf: Care.bear(w, self, dt)
			else: Care.van(w, self, dt)
			if dead: return
		"amove":
			if target == null and arrived:
				if p2.distance_to(job) < 9.0: order = "idle"
				else: go(job)
			elif target and in_range(target) and not arrived: halt()
	if scan <= 0.0:
		scan = 0.35 + randf() * 0.15
		if data.has("self_fix") or level > 2: hp = minf(maxhp, hp + maxhp * 0.004)
		if inf and data.has("medic") and order in ["idle", "amove"] and not w.lying.is_empty(): Care.medic(w, self)
		if inf and (hp < maxhp * 0.6 or load_n == 3): Care.patch(w, self, 0.42)
		if data.has("hive"): _hive()
		if not weap.is_empty() and not forced and (target == null or not in_range(target) or (target.armor != "drone" and randf() < 0.3)):
			var t := find_target(reach())
			if t and not (order == "capture" and t == job): target = t
		if data.has("haul") and order == "idle" and w.ticks % 20 == id % 20 and (not data.has("builder") or still_t > 4.0): w.send_truck(self)
	if kind == "droneop": _operator(dt)
	var moving := _move(dt)
	var fighting := false
	if data.has("setup") and still_t < data.setup: cool = maxf(cool - dt, 0.2)
	elif turret or not moving or (weap.has("flame") and armor != "infantry"): fighting = fight(dt)
	else: cool -= dt
	_pose(dt, moving, fighting)

## Fighting from a window or a trench: no walking, only turning and shooting.
func _inside(dt: float) -> void:
	if not is_instance_valid(inside) or inside.dead: Shelter.leave(w, self); return
	if inside is Unit: p2 = inside.p2; position = inside.position + Vector3(0, 1.5, 0); if not inside.data.has("ports"): return
	if order == "attack" and (not can_hit(target) or not in_range(target)): order = "idle"; forced = false; target = null
	if scan <= 0.0:
		scan = 0.35 + randf() * 0.15
		if not weap.is_empty() and not forced and (target == null or not in_range(target) or randf() < 0.3): var t := find_target(reach()); if t: target = t
	if kind == "droneop": _operator(dt)
	var f := fight(dt)
	if hid: return
	var to := Shelter.spot(inside, spot_n) - p2; var walk := to.length() > 0.12
	if walk:
		speed = minf(2.2, to.length() / dt); p2 += to.limit_length(speed * dt)
		if target == null: rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.y), 1.0 - exp(-dt * 9.0))
	else: speed = 0.0; run_n = 0.0
	crouch = move_toward(crouch, 0.0 if f else 0.35, dt * 2.0); step_y = move_toward(step_y, 0.0 if walk or not inside.data.has("dig") else 0.2, dt); position = w.land.foot3(p2) + Vector3(0, step_y, 0); if not w.headless: _act(dt, walk, f)

func _operator(dt: float) -> void:
	drone_cd -= dt * (1.0 if near_stores() else 0.45) * (1.4 if w.players[team].flag("fast_drones") else 1.0)
	if not is_instance_valid(drone) or drone.dead: drone = null
	if drone_cd <= 0.0 and auto_drone and drone == null and scan > 0.33:
		var best: Ent = null; var bs := 0.0
		for e in w.foes_near(team, p2, drone_range(), 40):
			if e.armor == "drone" or e.armor == "air": continue
			var s: float = 0.15 if e.armor == "infantry" else (e.data.get("cost", 300) / 1000.0 + (0.4 if not e.is_b else 0.0))
			if s > bs: bs = s; best = e
		if best and bs > 0.2: launch(best)

## Batteries and bombs come from the base, a supply truck or a camp close by.
var stores_t := 0.0
var stores := true
func near_stores() -> bool:
	if w.time > stores_t:
		stores_t = w.time + 2.0; stores = false
		for e in w.near(p2, 34.0): if e.team < 8 and w.side[e.team] == w.side[team] and e != self and ((e.is_b and e.done and not e.data.has("field")) or e.data.has("haul") or e.data.has("carry") or e.data.has("camp")): stores = true; break
	return stores

func drone_range() -> float: return Data.DRONE.range * (0.7 if w.land.season == "autumn" else 1.0)     # fog cuts the picture

func launch(t: Ent, pilot := false, yaw := 0.0) -> Drone:
	drone_cd = maxf(drone_cd, 0.0) + Data.DRONE.reload; drone = w.spawn_drone(team, position + Vector3(0, 1.6, 0) - basis.z * 1.5, t, self, pilot)
	if pilot: drone.yaw = yaw; drone.tilt = 0.12; drone.throttle = 0.45; drone.vel = Vector3(0, 7, 0)
	w.snd("drone", p2); return drone

## A second drone without a bomb that watches a place and finds hidden enemies.
func scout(p: Vector2) -> Drone:
	var o := drone; abil_cd["scout"] = w.time + Data.RECON.cool; var d := w.spawn_drone(team, position + Vector3(0, 1.6, 0) - basis.z * 1.5, null, self, false); d.recon = true; d.spot = w.land.clamp_in(p2 + (p - p2).limit_length(Data.RECON.range)); d.life = Data.RECON.life; d.sight = Data.RECON.sight; d.data = {"name": "Scout drone", "cost": 60, "detect": Data.RECON.detect}; drone = o; w.snd("drone", p2); w.ev(["rec", d.id]); return d

## A drone carrier sends its bombs one after the other at whatever its side can see.
var hive: Array = []
func _hive() -> void:
	hive = hive.filter(func(d): return is_instance_valid(d) and not d.dead)
	if hive.size() >= data.hive or w.time < abil_cd.get("hive", 0.0): return
	var best: Ent = null; var bs := 0.0
	for e in w.foes_near(team, p2, 105.0): if e is Unit and e.armor in ["light", "heavy"] and e.down <= 0.0 and not e.hidden_from(w.side[team]) and w.land.visible_to(team, e.p2): var s: float = e.data.cost / (30.0 + p2.distance_to(e.p2)); if s > bs: bs = s; best = e
	if best: abil_cd["hive"] = w.time + (6.0 if w.players[team].flag("fast_drones") else 9.0); hive.append(w.spawn_drone(team, position + Vector3(0, 3.0, 0), best, self, false)); w.snd("drone", p2)

func suppress() -> void: alert = 1.0; crouch = 1.0; halt(); target = null
## Hang on a parachute from this height.
func drop(h: float) -> void:
	air_y = h; w.ev(["ch", id, h]); if w.headless: return
	var m := MeshKit.new(0); m.paint(Color(0.33, 0.35, 0.26), 0.9).ball(Vector3(0, 5.2, 0), Vector3(2.5, 1.5, 2.5), 16, true)
	for i in 8: m.paint(Color(0.12, 0.12, 0.1)).cyl(Vector3(cos(i * PI / 4) * 2.5, 5.2, sin(i * PI / 4) * 2.5), Vector3(0, 1.4, 0), 0.012, 0.012, 4, false)
	silk = MeshInstance3D.new(); silk.mesh = m.done(); add_child(silk)
func _fall(dt: float) -> void:
	air_y = maxf(0.0, air_y - dt * 6.5); position = w.land.pos3(p2) + Vector3(sin(w.time + id) * 0.6 * minf(1.0, air_y * 0.1), air_y, 0)
	if air_y <= 0.0: if silk: silk.queue_free(); silk = null

# --- wounded men ------------------------------------------------------------------------------------------

func fall() -> void:
	down = Data.DOWN_TIME; aid = 0.0; aid_t = -9.0; hp = maxhp * 0.2; Care.fall(w, self); halt(); order = "idle"; phase = ""; back = false; job = null; target = null; forced = false; burst = 0; speed = 0.0; sel = false; if ring: ring.visible = false
	select(false); if is_instance_valid(drone) and not drone.recon: drone.life = minf(drone.life, 2.0)
	w.say(team, "%s is wounded" % data.name, p2) if data.has("hero") else null; w.cry(self)

func rise() -> void:
	down = 0.0; aid = 0.0; load_n = 0; hp = maxhp * (0.75 if by_medic else 0.45); crouch = 1.0; w.lying.erase(self); if w.puppet: return
	w.ev(["up", id]); w.say(team, "%s is back on his feet" % data.name, p2) if data.has("hero") else null; Care.talk(w, self, "up", 0.6)
	var b: Variant = post; post = null; if is_instance_valid(b) and Shelter.may_enter(w, b, team): Shelter.send(w, [self], b)

## Second man, stretcher and patient of a stretcher team.
func _pair() -> void:
	mate = MeshInstance3D.new(); bed = MeshInstance3D.new(); guest = MeshInstance3D.new(); for x in [mate, bed, guest]: body.add_child(x)
	mate.mesh = hull.mesh; bed.mesh = Art.get_model("litter", 0).hull; guest.visible = false; hull.position.z = -1.22; mate.position.z = 1.22; body.scale = Vector3.ONE; tint(0.0)
func parts() -> Array: return [hull, mate, bed, guest] if bed else (super() if mate == null else super() + [mate])
func set_lod(l: int) -> void:
	super(l); if bed: mate.mesh = hull.mesh
## Ambulance: the ramp swings down, a medic pulls the wounded man in. load_n: 2 ramp open, 3 he is being pulled.
func _ramp(dt: float) -> void:
	if turret == null or w.headless: return
	turret.rotation.x = move_toward(turret.rotation.x, 2.04 if load_n > 1 else 0.0, dt * 2.6); var m: Unit = null
	if load_n == 3: for q in w.lying: if is_instance_valid(q) and q.inside == null and w.side[q.team] == w.side[team] and q.p2.distance_to(p2) < 8.0 and (m == null or q.p2.distance_squared_to(p2) < m.p2.distance_squared_to(p2)): m = q
	if m == null or not visible: mate.visible = false; return
	var back_at := p2 - fwd() * (r + 1.3); var d := back_at - m.p2; d = d.normalized() if d.length() > 0.3 else fwd()
	var at2 := m.p2 + d * 1.12; var first := not mate.visible; mate.mesh = Art.get_model("medic", lod).hull; mate.global_transform = Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)), w.land.foot3(at2)); mate.visible = true
	mate.set_instance_shader_parameter("pose", Vector4(Men.row(Men.clip("medic", "drag"), w.time), 0, 0, 0)); if first: tint(0.0); mate.reset_physics_interpolation()

func _carry(dt: float) -> void:
	crouch = move_toward(crouch, 1.0 if low or net_fight else 0.0, dt * 2.4); if mate == null or not visible: return
	var f := fwd() * 1.22; var a := w.land.foot(p2.x + f.x, p2.y + f.y) - position.y; var b := w.land.foot(p2.x - f.x, p2.y - f.y) - position.y; hull.position.y = clampf(a, -0.8, 0.8); mate.position.y = clampf(b, -0.8, 0.8)
	bed.position.y = (hull.position.y + mate.position.y) * 0.5 + lerpf(0.72, 0.15, smoothstep(0.0, 1.0, crouch)); bed.rotation.x = atan2(hull.position.y - mate.position.y, 2.44); guest.transform = bed.transform * Transform3D(Basis(), Vector3(0, 0.0, 0.02))
	var on: Array = Care.people(self); guest.visible = not on.is_empty(); if not on.is_empty(): guest.mesh = Art.get_model(on[0].mdl, lod).hull; guest.set_instance_shader_parameter("pose", Vector4(Men.row(Men.clip(on[0].kind, "hurt"), w.time), 0, 0, 0))

# --- taking things over -------------------------------------------------------------------------------------

func _capture(dt: float) -> void:
	if not is_instance_valid(job) or job.dead or not w.foe(team, job.team): give("idle"); return
	if (gap_box(job) if job is Building else p2.distance_to(job.p2) - job.r - r) > 4.4:
		if arrived: act_t += dt; if act_t > 0.6: act_t = 0.0; go(job.edge(p2) if job is Building else job.p2)
		return
	if not arrived: halt()
	if target == job: target = null
	rotation.y = rotate_toward(rotation.y, atan2(p2.x - job.p2.x, p2.y - job.p2.y), dt * 6.0); job.cap = minf(1.0, job.cap + dt / 14.0); job.cap_t = w.time; job.cap_by = team
	if job.cap >= 1.0: w.convert(job, team); give("idle")

## Walk to a vehicle and climb in. Helicopters come down for it. An empty vehicle belongs to whoever gets in.
func _board(dt: float) -> void:
	var v: Unit = job; v.load_t = w.time + 0.6
	if p2.distance_to(v.p2) < v.r + 2.2:
		if v is Air and v.y - w.land.height(v.p2.x, v.p2.y) > 3.0:
			if not arrived: halt()
		elif not Shelter.enter(w, self, v): give("idle")
	elif arrived or act_t > 1.0:
		act_t = 0.0; phase += "x"; go(v.p2 + (p2 - v.p2).normalized() * v.r); if phase.length() > 40: give("idle")
	else: act_t += dt

func edge(from: Vector2) -> Vector2: return p2 + (from - p2).normalized() * (r + 0.8)
func height_top() -> float: return 3.0

func _work(dt: float) -> void:
	var b: Building = job if is_instance_valid(job) else null
	if b == null or b.dead or (order == "build" and b.done) or (order == "repair" and b.done and b.hp >= b.maxhp):
		give("idle"); while not todo.is_empty(): var nx: Variant = todo.pop_front(); if is_instance_valid(nx) and not nx.dead and not nx.done: give("build", nx.edge(p2), nx); return
		for e: Ent in w.near(p2, 45.0):                       # carry on with the next site
			if e.is_b and e.team == team and not e.done: give("build", e.edge(p2), e); return
		return
	if gap_box(b) > 5.0:
		if arrived: act_t += dt; if act_t > 0.5: act_t = 0.0; go(b.edge(p2))
		return
	if not arrived: halt()
	var to := b.p2 - p2; var face := atan2(-to.x, -to.y)
	if turret and not kind in BLADES: turret.rotation.y = rotate_toward(turret.rotation.y, wrapf(face - rotation.y, -PI, PI), dt * 1.5); barrel.rotation.x = sin(w.time * 1.7) * 0.25 - 0.05
	elif turret: rotation.y = rotate_toward(rotation.y, face, dt * 1.5); barrel.rotation.x = sin(w.time * 1.3) * 0.13 + 0.05; roll_n += dt * 1.4 * signf(sin(w.time * 0.65)); gas = maxf(gas, 0.5)
	else: rotation.y = rotate_toward(rotation.y, face, dt * 2.0)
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
			if p2.distance_to(job.p) < 10.5:
				if not arrived: halt()
				act_t += dt
				if act_t > 1.3: act_t = 0.0; load_n += 1; w.take_box(job)
				if load_n >= data.get("haul", Data.LOAD_BOXES) or job.left <= 0: phase = "home"; act_t = 0.0; _home()
			elif arrived: act_t += dt; if act_t > 0.8: act_t = 0.0; go(job.p + (p2 - job.p).normalized() * 7.0)
		"home":
			var d: Building = w.best_depot(team, p2)
			if d == null: act_t += dt; if act_t > 3.0: act_t = 0.0; return
			if d == null: return
			if gap_box(d) < 5.5:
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
	act_t += dt; if barrel: barrel.rotation.x = sin(w.time * 2.0) * 0.25
	if act_t > 3.0: w.players[team].earn(job.value); w.say(team, "+$%d from the wreck" % job.value, p2); w.drop_wreck(job); give("idle")

func _move(dt: float) -> bool:
	if want_path and w.path_us < 5000:                  # at most about 5 ms of route finding per step
		var t0 := Time.get_ticks_usec(); want_path = false; path = w.land.way(p2, dest, g, w.time); pi = 0; w.path_us += Time.get_ticks_usec() - t0
		if path.is_empty(): arrived = true
	var maxs: float = data.speed
	if inf: maxs = Care.DRAG / Data.REVERSE if load_n == 2 and back else maxs * (0.72 if hp < maxhp * 0.4 or (data.has("cross") and not holds.is_empty()) else 1.0)
	if not inf and layer == "":
		if ticks_road <= 0: ticks_road = 6; on_road = w.land.on_road(p2) or w.land.on_bridge(p2.x, p2.y)
		ticks_road -= 1; if not on_road: maxs *= w.land.mud
	elif layer == "sea" and w.land.winter: maxs *= 0.75        # drifting ice
	elif inf and not w.wires.is_empty():
		if ticks_road <= 0: ticks_road = 8; on_road = w.in_wire(p2)
		ticks_road -= 1; if on_road: maxs *= 0.3
	if frenzy > w.time: maxs *= 1.15
	if back: maxs *= Data.REVERSE
	var tgt := 0.0; var moving := false
	if pi < path.size():
		moving = true
		var wp := path[pi]; var to := wp - p2; var d := to.length(); var last := pi == path.size() - 1
		if d < (0.5 if last else maxf(1.0, r * 0.7)):
			pi += 1
			if last: path.clear(); arrived = true; moving = false
		else:
			var yaw := atan2(-to.x, -to.y) if not back else atan2(to.x, to.y); var err := angle_difference(rotation.y, yaw)
			rotation.y += clampf(err, -data.turn * dt, data.turn * dt)
			var al := cos(err)
			tgt = maxs * (clampf(al, 0.25, 1.0) if inf else (clampf((al - 0.35) / 0.6, 0.0, 1.0)))
			if last: tgt = minf(tgt, maxf(d * 1.8, 1.0))
			if not inf and absf(err) > 0.5 and d < 4.0 and tgt < 0.5: tgt = 1.2
			if layer == "" and w.wet(p2): tgt *= 0.55
	elif arrived and face != INF and order == "idle" and not want_path and (turret or target == null):
		rotation.y = rotate_toward(rotation.y, face, data.turn * dt); if absf(angle_difference(rotation.y, face)) < 0.02: face = INF
	if back: tgt = -tgt
	var old := speed; speed = move_toward(speed, tgt, maxs * (4.0 if inf else (0.9 if absf(tgt) > absf(speed) else 2.0)) * dt)
	pitch_v += (speed - old) * 0.108
	var np := p2 + fwd() * speed * dt; var push := Vector2.ZERO
	near_t += 1
	var around: Array
	if not moving and near_t % 3 != 0: pass
	elif layer != "": around = w.near(p2, r + 8.0)
	else:
		var x0 := floori((p2.x - r - 2.8) * 0.25); var x1 := floori((p2.x + r + 2.8) * 0.25); var fg := w.fine
		for j in range(floori((p2.y - r - 2.8) * 0.25), floori((p2.y + r + 2.8) * 0.25) + 1):
			for i in range(x0, x1 + 1):
				var l: Variant = fg.get(j * 4096 + i)
				if l != null: around.append_array(l)
	for e in around:
		if e == self or e.is_b or e.layer != layer or e.armor == "drone" or e.dead or (inf and e.inf and (deep or e.inside != null)): continue      # in a trench they squeeze past each other
		var dv: Vector2 = p2 - e.p2; var dd := dv.length(); var mn: float = r + e.r; var pals: bool = order == "gather" and e.team == team and e.data.has("haul") and e.order == "gather"      # supply trucks let each other through
		if pals: mn *= 0.62
		if dd < mn:
			if inf and not e.inf and w.foe(team, e.team) and absf(e.speed) > 3.0 and e.armor == "heavy" and dd < e.r * 0.8: down = 0.0; w.hurt(self, 999.0, "blast", e.team, e, dv); return false
			if dd < 0.05: dv = Vector2(randf() - 0.5, randf() - 0.5); dd = maxf(dv.length(), 0.01)
			var share := 0.5 if inf == e.inf else (1.0 if inf else 0.0)
			if arrived and not e.arrived: share *= 1.5
			if pals: share *= 0.25
			push += dv / dd * (mn - dd) * share
	np += push.limit_length(maxs * 1.2 * dt)
	if np != p2:
		if g.is_point_solid(w.land.cell(np)) and not g.is_point_solid(w.land.cell(p2)):
			var a := Vector2(np.x, p2.y); var b := Vector2(p2.x, np.y)
			if not g.is_point_solid(w.land.cell(a)): np = a
			elif not g.is_point_solid(w.land.cell(b)): np = b
			else: np = p2
		if moving and np.distance_to(p2) < absf(tgt) * dt * 0.3 + 0.004:
			stuck += dt
			if stuck > 0.9:
				stuck = 0.0
				if p2.distance_to(dest) < 5.0 + r * 1.5: path.clear(); arrived = true
				else: want_path = true
		else: stuck = maxf(0.0, stuck - dt * 0.5)
		track_d += np.distance_to(p2); p2 = np
	return moving

func _pose(dt: float, moving: bool, fighting: bool) -> void:
	if beat > 1:                                       # far away or unseen: only the place matters
		var to := Vector3(p2.x, Terrain.WATER if layer == "sea" else (w.land.foot(p2.x, p2.y) if inf else w.land.height(p2.x, p2.y)), p2.y); glide = (to - position) / beat; position += glide
		if not visible:
			if track_d > 1.5: track_d = 0.0; if absf(speed) > 2.0 and not inf and layer == "" and not w.puppet: for t in w.land.trees_near(p2 + fwd() * signf(speed) * r * 0.6, r * 0.75): w.fell(t, Vector3(fwd().x, 0, fwd().y) * signf(speed), true)
			return
	glide = Vector3.ZERO if beat == 1 else glide
	if layer == "sea":
		if beat == 1: position = Vector3(p2.x, Terrain.WATER, p2.y)
		roll_n += speed * dt; var k := 0.022 if armor == "ship" and r < 5.0 else 0.008
		body.rotation = Vector3(sin(w.time * 0.9 + id) * k + speed * k * 0.10, 0, sin(w.time * 0.7 + id * 2.0) * k * 1.4)
		if track_d > 1.6 and w.eye(p2):
			track_d = 0.0; var sd := fwd().orthogonal() * r * 0.28
			for s in [-1.0, 1.0]: w.fx.puff(position + Vector3(fwd().x * r * 0.7 + sd.x * s, 0.15, fwd().y * r * 0.7 + sd.y * s), Vector3(sd.x * s, 0.5, sd.y * s) * 1.4, 0.5, 2.6, 1.8, Color(0.86, 0.91, 0.92, 0.5), 0, -0.6)
			for i in 2: w.fx.puff(position - Vector3(fwd().x, -0.02, fwd().y) * r * 0.95 + w.fx.rnd(0.5), Vector3(0, 0.1, 0), 1.0, 4.0, 3.6, Color(0.82, 0.88, 0.9, 0.38), 0, 0, 1.5)
		return
	var y := w.land.foot(p2.x, p2.y) if inf else w.land.drive(p2.x, p2.y)
	if beat == 1: position = Vector3(p2.x, maxf(y, position.y - 12.0 * dt), p2.y)
	if inf:
		if moving:
			guard_t = 0.0; if not guards.is_empty(): guards.clear()
		else:
			guard_t -= dt
			if guard_t <= 0.0: guard_t = 2.5; Shelter.look_round(w, self)
		roll_n += speed * dt * (4.4 if data.has("robot") else 2.1); run_n = move_toward(run_n, clampf(speed / 3.0, 0, 1), dt * 5.0); crouch = move_toward(crouch, 1.0 if (fighting and not moving) or (kind == "droneop" and drone) or (not moving and not guards.is_empty()) else 0.0, dt * 3.5)
		if data.has("cross"): _carry(dt)
		if not w.headless: _act(dt, moving, fighting)
		if moving and p2.distance_squared_to(mark_at) > 2.2:
			if inside == null and p2.distance_squared_to(mark_at) < 9.0 and w.eye(p2) and not w.land.on_bridge(p2.x, p2.y): w.land.tracks.steps(mark_at, p2)
			mark_at = p2
		if track_d > 3.0: track_d = 0.0; if w.eye(p2) and randf() < 0.3: w.fx.puff(position, Vector3(0, 0.4, 0), 0.2, 0.9, 0.8, Color(w.fx.dust, 0.25))
		return
	if data.has("cross"): _ramp(dt)
	# vehicles lean on the ground under them and rock on springs
	up = up.lerp(w.land.slope(p2.x, p2.y, r * 0.75), 1.0 - exp(-dt * 7.0)).normalized()
	dt = minf(dt, 0.04); pitch_v += (-pitch * 70.0 - pitch_v * 6.0) * dt; pitch += pitch_v * dt; bank_v += (-bank * 60.0 - bank_v * 5.0) * dt; bank += bank_v * dt
	var l := up * Basis(Vector3.UP, rotation.y)
	body.rotation = Vector3(atan2(l.z, l.y) + clampf(pitch, -0.2, 0.2), 0, -atan2(l.x, l.y) + clampf(bank, -0.2, 0.2))
	var tr := angle_difference(was_yaw, rotation.y) / dt; was_yaw = rotation.y; var ac := (speed - was_v) / dt; var pull := (absf(speed) - absf(was_v)) / dt; was_v = speed
	bank_v += clampf(tr * speed, -14.0, 14.0) * dt * 0.42; aer_v += Vector2(-tr * speed * 0.55, ac * 0.5) * dt; if absf(speed) > 1.0: aer_v += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * speed * (0.030 if on_road else 0.055)
	roll_n += (speed + absf(tr) * r * 0.45) * dt / 0.42; gas = lerpf(gas, clampf(maxf(pull, 0.0) * 0.13 + absf(speed) / data.speed * 0.42 + absf(tr) * 0.25, 0.0, 1.0), 1.0 - exp(-dt * 4.0)); _fumes(dt)
	if track_d > 1.5:
		track_d = 0.0
		if w.eye(p2):
			var side := fwd().orthogonal() * (1.4 if armor == "heavy" or kind == "arty" else 0.95); var belt: bool = armor == "heavy" or kind == "arty" or data.has("belt")
			for s in [-1.0, 1.0]: w.land.paint(p2 + side * s, 0.75, 0, (0.38 if belt else 0.22) if w.land.biome == "green" and not w.land.winter else 0.07)
			var ms := fwd().orthogonal() * clampf(r / 3.2, 0.72, 1.15); var gap := p2.distance_to(mark_at)
			if gap < 6.0 and not w.land.on_bridge(p2.x, p2.y) and w.land.ground(p2.x, p2.y) > Terrain.WATER + 0.2: w.land.tracks.rut(mark_at, p2, mark_s, ms, belt)
			mark_at = p2; mark_s = ms
			if absf(speed) > 2.0 and not w.land.on_bridge(p2.x, p2.y):
				if w.wet(p2):
					for i in 3: w.fx.puff(position + w.fx.rnd(1.2), Vector3(0, 2.5, 0) + w.fx.rnd(1.5), 0.4, 1.6, 0.7, Color(0.8, 0.88, 0.9, 0.5), 0, -7.0)
				elif not on_road or randf() < 0.3: for s in [-1.0, 1.0]: w.fx.puff(position - Vector3(fwd().x, 0, fwd().y) * signf(speed) * r * 0.9 + Vector3(side.x * s, 0.2, side.y * s), Vector3(-fwd().x * signf(speed), 0.7, -fwd().y * signf(speed)), 0.6, 2.8, randf_range(1.3, 2.4) * w.fx.dust_n, Color(w.fx.dust, 0.34 * minf(w.fx.dust_n, 1.3)))
		if absf(speed) > 2.0:
			for t in w.land.trees_near(p2 + fwd() * signf(speed) * r * 0.6, r * 0.75): if not w.puppet: w.fell(t, Vector3(fwd().x, 0, fwd().y) * signf(speed), true)
	if hp < maxhp * 0.4 and randf() < dt * 7.0 and w.eye(p2): w.fx.puff(position + Vector3(0, 1.6, 0) + w.fx.rnd(0.4), Vector3(0.4, 1.8, 0), 0.4, 2.4, 2.2, Color(0.13, 0.12, 0.12, 0.6), 0, 0.2)

func _process(dt: float) -> void:
	if dead or not visible or lod > 0 and not inf: return
	if inf and data.has("robot"): hull.set_instance_shader_parameter("roll", roll_n); hull.set_instance_shader_parameter("pose", Vector4(run_n, 0, 0, 0)); return
	if inf: if not act.is_empty(): hull.set_instance_shader_parameter("pose", Vector4(Men.row(act, at), Men.row(was, was_at), smoothstep(0.0, 1.0, melt), kick)); if mate: mate.set_instance_shader_parameter("pose", Vector4(Men.row(act, at + 0.43), Men.row(was, was_at + 0.43), smoothstep(0.0, 1.0, melt), 0)); return
	if inf: return
	hull.set_instance_shader_parameter("roll", roll_n)
	dt = minf(dt, 0.04); aer_v += (-aer * 95.0 - aer_v * 2.6) * dt; aer = (aer + aer_v * dt).limit_length(0.55)
	if lit != was_lit or aer_v.length_squared() + aer.length_squared() > 0.0004:
		was_lit = lit; var q := 1.0 if lit else 0.0; hull.set_instance_shader_parameter("pose", Vector4(aer.x, aer.y, 0, q))
		if turret: var a := aer.rotated(turret.rotation.y); turret.set_instance_shader_parameter("pose", Vector4(a.x, a.y, 0, q)); barrel.set_instance_shader_parameter("pose", Vector4(0, 0, 0, q))

## Exhaust: a thin haze while it idles, dark clouds when the engine has to pull.
func _fumes(dt: float) -> void:
	if lod > 0 or not visible or not model.has("ex"): return
	fume_t -= dt; if fume_t > 0.0: return
	fume_t = lerpf(0.42, 0.07, gas); var b := body.global_transform
	for p: Vector3 in model.ex:
		var side := p.y < 1.5; var v := b.basis * Vector3(signf(p.x) * 0.8 if absf(p.x) > 1.3 else 0.0, 0.5, 1.6 if absf(p.x) <= 1.3 else 0.4) if side else Vector3(0.15, 1.5 + gas * 2.2, 0.1)
		w.fx.puff(b * p, v + w.fx.rnd(0.12), 0.16 + gas * 0.10, 0.9 + gas * 1.0, 0.9 + gas * 0.9, Color(0.055, 0.052, 0.05, 0.10 + gas * 0.42), 0, 0.35, 1.3)

## Chooses the movement of a soldier: what a person would do here. Only for the eye, the rules do not use it.
func _act(dt: float, moving: bool, fighting: bool) -> void:
	if data.has("robot"): return
	alert = 9.0 if fighting or (target and not moving) or w.time - last_hit < 0.5 else maxf(0.0, alert - dt); calm -= dt; kick = move_toward(kick, 0.0, dt * 9.0); melt = maxf(0.0, melt - dt / (0.20 if moving else 0.32)); var n := act_n; var k := id % 5
	if down > 0.0: alert = 0.0; n = "crawl" if speed > 0.05 else ("hurt" if lay_t > 1.75 else ("die1" if id % 2 else "die2"))
	elif data.has("cross"): n = "bearlow" if crouch > 0.45 else ("bear" if absf(speed) > 0.3 else "bearstand")
	elif load_n == 1 or load_n == 3: n = "treat"
	elif load_n == 2: n = "drag"
	elif moving and speed > 0.3 and hp < maxhp * 0.4 and speed < 3.9 and Men.hold(kind) == "rifle": n = "limp"
	elif moving and speed > 0.3:
		n = "run2" if speed > 3.3 else ("run" if speed > 2.4 else ("sneak" if alert > 0.0 else "walk"))
	elif kind == "droneop": n = "kneel" if is_instance_valid(drone) else "idle"
	elif stun > w.time: n = "kneel"
	elif alert > 0.0:
		if inside: n = "aim"
		elif act_n not in ["kneel", "aim", "prone"]: n = "aim" if k == 3 and guards.is_empty() else "kneel"
		if w.time - last_hit < 2.0 and guards.is_empty() and k != 0 and Men.hold(kind) == "rifle" and not inside: n = "prone"       # under fire in the open: down
	elif calm <= 0.0 or not n.begins_with("idle"): n = "idle2" if randf() < 0.4 else "idle"; calm = randf_range(6.0, 15.0)
	if n != act_n:
		was = act if not act.is_empty() else Men.clip(kind, n); was_at = at; act = Men.clip(kind, n); melt = 1.0
		if not (act[2] > 0.0 and was[2] > 0.0): at = randf() if act[2] > 0.0 else randf() * 6.0
		act_n = n
	if act[2] > 0.0: at += speed * dt / act[2]
	else: at += dt * (0.9 + 0.05 * k)
	if was[2] <= 0.0: was_at += dt
	else: was_at += dt * 1.2

## Shove from an explosion.
func rock(from: Vector2, f: float) -> void:
	if inf: return
	var d := (p2 - from).normalized().rotated(rotation.y); pitch_v += d.y * f * (0.5 if armor == "heavy" else 1.2); bank_v -= d.x * f * (0.5 if armor == "heavy" else 1.2)
