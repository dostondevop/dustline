class_name Care
## Wounded men and everybody who saves them: crawling into cover, comrades, medics, smoke, stretcher teams, beds in the medical tent.
## Only the host decides; joined PCs get the places, "in" and "out" and a state number (Unit.load_n: 1 treats, 2 drags, 3 bandages himself, 10-110 = how far a wounded man is saved).
const CRAWL := 0.55              # metres a second
const DRAG := 1.25
const REACH := 120.0             # how far from the tent the stretcher teams go
const VAN_REACH := 95.0          # how far the ambulance drives from where it waits
const LINES := ["I'm down!", "Medic!", "My leg!", "Need help over here!", "I can't get up!",
	"Coming to you!", "Hold on, I'm coming!", "Cover me!", "Throwing smoke!",
	"Got you. Hold on to me.", "Off the open ground, quick.",
	"Press here, hard.", "Look at me. Stay awake.", "You'll walk again, I promise.", "Nearly done.",
	"I can stand.", "Back on my feet.", "Thank you, brother.",
	"Only a scratch.", "Quick bandage.",
	"Lift on three.", "Easy with him.", "Next one."]
const SAY := {"hit": [0, 5], "come": [5, 8], "smoke": [8, 9], "drag": [9, 11], "treat": [11, 15], "up": [15, 18], "self": [18, 20], "lift": [20, 22], "bed": [22, 23]}

static func people(e: Ent) -> Array: return e.holds.filter(func(u): return is_instance_valid(u) and not u.dead)
static func ward(e: Variant) -> bool: return is_instance_valid(e) and e is Ent and not e.dead and e.data.has("ward")

## A few words over a man's head, seen by his own side.
static func talk(w: World, u: Unit, k: String, chance := 1.0) -> void:
	if randf() > chance or w.time < u.talk_t: return
	var n := randi_range(SAY[k][0], SAY[k][1] - 1); u.talk_t = w.time + 5.0; w.ev(["tk", u.id, n]); hear(w, u, n)
static func hear(w: World, u: Unit, n: int) -> void:
	if w.headless or n < 0 or n >= LINES.size() or w.foe(u.team, w.me): return
	w.bubbles = w.bubbles.filter(func(b): return is_instance_valid(b.u) and b.u != u and w.time - b.t < 3.0); if w.bubbles.size() < 9: w.bubbles.append({"u": u, "s": LINES[n], "t": w.time})

# --- the wounded man ----------------------------------------------------------------------------------------

static func fall(w: World, u: Unit) -> void:
	var was_in: Ent = u.inside
	if was_in: Shelter.leave(w, u, u.p2)
	u.post = was_in if was_in is Building else null; u.lay_t = 0.0; u.crawl_to = Vector2.INF; u.helper = null; u.load_n = 10; u.by_medic = false; w.lying.append(u)
	if w.land.tracks and w.eye(u.p2): w.land.tracks.pool(u.p2, randf_range(0.22, 0.34), 0.8)
	if w.puppet: return
	talk(w, u, "hit", 0.7)
	if u.foe_at == Vector2.ZERO: var l := w.foes_near(u.team, u.p2, 70.0, 1); if not l.is_empty(): u.foe_at = (l[0].p2 - u.p2).normalized()
	if not covered(w, u): u.crawl_to = haven(w, u.team, u.p2, u.foe_at, 9.0)

static func covered(w: World, u: Unit) -> bool:
	if w.land.in_dig(u.p2) or u.foe_at == Vector2.ZERO: return true
	Shelter.look_round(w, u); return u.guards.any(func(g): return g.dot(u.foe_at) > 0.45)

