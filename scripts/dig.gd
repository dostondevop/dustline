class_name Dig
## Trenches: short pieces that meet at any angle. This file knows where they join, how they look, how a line is laid out and how to walk along it.
## Heights in the model are measured from the ground; the shader lays the model over hills (surface.gdshader, `drape`).
const DEEP := 1.35
const JOIN := 1.7                                          # ends closer than this belong together
const SHAPES := ["Zigzag", "Straight", "Free line", "Ring"]
const TURN := 1.15                                         # sharpest bend of a drawn line
static var cache := {}
static var waiting := 0                                   # models still being made

static func is_line(b: Variant) -> bool: return b is Building and not b.civ and b.data.has("dig")

# --- laying out a line -------------------------------------------------------------------------------------------------

## End of a friendly trench near p, or p itself.
static func snap(w: World, team: int, k: String, p: Vector2) -> Vector2:
	if not Data.BUILDINGS[k].has("dig"): return p
	var best := p; var bd := 3.6
	for e in w.near(p, 9.0):
		if is_line(e) and not e.dead and not w.foe(e.team, team): for q in ([e.ja, e.jb] if e.cut else ends(e)): var d: float = q.distance_to(p); if d < bd: bd = d; best = q
	return best

static func ends(b: Building) -> Array: var h := Vector2(b.data.size.x * 0.5, 0).rotated(-b.rotation.y); return [b.p2 - h, b.p2 + h]

## Joints from a to b. `drawn` is the way the mouse went.
static func lay(k: String, a: Vector2, b: Vector2, shape: int, drawn := PackedVector2Array(), most := 16) -> PackedVector2Array:
	var c: float = Data.BUILDINGS[k].size.x - (0.0 if Data.BUILDINGS[k].has("dig") else 0.4); var o := PackedVector2Array(); var d := a.distance_to(b)
	match shape:
		0:
			var raw := PackedVector2Array([Vector2.ZERO]); var at := Vector2.ZERO; var best := 1; var gap := 1e9; var x := 0.0
			for i in most:
				at += Vector2.from_angle([0.0, 0.88, 0.0, -0.88][i % 4]) * c; raw.append(at); x = at.length()
				if absf(x - d) < gap: gap = absf(x - d); best = i + 1
			if gap > c * 0.45 and d < c: best = 1
			var to := raw[best]; var f := minf(d / to.length(), 1.2); var r := (b - a).angle() - to.angle()
			for i in best + 1: o.append(a + (raw[i] * f).rotated(r))
		1:
			var n := clampi(roundi(d / c), 1, most); var s := (b - a).normalized() * minf(d / n, c * 1.2); for i in n + 1: o.append(a + s * i)
		2:
			o.append(a); var was := INF
			for p in drawn + PackedVector2Array([b]):
				while o.size() <= most:
					var l := p.distance_to(o[-1]); if l < c: break
					var an := (p - o[-1]).angle(); if was != INF: an = was + clampf(angle_difference(was, an), -TURN, TURN)
					o.append(o[-1] + Vector2.from_angle(an) * c); was = an
			if o.size() <= most and b.distance_to(o[-1]) > c * 0.7: var an := (b - o[-1]).angle(); if was == INF or absf(angle_difference(was, an)) < TURN: o.append(b)
			if o.size() < 2: return lay(k, a, b, 1)
		3:
			var n := clampi(roundi(TAU * d / c), 5, most); var rr := minf(d, c * 1.2 / (2.0 * sin(PI / n))); var a0 := (b - a).angle(); for i in n + 1: o.append(a + Vector2.from_angle(a0 + TAU * (i % n) / n) * maxf(rr, c * 0.75 / (2.0 * sin(PI / n))))
	return o

## The side with the firing step looks away from home, on a ring away from the middle.
static func face_out(j: PackedVector2Array, home: Vector2) -> PackedVector2Array:
	var ring := j.size() > 4 and j[0].distance_to(j[-1]) < 0.5; var mid := Vector2.ZERO; for p in j: mid += p / j.size()
	var s := 0.0; for i in j.size() - 1: var d := j[i + 1] - j[i]; s += Vector2(d.y, -d.x).dot((j[i] + j[i + 1]) * 0.5 - mid if ring else mid - home)
	if s < 0.0: j.reverse()
	return j

