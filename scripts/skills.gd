class_name Skills
## Everything special that is not simply shooting: auras, hiding, smoke, burning ground, abilities, command powers, superweapons.

const FIELDS := {"fire": ["fire", 0.5]}                  # kind of damage, how often

# --- twice a second: who helps whom, who is hidden ------------------------------------------------------------

static func auras(w: World) -> void:
	var now := w.time; w.guards.clear(); w.jammers.clear()
	var dim: Array[Ent] = []; var bugs: Array[Ent] = []        # the few that can be found or jammed
	for e in w.ents:
		if e.team > 7 or e.dead: continue
		e.spotted = 0; _cloak(w, e)
		if e.cloaked: dim.append(e)
		if e is Drone: bugs.append(e)
	for e in w.ents.duplicate():
		if e.team > 7 or e.dead or (e.is_b and not e.done) or (e is Unit and (e.down > 0.0 or e.stun > now)): continue
		var d: Dictionary = e.data; var sd: int = w.side[e.team]
		if d.has("detect"): for o in dim: if w.foe(o.team, e.team) and o.p2.distance_squared_to(e.p2) < (d.detect + o.r) * (d.detect + o.r): o.spotted |= 1 << sd
		if d.has("guard"): w.guards.append(e)
		if d.has("jam"):
			w.jammers.append(e)
			for o in bugs: if w.foe(o.team, e.team) and o.p2.distance_squared_to(e.p2) < (d.jam + 1.0) * (d.jam + 1.0): o.jam_t = now + 0.8
		if d.has("aura"):
			var rad := 28.0 * (2.0 if d.aura == "link" and w.players[e.team].flag("widelink") else 1.0)
			for o in w.near(e.p2, rad):
				if o.team > 7 or w.side[o.team] != sd: continue
				match d.aura:
					"link": if o.data.has("link"): o.link = now + 1.0
					"robot": if o.data.has("robot"): o.link = now + 1.0
					"wind": if o.data.has("steppe"): o.wind = now + 1.0
					"shield": if o != e: o.shield = now + 1.0
					"dug": if o is Unit and o.data.has("dug") and absf(o.speed) < 0.3: o.still_t = maxf(o.still_t, 5.5)
		if (d.has("heal") or d.has("fix")) and not (d.has("camp") and absf(e.speed) > 0.3):
			var rad2 := 9.0 if e is Unit and e.inf else 18.0
			for o in w.near(e.p2, rad2):
				if o.team > 7 or w.side[o.team] != sd or o.is_b or o.hp >= o.maxhp or now - o.last_hit < 2.0: continue
				if o.armor == "infantry" and d.has("heal") and o.down <= 0.0: o.hp = minf(o.maxhp, o.hp + d.heal * 0.5)
				elif o.armor in ["light", "heavy"] and d.has("fix"): o.hp = minf(o.maxhp, o.hp + d.fix * 0.5 * o.maxhp / 400.0)
			if d.has("medic"): for o in w.near(e.p2, rad2 * 0.5): if o is Unit and o.down > 0.0 and o.inside == null and w.side[o.team] == sd and (e.is_b or absf(e.speed) < 0.5): o.aid += 0.14

static func _cloak(w: World, e: Ent) -> void:
	if e.is_b and e.data.has("field"): e.cloaked = e.data.has("stealth"); return
	var quiet: bool = w.time - e.shot_at > 4.0 and w.time - e.last_hit > 1.5; var s: String = e.data.get("stealth", "")
	var still: bool = e.is_b or (e is Unit and e.still_t > 2.0 and not e.hid)
	e.cloaked = quiet and (s == "always" or (s == "still" and still) or e.veil > w.time or (still and not e.is_b and w.netted(e.p2)))
	if e is Air and e.data.has("jet") and e.order == "attack" and is_instance_valid(e.target) and e.p2.distance_to(e.target.p2) < 60.0: e.cloaked = false
	if e.cloaked and s != "always": for o in w.foes_near(e.team, e.p2, 10.0, 1): if not o.is_b: e.spotted |= 1 << w.side[o.team]

# --- smoke and burning ground ---------------------------------------------------------------------------------