## The nearest place within rad with something solid between it and the enemy, or a trench. INF if there is none.
static func haven(w: World, team: int, p: Vector2, to_foe: Vector2, rad: float) -> Vector2:
	if to_foe == Vector2.ZERO: return Vector2.INF
	var best := Vector2.INF; var bd := rad; var l := []
	for t in w.land.trees_near(p, rad): if Shelter.SOLID.get(t.k, 0.0) >= 1.0: l.append(t.p - to_foe * (Shelter.SOLID[t.k] + 0.35))
	for k in w.wrecks: if k.t > 4.0 and not k.sink and k.p.distance_to(p) < rad + 4.0: l.append(k.p - to_foe * (k.node.r + 0.7))
	for b in w.near(p, rad):
		if not (b is Building) or b.data.is_empty() or (not b.civ and not b.done): continue
		if Dig.is_line(b):
			if not w.foe(b.team, team): l.append(Geometry2D.get_closest_point_to_segment(p, b.ja, b.jb))
		elif not Shelter.open(b) and b.height_top() > 1.2 and not b.data.has("net"):
			var h: Vector2 = b.data.size * 0.5; var q := to_foe.rotated(b.rotation.y); var sd := to_foe.orthogonal(); var deep := absf(q.x) * h.x + absf(q.y) * h.y; var wide := maxf(0.0, absf(q.y) * h.x + absf(q.x) * h.y - 1.0)
			for i in 3: l.append(b.p2 - to_foe * (deep + 0.9 + i) + sd * clampf((p - b.p2).dot(sd), -wide, wide))
	for q: Vector2 in l: var d := q.distance_to(p); if d < bd and (w.land.in_dig(q) or not w.land.nav.is_point_solid(w.land.cell(q))): bd = d; best = q
	return best

## Lies, crawls, bleeds and calls. dt is the time since the last look.
static func lie(w: World, u: Unit, dt: float) -> void:
	if u.inside:                                          # on a stretcher or in a bed
		if not ward(u.inside): Shelter.leave(w, u); return
		u.p2 = u.inside.p2; u.position = u.inside.position; u.speed = 0.0
		if u.inside is Building or not u.inside.inf: u.aid += dt / (7.0 if u.inside is Building else 22.0); if u.aid >= 1.0 and absf(u.inside.get("speed") if u.inside is Unit else 0.0) < 0.5: Shelter.leave(w, u); u.by_medic = true; u.rise()
		return
	var helped := u.aid_t > w.time; u.lay_t += dt; u.load_n = 10 + int(clampf(u.aid, 0.0, 1.0) * 100.0); u.speed = 0.0
	if not helped: u.down -= dt
	if u.aid >= 1.0: u.rise(); return
	if u.down <= 0.0: u.down = 0.0; w.kill(u, u.hit_team, null); return
	if u.crawl_to != Vector2.INF and u.lay_t > 2.3 and not helped:
		var d := u.crawl_to - u.p2; var q := u.p2 + d.limit_length(CRAWL * dt)
		if d.length() < 0.3 or u.lay_t > 22.0 or (w.land.nav.is_point_solid(w.land.cell(q)) and not w.land.nav.is_point_solid(w.land.cell(u.p2)) and not w.land.in_dig(q)): u.crawl_to = Vector2.INF
		else: u.rotation.y = rotate_toward(u.rotation.y, atan2(-d.x, -d.y), dt * 2.2); u.p2 = q; u.speed = CRAWL
	show(w, u, dt)
	if u.scan <= 0.0:
		u.scan = 0.5; if randf() < 0.05: talk(w, u, "hit")
		if not helped and not (is_instance_valid(u.helper) and not u.helper.dead and u.helper.job == u): u.helper = null; call_help(w, u)

## Picture and trail, the same on every PC.
static func show(w: World, u: Unit, dt: float) -> void:
	u.position = w.land.foot3(u.p2)
	if w.headless: return
	u._act(dt, u.speed > 0.05, false)
	if u.mark_at == Vector2.INF or u.mark_at.distance_squared_to(u.p2) > 9.0: u.mark_at = u.p2
	elif u.mark_at.distance_squared_to(u.p2) > 0.16:
		if w.eye(u.p2) and w.land.tracks: w.land.tracks.smear(u.mark_at, u.p2, 0.75)
		u.mark_at = u.p2
	if u.speed < 0.05 and u.lay_t > 1.5 and randf() < dt * 0.22 and w.eye(u.p2) and w.land.tracks: w.land.tracks.pool(u.p2 + Vector2.from_angle(randf() * TAU) * 0.18, randf_range(0.16, 0.36), 0.5)

