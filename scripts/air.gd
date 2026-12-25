class_name Air
extends Unit
## Helicopters hover and fight like ground units. Jets park at an airfield, strike once, and return to rearm.
var parked := false
var ammo := true
var rearm := 0.0
var pad: Building
var bay := -1                  # parking place on that airfield
var loiter := 0.0
var rotor := 0.0
var y := 0.0
var tilt := Vector2.ZERO
var gear := 0.0                  # 0 wheels down, 1 folded away
var nose := 0.0
var was_y := 0.0
var burn := 0.0                  # jet: thrust, lights the nozzle
var flaps := Vector2.ZERO        # elevator, aileron

func setup(world: World, k: String, t: int, p: Vector2, yw := 0.0) -> void:
	super(world, k, t, p, yw); y = world.land.height(p.x, p.y) + 0.4; position.y = y; parked = jet()
	if parked and not world.puppet:                         # comes out of the hangar straight into its bay
		pad = _find_pad()
		if pad and pad.p2.distance_to(p2) < 26.0: p2 = _slot(); rotation.y = _nose(); y = pad.position.y + 0.6; position = Vector3(p2.x, y, p2.y)

func every() -> int: return 1 if not parked else 3
func mid() -> Vector3: return position
func jet() -> bool: return data.has("jet")

func give(o: String, p := Vector2.INF, j: Variant = null) -> void:
	super(o, p, j); loiter = 0.0
	if jet() and o == "idle" and not parked: order = "back"

func tick(dt: float) -> void:
	if not jet():
		if data.has("medic") and scan <= 0.05 and order in ["idle", "help"]: _rescue()
		super(dt); return
	scan -= dt; if not is_instance_valid(pad) or pad.dead: pad = null
	if parked: _parked(dt); return
	var goal := p2 + fwd() * 50.0
	if not ammo: order = "back"
	match order:
		"attack":
			if not can_hit(target): order = "back"
			else:
				goal = target.p2; var d := gap_to(target); var off := absf(angle_difference(rotation.y, atan2(p2.x - goal.x, p2.y - goal.y)))
				if burst > 0:
					bt -= dt; if bt <= 0.0: burst -= 1; bt = weap.bgap; _shot(); if burst == 0: ammo = false
				elif d < weap.range * m_rng and d > 18.0 and off < 0.25: 
					burst = weap.burst - 1; bt = weap.bgap; _shot(); if burst == 0: ammo = false
				elif d < 40.0 and off > 0.6: goal = p2 + fwd() * 60.0          # flew past: straighten out, then turn round
		"move", "amove":
			goal = dest
			if order == "amove" and scan <= 0.0: scan = 0.4; var t := find_target(weap.range * 1.2); if t: target = t; order = "attack"
			if p2.distance_to(dest) < 22.0 or loiter > 0.0: loiter += dt; goal = dest + Vector2(cos(w.time * 0.9), sin(w.time * 0.9)) * 40.0
			if loiter > 14.0: order = "back"
		_:
			if pad == null and scan <= 0.0: scan = 1.0; pad = _find_pad()
			goal = _slot() if pad else w.players[team].home + Vector2(cos(w.time * 0.7), sin(w.time * 0.7)) * 45.0
			if pad and p2.distance_to(goal) < 16.0 + speed * 0.25:
				speed = move_toward(speed, maxf(4.0, p2.distance_to(goal) * 2.2), dt * 60.0); p2 = p2.move_toward(goal, speed * dt); y = move_toward(y, pad.position.y + 0.6, dt * 26.0); rotation.y = rotate_toward(rotation.y, _nose(), dt * 2.6)
				if p2.distance_to(goal) < 0.4 and y < pad.position.y + 0.8: parked = true; speed = 0.0; order = "idle"; rearm = (4.5 if data.has("quick") else 9.0) if not ammo else 0.0
				_place(dt, 0.0); return
	var to := goal - p2; var err := angle_difference(rotation.y, atan2(-to.x, -to.y)); var turn := clampf(err, -data.turn * dt, data.turn * dt); rotation.y += turn
	if speed < 26.0: rotation.y -= turn; turn = 0.0                       # still rolling on the runway
	speed = move_toward(speed, data.speed * (0.75 if absf(err) > 1.0 else 1.0), dt * 30.0); p2 = w.land.clamp_in(p2 + fwd() * speed * dt, -20.0)
	y = move_toward(y, maxf(w.land.ground(p2.x, p2.y), w.land.ground(p2.x + fwd().x * 40.0, p2.y + fwd().y * 40.0)) + data.alt, dt * 22.0 * clampf((speed - 24.0) / 16.0, 0.0, 1.0)); _place(dt, clampf(turn / dt * 0.75, -1.1, 1.1))