## Also drawn on joined PCs: the host sends the same line.
static func cloud(w: World, k: String, p: Vector2, r: float, t: float) -> void: w.ev(["cl", k, p, r, t]); w.smokes.append({"k": k, "p": p, "r": r, "t": t, "e": 0.0}); w.smoky = true; w.snd("pop", p)
static func burn(w: World, k: String, p: Vector2, r: float, t: float, dps: float, team: int, by: Ent) -> void:
	for f in w.fields: if f.k == k and f.team == team and f.p.distance_to(p) < f.r * 0.6: f.t = maxf(f.t, t); f.r = maxf(f.r, r); return
	w.ev(["bu", k, p, r, t]); w.fields.append({"k": k, "p": p, "r": r, "t": t, "dps": dps, "team": team, "by": by, "n": 0.0, "e": 0.0}); w.land.paint(p, r * 0.9, 1, 0.7)

static func step_clouds(w: World, dt: float) -> void:
	for i in range(w.smokes.size() - 1, -1, -1):
		var s: Dictionary = w.smokes[i]; s.t -= dt; s.e -= dt
		if s.t <= 0.0: w.smokes.remove_at(i); w.smoky = not w.smokes.is_empty(); continue
		if s.e <= 0.0 and w.eye(s.p):
			s.e = 0.10 if s.r < 16.0 else 0.06; var a := randf() * TAU; var d: float = sqrt(randf()) * s.r; var c: Color = {"smoke": Color(0.80, 0.875, 0.98, 0.62), "dust": Color(w.fx.dust, 0.5), "snow": Color(0.92, 0.94, 0.97, 0.5)}[s.k]
			w.fx.puff(w.land.pos3(s.p + Vector2(cos(a), sin(a)) * d) + Vector3(0, randf_range(0.5, 2.5), 0), Vector3(randf_range(-0.6, 0.6), 0.35, randf_range(-0.6, 0.6)) if s.k == "smoke" else Vector3(5.0, 0.2, 2.0), 2.0, 6.0 if s.r < 16.0 else 11.0, 3.4, c, 0.0, 0.0, 0.8)
	for i in range(w.fields.size() - 1, -1, -1):
		var f: Dictionary = w.fields[i]; f.t -= dt; f.n -= dt; f.e -= dt
		if f.t <= 0.0: w.fields.remove_at(i); continue
		if f.e <= 0.0 and w.eye(f.p):
			f.e = 0.05; var a := randf() * TAU; var q: Vector3 = w.land.pos3(f.p + Vector2(cos(a), sin(a)) * sqrt(randf()) * f.r)
			w.fx.puff(q + Vector3(0, 0.3, 0), Vector3(0, randf_range(1.6, 3.0), 0), 0.9, 0.3, 0.7, Color(1.0, 0.48, 0.13, 0.85), 3.0)
			if randf() < 0.3: w.fx.puff(q + Vector3(0, 1.5, 0), Vector3(0.5, 2.4, 0), 0.8, 3.6, 2.6, Color(0.07, 0.065, 0.06, 0.5), 0.0, 0.1)
			if w.lamps and w.dark > 0.1: w.lamps.flash(f.p, f.r * 2.5, Color(1.0, 0.5, 0.2) * 0.8, 0.12)
		if f.n <= 0.0 and not w.puppet:
			f.n = 0.5; var by: Ent = f.by if is_instance_valid(f.by) else null
			for e in w.near(f.p, f.r): if not (e.armor in ["air", "drone"]) and not e.civ_house(): w.hurt(e, f.dps * 0.5, FIELDS[f.k][0], f.team, by)

# --- abilities of units -----------------------------------------------------------------------------------------

static func ready(w: World, u: Unit, n: String) -> bool: return u.data.get("abil", []).has(n) and u.abil_cd.get(n, -1.0) <= w.time and u.down <= 0.0 and u.stun <= w.time

static func order(w: World, u: Unit, n: String, p: Vector2, tg: Ent) -> bool:
	if not ready(w, u, n) or u.inside: return false
	var a: Dictionary = Army.ABIL[n]
	if a.at == "ent" and (tg == null or not w.foe(tg.team, u.team)): return false
	u.give("skill", p if tg == null else tg.p2, {"n": n, "p": p, "tg": tg}); return true