## Nobody near may just walk past a friend. One comrade comes, from the trench too.
static func call_help(w: World, u: Unit) -> void:
	var best: Unit = null; var bd := 14.0
	for e in w.near(u.p2, 14.0):
		if not (e is Unit) or not e.inf or e.down > 0.0 or e.team > 7 or w.side[e.team] != w.side[u.team] or e.order != "idle" or e.data.has("medic") or e.data.has("robot") or e.data.has("cross") or e.forced: continue
		if e.inside and (e.hid or e.p2.distance_to(u.p2) > 9.0): continue
		if (e.target != null and randf() > 0.2) or w.time - e.last_hit < 1.5 or (e.kind == "droneop" and is_instance_valid(e.drone)): continue
		var d: float = e.p2.distance_to(u.p2); if d < bd: bd = d; best = e
	if best: send(w, best, u)

static func send(w: World, e: Unit, u: Unit) -> void:
	var from: Variant = e.p2
	if e.inside is Building and Shelter.open(e.inside): from = e.inside
	if e.order == "help" and e.post != null: from = e.post
	u.helper = e; e.give("help", u.p2 + (e.p2 - u.p2).limit_length(0.75), u); e.post = from; talk(w, e, "come", 0.6)
	if danger(w, u): _smoke(w, e, u)

static func danger(w: World, u: Unit) -> bool: return u.foe_at != Vector2.ZERO and w.time - u.last_hit < 25.0 and not w.foes_near(u.team, u.p2, 80.0, 1).is_empty()

## A smoke grenade between the wounded man and those who shot him.
static func _smoke(w: World, e: Unit, u: Unit) -> void:
	var p: P = w.players[e.team]; if w.time < p.smoke_t or w.time < e.abil_cd.get("smoke", 0.0) or e.p2.distance_to(u.p2) > 32.0 or w.land.in_dig(u.p2): return
	p.smoke_t = w.time + 9.0; e.abil_cd["smoke"] = w.time + 45.0; var at := w.land.clamp_in(u.p2 + u.foe_at * 5.5); w.lob(e, at, 1.1, func(): Skills.cloud(w, "smoke", at, 4.6, 13.0)); talk(w, e, "smoke")

# --- the one who helps ---------------------------------------------------------------------------------------

## Medics look for wounded men by themselves.
static func medic(w: World, e: Unit) -> void:
	var best: Unit = null; var bd := 55.0
	for u in w.lying:
		if not is_instance_valid(u) or u.dead or u.down <= 0.0 or u.inside or w.side[u.team] != w.side[e.team]: continue
		var h: Unit = u.helper if is_instance_valid(u.helper) and not u.helper.dead and u.helper.job == u else null; if h and h != e and (h.data.has("medic") or u.aid > 0.5): continue
		var d: float = u.p2.distance_to(e.p2); if d < bd: bd = d; best = u
	if best: send(w, e, best)

static func help(w: World, e: Unit, dt: float) -> void:
	var u: Unit = e.job if is_instance_valid(e.job) else null
	if u == null or u.dead or u.down <= 0.0 or u.inside: back(w, e); return
	if not (is_instance_valid(u.helper) and not u.helper.dead and u.helper.job == u and u.helper.data.has("medic")): u.helper = e
	var d := e.p2.distance_to(u.p2); e.load_n = 0
	match e.phase:
		"":
			if d < 1.4:
				if not e.arrived: e.halt()
				u.crawl_to = Vector2.INF; e.act_t = 0.0; var q := haven(w, u.team, u.p2, u.foe_at, 13.0) if danger(w, u) and not covered(w, u) else Vector2.INF
				if q != Vector2.INF and q.distance_to(u.p2) > 1.5: e.phase = "drag"; e.go(q); e.back = true; talk(w, e, "drag")
				else: e.phase = "treat"; talk(w, e, "treat", 0.6)
			elif e.arrived: e.act_t += dt; if e.act_t > 0.4: e.act_t = 0.0; e.go(u.p2)
		"drag":
			e.act_t += dt; e.load_n = 2; u.aid_t = w.time + 0.5
			if (e.arrived and not e.want_path) or e.act_t > 16.0: e.halt(); e.back = false; e.phase = "treat"; e.act_t = 0.0; return
			var q := u.p2.move_toward(e.p2 + e.fwd() * 1.15, 2.4 * dt); u.speed = 0.0; u.rotation.y = lerp_angle(u.rotation.y, e.rotation.y, 1.0 - exp(-dt * 5.0)); u.p2 = q; show(w, u, dt)
		"treat":
			if d > 2.2: e.phase = ""; return
			var to := u.p2 - e.p2; e.rotation.y = rotate_toward(e.rotation.y, atan2(-to.x, -to.y), dt * 6.0); e.load_n = 1; e.act_t += dt; u.aid_t = w.time + 0.5
			u.aid += dt / (5.0 if e.data.has("medic") else 10.0); u.by_medic = u.by_medic or e.data.has("medic")
			if e.act_t > 18.0: back(w, e)

