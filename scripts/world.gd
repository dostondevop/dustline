class_name World
extends Node3D
## One battle: all units, shots, blasts, supplies, towns, powers and the win rule.
signal message(text: String, at: Vector2, alert: bool)
signal ended(win: bool)
var land: Terrain
var fx: FX
var look: Look
var cam: CameraRig
var audio: Snd
var colors: Array[Color] = [Color(0.10, 0.32, 0.72), Color(0.72, 0.10, 0.07), Color(0.62, 0.60, 0.55)]
var players: Array[P] = []
var ents: Array[Ent] = []
var grid := {}
var shots := []
var dumps := []                # {p, left, full, node}
var towns := []                # {p, owner, prog, by, node}
var crates := []               # {p, y, value, node, chute}
var wrecks := []               # {p, node, value, t}
var corpses := []
var strikes := []              # planes in flight
var ruins := []
var time := 0.0
var paths_left := 8
var over := false
var winner := -1
var fog_t := 0.0
var slow_t := 0.0
var income_t := 0.0
var crate_t := 70.0
var squads := 0
var last_alarm := -99.0
var last_alert := Vector2.ZERO
var headless := false
var shot_count := 0

func setup(winter: bool, ai_mask := 2, difficulty := 1) -> void:
	headless = Cfg.headless
	Art.setup(winter)
	land = Terrain.new(); add_child(land); land.setup(winter)
	fx = FX.new(); add_child(fx); fx.setup(winter)
	audio = Snd.new(); add_child(audio)
	for i in 2:
		var p := P.new(); p.id = i; players.append(p)
		if ai_mask & (1 << i): p.ai = AI.new(); p.ai.setup(self, p, difficulty)
	for i in land.dumps_at.size():
		var n := MeshInstance3D.new(); n.mesh = Art.get_model("supply", 0).hull; n.position = land.pos3(land.dumps_at[i]); add_child(n)
		var full: int = [120, 90, 160][i % 3]; dumps.append({"p": land.dumps_at[i], "left": full, "full": full, "node": n})
	for p in land.towns_at:
		var n := MeshInstance3D.new(); n.mesh = Art.get_model("flag", 0).hull; n.position = land.pos3(p); add_child(n); n.set_instance_shader_parameter("tint", Color(0.62, 0.6, 0.55, 0)); towns.append({"p": p, "owner": 2, "prog": 0.0, "by": -1, "node": n})
	for h in land.houses_at: add_building(h.kind, 2, h.p, h.rot, true)
	for i in 2:
		var b: Vector2 = Terrain.BASES[i]; var f := 1.0 if i == 0 else -1.0; var yaw := -PI * 0.25 if i == 0 else PI * 0.75
		add_building("hq", i, b, 0.0 if i == 0 else PI, true)
		for k in 2: add_unit("digger", i, b + Vector2(-6 + k * 12, -15) * f, yaw)
		add_unit("truck", i, b + Vector2(-14, 6) * f, yaw)
		squads += 1
		for k in 4: add_unit("rifle", i, b + Vector2(14 + k * 1.6, -14) * f, yaw).squad = squads
	refresh()

func eye(p: Vector2) -> bool: return not headless and land.visible_to(0, p)
func wet(p: Vector2) -> bool: return land.ground(p.x, p.y) < Terrain.WATER - 0.1 and not land.on_bridge(p.x, p.y)
func say(t: String, p := Vector2.INF, alert := false) -> void: message.emit(t, p, alert)
func snd(n: String, p: Vector2, vol := 0.0) -> void:
	if not headless and (p == Vector2.INF or land.visible_to(0, p)): audio.play(n, p, cam, vol)

func add_building(k: String, t: int, p: Vector2, yaw: float, ready := false) -> Building:
	var b := Building.new(); add_child(b); b.setup(self, k, t, p, yaw, ready); ents.append(b); return b

func add_unit(k: String, t: int, p: Vector2, yaw := 0.0) -> Unit:
	var u := Unit.new(); add_child(u); u.setup(self, k, t, p, yaw); ents.append(u); u.reset_physics_interpolation(); u.visible = t == 0 or land.visible_to(0, p); return u

func spawn_drone(t: int, p: Vector3, tg: Ent, op: Unit) -> Drone:
	var d := Drone.new(); add_child(d); d.setup(self, t, p, tg, op); ents.append(d); d.reset_physics_interpolation(); return d