static func step(w: World, u: Unit, _dt: float) -> void:
	var j: Dictionary = u.job; var a: Dictionary = Army.ABIL[j.n]
	if a.at == "ent" and (not is_instance_valid(j.tg) or j.tg.dead): u.give("idle"); return
	var p: Vector2 = j.tg.p2 if a.at == "ent" else j.p; var d := u.p2.distance_to(p)
	if d > a.get("range", 0.0):
		if u.arrived: if u.phase == "x": u.give("idle")
		else: u.phase = "x"; u.go(p)
		return
	u.halt(); u.rotation.y = atan2(u.p2.x - p.x, u.p2.y - p.y); u.abil_cd[j.n] = w.time + a.cool; w.ev(["cd", u.id, j.n]); u.give("idle"); use(w, u, j.n, p, j.tg)
	for x in w.near(u.p2, 7.0): if x is Unit and x.squad == u.squad and x.kind == u.kind and x != u and j.n in ["smoke", "stun"]: x.abil_cd[j.n] = w.time + a.cool      # one grenade per squad

static func use(w: World, u: Unit, n: String, p: Vector2, tg: Ent) -> void:
	match n:
		"smoke": w.lob(u, p, 0.9, func(): cloud(w, "smoke", p, 8.5, 18.0))
		"stun": w.lob(u, p, 0.8, func():
			w.ev(["x", w.land.pos3(p), 2.0, 0.5]); w.blast_fx(w.land.pos3(p) + Vector3(0, 0.6, 0), 2.0, 0.5)
			for e in w.near(p, 7.0):
				if not w.foe(e.team, u.team) and e.team < 8: continue
				if e is Unit and e.inf: e.stun = w.time + 6.0; e.suppress()
				for x in e.holds.duplicate(): if is_instance_valid(x) and w.foe(x.team, u.team): x.stun = w.time + 7.0; w.hurt(x, 22.0, "micro", u.team, u))
		"mark": tg.marked = w.time + 15.0; w.ev(["mk", tg.id]); w.snd("select", u.p2)
		"callair": w.say(u.team, "Jet on its way", p); w.later(3.0, func(): w.bombs(u.team, p, (p - u.p2).normalized(), 2, 10.0, 520.0, 9.0))
		"pulse": pulse(w, u.team, p, 15.0, 10.0)
		"layline": w.add_building("mines", u.team, w.land.clamp_in(p), atan2(u.p2.x - p.x, u.p2.y - p.y), true)

## Electronics stop: vehicles, drones, buildings. Soldiers do not notice.
static func pulse(w: World, t: int, p: Vector2, r: float, sec: float) -> void:
	w.ev(["pu", p, r]); show_pulse(w, p, r)
	for e in w.near(p, r):
		if not w.foe(e.team, t): continue
		if e is Drone: e.jam_t = w.time + 9.0
		elif e.is_b or e.armor in ["light", "heavy", "ship"]: e.stun = w.time + sec
		elif e.armor == "air": w.hurt(e, 120.0, "blast", t, null)
static func show_pulse(w: World, p: Vector2, r: float) -> void:
	w.snd("static", p, 4.0)
	if not w.eye(p): return
	for i in 40: var a := TAU * i / 40.0; w.fx.puff(w.land.pos3(p) + Vector3(0, 1.2, 0), Vector3(cos(a), 0.05, sin(a)) * r * 1.6, 0.6, 1.6, 0.7, Color(0.45, 0.68, 1.0, 0.8), 3.0, 0.0, 0.6)
	w.fx.light(w.land.pos3(p) + Vector3(0, 4, 0), 9.0, r * 1.6)

# --- command powers -----------------------------------------------------------------------------------------------

