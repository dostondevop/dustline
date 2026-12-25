class_name Shelter
## Soldiers in houses, bunkers and trenches, and the cover they find behind walls, wrecks and corners.
const HOUSE := 6
const CLEAR := ["fire", "toxin", "micro"]        # gets in through every slit
const BLOCK := 12
## What gets through to the people inside or behind something.
const WALLS := {"bullet": 0.15, "rocket": 0.30, "shell": 0.30, "blast": 0.25, "missile": 0.0}
const BUNKER := {"bullet": 0.05, "rocket": 0.18, "shell": 0.15, "blast": 0.10, "missile": 0.0}
const TRENCH := {"bullet": 0.30, "rocket": 0.45, "shell": 0.35, "blast": 0.60, "missile": 1.0}
const BEHIND := {"bullet": 0.50, "rocket": 0.65, "shell": 0.60, "blast": 0.65, "missile": 1.0}

static func seats(b: Ent) -> bool: return b is Unit                     # a vehicle that carries soldiers
static func room(b: Ent) -> int:
	if b is Unit: return b.data.get("carry", 0)
	if b.data.is_empty(): return 0
	if b.civ: return {"b": BLOCK, "w": 8 if b.kind != "works2" else 0}.get(b.kind[0], HOUSE)
	return b.data.get("hold", 0)
static func open(b: Ent) -> bool: return b.data.has("open")
static func people(b: Ent) -> Array: return b.holds.filter(func(u): return is_instance_valid(u) and not u.dead)
## Player whose soldiers are inside, or -1.
static func owner(b: Ent) -> int:
	for u in b.holds: if is_instance_valid(u) and not u.dead: return u.team
	return -1

static func may_enter(w: World, b: Ent, team: int) -> bool:
	if b.dead or room(b) == 0 or b.data.has("ward"): return false
	if b is Unit: return b.team == team or (b.team < 8 and not w.foe(b.team, team) and b.inside == null)
	if not b.done: return false
	if not b.civ and (b.team > 7 or w.foe(b.team, team)): return false
	var o := owner(b); return o < 0 or not w.foe(o, team)

## Places not yet taken by someone inside or on the way.
static func places(w: World, b: Ent, skip: Array = []) -> int:
	var n := room(b) - people(b).size()
	for e in w.near(b.p2, 90.0): if e is Unit and e.order == "enter" and is_instance_valid(e.job) and e.job == b and not skip.has(e): n -= 1
	return maxi(n, 0)

## Place of soldier number i in an open trench: two rows of firing steps along its length.
static func spot(b: Ent, i: int) -> Vector2:
	if b.data.has("dig"): var d: Vector2 = (b.jb - b.ja).normalized(); return b.ja.lerp(b.jb, (i + 0.5) / room(b)) + Vector2(d.y, -d.x) * (0.24 if b.data.dig > 0.7 else 0.0)
	if b.data.has("holes"): return b.p2 + Vector2((i - 1) * 2.25, 0).rotated(-b.rotation.y)
	var n := room(b); var x: float = ((i + 0.5) / n - 0.5) * (b.data.size.x - 2.4); return b.p2 + Vector2(x, 0.0).rotated(-b.rotation.y)

static func send(w: World, all: Array, b: Ent) -> bool:
	var l := all.filter(func(u): return u.inf and u.inside != b and u != b and u.down <= 0.0); if l.is_empty() or not may_enter(w, b, l[0].team): return false
	if Dig.is_line(b) and l.size() > places(w, b, l):            # a group spreads along the whole trench
		var todo := [b]; var done := {b: true}; var some := false
		while not todo.is_empty() and not l.is_empty():
			var c: Building = todo.pop_front(); var k := places(w, c, l); l.sort_custom(func(x, y): return x.p2.distance_squared_to(c.p2) < y.p2.distance_squared_to(c.p2))
			if k > 0: _walk_in(l.slice(0, k), c); l = l.slice(k); some = true
			for q in c.links: if is_instance_valid(q) and not done.has(q) and may_enter(w, q, b.team): done[q] = true; todo.append(q)
		if not l.is_empty(): w.order_move(l, _door(b, l[0].p2), false)
		return some
	l.sort_custom(func(x, y): return x.p2.distance_squared_to(b.p2) < y.p2.distance_squared_to(b.p2)); var n := places(w, b, l)
	_walk_in(l.slice(0, n), b)
	var rest := l.slice(n); if not rest.is_empty(): w.order_move(rest, _door(b, rest[0].p2), false)
	return n > 0

static func _walk_in(l: Array, b: Ent) -> void:
	for u in l:
		var a: Ent = u.inside; u.give("enter", _door(b, u.p2), b)
		if Dig.is_line(a) and Dig.is_line(b):                    # from one part of a trench to another: along the bottom
			var r := Dig.route(a, b); if not r.is_empty(): u.path = r; u.deep = true; u.pi = 0; u.want_path = false; u.arrived = false; u.dest = r[-1]

static func _door(b: Ent, from: Vector2) -> Vector2:
	if Dig.is_line(b): return Geometry2D.get_closest_point_to_segment(from, b.ja.lerp(b.jb, 0.12), b.ja.lerp(b.jb, 0.88))
	return b.edge(from) if b is Building else b.p2 + (from - b.p2).normalized() * (b.r + 0.6)