func _parked(dt: float) -> void:
	if pad == null: pad = _find_pad()
	if pad: hp = minf(maxhp, hp + maxhp * dt / 30.0); rearm -= dt; if rearm <= 0.0: ammo = true
	if pad and speed == 0.0: p2 = p2.move_toward(_slot(), dt * 6.0); rotation.y = rotate_toward(rotation.y, _nose(), dt * 1.5); y = pad.position.y + 0.6
	elif pad == null: ammo = true
	if order in ["attack", "move", "amove"] and ammo: parked = false; speed = 3.0; w.snd("jet", p2, -4.0)
	elif order == "back": order = "idle"
	_place(dt, 0.0)

## Nearest airfield of our own with a free bay.
func _find_pad() -> Building:
	var b: Building = null; var bd := 1e9; bay = -1
	for e in w.ents:
		if not e.is_b or not e.done or e.kind != "airfield" or e.team != team: continue
		var far: float = e.p2.distance_to(p2) + (0.0 if _free_bay(e) >= 0 else 5000.0)
		if far < bd: bd = far; b = e
	return b
func _free_bay(f: Building) -> int:
	var used := {}
	for e in w.ents: if e is Air and e != self and e.team == team and e.pad == f and not e.dead: used[e.bay] = true
	for i in Data.BAYS: if not used.has(i): return i
	return -1
## Six bays in two rows, back to back: each row takes off away from the other.
func _slot() -> Vector2:
	if bay < 0: bay = maxi(0, _free_bay(pad))
	return pad.p2 + Vector2(-13.4 + (bay % 3) * 11.2, -7.7 if bay < 3 else 7.7).rotated(-pad.rotation.y)
func _nose() -> float: return pad.rotation.y + (PI if bay > 2 else 0.0)

func _place(dt: float, bank_to: float) -> void:
	var vy := (y - was_y) / dt; was_y = y; var gap := y - w.land.height(p2.x, p2.y); var home := order == "back" and is_instance_valid(pad) and p2.distance_to(pad.p2) < 75.0
	flaps = flaps.lerp(Vector2(clampf(vy * 0.03 + absf(bank) * 0.3, -0.45, 0.45) + (0.35 if home else 0.0), clampf((bank_to - bank) * 0.9, -0.5, 0.5)), 1.0 - exp(-dt * 7.0))
	gear = move_toward(gear, 0.0 if parked or home or gap < 5.0 else 1.0, dt * 0.8); burn = move_toward(burn, 0.0 if parked else (0.25 if home else clampf(0.45 + (0.5 if speed > was_v + 0.05 else 0.0) + vy * 0.03, 0.4, 1.0)), dt * 2.0); was_v = speed
	nose = lerpf(nose, clampf(vy / maxf(speed, 12.0), -0.3, 0.5) * 0.75 + (0.10 if home and gap > 1.5 else 0.0), 1.0 - exp(-dt * 4.0))
	bank = lerpf(bank, bank_to, 1.0 - exp(-dt * 4.0)); position = Vector3(p2.x, y, p2.y); body.rotation = Vector3(nose, 0, bank); track_d += speed * dt
	if burn > 0.7 and gap < 12.0 and w.eye(p2) and randf() < dt * 40.0: w.fx.puff(position - Vector3(fwd().x, 0, fwd().y) * 6.0, Vector3(-fwd().x, 0.3, -fwd().y) * 9.0, 0.5, 3.0, 1.2, Color(w.fx.dust, 0.3), 0, 0, 1.8)
	if not parked and speed > 30.0 and track_d > 5.0 and w.eye(p2): track_d = 0.0; w.fx.puff(position - Vector3(fwd().x, 0, fwd().y) * 5.0, Vector3.ZERO, 0.35, 1.2, 0.9, Color(0.8, 0.8, 0.82, 0.16))

## Down on the ground: somebody wants to get in, or wounded men lie below a rescue helicopter.
func landing() -> bool: return load_t > w.time or saving
var saving := false
func _rescue() -> void:
	saving = false; var best: Unit = null; var bd := 60.0
	for e in w.near(p2, 60.0): if e is Unit and e.down > 0.0 and e.inside == null and e.team < 8 and w.side[e.team] == w.side[team]: var d: float = e.p2.distance_to(p2); if d < bd: bd = d; best = e
	if best == null: return
	if bd > 6.0:
		if arrived: go(best.p2 + (p2 - best.p2).normalized() * 4.0)
	else: saving = true

# --- helicopter ------------------------------------------------------------------------------------------

func _move(dt: float) -> bool:
	if want_path: want_path = false; arrived = false
	if data.has("plane"): return _circle(dt)
	var to := dest - p2; var d := to.length(); var tgt := 0.0; var moving := not arrived
	if moving:
		if d < 1.2: arrived = true; moving = false
		else: rotation.y = rotate_toward(rotation.y, atan2(-to.x, -to.y), data.turn * dt); tgt = minf(data.speed, d * 0.9 + 1.0) * clampf(cos(angle_difference(rotation.y, atan2(-to.x, -to.y))) + 0.2, 0.15, 1.0)
	elif face != INF and target == null:
		rotation.y = rotate_toward(rotation.y, face, data.turn * dt); if absf(angle_difference(rotation.y, face)) < 0.02: face = INF
	var old := speed; speed = move_toward(speed, tgt, 9.0 * dt); tilt.x = lerpf(tilt.x, clampf((old - speed) / dt * 0.02 - speed * 0.011, -0.35, 0.3), 1.0 - exp(-dt * 3.0))
	var push := Vector2.ZERO
	for e in w.near(p2, r + 6.0): if e != self and e is Air and not e.parked: var v: Vector2 = p2 - e.p2; if v.length() < r + e.r: push += v.normalized() * (r + e.r - v.length())
	p2 += (to.normalized() if d > 0.1 else fwd()) * speed * dt + push.limit_length(dt * 6.0); return moving

