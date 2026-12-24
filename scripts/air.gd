class_name Air
extends Unit
## Helicopters hover and fight like ground units. Jets park at an airfield, strike once, and return to rearm.
var parked := false
var ammo := true
var rearm := 0.0
var pad: Building
var loiter := 0.0
var rotor := 0.0
var y := 0.0
var tilt := Vector2.ZERO

func setup(world: World, k: String, t: int, p: Vector2, yw := 0.0) -> void:
	super(world, k, t, p, yw); y = world.land.height(p.x, p.y) + 0.4; position.y = y; parked = jet()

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
				speed = move_toward(speed, maxf(4.0, p2.distance_to(goal) * 2.2), dt * 60.0); p2 = p2.move_toward(goal, speed * dt); y = move_toward(y, pad.position.y + 0.6, dt * 26.0); rotation.y = rotate_toward(rotation.y, pad.rotation.y, dt * 2.0)
				if p2.distance_to(goal) < 0.4 and y < pad.position.y + 0.8: parked = true; speed = 0.0; order = "idle"; rearm = (4.5 if data.has("quick") else 9.0) if not ammo else 0.0
				_place(dt, 0.0); return
	var to := goal - p2; var err := angle_difference(rotation.y, atan2(-to.x, -to.y)); var turn := clampf(err, -data.turn * dt, data.turn * dt); rotation.y += turn
	speed = move_toward(speed, data.speed * (0.75 if absf(err) > 1.0 else 1.0), dt * 30.0); p2 = w.land.clamp_in(p2 + fwd() * speed * dt, -20.0)
	y = move_toward(y, maxf(w.land.ground(p2.x, p2.y), w.land.ground(p2.x + fwd().x * 40.0, p2.y + fwd().y * 40.0)) + data.alt, dt * 22.0); _place(dt, clampf(turn / dt * 0.75, -1.1, 1.1))

func _parked(dt: float) -> void:
	if pad == null: pad = _find_pad()
	if pad: hp = minf(maxhp, hp + maxhp * dt / 30.0); rearm -= dt; if rearm <= 0.0: ammo = true
	if pad and speed == 0.0: p2 = p2.move_toward(_slot(), dt * 5.0); y = pad.position.y + 0.6
	elif pad == null: ammo = true
	if order in ["attack", "move", "amove"] and ammo: parked = false; speed = 22.0; w.snd("jet", p2, -4.0)
	elif order == "back": order = "idle"
	_place(dt, 0.0)

func _find_pad() -> Building:
	var b: Building = null; var bd := 1e9
	for e in w.ents: if e.is_b and e.done and e.kind == "airfield" and e.team == team and e.p2.distance_to(p2) < bd: bd = e.p2.distance_to(p2); b = e
	return b
func _slot() -> Vector2:
	var i := 0
	for e in w.ents: if e is Air and e.jet() and e.team == team and e.id < id and e.pad == pad: i += 1
	return pad.p2 + Vector2(-8.5 + (i % 3) * 8.0, 3.0 - float((i / 3) % 2) * 8.0).rotated(-pad.rotation.y)

func _place(dt: float, bank_to: float) -> void:
	bank = lerpf(bank, bank_to, 1.0 - exp(-dt * 4.0)); position = Vector3(p2.x, y, p2.y); body.rotation = Vector3(0, 0, bank); track_d += speed * dt
	if not parked and speed > 30.0 and track_d > 5.0 and w.eye(p2): track_d = 0.0; w.fx.puff(position - Vector3(fwd().x, 0, fwd().y) * 5.0, Vector3.ZERO, 0.35, 1.2, 0.9, Color(0.8, 0.8, 0.82, 0.16))

## Down on the ground: somebody wants to get in, or wounded men lie below a rescue helicopter.
func landing() -> bool: return load_t > w.time or saving
var saving := false
func _rescue() -> void:
	saving = false; var best: Unit = null; var bd := 60.0
	for e in w.near(p2, 60.0): if e is Unit and e.down > 0.0 and e.team < 8 and w.side[e.team] == w.side[team]: var d: float = e.p2.distance_to(p2); if d < bd: bd = d; best = e
	if best == null: return
	if bd > 6.0:
		if arrived: go(best.p2 + (p2 - best.p2).normalized() * 4.0)
	else: saving = true

# --- helicopter ------------------------------------------------------------------------------------------

func _move(dt: float) -> bool:
	if want_path: want_path = false; arrived = false
	var to := dest - p2; var d := to.length(); var tgt := 0.0; var moving := not arrived
	if moving:
		if d < 1.2: arrived = true; moving = false
		else: rotation.y = rotate_toward(rotation.y, atan2(-to.x, -to.y), data.turn * dt); tgt = minf(data.speed, d * 0.9 + 1.0) * clampf(cos(angle_difference(rotation.y, atan2(-to.x, -to.y))) + 0.2, 0.15, 1.0)
	var old := speed; speed = move_toward(speed, tgt, 9.0 * dt); tilt.x = lerpf(tilt.x, clampf((old - speed) / dt * 0.02 - speed * 0.011, -0.35, 0.3), 1.0 - exp(-dt * 3.0))
	var push := Vector2.ZERO
	for e in w.near(p2, r + 6.0): if e != self and e is Air and not e.parked: var v: Vector2 = p2 - e.p2; if v.length() < r + e.r: push += v.normalized() * (r + e.r - v.length())
	p2 += (to.normalized() if d > 0.1 else fwd()) * speed * dt + push.limit_length(dt * 6.0); return moving

func _pose(dt: float, _m: bool, _f: bool) -> void:
	y = move_toward(y, w.land.height(p2.x, p2.y) + (0.5 if landing() else data.alt + sin(w.time * 0.8 + id) * 0.5), dt * 7.0); position = Vector3(p2.x, y, p2.y); body.rotation = Vector3(tilt.x, 0, sin(w.time * 0.6 + id) * 0.02); roll_n += dt * 30.0; track_d += dt
	if track_d > 0.12 and y - w.land.height(p2.x, p2.y) < 20.0 and w.eye(p2):   # the rotor beats dust off the ground
		track_d = 0.0; var a := randf() * TAU; var g2 := w.land.height(p2.x, p2.y); w.fx.puff(Vector3(p2.x + cos(a) * 3.0, g2 + 0.3, p2.y + sin(a) * 3.0), Vector3(cos(a) * 7.0, 0.4, sin(a) * 7.0), 0.8, 3.4, 1.4, Color(w.fx.dust if not w.wet(p2) else Color(0.85, 0.9, 0.92), 0.22), 0, 0, 1.8)

func puppet_tick(dt: float) -> void:
	var o := p2; p2 = p2.move_toward(net_p, net_v * dt); speed = p2.distance_to(o) / dt; var old := rotation.y; rotation.y = lerp_angle(rotation.y, net_yaw, 1.0 - exp(-dt * 12.0)); y = lerpf(y, net_y, 1.0 - exp(-dt * 10.0)); parked = jet() and speed < 0.5 and not net_fight
	if jet(): _place(dt, clampf(angle_difference(old, rotation.y) / dt * 0.75, -1.1, 1.1))
	else: tilt.x = lerpf(tilt.x, -speed * 0.011, 0.1); _pose(dt, false, false); position.y = y

func _process(_dt: float) -> void:
	if visible and not dead and not jet(): hull.set_instance_shader_parameter("roll", roll_n)
	if lit != was_lit: was_lit = lit; hull.set_instance_shader_parameter("pose", Vector4(0, 0, 0, 1.0 if lit else 0.0))