func gone(e: Ent) -> void:
	e.dead = true; e.sel = false; ents.erase(e); e.queue_free()

func near(p: Vector2, rad: float) -> Array[Ent]:
	var out: Array[Ent] = []; var a := Vector2i(int(floor((p.x - rad) / 10.0)), int(floor((p.y - rad) / 10.0))); var b := Vector2i(int(floor((p.x + rad) / 10.0)), int(floor((p.y + rad) / 10.0)))
	for j in range(a.y, b.y + 1):
		for i in range(a.x, b.x + 1):
			var l: Variant = grid.get(Vector2i(i, j))
			if l == null: continue
			for e in l:
				if is_instance_valid(e) and not e.dead and e.p2.distance_squared_to(p) < (rad + e.r) * (rad + e.r): out.append(e)
	return out

func refresh() -> void:
	grid.clear()
	for e in ents:
		var c := Vector2i(int(floor(e.p2.x / 10.0)), int(floor(e.p2.y / 10.0)))
		if grid.has(c): grid[c].append(e)
		else: grid[c] = [e]

func _physics_process(dt: float) -> void: step(dt)

func step(dt: float) -> void:
	if over and time > 0 and winner == -1: return
	time += dt; paths_left = 8; refresh()
	for p in players: p.clock = time
	for e in ents.duplicate():
		if e.dead: continue
		if not is_instance_valid(e.target): e.target = null       # it may have been removed since last step
		e.call("tick", dt)
	_shots(dt); _air(dt); _crates(dt)
	fog_t -= dt
	if fog_t <= 0.0: fog_t = 0.25; _sight()
	slow_t -= dt
	if slow_t <= 0.0: slow_t = 0.5; _towns(0.5); _check()
	income_t += dt
	if income_t >= Data.TOWN_EVERY:
		income_t = 0.0
		for d in dumps: if d.left < d.full and d.left > 0 or (d.left == 0 and randf() < 0.3): d.left += 1; d.node.visible = true
		for t in towns: if t.owner < 2: players[t.owner].earn(Data.TOWN_INCOME)
	for p in players:
		for k in p.powers: p.powers[k] = maxf(0.0, p.powers[k] - dt)
		if p.ai and not over: p.ai.tick(dt)
	_remains(dt)

func _sight() -> void:
	for t in 2:
		var eyes := []
		for e in ents:
			if e.team == t: eyes.append([e.p2, e.sight if not (e is Building) or e.done else 14.0])
		for tw in towns: if tw.owner == t: eyes.append([tw.p, 36.0])
		land.update_fog(t, eyes)
	for e in ents:
		var v := e.team == 0 or land.visible_to(0, e.p2)
		if e is Building: e.known = e.known or v or e.civ; e.visible = e.known
		else: e.visible = v
		if cam and v: e.set_lod(0 if cam.position.distance_to(e.position) < [55.0, 85.0, 130.0][Cfg.v.quality] else 1)
	if cam:
		for n in get_tree().get_nodes_in_group("plants"):
			var nearby: bool = cam.position.distance_to(n.position) < [70.0, 105.0, 150.0][Cfg.v.quality]; n.visible = nearby == (n.get_meta("lod") == 0)

func _towns(dt: float) -> void:
	for t in towns:
		var by := [0, 0]
		for e in near(t.p, 13.0):
			if e.team < 2 and not e.is_b and e.kind == "rifle": by[e.team] += 1
		var side := -1
		if by[0] > 0 and by[1] == 0: side = 0
		elif by[1] > 0 and by[0] == 0: side = 1
		if side >= 0 and side != t.owner:
			if t.by != side: t.by = side; t.prog = 0.0
			t.prog += dt / 8.0
			if t.prog >= 1.0:
				t.owner = side; t.prog = 0.0; t.by = -1; var c := colors[side]; t.node.set_instance_shader_parameter("tint", Color(c.r, c.g, c.b, 0)); players[side].add_xp(300, self)
				say("Town captured: +$%d a minute" % int(Data.TOWN_INCOME * 60 / Data.TOWN_EVERY) if side == 0 else "The enemy captured a town", t.p, side == 1); snd("ready" if side == 0 else "alarm", Vector2.INF)
		elif side == -1 or side == t.owner: t.prog = maxf(0.0, t.prog - dt / 8.0)