## A drone with wings cannot stop: it circles over the place it was sent to and shoots while it turns.
func _circle(dt: float) -> bool:
	var v := p2 - dest; var d := v.length(); var goal := dest if d > 30.0 else dest + v.normalized().rotated(0.75) * 19.0
	if d < 26.0: arrived = true
	var err := angle_difference(rotation.y, atan2(p2.x - goal.x, p2.y - goal.y)); var turn := clampf(err, -data.turn * dt, data.turn * dt); rotation.y += turn
	speed = move_toward(speed, data.speed * (1.0 if d > 40.0 else 0.72), 9.0 * dt); p2 = w.land.clamp_in(p2 + fwd() * speed * dt, -10.0); tilt.y = lerpf(tilt.y, clampf(turn / dt * 0.55, -0.6, 0.6), 1.0 - exp(-dt * 3.0)); flaps = flaps.lerp(Vector2(0.05, clampf(turn / dt * 0.55 - tilt.y, -0.4, 0.4)), 1.0 - exp(-dt * 5.0)); return false

func _pose(dt: float, _m: bool, _f: bool) -> void:
	var gap := y - w.land.height(p2.x, p2.y); var down2 := landing() and gap < 1.2
	rotor = move_toward(rotor, 0.45 if down2 else 1.0, dt * 0.55); gear = move_toward(gear, 0.0 if gap < 6.0 else 1.0, dt * 0.6)
	if not data.has("plane"): var yr := angle_difference(was_yaw, rotation.y) / dt; tilt.y = lerpf(tilt.y, clampf(yr * speed * 0.03, -0.35, 0.35), 1.0 - exp(-dt * 3.0))
	was_yaw = rotation.y; if data.has("plane") and landing(): y = maxf(y, w.land.height(p2.x, p2.y) + 9.0)
	y = move_toward(y, w.land.height(p2.x, p2.y) + (0.5 if landing() else data.alt + sin(w.time * 0.8 + id) * 0.5), dt * 7.0 * clampf(rotor * 1.8 - 0.8, 0.0 if gap < 1.0 else 0.6, 1.0)); position = Vector3(p2.x, y, p2.y); body.rotation = Vector3(tilt.x, 0, tilt.y + sin(w.time * 0.6 + id) * 0.02); roll_n += dt * 30.0 * rotor; track_d += dt
	if lod == 0 and not data.has("plane") and randf() < dt * 5.0 and w.eye(p2): for s in [-1.0, 1.0]: w.fx.puff(body.global_transform * Vector3(s * 0.95, 0.95, 2.2), Vector3(0, 0.4, 0) - Vector3(fwd().x, 0, fwd().y) * -2.0, 0.2, 1.3, 1.1, Color(0.07, 0.065, 0.06, 0.20), 0, 0.2, 1.2)      # sooty exhaust
	if track_d > 0.12 and not data.has("plane") and gap < 20.0 and w.eye(p2):   # the rotor beats dust off the ground
		track_d = 0.0; var a := randf() * TAU; var g2 := w.land.height(p2.x, p2.y); w.fx.puff(Vector3(p2.x + cos(a) * 3.0, g2 + 0.3, p2.y + sin(a) * 3.0), Vector3(cos(a) * 7.0, 0.4, sin(a) * 7.0), 0.8, 3.4, 1.4, Color(w.fx.dust if not w.wet(p2) else Color(0.85, 0.9, 0.92), 0.22), 0, 0, 1.8)

func puppet_tick(dt: float) -> void:
	var o := p2; p2 = p2.move_toward(net_p, net_v * dt); speed = p2.distance_to(o) / dt; var old := rotation.y; rotation.y = lerp_angle(rotation.y, net_yaw, 1.0 - exp(-dt * 12.0)); y = lerpf(y, net_y, 1.0 - exp(-dt * 10.0)); parked = jet() and speed < 0.5 and not net_fight
	if jet(): _place(dt, clampf(angle_difference(old, rotation.y) / dt * 0.75, -1.1, 1.1))
	else: tilt.x = lerpf(tilt.x, -speed * 0.011, 0.1); _pose(dt, false, false); position.y = y

func _process(_dt: float) -> void:
	if dead or not visible: return
	hull.set_instance_shader_parameter("roll", burn if jet() else roll_n); hull.set_instance_shader_parameter("pose", Vector4(flaps.x, flaps.y, gear, 1.0 if lit else 0.0))