## May a piece from a to b be dug although this one is there? They may touch at the ends, not cross.
static func clash(a: Vector2, b: Vector2, e: Building) -> bool:
	var q := [e.ja, e.jb] if e.cut else ends(e); var x: Variant = Geometry2D.segment_intersects_segment(a, b, q[0], q[1])
	if ((a + b) * 0.5).distance_to((q[0] + q[1]) * 0.5) < 2.4: return true
	if x == null: return false
	return minf(x.distance_to(a), x.distance_to(b)) > JOIN + 0.3 or minf(x.distance_to(q[0]), x.distance_to(q[1])) > JOIN + 0.3

# --- which pieces belong together ----------------------------------------------------------------------------------------

## Finds the joints again after something was dug or destroyed, and redraws only what changed.
static func refresh(w: World) -> void:
	var l := []; for e in w.ents: if e is Building and not e.civ and not e.dead and e.cut: l.append(e)
	if l.is_empty() and w.digs.is_empty(): return
	l.sort_custom(func(a, b): return a.id < b.id); var grid := {}; var knots := []
	for b in l:
		b.links.clear(); if not b.data.has("dig"): continue
		var en := ends(b)
		for i in 2:
			var p: Vector2 = en[i]; var c := Vector2i((p / 2.0).floor()); var hit := -1; var hd := JOIN
			for y in range(-1, 2):
				for x in range(-1, 2):
					for n in grid.get(c + Vector2i(x, y), []): var d: float = knots[n].first.distance_to(p); if d < hd and not knots[n].who.any(func(q): return q[0] == b): hd = d; hit = n
			if hit < 0: hit = knots.size(); knots.append({"first": p, "sum": Vector2.ZERO, "who": []}); if not grid.has(c): grid[c] = []
			if knots[hit].who.is_empty(): grid[c].append(hit)
			knots[hit].sum += p; knots[hit].who.append([b, i])
	for k in knots:
		var at: Vector2 = k.sum / k.who.size()
		for q in k.who:
			if q[1] == 0: q[0].ja = at
			else: q[0].jb = at
			for o in k.who: if o[0] != q[0]: q[0].links.append(o[0])
	var now := {}
	for k in knots: for q in k.who: if not now.has(q[0].id): now[q[0].id] = {"b": q[0], "end": [null, null]}
	for k in knots: for q in k.who: now[q[0].id].end[q[1]] = k
	var fresh := {}; var dirty: Array[Rect2] = []
	for b in l:
		var s := []; var key := ""
		if b.data.has("dig"):
			s = [[b.ja, b.jb, b.data.dig]]; var len_: float = snappedf(b.ja.distance_to(b.jb), 0.05); var me: float = (b.jb - b.ja).angle(); var sp := {"len": len_, "half": b.data.dig, "a": _end(now[b.id].end[0], b, 0, me), "b": _end(now[b.id].end[1], b, 1, me), "seed": b.id % 5}; key = var_to_str(sp).replace("\n", "")
			if key != b.look_key or b.lay_at != b.ja: b.look_key = key; b.lay_at = b.ja; _draw(w, b, sp, key)
		else: for x in [-2.25, 0.0, 2.25]: var p: Vector2 = b.p2 + Vector2(x, 0).rotated(-b.rotation.y); s.append([p, p, 0.72])
		var r := Rect2(s[0][0], Vector2.ZERO); for x in s: r = r.expand(x[0]).expand(x[1])
		fresh[b.id] = {"s": s, "r": r.grow(4.2)}
		if not w.digs.has(b.id): dirty.append(r.grow(4.2)); for x in s: w.land.clear_strip(x[0], x[1], x[2])
		elif str(w.digs[b.id].s) != str(s): dirty.append(r.grow(4.2)); dirty.append(w.digs[b.id].r)
	for i in w.digs: if not fresh.has(i): dirty.append(w.digs[i].r)
	w.digs = fresh; if not dirty.is_empty(): w.land.stamp(dirty, fresh.values())

## What waits at one end: null for a dead end, else for the front and the back side the angle to the next piece and its width.
static func _end(k: Dictionary, b: Building, i: int, me: float) -> Variant:
	if k.who.size() < 2: return null
	var mine := me if i == 0 else me + PI; var front := [9.0, 0.0]; var back := [9.0, 0.0]            # seen from the joint, my piece runs this way
	for q in k.who:
		if q[0] == b: continue
		var o: Building = q[0]; var dir := (o.jb - o.ja).angle() + (0.0 if q[1] == 0 else PI); var an := fposmod(dir - mine, TAU)      # turning to the right as seen from above
		var f := TAU - an if i == 0 else an; var g := TAU - f                         # local -z is on the left of a piece that runs towards +x
		if f < front[0]: front = [snappedf(f, 0.01), o.data.dig]
		if g < back[0]: back = [snappedf(g, 0.01), o.data.dig]
	return [front, back]