func _check() -> void:
	if over: return
	var alive := [false, false]
	for e in ents: if e is Building and e.team < 2: alive[e.team] = true
	if not (alive[0] and alive[1]): over = true; winner = 0 if alive[0] else 1; ended.emit(winner == 0)

# --- weapons ---------------------------------------------------------------------------------------

func shoot(by: Ent, tg: Ent, wp: Dictionary, from: Vector3) -> void:
	shot_count += 1
	var to := tg.mid(); var ok := true; var dir := (to - from).normalized(); var dist := from.distance_to(to)
	if tg.is_b:                                             # aim at the wall, not the middle
		to -= dir * minf(tg.r * 0.8, dist * 0.5); to.y = tg.position.y + randf_range(0.8, 2.6)
	if wp.has("acc"):
		var acc: float = wp.acc * (1.0 - 0.35 * dist / wp.range) if tg.armor != "drone" else 0.16
		if tg.armor == "infantry" and tg.crouch > 0.5: acc *= 0.8
		ok = randf() < acc or tg.is_b
		if not ok: to += Vector3(randf_range(-1.8, 1.8), 0, randf_range(-1.8, 1.8)); to.y = land.height(to.x, to.z) if tg.armor != "drone" else to.y
	elif wp.has("spread"): var a := randf() * TAU; to += Vector3(cos(a), 0, sin(a)) * wp.spread * randf(); to.y = land.height(to.x, to.z)
	elif not tg.is_b and tg.speed > 0.5: to += Vector3(tg.fwd().x, 0, tg.fwd().y) * tg.speed * dist / wp.speed
	dist = from.distance_to(to)
	shots.append({"a": from, "b": to, "t": 0.0, "d": maxf(dist / wp.speed, 0.02), "w": wp, "by": by, "team": by.team, "tg": tg, "ok": ok, "arc": dist * (0.30 if wp.has("arc") else 0.012), "dmg": wp.dmg * by.vet().dmg, "p": from, "smoke": 0.0})
	if eye(by.p2):
		fx.muzzle(from, dir if not wp.has("arc") else (dir + Vector3(0, 0.9, 0)).normalized(), 1.5 if wp.has("recoil") else (0.8 if wp.has("trail") else 0.38)); snd(wp.snd, by.p2)
	if wp.has("recoil") and by is Unit:
		var l := (Vector2(dir.x, dir.z)).rotated(by.rotation.y); by.pitch_v += -l.y * 1.1 * wp.recoil; by.bank_v += -l.x * 0.9 * wp.recoil

func _shots(dt: float) -> void:
	var draw := []; var show := not headless
	for i in range(shots.size() - 1, -1, -1):
		var s: Dictionary = shots[i]; s.t += dt; var f: float = s.t / s.d; var wp: Dictionary = s.w
		var tg: Ent = s.tg if is_instance_valid(s.tg) else null
		if tg and not tg.dead and s.ok and wp.has("trail") and not tg.is_b: s.b = s.b.lerp(tg.mid(), 0.2)
		if f >= 1.0:
			shots.remove_at(i); var by: Ent = s.by if is_instance_valid(s.by) else null
			var hits: bool = tg != null and not tg.dead and s.ok and (tg.is_b or tg.mid().distance_to(s.b) < tg.r + 1.4)
			if wp.has("splash"):
				if hits: hurt(tg, s.dmg, wp.type, s.team, by, Vector2(s.b.x - s.a.x, s.b.z - s.a.z))
				blast(s.b, wp.splash, s.dmg * (0.55 if not wp.has("arc") else 0.9), wp.type, s.team, by, 1.9 if wp.has("arc") else (1.05 if wp.has("recoil") else 0.85), tg if hits else null)
			else:
				if hits: hurt(tg, s.dmg, wp.type, s.team, by, Vector2(s.b.x - s.a.x, s.b.z - s.a.z))
				if eye(Vector2(s.b.x, s.b.z)): fx.hit(s.b, hits and tg.armor != "infantry" and not tg.is_b)
			continue
		var q: Vector3 = s.a.lerp(s.b, f); q.y += 4.0 * s.arc * f * (1.0 - f)
		var d: Vector3 = (q - s.p).normalized() if s.t > dt else (s.b - s.a).normalized()
		if show and eye(Vector2(q.x, q.z)):
			if wp.has("trail"):
				draw.append([q, d, 1.6, 0.16, Color(1.0, 0.7, 0.3)])
				for k in 2: fx.puff(q.lerp(s.p, k * 0.5), fx.rnd(0.4), 0.25, 1.3, 1.4, Color(0.75, 0.73, 0.7, 0.42))
			elif wp.has("arc"): draw.append([q, d, 1.4, 0.12, Color(0.6, 0.45, 0.3)])
			elif wp.has("recoil"): draw.append([q, d, 5.0, 0.16, Color(1.0, 0.62, 0.25)])
			else: draw.append([q, d, 4.0, 0.045, Color(1.0, 0.78, 0.4)])
		s.p = q
	if show and cam: fx.tracers(draw, cam.position)