## Back to where he was: his place in the trench or the spot he stood on.
static func back(w: World, e: Unit) -> void:
	var p: Variant = e.post; e.post = null; e.load_n = 0; e.give("idle")
	if p is Vector2:
		if p.distance_to(e.p2) > 2.0 and not e.data.has("medic"): e.give("move", p)
	elif is_instance_valid(p) and Shelter.may_enter(w, p, e.team): Shelter.send(w, [e], p)

## Out of the fight for a moment a man bandages his own wounds, up to a point.
static func patch(w: World, u: Unit, dt: float) -> void:
	var ok: bool = u.hp < u.maxhp * 0.6 and u.still_t > 3.0 and w.time - u.last_hit > 7.0 and u.target == null and u.order == "idle" and not u.data.has("robot") and not u.data.has("cross") and not (u.kind == "droneop" and is_instance_valid(u.drone))
	if ok and u.load_n != 3: talk(w, u, "self", 0.4)
	if ok: u.load_n = 3; u.hp = minf(u.maxhp, u.hp + 2.2 * dt)
	elif u.load_n == 3: u.load_n = 0

# --- stretcher teams ------------------------------------------------------------------------------------------

## The tent sends out its teams and replaces lost ones.
static func tent(w: World, b: Building) -> void:
	if b.data.has("van"): _garage(w, b)
	b.crew = b.crew.filter(func(u): return is_instance_valid(u) and not u.dead and u.team == b.team)
	if b.crew.size() >= b.data.teams or w.time < b.crew_t: return
	b.crew_t = w.time + (6.0 if b.crew.is_empty() else 25.0); var i := b.crew.size(); var u := w.add_unit("bearer", b.team, rest(w, b, i), b.rotation.y); u.post = b; u.order = "bear"; u.spot_n = i; b.crew.append(u)

static func rest(w: World, b: Building, i: int) -> Vector2: var p: Vector2 = b.p2 + Vector2(-2.6 + i * 5.2, -b.data.size.y * 0.5 - 2.6).rotated(-b.rotation.y); return p if not w.land.nav.is_point_solid(w.land.cell(p)) else w.land.cell_mid(w.land.free_cell(w.land.cell(p)))

## Two men with a stretcher. Nobody gives them orders: out to the nearest wounded man, back to the tent.
static func bear(w: World, u: Unit, dt: float) -> void:
	var b: Building = u.post if ward(u.post) and u.post.team == u.team else null; var on: Array = people(u); u.low = false
	if b == null:                                         # the tent is lost: they work on as medics
		for x in on: Shelter.leave(w, x)
		var p := u.p2; var t := u.team; w.gone(u); for i in 2: w.add_unit("medic", t, p + Vector2(i * 1.2 - 0.6, 0))
		return
	match u.phase:
		"":
			if u.scan <= 0.0:
				u.scan = 0.6; var m := _next(w, u, b)
				if m: m.litter = u; u.job = m; u.phase = "out"; u.act_t = 0.0; u.go(m.p2)
				elif u.arrived and u.p2.distance_to(rest(w, b, u.spot_n)) > 2.5: u.go(rest(w, b, u.spot_n))
				elif u.arrived: u.rotation.y = lerp_angle(u.rotation.y, b.rotation.y, 0.4)
		"out":
			var m: Unit = u.job if is_instance_valid(u.job) else null
			if m == null or m.dead or m.down <= 0.0 or m.inside or m.litter != u: u.phase = ""; u.job = null; u.scan = 0.0; u.go(rest(w, b, u.spot_n)); return
			if u.p2.distance_to(m.p2) < 2.0:
				if not u.arrived: u.halt(); talk(w, u, "lift", 0.7)
				u.low = true; u.act_t += dt; m.aid_t = w.time + 0.5; m.crawl_to = Vector2.INF
				if u.act_t > 1.7: Shelter.enter(w, m, u); u.job = null; u.phase = "home" if m.inside == u else ""; u.act_t = 0.0; u.go(b.edge(u.p2))
			elif u.arrived: u.act_t += dt; if u.act_t > 0.5: u.act_t = 0.0; u.go(m.p2)
		"home":
			if on.is_empty(): u.phase = ""; return
			if u.gap_box(b) < 3.0:
				if not u.arrived: u.halt()
				u.low = true; u.act_t += dt
				if u.act_t > 1.2:
					u.phase = ""; u.act_t = 0.0; talk(w, u, "bed", 0.5)
					for x in on: Shelter.leave(w, x); if people(b).size() < b.data.ward: Shelter.enter(w, x, b)
			elif u.arrived: u.act_t += dt; if u.act_t > 0.6: u.act_t = 0.0; u.go(b.edge(u.p2))