static func enter(w: World, u: Unit, b: Ent, at := -1) -> bool:
	if u.down > 0.0:
		if not b.data.has("ward") or people(b).size() >= b.data.ward: return false
	elif not w.puppet and (not may_enter(w, b, u.team) or people(b).size() >= room(b)): return false
	if at < 0:
		var used := people(b).map(func(x): return x.spot_n); at = 0
		while used.has(at): at += 1
	u.halt(); u.order = "idle"; u.job = null; u.inside = b; u.spot_n = at; b.holds.append(u); u.speed = 0.0; u.forced = false; u.target = null; u.guards.clear()
	if open(b): u.position = w.land.foot3(u.p2)              # walks to the place in Unit._inside()
	else: u.hid = true; u.visible = false; u.lit = false; u.p2 = b.p2; u.position = b.position + Vector3(0, b.height_top() if b is Building else 1.5, 0)
	u.net_p = u.p2; u.reset_physics_interpolation(); w.ev(["in", u.id, b.id, at])
	return true

static func leave(w: World, u: Unit, to := Vector2.INF) -> void:
	var b := u.inside; if b == null: return
	u.inside = null; u.hid = false
	if is_instance_valid(b):
		b.holds.erase(u)
		if not open(b):
			var a := u.id * 2.4; var out := _door(b, to if to != Vector2.INF else b.p2 + Vector2(0, -20 if b is Building else 20).rotated(-b.rotation.y)); u.p2 = w.land.cell_mid(w.land.free_cell(w.land.cell(out + Vector2(cos(a), sin(a)) * 1.2))) + Vector2(sin(a), cos(a)) * 0.5
	u.position = w.land.foot3(u.p2); u.net_p = u.p2; u.visible = w.mine(u) or w.land.visible_to(w.me, u.p2); u.reset_physics_interpolation(); w.ev(["out", u.id, u.p2])

static func empty(w: World, b: Ent, team := -1) -> void:
	for u in people(b): if team < 0 or u.team == team: leave(w, u); u.give("idle")

## The roof comes down: everyone is thrown out and badly hurt.
static func bury(w: World, b: Ent, team: int, by: Ent) -> void:
	for u in people(b):
		leave(w, u); if u.down > 0.0: w.kill(u, team, by); continue
		if not open(b): u.boom = 0.5; w.hurt(u, randf_range(28.0, 62.0), "blast", team, by, u.p2 - b.p2); if not u.dead: u.boom = 0.0; u.give("idle")

## A hit on an occupied building also reaches one of the people inside.
static func pass_on(w: World, b: Ent, amount: float, type: String, team: int, by: Ent, dir: Vector2) -> void:
	if open(b): return
	var l := people(b); if l.is_empty(): return
	w.hurt(l.pick_random(), amount * (WALLS if b.civ else BUNKER).get(type, 0.05 if not CLEAR.has(type) else 0.9), type, team, by, dir)

## Part of the damage a soldier in the open or in a trench really takes.
static func share(u: Unit, type: String, dir: Vector2) -> float:
	if u.inside: return 1.0 if u.hid else (0.95 if dir.length() < 1.6 and not w_net(u) else TRENCH.get(type, 1.0) * float(u.inside.data.get("cover", 1.0)))     # a drone or bomb right on top ignores the trench
	if dir.length() < 0.8: return 1.0
	if u.w.land.in_dig(u.p2): return TRENCH.get(type, 1.0)      # also on the way through
	var from := -dir.normalized()
	for g in u.guards: if g.dot(from) > 0.45: return BEHIND.get(type, 1.0)
	return 1.0

static func w_net(u: Unit) -> bool: return u.w.netted(u.p2)
const SOLID := {"wall": 1.0, "car": 1.9, "hedgehog": 1.0, "tree": 0.6, "pine": 0.6, "junk0": 1.0, "junk1": 1.0, "junk2": 1.0, "junk3": 1.0, "junk4": 1.0, "junk8": 1.6}
## Directions in which something solid stands right next to this soldier.
static func look_round(w: World, u: Unit) -> void:
	u.guards.clear()
	for t in w.land.trees_near(u.p2, 2.6): if SOLID.has(t.k): var d: Vector2 = t.p - u.p2; if d.length() > 0.2 and d.length() < SOLID[t.k] + 0.9: u.guards.append(d.normalized())
	for k in w.wrecks: var d: Vector2 = k.p - u.p2; if k.t > 0.0 and not k.sink and d.length() < k.node.r + 1.7 and d.length() > 0.2: u.guards.append(d.normalized())
	for b in w.near(u.p2, 3.0):
		if not b.is_b or open(b) or b.data.is_empty(): continue
		var h: Vector2 = b.data.size * 0.5; var l: Vector2 = (u.p2 - b.p2).rotated(b.rotation.y); var c := l.clamp(-h, h); var d := (c - l).rotated(-b.rotation.y); if d.length() > 0.05 and d.length() < 2.4: u.guards.append(d.normalized())

## A better place within a few steps of p, with something solid between it and where the group is heading.
static func better(w: World, p: Vector2, dir: Vector2, used: Dictionary) -> Vector2:
	var best := p; var bd := 4.2
	for t in w.land.trees_near(p, 4.5):
		if not SOLID.has(t.k) or used.get(t.i, 0) > 1 + int(t.k == "car"): continue
		var q: Vector2 = t.p - dir * (SOLID[t.k] + 0.15) + dir.orthogonal() * 0.8 * (1 if used.get(t.i, 0) % 2 else -1) * float(t.k in ["wall", "car"])
		if q.distance_to(p) < bd and not w.land.nav.is_point_solid(w.land.cell(q)): bd = q.distance_to(p); best = q; used["now"] = t.i
	if best != p: used[used.now] = used.get(used.now, 0) + 1
	return best