func hurt(e: Ent, amount: float, type: String, team: int, by: Ent, dir := Vector2.ZERO) -> void:
	if e.dead: return
	e.hp -= Data.damage(amount, type, e.armor); e.last_hit = time
	if e.team == 0 and time - last_alarm > 14.0 and (e.is_b or e.kind == "truck" or e.kind == "digger") and team == 1:
		last_alarm = time; last_alert = e.p2; say("Your %s is under attack" % e.data.name.to_lower(), e.p2, true); snd("alarm", Vector2.INF)
	if e.hp <= 0.0: kill(e, team, by, dir); return
	if by and not by.dead and by.team != e.team and e is Unit and e.target == null and e.can_hit(by) and e.order == "idle" and e.gap_to(by) < 75.0:
		e.target = by
		if not e.in_range(by): e.give("amove", by.p2, by.p2)

func kill(e: Ent, team: int, by: Ent, dir := Vector2.ZERO) -> void:
	if e.dead: return
	e.dead = true; var cost: float = e.data.get("cost", 0) / float(e.data.get("count", 1))
	if team < 2 and team != e.team:
		if e.team < 2: players[team].killed += 1; players[team].add_xp(cost * 0.8, self)
		if by and not by.dead and e.team < 2: by.gain(clampf(cost / 700.0, 0.12, 2.0))
	if e.team < 2: players[e.team].lost += 1
	var p := e.position; var show := eye(e.p2)
	if e is Drone:
		if show: fx.explosion(p, 0.6)
		gone(e); return
	if e is Building: _collapse(e); return
	ents.erase(e); e.select(false)
	if e.armor == "infantry":
		if show: snd("hurt", e.p2, -8.0)
		var u: Unit = e; var f: float = u.boom; var dr := Vector3(dir.x, 0, dir.y).normalized()
		corpses.append({"n": e, "v": dr * (1.2 + f * randf_range(3, 6)) + Vector3(0, f * randf_range(5, 9), 0), "t": 0.0, "a": 0.0, "side": 1.0 if randf() < 0.5 else -1.0, "spin": f * randf_range(-6, 6)})
		if corpses.size() > 50: corpses[0].n.queue_free(); corpses.pop_front()
		return
	# vehicles burn and stay as wrecks
	e.tint(1.0)
	if show or not headless:
		fx.explosion(p + Vector3(0, 0.6, 0), 1.7 if e.armor == "heavy" else 1.35); snd("boom", e.p2); shake(e.p2, 0.7)
		if e.turret and e.armor == "heavy" and randf() < 0.65:
			var tr := e.turret.global_transform; var b := fx.chunk(tr.origin + Vector3(0, 0.7, 0), Vector3(randf_range(-3, 3), randf_range(9, 14), randf_range(-3, 3)), e.model.turret, Color(0.1, 0.1, 0.1, 1.0), 25.0, true)
			if b: e.turret.visible = false
	land.paint(e.p2, e.r * 1.5, 1, 0.8)
	wrecks.append({"p": e.p2, "node": e, "value": int(cost * 0.2), "t": 80.0, "s": 0.0})

func drop_wreck(wk: Dictionary) -> void: wk.t = 0.0