static func _next(w: World, u: Unit, b: Building) -> Unit:
	var best: Unit = null; var bs := 1e9
	for m in w.lying:
		if not is_instance_valid(m) or m.dead or m.down <= 0.0 or m.inside or w.side[m.team] != w.side[u.team] or m.aid > 0.35 or m.p2.distance_to(b.p2) > REACH: continue
		if is_instance_valid(m.litter) and not m.litter.dead and m.litter != u and m.litter.job == m: continue
		var d: float = m.p2.distance_to(u.p2); if d / u.data.speed > m.down + 4.0: continue
		if d < bs: bs = d; best = m
	return best

# --- the ambulance --------------------------------------------------------------------------------------------

## Every medical tent has one. A lost one is replaced after a while; one that has lost its tent joins the next tent.
static func _garage(w: World, b: Building) -> void:
	if b.van != null:
		if is_instance_valid(b.van) and not b.van.dead and b.van.team == b.team: return
		b.van = null; b.van_t = w.time + 50.0; return
	if b.van_t == 0.0: b.van_t = w.time + 2.0
	if w.time < b.van_t: return
	for e in w.ents:
		if e is Unit and e.kind == "ambulance" and e.team == b.team and not (ward(e.post) and e.post.team == e.team and e.post.van == e): b.van = e; e.post = b; return
	var from := b
	for e in w.ents: if e is Building and e.team == b.team and e.done and e.kind == "hq" and e.p2.distance_to(b.p2) < 160.0: from = e
	var p := stand(w, b) if from == b else w.land.cell_mid(w.land.free_cell(w.land.cell(from.edge(b.p2)))); var u := w.add_unit("ambulance", b.team, p, atan2(p.x - b.p2.x, p.y - b.p2.y)); u.post = b; u.order = "bear"; u.park = stand(w, b); u.go(u.park); b.van = u

## Where it waits: beside the tent, or where the player told the tent to collect the wounded.
static func stand(w: World, b: Building) -> Vector2:
	var p := b.rally if b.rally != Vector2.INF else b.p2 + Vector2(b.data.size.x * 0.5 + 4.2, -b.data.size.y * 0.5 + 0.6).rotated(-b.rotation.y); return w.land.cell_mid(w.land.free_cell(w.land.cell(p)))