static func power(w: World, t: int, n: String, p: Vector2) -> void:
	var pl := w.players[t]; var lv: int = pl.plv.get(n, 1); var d: Vector2 = (p - pl.home).normalized(); if d == Vector2.ZERO: d = Vector2.UP
	var rad: float = Army.POWERS[n].get("r", 10.0)
	match n:
		"airdrop", "convoy", "parcel", "karvon": for i in 3: w.add_crate(w.land.cell_mid(w.land.free_cell(w.land.cell(p + Vector2(cos(i * 2.1), sin(i * 2.1)) * 4.0))), 500)
		"eye", "falcon", "aurora": watch(w, t, p, rad, 30.0)
		"satellite": watch(w, t, p, rad, 25.0)
		"strike": w.bombs(t, p, d, 7 if lv < 2 else 12, 8.0, 420.0, 8.5); w._warn(t, p, "Enemy airstrike incoming")
		"swarm": swarm(w, t, p, d, 6 if lv < 2 else 10); w._warn(t, p, "Enemy drone swarm")
		"para":
			w.flyby(t, p, d)
			for q in lv: for i in 4: chute(w, "us_rifles", t, p + d * (q * 6.0 - 4.0) + d.orthogonal() * (i * 3.0 - 4.5), 0.4 * i + q * 0.5, 1)
		"riders": for i in 2 + lv: var u := w.add_unit("gun", t, w.land.cell_mid(w.land.free_cell(w.land.cell(w.land.clamp_in(p - d * 30.0 + d.orthogonal() * (i * 5.0 - 5.0))))), atan2(-d.x, -d.y)); u.give("amove", p + d.orthogonal() * (i * 5.0 - 5.0))
		"barrage":
			w._warn(t, p, "Enemy artillery barrage")
			for i in 12 + 8 * lv: var q := _in(p, rad); w.later(1.5 + i * 0.28, func(): w.shell(t, pl.home, q, 1.6, 170.0, 7.0))
		"katyusha":
			w._warn(t, p, "Enemy rockets incoming")
			for i in 40: var q := _in(p, rad); w.later(1.0 + i * 0.14, func(): w.shell(t, pl.home, q, 1.7, 125.0, 6.0, true))
		"gunship":
			w.flyby(t, p, d, true); w._warn(t, p, "Enemy gunship overhead")
			for i in 50: w.later(3.0 + i * 0.4, func(): gun_from_above(w, t, p, rad, i))
		"overdrive": for e in w.near(p, rad): if e.team < 8 and w.side[e.team] == w.side[t]: e.frenzy = w.time + 20.0
		"gur": for e in w.near(p, rad): if e.team < 8 and w.side[e.team] == w.side[t]: e.gur = w.time + 25.0
		"blackout": pulse(w, t, p, rad, 20.0); w._warn(t, p, "Enemy blackout: vehicles and buildings stopped")
		"whiteout": cloud(w, "snow", p, rad, 28.0)
		"dust": cloud(w, "dust", p, rad, 28.0)
		"scatter": w.flyby(t, p, d); for i in 2: var q := w.land.clamp_in(p + d * (i * 9.0 - 4.5)); w.later(2.2, func(): w.add_building("mines", t, q, atan2(-d.x, -d.y), true))
		"dig":
			var yaw := atan2(-d.x, -d.y)
			var side := Vector2(6.0, 0).rotated(-yaw); var j := Dig.face_out(Dig.lay("trench", p - side * 1.3, p + side * 1.3, 0), p - d * 60.0)
			for i in j.size() - 1: var c := (j[i] + j[i + 1]) * 0.5; var e := j[i + 1] - j[i]; var y := atan2(-e.y, e.x); if w.can_place("trench", c, y, t): w.add_building("trench", t, c, y, true)
			for x in [["nest", -8.0, 2.0], ["nest", 8.0, 2.0], ["wire", -6.0, -9.0], ["wire", 6.0, -9.0]]:
				var q: Vector2 = p + Vector2(x[1], x[2]).rotated(-yaw); if w.can_place(x[0], q, yaw, t): w.add_building(x[0], t, q, yaw, true)
		"fixall": for e in w.near(p, rad): if e.team < 8 and w.side[e.team] == w.side[t] and e is Unit: e.hp = minf(e.maxhp, e.hp + e.maxhp * (0.35 + 0.25 * lv)); if e.down > 0.0: e.rise()