func _collapse(b: Building) -> void:
	var show := eye(b.p2) or b.civ; var sz: Vector2 = b.data.size
	if show:
		for i in int(sz.x * sz.y / 24.0) + 3:
			var q := b.position + Vector3(randf_range(-0.5, 0.5) * sz.x, 0.6, randf_range(-0.5, 0.5) * sz.y).rotated(Vector3.UP, b.rotation.y)
			fx.puff(q, fx.rnd(2.5) + Vector3(0, randf_range(1.5, 5), 0), 2.0, 8.5, randf_range(2.8, 5.5), Color(fx.dust.lerp(Color(0.45, 0.42, 0.4), randf()), 0.6), 0, 0.1, 1.2)
		if not b.civ: fx.explosion(b.position + Vector3(0, 1.5, 0), 2.6)
		for i in 10: fx.chunk(b.position + Vector3(randf_range(-0.4, 0.4) * sz.x, randf_range(2, 5), randf_range(-0.4, 0.4) * sz.y), fx.rnd(5.0) + Vector3(0, 5, 0))
		snd("collapse", b.p2, 3.0); shake(b.p2, 1.4)
	var n := MeshInstance3D.new(); n.mesh = Art.get_model("ruin_" + b.kind, 0).hull; n.position = b.position; n.rotation.y = b.rotation.y; n.scale.y = 0.05; add_child(n); n.set_instance_shader_parameter("tint", Color(0.5, 0.5, 0.5, 0.25))
	ruins.append({"n": n, "h": b, "t": 0.0, "civ": b.civ}); land.paint(b.p2, sz.length() * 0.6, 1, 0.6)
	ents.erase(b)
	for c in b.get_children(): if c is StaticBody3D: c.queue_free()
	if not b.civ:
		land.block_rect(b.p2, sz, b.rotation.y, false, 0.8); players[b.team].recount(self)
		if b.team == 0: say("%s lost" % b.data.name, b.p2, true)
		elif b.known: say("Enemy %s destroyed" % b.data.name.to_lower(), b.p2)

func shake(p: Vector2, s: float) -> void:
	if cam: cam.shake = maxf(cam.shake, s * clampf(1.4 - cam.at.distance_to(p) / 110.0, 0.0, 1.0))

func blast(p: Vector3, rad: float, dmg: float, type: String, team: int, by: Ent, vis := 1.0, skip: Ent = null) -> void:
	var c := Vector2(p.x, p.z); var gy := land.height(c.x, c.y)
	for e in near(c, rad):
		if e == skip or e.dead: continue
		var d: float = maxf(0.0, e.p2.distance_to(c) - e.r * 0.8)
		if d > rad or (e.armor == "drone" and e.position.y - p.y > rad): continue
		var a := dmg * (1.0 - 0.7 * d / rad) * (0.3 if e.team == team else 1.0)
		if e is Unit: e.boom = vis; e.rock(c, vis * 3.0 * (1.0 - 0.6 * d / rad))
		hurt(e, a, type, team, by, e.p2 - c)
		if is_instance_valid(e) and e is Unit and not e.dead: e.boom = 0.0
	if p.y < gy + 2.2 and vis > 0.9:
		var hard := false
		for e in near(c, 0.5): if e.is_b: hard = true
		if not hard and not wet(c): land.crater(c, vis * 1.9, vis * 0.55); land.paint(c, vis * 3.3, 1, 0.75)
	for t in land.trees_near(c, rad * 0.8): fell(t, Vector3(t.p.x - c.x, 0, t.p.y - c.y))
	if eye(c): fx.explosion(p, vis, true); snd("boom" if vis > 0.95 else "pop", c, 0.0 if vis < 1.5 else 3.0); shake(c, vis * 0.45)

func fell(t: Dictionary, dir: Vector3) -> void:
	land.drop_tree(t)
	if not headless: fx.fell(t, dir)