## Nobody drives it either: out to the wounded, smoke towards the enemy, up to four men on board, home to the beds.
static func van(w: World, u: Unit, dt: float) -> void:
	var b: Building = u.post if ward(u.post) and u.post.team == u.team else null; var on: Array = people(u); u.load_n = 0
	match u.phase:
		"":
			if u.scan > 0.0: return
			u.scan = 0.6; if b: u.park = stand(w, b)
			var m := _fare(w, u, b, on) if on.size() < u.data.ward else null
			if m: m.litter = u; u.job = m; u.phase = "out"; u.act_t = 0.0; u.tries = 0; u.go(m.p2)
			elif b and not on.is_empty(): u.phase = "home"; u.act_t = 0.0; u.go(b.edge(u.p2))
			elif u.p2.distance_to(u.park) > 4.0 and (u.arrived or u.dest.distance_to(u.park) > 3.0): u.go(u.park)
		"out":
			var m: Unit = u.job if is_instance_valid(u.job) else null
			if m == null or m.dead or m.down <= 0.0 or m.inside: _leave_it(u); return
			if u.p2.distance_to(m.p2) < u.r + 3.6:
				if not u.arrived: u.halt()
				if danger(w, m) and w.time > u.abil_cd.get("smoke", 0.0): _screen(w, u, m)
				if absf(u.speed) < 0.4: u.phase = "load"; u.act_t = 0.0
			elif u.arrived:
				u.act_t += dt
				if u.act_t > 0.5: u.act_t = 0.0; u.tries += 1; u.go(m.p2); if u.tries > 6: u.abil_cd["no%d" % m.id] = w.time + 45.0; _leave_it(u)
		"load":                                               # turns its back to him, lets the ramp down, a medic pulls him in
			var m: Unit = u.job if is_instance_valid(u.job) else null; u.act_t += dt
			if m == null or m.dead or m.down <= 0.0 or m.inside or u.act_t > 16.0: _leave_it(u); return
			m.aid_t = w.time + 0.5; m.crawl_to = Vector2.INF; var d := m.p2 - u.p2; var yaw := atan2(d.x, d.y)
			if u.act_t < 4.5 and absf(angle_difference(u.rotation.y, yaw)) > 0.12: u.rotation.y = rotate_toward(u.rotation.y, yaw, u.data.turn * dt); return
			u.load_n = 2; u.act_t = maxf(u.act_t, 4.5); if u.act_t < 5.3: return
			u.load_n = 3; var foot := u.p2 - u.fwd() * (u.r + 0.4); var q := m.p2.move_toward(foot, 1.5 * dt); var go := foot - m.p2; m.speed = 0.0
			if go.length() > 0.2: m.rotation.y = lerp_angle(m.rotation.y, atan2(-go.x, -go.y), 1.0 - exp(-dt * 4.0))
			m.p2 = q; show(w, m, dt)
			if q.distance_to(foot) < 0.35: talk(w, u, "lift", 0.5); Shelter.enter(w, m, u); _leave_it(u)
		"home":
			if on.is_empty() or b == null: u.phase = ""; return
			if u.gap_box(b) < 4.6:
				if not u.arrived: u.halt()
				u.phase = "unload"; u.act_t = 0.0
			elif u.arrived: u.act_t += dt; if u.act_t > 0.6: u.act_t = 0.0; u.go(b.edge(u.p2))
		"unload":                                             # one after the other into the beds; without a free bed they stay on board and are treated there
			if on.is_empty() or b == null: u.phase = ""; u.scan = 0.5; return
			u.load_n = 2; u.act_t += dt; if u.act_t < 1.4: return
			u.act_t = 0.8
			if people(b).size() < b.data.ward: Shelter.leave(w, on[0]); Shelter.enter(w, on[0], b); talk(w, u, "bed", 0.3)

static func _leave_it(u: Unit) -> void: u.phase = ""; u.job = null; u.scan = 0.0; u.act_t = 0.0

## Two clouds between the wounded man and those who shot him.
static func _screen(w: World, u: Unit, m: Unit) -> void:
	u.abil_cd["smoke"] = w.time + 24.0; talk(w, u, "smoke")
	for s in [-1.0, 1.0]: var at := w.land.clamp_in(m.p2 + m.foe_at * 7.0 + m.foe_at.orthogonal() * s * 4.4); w.lob(u, at, 1.0, func(): Skills.cloud(w, "smoke", at, 5.4, 15.0))

## The wounded man worth driving to: near, and with others lying around him. Those beside the tent are left to the stretcher teams.
static func _fare(w: World, u: Unit, b: Building, on: Array) -> Unit:
	var best: Unit = null; var bs := 1e9
	for m in w.lying:
		if not is_instance_valid(m) or m.dead or m.down <= 0.0 or m.inside or w.side[m.team] != w.side[u.team] or m.aid > 0.35: continue
		var d: float = m.p2.distance_to(u.p2)
		if is_instance_valid(m.litter) and not m.litter.dead and m.litter != u and m.litter.job == m and m.litter.p2.distance_to(m.p2) < d + 10.0: continue      # a stretcher team is nearer
		if m.p2.distance_to(u.park) > VAN_REACH and (b == null or m.p2.distance_to(b.p2) > VAN_REACH): continue
		if not on.is_empty() and d > 40.0 or b and m.p2.distance_to(b.p2) < 20.0 and not b.crew.is_empty(): continue
		if d / u.data.speed > m.down + 2.0 or u.abil_cd.get("no%d" % m.id, 0.0) > w.time: continue
		for x in w.lying: if x != m and is_instance_valid(x) and x.p2.distance_squared_to(m.p2) < 144.0: d -= 7.0
		if d < bs: bs = d; best = m
	return best