static func route(a: Building, b: Building) -> PackedVector2Array:
	var from := {a: null}; var q := [a]
	while not q.is_empty() and not from.has(b):
		var c: Building = q.pop_front()
		for n in c.links: if is_instance_valid(n) and n.done and not from.has(n) and not a.w.foe(a.team, n.team): from[n] = c; q.append(n)
	var o := PackedVector2Array(); if not from.has(b) or a == b: return o
	var x := b
	while from[x] != null:
		var y: Building = from[x]; for p in [x.ja, x.jb]: if minf(p.distance_to(y.ja), p.distance_to(y.jb)) < 0.1: o.append(p); break
		x = y
	o.reverse(); o.append((b.ja + b.jb) * 0.5); return o

# --- the model ---------------------------------------------------------------------------------------------------------

static func _draw(w: World, b: Building, sp: Dictionary, key: String) -> void:
	if w.headless: return
	var d := b.jb - b.ja; var m := (b.ja + b.jb) * 0.5; var rel := (m - b.p2).rotated(b.rotation.y); b.hull.transform = Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x) - b.rotation.y) * Basis.from_scale(Vector3(d.length() / float(sp.len), 1, 1)), Vector3(rel.x, 0, rel.y))
	key += Art.look_key("trench")
	if cache.has(key): _wear(b, cache[key]); return
	var id := b.get_instance_id(); var want := b.look_key
	waiting += 1; WorkerThreadPool.add_task(func(): var kits := [piece(sp, 0), piece(sp, 1)]; _built.bind(key, want, id, kits, w.land.get_instance_id()).call_deferred())
static func _built(key: String, want: String, id: int, kits: Array, land: int) -> void:
	if cache.size() > 300: cache.clear()
	if not cache.has(key): cache[key] = [kits[0].done(), kits[1].done()]
	var b: Variant = instance_from_id(id) if is_instance_id_valid(id) else null
	if b is Building and b.look_key == want: _wear(b, cache[key])
	waiting -= 1; if waiting == 0 and is_instance_id_valid(land): (instance_from_id(land) as Terrain).show_pit()
static func _wear(b: Building, m: Array) -> void:
	b.hull.visible = true; b.dig_mesh = m; b.hull.mesh = m[b.lod]; b.hull.material_override = Art.drape; b.hull.custom_aabb = AABB(Vector3(-8, -6, -7), Vector3(16, 12, 14))

static func wood(g: RandomNumberGenerator) -> Color: return Color(0.215, 0.155, 0.10).lerp(Color(0.17, 0.15, 0.125), g.randf()).darkened(g.randf() * 0.25)
static func soil(g: RandomNumberGenerator, d := 0.0) -> Color: return Forts.earth().darkened(d + g.randf() * 0.16)

## Cross-section from the middle of the floor to the edge of the thrown-up earth: distance, height.
static func profile(h: float, front: bool) -> Array:
	var c := 0.30 if front else 0.20
	return [Vector2(0, -DEEP), Vector2(h * 0.96, -DEEP + 0.03), Vector2(h + 0.05, -0.5), Vector2(h + 0.10, 0.02), Vector2(h + 0.24, 0.13), Vector2(h + 0.62, c), Vector2(h + 1.10, c * 0.62), Vector2(h + 1.75, -0.10)]