func _remains(dt: float) -> void:
	for i in range(corpses.size() - 1, -1, -1):
		var c: Dictionary = corpses[i]; var n: Node3D = c.n; c.t += dt
		var g := land.height(n.position.x, n.position.z)
		if c.t < 3.0:
			c.v.y -= 14.0 * dt; n.position += c.v * dt
			if n.position.y <= g: n.position.y = g; c.v = c.v * 0.6; c.v.y = 0.0; c.spin *= 0.8
			c.a = move_toward(c.a, 1.0, dt * 2.6); n.rotation.y += c.spin * dt * 0.5; var e := smoothstep(0.0, 1.0, c.a); n.body.rotation.x = -PI * 0.5 * e * c.side; n.body.position.y = 0.16 * e
		elif c.t > 26.0: n.position.y -= dt * 0.12
		if c.t > 30.0: n.queue_free(); corpses.remove_at(i)
	for i in range(wrecks.size() - 1, -1, -1):
		var k: Dictionary = wrecks[i]; k.t -= dt; k.s -= dt
		if k.s < 0.0 and k.t > 18.0 and eye(k.p):
			k.s = 0.2; var q: Vector3 = k.node.position + Vector3(0, 1.3, 0); fx.puff(q + fx.rnd(0.6), Vector3(0.7, 3.4, 0.2), 0.7, 4.2, 3.4, Color(0.17, 0.16, 0.15, 0.6), 0, 0.2)
			if k.t > 45.0: fx.puff(q + fx.rnd(0.7), Vector3(0, 2.6, 0), 0.9, 0.4, 0.6, Color(1.0, 0.45, 0.12, 0.9), 3.2)
		if k.t < 0.0: k.node.position.y -= dt * 0.5
		if k.t < -5.0: k.node.queue_free(); wrecks.remove_at(i)
	for i in range(ruins.size() - 1, -1, -1):
		var q: Dictionary = ruins[i]; q.t += dt
		if q.h: q.h.position.y -= dt * (3.0 + q.t * 9.0); q.h.rotation.z += dt * 0.06; q.n.scale.y = minf(1.0, q.n.scale.y + dt * 1.1); if q.t > 1.7: q.h.queue_free(); q.h = null
		if not q.civ and q.t > 60.0: q.n.position.y -= dt * 0.4
		if not q.civ and q.t > 66.0: q.n.queue_free(); ruins.remove_at(i)

# --- supplies ----------------------------------------------------------------------------------------

func best_depot(team: int, p: Vector2) -> Building:
	var best: Building = null; var bd := 1e9
	for e in ents:
		if e is Building and e.team == team and e.done and e.kind == "depot" and e.p2.distance_to(p) < bd: bd = e.p2.distance_to(p); best = e
	return best

func send_truck(u: Unit) -> void:
	if u.load_n > 0: u.order = "gather"; u.phase = "home"; u.job = dumps[0]; return
	var from := best_depot(u.team, u.p2); var c := from.p2 if from else u.p2; var best: Variant = null; var bs := 1e9
	for d in dumps:
		if d.left <= 0: continue
		var busy := 0
		for e in ents: if e.kind == "truck" and e != u and e.team == u.team and e.order == "gather" and e.job == d: busy += 1
		var s: float = c.distance_to(d.p) + busy * 9.0
		if s < bs: bs = s; best = d
	if best == null or from == null: u.order = "idle"; return
	u.give("gather", best.p + (u.p2 - best.p).normalized() * 7.0, best)

func take_box(d: Dictionary) -> void:
	d.left -= 1; var f: float = float(d.left) / d.full; d.node.scale = Vector3(0.55 + 0.45 * f, 0.25 + 0.75 * f, 0.55 + 0.45 * f); d.node.visible = d.left > 0

func add_crate(p: Vector2, value: int) -> void:
	var n := Node3D.new(); add_child(n); var m := MeshKit.new(0); Models.crate(m, Vector3(0, 0.7, 0), 1.5)
	var a := MeshInstance3D.new(); a.mesh = m.done(); n.add_child(a); var k := MeshKit.new(0); k.paint(Color(0.80, 0.78, 0.70), 0.9).ball(Vector3(0, 4.6, 0), Vector3(2.4, 1.6, 2.4), 16, true)
	for i in 8: k.paint(Color(0.2, 0.2, 0.2)).cyl(Vector3(cos(i * PI / 4) * 2.4, 4.6, sin(i * PI / 4) * 2.4), Vector3(0, 1.3, 0), 0.015, 0.015, 4, false)
	var c := MeshInstance3D.new(); c.mesh = k.done(); n.add_child(c); n.position = land.pos3(p) + Vector3(0, 48, 0); n.reset_physics_interpolation(); crates.append({"p": p, "value": value, "node": n, "chute": c})

func _crates(dt: float) -> void:
	crate_t -= dt
	if crate_t < 0.0:                                       # a neutral air drop somewhere in the middle
		crate_t = 95.0; var p := Terrain.xz(randf_range(-55, 55), randf_range(-70, 70)); var c := land.cell_mid(land.free_cell(land.cell(p)))
		if not wet(c): add_crate(c, 500); say("Supplies dropped near the river: $500 to whoever gets there first", c)
	for i in range(crates.size() - 1, -1, -1):
		var k: Dictionary = crates[i]; var n: Node3D = k.node; var g := land.height(k.p.x, k.p.y)
		if n.position.y > g: n.position.y = maxf(g, n.position.y - dt * 7.0); n.rotation.y += dt * 0.2; if n.position.y <= g: k.chute.visible = false; n.reset_physics_interpolation()
		if n.position.y > g + 0.5: continue
		for e in near(k.p, 2.6):
			if e is Unit and e.team < 2:
				players[e.team].earn(k.value); if e.team == 0: say("+$%d supplies" % k.value, k.p); snd("cash", k.p)
				n.queue_free(); crates.remove_at(i); break