static func _in(p: Vector2, r: float) -> Vector2: return p + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * r
static func watch(w: World, t: int, p: Vector2, r: float, sec: float) -> void: w.watches.append({"side": w.side[t], "p": p, "r": r, "t": w.time + sec})
static func chute(w: World, k: String, t: int, p: Vector2, wait: float, _n: int) -> void:
	w.later(1.8 + wait, func(): var u := w.add_unit(k, t, w.land.cell_mid(w.land.free_cell(w.land.cell(w.land.clamp_in(p)))), randf() * TAU); u.squad = 90000 + t; u.drop(34.0))
static func gun_from_above(w: World, t: int, p: Vector2, rad: float, i: int) -> void:
	var best: Ent = null; var bs := 0.0
	for e in w.near(p, rad): if w.foe(e.team, t) and e.armor != "air" and e.armor != "drone" and not e.hidden_from(w.side[t]): var s: float = randf() * (e.data.get("cost", 100) + 100.0); if s > bs: bs = s; best = e
	var a := w.time * 0.35; var from := Vector3(p.x + cos(a) * 60.0, 48.0, p.y + sin(a) * 60.0); var q: Vector2 = best.p2 if best else _in(p, rad)
	if i % 5 == 0: w.sky_shot(t, from, w.land.pos3(q), 0.5, 170.0, 5.0)
	else: w.sky_shot(t, from, w.land.pos3(q + Vector2(randf_range(-1, 1), randf_range(-1, 1))), 0.4, 45.0, 2.4)

static func swarm(w: World, t: int, p: Vector2, d: Vector2, n: int, from := Vector2.INF, rad := 32.0) -> void:
	var tg: Array[Ent] = []
	for e in w.near(p, rad): if w.foe(e.team, t) and e.armor != "drone" and e.armor != "air" and not e.hidden_from(w.side[t]): tg.append(e)
	tg.sort_custom(func(a, b): return a.data.cost > b.data.cost)
	for i in n:
		var q: Vector2 = w.land.clamp_in((p - d * 85.0 if from == Vector2.INF else from) + d.orthogonal() * (i - n * 0.5) * (5.0 if from == Vector2.INF else 1.2), -8.0); var e: Ent = tg[i % tg.size()] if not tg.is_empty() else null
		var dr := w.spawn_drone(t, Vector3(q.x, w.land.ground(q.x, q.y) + 16.0, q.y), e, null); dr.goal = p; dr.life = 60.0

# --- superweapons ---------------------------------------------------------------------------------------------------

static func launch(w: World, b: Building, p: Vector2) -> bool:
	if not b.done or not b.data.has("super") or b.charge < b.data.super[1] or b.stun > w.time: return false
	b.charge = 0.0; var t := b.team; var k: String = b.data.super[0]; var d := (p - b.p2).normalized(); w.ev(["su", b.id]); w.say(-1, "%s: %s launched" % [w.players[t].name, Army.SUPER[k].name], p, true); w.snd("alarm", Vector2.INF)
	match k:
		"hyper": for i in 3: var q := p + Vector2.from_angle(i * TAU / 3.0) * (0.0 if i == 0 else 7.0); w.later(3.0 + i * 0.7, func(): w.shell(t, b.p2 if is_instance_valid(b) else p, q, 0.7, 1300.0, 13.0, true, 2.8))
		"hive": for i in 4: w.later(0.6 + i * 1.6, func(): swarm(w, t, p, d, 10, b.p2 if is_instance_valid(b) else Vector2.INF, 38.0))
		"thunder": for i in 12: var q := p + d * (i * 5.0 - 27.0) + d.orthogonal() * randf_range(-5, 5); w.later(3.0 + i * 0.35, func(): w.shell(t, b.p2 if is_instance_valid(b) else p, q, 1.5, 620.0, 10.0, true, 2.0))
		"sun":
			w.later(2.0, func(): w.ev(["sun", b.p2, p]); w.sunbeam(b.p2, p))
			for i in 16: w.later(2.0 + i * 0.5, func():
				for e in w.near(p, 15.0): if not (e.armor in ["drone"]): w.hurt(e, 190.0 if e.is_b else 150.0, "blast", t, null)
				for e in w.near(p, 26.0): if w.foe(e.team, t): e.stun = maxf(e.stun, w.time + 1.5)
				if i % 4 == 0: burn(w, "fire", _in(p, 9.0), 7.0, 14.0, 16.0, t, null))
	return true