static func piece(sp: Dictionary, lod: int) -> MeshKit:
	var m := MeshKit.new(lod); var g := RandomNumberGenerator.new(); g.seed = 7 + sp.seed * 131; var hi := lod == 0; var hx: float = sp.len * 0.5; var h: float = sp.half
	for sd in 2:
		var z := -1.0 if sd == 0 else 1.0; var pro := profile(h, sd == 0); var n := 12 if hi else 3; var wa: float = h if sp.a == null else minf(h, sp.a[sd][1]); var wb: float = h if sp.b == null else minf(h, sp.b[sd][1])
		var pa := profile(wa, sd == 0); var pb := profile(wb, sd == 0); var sa := []; var sb := []
		for i in pro.size(): sa.append(0.0 if sp.a == null else _cut(pa[i].x, sp.a[sd][0])); sb.append(0.0 if sp.b == null else _cut(pb[i].x, sp.b[sd][0]))
		var rows := []
		for j in n + 1:
			var t := j / float(n); var row := []; var ea := smoothstep(0.0, 0.22, t) if wa != h else 1.0; var eb := smoothstep(1.0, 0.78, t) if wb != h else 1.0
			for i in pro.size():
				var q: Vector2 = pa[i].lerp(pro[i], ea).lerp(pb[i], 1.0 - eb); var jj := 0.0 if j == 0 or j == n or not hi else 1.0; var r := Vector3.ZERO
				if i > 3: r = Vector3(g.randf_range(-0.18, 0.18), g.randf_range(-0.09, 0.13) if i < 7 else 0.0, (g.randf_range(-0.17, 0.17) if i < 7 else g.randf_range(-0.5, 0.35)) if i > 4 else 0.03) * jj
				elif i > 1: r = Vector3(0, 0, g.randf_range(0.0, 0.09)) * jj
				row.append(Vector3(lerpf(-hx + sa[i], hx - sb[i], t), q.y, q.x * z) + r)
			rows.append(row)
		_skin(m, g, rows, hx + 9.0)
		for e in 2:                                        # a dead end runs out round
			if (sp.a if e == 0 else sp.b) != null: continue
			var fan := []; var c := Vector3(-hx if e == 0 else hx, 0, 0); var fn := 6 if hi else 3
			for j in fn + 1:
				var an := PI * 0.5 * j / fn; var row := []
				for i in pro.size(): var q: Vector2 = pro[i]; var jj := 0.0 if j == 0 or j == fn or not hi or i < 5 else 1.0; row.append(rows[0 if e == 0 else n][i] if j == 0 else c + Vector3(sin(an) * q.x * (-1.0 if e == 0 else 1.0) + g.randf_range(-0.1, 0.1) * jj, profile(h, true)[i].lerp(q, cos(an)).y if i > 3 else q.y, cos(an) * q.x * z + g.randf_range(-0.1, 0.1) * jj))
				fan.append(row)
			_skin(m, g, fan, hx)
		var x0: float = -hx + maxf(sa[2], 0.0) + 0.05; var x1: float = hx - maxf(sb[2], 0.0) - 0.05; if sa[2] < 0.0: x0 = -hx + sa[2] + 0.05
		if sb[2] < 0.0: x1 = hx - sb[2] - 0.05
		_boards(m, g, x0, x1, h, z, sd == 0)
		if not hi: continue
		var nb := 0                                       # sandbags lie in groups, mostly on the side of the enemy
		var x := x0 + g.randf_range(0.0, 0.8)
		while x < x1 - 0.8 and nb < 3:
			var ln := g.randf_range(1.2, 2.4); if g.randf() < (0.72 if sd == 0 else 0.22): Bases.bags(m, Vector3(x, 0.16, z * (h + 0.40)), Vector3(minf(x + ln, x1), 0.16, z * (h + 0.40)), 2 if sd == 0 and g.randf() < 0.45 else 1); nb += 1
			x += ln + g.randf_range(0.3, 1.0)
		m.still(11)
		for i in 40: var d := h + 0.5 + absf(g.randfn(0.0, 0.85)); var s := g.randf_range(0.03, 0.12); m.paint(soil(g, 0.05), 0.98).ball(Vector3(g.randf_range(-hx + maxf(0.0, sa[6]), hx - maxf(0.0, sb[6])), maxf(0.0, 0.24 - (d - h - 0.5) * 0.24) + s * 0.3, d * z), Vector3(s * g.randf_range(1.0, 1.6), s * 0.8, s), 5)
		m.still()
	_floor(m, g, hx, h, sp, hi)
	if sp.seed == 4 and hi: m.team().box(Vector3(-0.2, 1.05, h + 0.85), Vector3(0.42, 0.26, 0.03)); m.paint(wood(g), 0.9).cyl(Vector3(-0.42, 0.1, h + 0.85), Vector3(-0.42, 1.22, h + 0.85), 0.02, 0.02, 6)
	for i in m.V.size(): m.X[i].x = lerpf(1.0, 0.36, smoothstep(0.12, -1.0, m.V[i].y))                       # little sky is seen from down there
	return m

## Where a line at this distance from the middle meets the one of the neighbour.
static func _cut(d: float, an: float) -> float: return clampf(d / tan(clampf(an, 0.5, TAU - 0.5) * 0.5), -3.0, 2.9)