# --- powers -------------------------------------------------------------------------------------------

func use_power(t: int, n: String, p: Vector2) -> bool:
	var pl := players[t]
	if not pl.powers.has(n) or pl.powers[n] > 0.0: return false
	pl.powers[n] = Data.POWERS[n].cool
	match n:
		"drop": for i in 3: add_crate(land.cell_mid(land.free_cell(land.cell(p + Vector2(cos(i * 2.1), sin(i * 2.1)) * 4.0))), 500)
		"strike":
			var d: Vector2 = (p - Terrain.BASES[t]).normalized(); var m := MeshInstance3D.new(); m.mesh = Art.get_model("plane", 0).hull; add_child(m); m.position = Vector3(p.x - d.x * 260, 46, p.y - d.y * 260); m.rotation.y = atan2(-d.x, -d.y); m.reset_physics_interpolation()
			strikes.append({"n": m, "d": d, "p": p, "s": -260.0, "team": t, "k": 0}); snd("jet", Vector2.INF)
			if t == 1 and land.visible_to(0, p): say("Enemy airstrike incoming", p, true)
		"swarm":
			var d: Vector2 = (p - Terrain.BASES[t]).normalized(); var tg: Array[Ent] = []
			for e in near(p, 32.0): if e.team != t and e.team != 2 and e.armor != "drone": tg.append(e)
			tg.sort_custom(func(a, b): return a.data.cost > b.data.cost)
			for i in 6:
				var q: Vector2 = p - d * 85.0 + d.orthogonal() * (i - 2.5) * 5.0; var e: Ent = tg[i % tg.size()] if not tg.is_empty() else null
				var dr := spawn_drone(t, Vector3(q.x, land.ground(q.x, q.y) + 16.0, q.y), e, null)
				if e == null: dr.vel = Vector3(d.x, 0, d.y) * 24.0
			if t == 1 and land.visible_to(0, p): say("Enemy drone swarm", p, true)
	return true

func _air(dt: float) -> void:
	for i in range(strikes.size() - 1, -1, -1):
		var s: Dictionary = strikes[i]; s.s += dt * 95.0; var q: Vector2 = s.p + s.d * s.s; s.n.position = Vector3(q.x, 46.0, q.y)
		if s.k < 7 and s.s > -70.0 + s.k * 7.0:                 # bombs keep the plane's speed as they fall
			var a: Vector2 = s.p + s.d * (-24.0 + s.k * 8.0) + Vector2(randf_range(-2, 2), randf_range(-2, 2)); s.k += 1
			shots.append({"a": s.n.position, "b": land.pos3(a), "t": 0.0, "d": 1.15, "w": {"type": "blast", "splash": 8.5, "arc": true, "speed": 40.0}, "by": null, "team": s.team, "tg": null, "ok": true, "arc": 6.0, "dmg": 420.0, "p": s.n.position, "smoke": 0.0})
		if s.s > 300.0: s.n.queue_free(); strikes.remove_at(i)

# --- orders (used by the player and by the computer) ---------------------------------------------------

func can_place(k: String, p: Vector2, yaw: float, team: int) -> bool:
	var s: Vector2 = Data.BUILDINGS[k].size; var lo := 1e9; var hi := -1e9
	if maxf(absf(p.x), absf(p.y)) > 150.0 or not land.visible_to(team, p): return false
	for j in range(-3, 4):
		for i in range(-3, 4):
			var q := p + Vector2(i / 6.0 * (s.x + 2.5), j / 6.0 * (s.y + 2.5)).rotated(-yaw)
			if land.nav.is_point_solid(land.cell(q)) or land.on_bridge(q.x, q.y): return false
			var h := land.ground(q.x, q.y); lo = minf(lo, h); hi = maxf(hi, h)
	if hi - lo > 1.8 or lo < Terrain.WATER + 0.3: return false
	for d in dumps: if d.left > 0 and d.p.distance_to(p) < 9.0 + s.length() * 0.5: return false
	for t in towns: if t.p.distance_to(p) < 5.0 + s.length() * 0.5: return false
	for e in near(p, s.length() * 0.5): if e.team != team and not e.is_b: return false
	return true

func has(team: int, k: String) -> bool:
	for e in ents: if e is Building and e.team == team and e.kind == k and e.done: return true
	return false

func place(k: String, p: Vector2, yaw: float, digger: Unit) -> Building:
	var d: Dictionary = Data.BUILDINGS[k]
	if d.has("needs") and not has(digger.team, d.needs): return null
	if not can_place(k, p, yaw, digger.team) or not players[digger.team].pay(d.cost): return null
	var b := add_building(k, digger.team, p, yaw)
	for e in near(p, d.size.length() * 0.5 + 3.0):          # own units step aside
		if e is Unit and land.nav.is_point_solid(land.cell(e.p2)): e.p2 = land.cell_mid(land.free_cell(land.cell(e.p2)))
	digger.give("build", b.edge(digger.p2), b); return b

func train(b: Building, k: String) -> bool:
	var d: Dictionary = Data.UNITS[k]
	if not b.done or d.from != b.kind or b.queue.size() >= 8 or (d.has("needs") and not has(b.team, d.needs)): return false
	if not players[b.team].pay(d.cost): return false
	b.queue.append(k); return true

func untrain(b: Building, i: int) -> void:
	if i >= b.queue.size(): return
	players[b.team].money += Data.UNITS[b.queue[i]].cost; b.queue.remove_at(i); if i == 0: b.qt = 0.0

func sell(b: Building) -> void:
	players[b.team].money += int(b.data.cost * (0.5 if b.done else 1.0 - 0.5 * b.prog))
	for k in b.queue: players[b.team].money += Data.UNITS[k].cost
	b.dead = true; _collapse(b)

func deploy(b: Building, k: String) -> void:
	var d: Dictionary = Data.UNITS[k]; var n: int = d.get("count", 1); var out := b.p2 + Vector2(0, -b.data.size.y * 0.5 - 4.0).rotated(-b.rotation.y); squads += 1; var list: Array[Unit] = []
	for i in n:
		var p := land.cell_mid(land.free_cell(land.cell(out + Vector2(i * 1.3 - n * 0.6, 0)))) + Vector2(randf_range(-0.7, 0.7), randf_range(-0.7, 0.7)); var u := add_unit(k, b.team, p, b.rotation.y); u.squad = squads; list.append(u)
	if k == "truck": send_truck(list[0])
	elif b.rally != Vector2.INF: order_move(list, b.rally, false)
	else: order_move(list, out + Vector2(randf_range(-7, 7), -randf_range(3, 9)).rotated(-b.rotation.y), false)
	if b.team == 0: snd("ready", b.p2, -6.0)

## Spread a group around a point, keeping its rough shape so lines do not cross.
func order_move(list: Array, p: Vector2, attack: bool) -> void:
	if list.is_empty(): return
	var c := Vector2.ZERO; var big := 0.0
	for u in list: c += u.p2; big = maxf(big, u.r)
	c /= list.size(); var gap := maxf(1.7, big * 2.0 + 1.0); var spots: Array[Vector2] = [p]; var ringn := 1
	var dir := (p - c).normalized() if p.distance_to(c) > 2.0 else Vector2.UP
	while spots.size() < list.size() * 3 and ringn < 14:
		for i in range(-ringn, ringn + 1):
			for j in range(-ringn, ringn + 1):
				if maxi(absi(i), absi(j)) != ringn: continue
				var q := p + (dir.orthogonal() * i + dir * j) * gap
				if absf(q.x) < 155 and absf(q.y) < 155 and not land.nav.is_point_solid(land.cell(q)): spots.append(q)
		ringn += 1
	spots.sort_custom(func(a, b): return a.distance_squared_to(p) < b.distance_squared_to(p)); spots.resize(mini(spots.size(), list.size()))
	var left := list.duplicate(); left.sort_custom(func(a, b): return a.p2.distance_squared_to(p) < b.p2.distance_squared_to(p))
	for u in left:
		var bi := 0; var bd := 1e9
		for i in spots.size():
			var d := (spots[i] - p).distance_squared_to(u.p2 - c); if d < bd: bd = d; bi = i
		var s := spots[bi] if not spots.is_empty() else p
		if spots.size() > 1: spots.remove_at(bi)
		u.give("amove" if attack and not u.weap.is_empty() else "move", s, s)