static func _skin(m: MeshKit, g: RandomNumberGenerator, rows: Array, ax: float) -> void:
	var from := m.V.size(); m.still(11)
	for j in rows.size() - 1:
		for i in rows[j].size() - 1:
			var a: Vector3 = rows[j][i]; var b: Vector3 = rows[j + 1][i]; var c: Vector3 = rows[j + 1][i + 1]; var d: Vector3 = rows[j][i + 1]; m.paint(soil(g, [0.42, 0.34, 0.26, 0.12, 0.0, 0.0, 0.02][i]), 0.98)
			for t in [[a, b, c], [a, c, d]]:
				var nn: Vector3 = (t[1] - t[0]).cross(t[2] - t[0]); if nn.length_squared() < 1e-9: continue
				nn = nn.normalized(); var mid: Vector3 = (t[0] + t[1] + t[2]) / 3.0; if (nn.dot(Vector3(clampf(mid.x, -ax, ax), 0.5, 0) - mid) if i in [1, 2] else nn.y) < 0.0: nn = -nn
				m.tri(t[0], t[1], t[2], nn)
	m.smooth(from, 0.55); m.still()

## Planks held by posts; here and there one is missing and the bare earth shows.
static func _boards(m: MeshKit, g: RandomNumberGenerator, x0: float, x1: float, h: float, z: float, front: bool) -> void:
	var n := maxi(1, roundi((x1 - x0) / 1.2)); var st := (x1 - x0) / n
	for i in n + 1:
		var x := x0 + i * st + g.randf_range(-0.06, 0.06); m.paint(wood(g).darkened(0.1), 0.95).box(Vector3(x, -0.60, z * (h - 0.05)), Vector3(0.10, 1.56 + g.randf_range(-0.08, 0.22), 0.10))
	for i in n:
		var bare := g.randf() < 0.20
		for k in (6 if m.lod == 0 else 1):
			if m.lod > 0: m.paint(wood(g), 0.95).box(Vector3(x0 + (i + 0.5) * st, -0.62, z * (h + 0.02)), Vector3(st, 1.22, 0.05)); continue
			if (bare and k > 1) or g.randf() < 0.06: continue
			m.xf = Transform3D(Basis(Vector3.BACK, g.randf_range(-0.022, 0.022)), Vector3(x0 + (i + 0.5) * st, -1.20 + k * 0.212, z * (h + 0.015 + g.randf_range(0.0, 0.03)))); m.paint(wood(g), 0.95).box(Vector3.ZERO, Vector3(st + g.randf_range(-0.03, 0.10), 0.195, 0.04))
	m.xf = Transform3D.IDENTITY
	if m.lod == 0 and front and h > 0.7: m.paint(wood(g), 0.95).box(Vector3((x0 + x1) * 0.5, -DEEP + 0.17, z * (h - 0.21)), Vector3(x1 - x0 - 0.3, 0.05, 0.34))      # step to shoot from

static func _floor(m: MeshKit, g: RandomNumberGenerator, hx: float, h: float, sp: Dictionary, hi: bool) -> void:
	if not hi: return
	var n := int(sp.len / 0.27)
	for i in n:
		if g.randf() < 0.10: continue
		m.xf = Transform3D(Basis(Vector3.UP, g.randf_range(-0.07, 0.07)), Vector3(-hx + (i + 0.5) * sp.len / n, -DEEP + 0.075, 0.10 if h > 0.7 else 0.0)); m.paint(wood(g).lightened(0.05), 0.95).box(Vector3.ZERO, Vector3(0.17, 0.035, h * 1.15))
	m.xf = Transform3D.IDENTITY; var x := g.randf_range(-hx + 1.3, hx - 1.3); var z := h - 0.27
	match int(sp.seed):
		0: Models.crate(m, Vector3(x, -DEEP + 0.24, z), 0.42)
		1: m.paint(Models.OLIVE, 0.75, 0.1); for k in 3: m.box(Vector3(x + 0.05 * k, -DEEP + 0.13 + k * 0.2, z + 0.05), Vector3(0.62, 0.19, 0.26), 0.015)
		2: m.paint(wood(g), 0.9).cyl(Vector3(x, -DEEP + 0.1, z + 0.12), Vector3(x + 0.2, 0.18, z + 0.24), 0.02, 0.02, 6); m.paint(Models.STEEL, 0.6, 0.5).box(Vector3(x + 0.21, 0.28, z + 0.25), Vector3(0.2, 0.26, 0.03), 0.01)
		3: m.paint(Color(0.16, 0.18, 0.12), 0.7, 0.2).cyl(Vector3(x, -DEEP + 0.06, z), Vector3(x, -DEEP + 0.42, z), 0.13, 0.13, 10)

## A straight piece with two round ends: for the button picture and the shadow under the mouse.
static func model(k: String, l: int) -> Dictionary: return {"hull": piece({"len": Data.BUILDINGS[k].size.x, "half": Data.BUILDINGS[k].dig, "a": null, "b": null, "seed": 1}, l).done()}
