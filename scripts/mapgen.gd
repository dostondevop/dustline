class_name MapGen
## Invents a battlefield from a few choices and a number. The same choices and number always give the same map,
## so a network game only has to send the short name, e.g. "gen-2-g-1-1-1-1-4711".
const OPT := {
	"players": ["2", "4", "8"], "ground": ["Desert", "Green land"], "area": ["Countryside", "Villages", "City", "Industry"],
	"water": ["None", "River", "Lakes", "Sea"], "hills": ["Flat", "Hills", "Mountains"], "woods": ["Open", "Groves", "Forest"]}
const ROW := {"players": "Players", "ground": "Ground", "area": "Area", "water": "Water", "hills": "Heights", "woods": "Trees"}
const FIRST := "gen-0-1-1-1-1-1-1"
static var made := {}

static func is_gen(id: String) -> bool: return id.begins_with("gen-")
## Choices from the name, or an empty list when the name is not a proper one (names arrive over the network).
static func parts(id: String) -> Array:
	var p := id.split("-"); if p.size() != 8 or p[0] != "gen" or id.length() > 32: return []
	var o := []; var k := OPT.values()
	for i in 7:
		if not p[i + 1].is_valid_int(): return []
		var v := int(p[i + 1]); if v < 0 or v > (k[i].size() - 1 if i < 6 else 99999) or str(v) != p[i + 1]: return []
		o.append(v)
	return o
static func name_of(o: Array) -> String: return "gen-" + "-".join(PackedStringArray(o.map(func(x): return str(x))))
static func change(id: String, k: int, v: int) -> String: var o := parts(id); o[k] = v; return name_of(o)

static func plan(id: String) -> Dictionary:
	if made.has(id): return made[id]
	var o := parts(id); if o.is_empty(): return {}
	if made.size() > 40: made.clear()
	var d := _plan(o); made[id] = d; return d

static func _plan(o: Array) -> Dictionary:
	var rng := RandomNumberGenerator.new(); rng.seed = 7919 * int(o[6]) + 101 * int(o[0]) + 11 * int(o[2]) + 3 * int(o[3]) + int(o[1])
	var n: int = [2, 4, 8][o[0]]; var area: int = o[2]; var water: int = o[3]; var hills: int = o[4]; var green: bool = o[1] == 1
	var half: float = [160.0, 200.0, 280.0][o[0]]; if n == 2 and water == 3: half = 200.0
	var split := water == 1 or water == 3; var sym := 2 if split or n == 2 else 4; var per := n / sym
	var big := (half / 200.0) * (half / 200.0); var lim := half - 56.0
	var def := {"name": "New map", "about": "", "players": n, "half": half, "sym": sym, "biome": "green" if green else "desert", "seed": 1 + int(o[6]) % 9973, "fields": [], "towns": [], "roads": [], "dumps": [], "mesas": [], "ridges": [], "ponds": [], "bridges": [], "paved": green or area >= 2,
		"trees": int([[40, 120, 260], [120, 420, 760]][int(green)][o[5]] * big), "water_trees": int(150 * big) if split else 90}
	# which way the first side looks out from the centre
	var out := Vector2.from_angle(rng.randf() * TAU) if n == 2 or not split else Vector2(0, 1)
	var starts := []; var side := out.orthogonal()
	if sym == 4: for i in per: starts.append(_box(out.rotated((i - (per - 1) * 0.5) * PI * 0.25) * half, lim))
	elif per == 1: starts.append(_box(out * half, lim))
	else: for i in per: starts.append(Vector2(lerpf(-lim, lim, (i + 0.5) / per) + rng.randf_range(-7, 7), lim + rng.randf_range(-8, 4)))
	def.starts = starts
	# water between the two sides, with crossings
	var w := 0.0; var lines := []; var cross := []
	if split:
		w = 9.5 + rng.randf() * 4.0 if n == 2 else (15.0 + rng.randf() * 6.0); if water == 3: w = 33.0
		var arm := []; var reach := half * 1.5; var steps := 6; var wob := 0.13 if water == 1 else 0.05; var last := 0.0
		for i in steps: last = clampf(last + rng.randf_range(-wob, wob) * half, -half * 0.17, half * 0.17); arm.append(side * reach * (i + 1) / steps + out * last * (1.0 if i < steps - 1 else 0.7))
		var pts := []; for i in range(steps - 1, -1, -1): pts.append(-arm[i])
		pts.append(Vector2.ZERO); pts.append_array(arm); def.rivers = [{"pts": pts, "w": w, "deep": 5.0 if water == 3 else (4.4 if w > 14.0 else 3.4)}]
		var ln := Maps.smooth_line(pts, 4.0); lines.append([ln, w]); var ln_len := w * 2.0 + clampf(w * 0.95, 9.0, 24.0); var mid := ln.size() / 2
		for f in ([0.0, 0.62] if n < 8 else [0.24, 0.68]):       # places along the river as a share of half the map
			var k := mid; while k < ln.size() - 2 and ln[k].length() < f * half: k += 1
			var t := (ln[k + 1] - ln[k - 1]).normalized(); var a := t.orthogonal(); if a.dot(out) < 0.0: a = -a
			if f == 0.0 and water == 1 and n == 2 and rng.randf() < 0.6: def.fords = [ln[mid]]
			elif f == 0.0: def.bridges.append({"p": Vector2.ZERO, "yaw": 0.0, "len": ln_len, "along": a, "wide": 10.0, "once": true})
			else: def.bridges.append({"p": ln[k], "yaw": 0.0, "len": ln_len, "along": a, "wide": 9.0})
			cross.append([ln[k], a]); if f > 0.0: cross.append([-ln[k], a])
	var all_starts := Maps.all(def, "starts")
	# keep-out circles, turned round the centre with everything else
	var busy := []
	var take := func(p: Vector2, r: float) -> void: for k in sym: busy.append([Maps.rot(p, k, sym), r])
	var fits := func(p: Vector2, r: float, from_start: float) -> bool:
		if maxf(absf(p.x), absf(p.y)) > half - 8.0 - r * 0.6: return false
		for k in range(1, sym): if Maps.rot(p, k, sym).distance_to(p) < r * 2.0: return false
		for s in all_starts: if s.distance_to(p) < from_start: return false
		for q in busy: if q[0].distance_to(p) < q[1] + r: return false
		for l in lines: for q in l[0]: if q.distance_to(p) < l[1] + r + 7.0: return false
		return true
	var find := func(r: float, from_start: float, lo: float, hi: float) -> Vector2:
		for i in 260:
			var p := Vector2(rng.randf_range(-half, half), rng.randf_range(-half, half)); var d := p.length() / half
			if d < lo or d > hi or (split and p.dot(out) < 0.0) or (n == 2 and not split and p.dot(out) < -half * 0.1): continue
			if fits.call(p, r, from_start): return p
		return Vector2.INF
	# goods: two beside every base, one or more on the way to the enemy
	for s in starts:
		var a0: float = s.angle() + rng.randf_range(-0.3, 0.3)
		for e in [-1.0, 1.0]:
			for i in 24:
				var p: Vector2 = s + Vector2.from_angle(a0 + e * (1.05 + i * 0.09)) * (44.0 + (i % 3) * 3.0); if maxf(absf(p.x), absf(p.y)) > half - 14.0 or not all_starts.all(func(q): return q.distance_to(p) > 40.0): continue
				if not busy.all(func(q): return q[0].distance_to(p) > q[1] + 12.0) or not lines.all(func(l): return Array(l[0]).all(func(q): return q.distance_to(p) > l[1] + 14.0)): continue
				def.dumps.append(p); take.call(p, 12.0); break
	# towns by kind of area: n = houses, city = a street grid with tall blocks, works = industry
	var centre := area >= 2 and not split
	if centre: def.towns.append({"p": Vector2.ZERO, "n": 26 if n > 2 else 18, "city": true, "once": true, "works": area == 3 and rng.randf() < 0.5}); take.call(Vector2.ZERO, 46.0 if n > 2 else 38.0)
	var want: Array = [[5], [10, 8], [16, 10] if split else [10], [12, 7]][area].duplicate(); if n == 8: want.append_array(want.duplicate())
	for i in want.size():
		var c: int = want[i]; var p: Vector2 = find.call(16.0 + c * 1.3, 66.0 + c, 0.12, 0.95)
		if p == Vector2.INF: c = maxi(4, c / 2); p = find.call(15.0 + c, 60.0, 0.1, 1.2)
		if p == Vector2.INF: continue
		def.towns.append({"p": p.round(), "n": c, "works": area == 3 and i % 2 == 0, "city": area == 2 and c > 12}); take.call(p, 16.0 + c * 1.3)
	if def.towns.is_empty(): def.towns.append({"p": Vector2.ZERO, "n": 6, "once": true}) if not split else def.towns.append({"p": (cross[0][0] + out * (w + 40.0)).round(), "n": 5})
	for i in (1 if n < 8 else 2): var p: Vector2 = find.call(11.0, 72.0, 0.1, 0.85); if p != Vector2.INF: def.dumps.append(p); take.call(p, 12.0)
	# roads: every base to its nearest town, towns in a chain, and on to the crossings or the middle
	var bend := func(a: Vector2, b: Vector2) -> Array: var m: Vector2 = (a + b) * 0.5 + (b - a).orthogonal() * rng.randf_range(-0.13, 0.13); return [a, m, b]
	var towns: Array = Maps.all(def, "towns").map(func(t): return t.p); if split: towns = towns.filter(func(p): return p.dot(out) > 0.0)
	var ends := []
	for i in starts.size():
		var s: Vector2 = starts[i]; var l: Array = towns.duplicate(); l.sort_custom(func(x, y): return x.distance_to(s) < y.distance_to(s))
		if not l.is_empty(): def.roads.append(bend.call(s, l[0])); ends.append(l[0])
		if split: var g: Array = cross.duplicate(); g.sort_custom(func(x, y): return x[0].distance_to(s) < y[0].distance_to(s)); var c: Array = g[i % g.size()] if n == 2 else g[0]; var foot: Vector2 = c[0] + c[1] * (w + 26.0); def.roads.append([s, (s + foot) * 0.5 + side * rng.randf_range(-12, 12), foot, c[0]])
		elif not centre: def.roads.append(bend.call(s, Vector2.ZERO))
	if split: for c in cross: if c[0].dot(side) >= -1.0: var foot: Vector2 = c[0] + c[1] * (w + 26.0); var t: Vector2 = towns.reduce(func(x, y): return x if x.distance_to(foot) < y.distance_to(foot) else y) if not towns.is_empty() else starts[0]; def.roads.append([t, (t + foot) * 0.5, foot, c[0]])
	var own: Array = def.towns.map(func(t): return t.p)
	for i in range(1, own.size()): def.roads.append(bend.call(own[i - 1], own[i]))
	if centre: for s in starts: def.roads.append(bend.call(s, Vector2.ZERO))
	var rd := []; for r in Maps.all(def, "roads"): rd.append(Maps.smooth_line(r, 6.0))
	var off_road := func(p: Vector2, r: float) -> bool:
		for l in rd: for q in l: if q.distance_to(p) < r: return false
		return true
	# lakes, plateaus and mountains stay clear of roads, so there is always a way through
	if water == 2:
		for i in (2 if n < 8 else 4):
			var r := rng.randf_range(14.0, 24.0)
			for k in 12: var p: Vector2 = find.call(r + 8.0, 62.0 + r, 0.0, 1.0); if p != Vector2.INF and off_road.call(p, r + 9.0): def.ponds.append({"p": p, "r": r}); take.call(p, r + 8.0); break
	for i in [0, 1, 2][hills] * (1 if n < 8 else 2):
		var r := rng.randf_range(12.0, 19.0)
		for k in 12: var p: Vector2 = find.call(r + 9.0, 64.0 + r, 0.05, 1.0); if p != Vector2.INF and off_road.call(p, r + 8.0): def.mesas.append({"p": p, "r": r, "h": rng.randf_range(6.0, 10.0), "ramps": [(-p).angle() + rng.randf_range(-0.8, 0.8), p.angle() + rng.randf_range(-0.6, 0.6)]}); take.call(p, r + 12.0); break
	for i in [0, 1, 3][hills] * (1 if n < 8 else 2):
		for k in 14:
			var p: Vector2 = find.call(24.0, 70.0, 0.1, 1.05); if p == Vector2.INF: continue
			var a := rng.randf() * PI; var ln := rng.randf_range(16.0, 30.0); var v := Vector2.from_angle(a); var l := [p - v * ln, p + v.orthogonal() * rng.randf_range(-8, 8), p + v * ln]
			if not l.all(func(q): return off_road.call(q, 22.0) and fits.call(q, 12.0, 62.0)): continue
			def.ridges.append({"pts": l, "w": rng.randf_range(9.0, 12.0), "h": rng.randf_range(10.0, 14.0) if hills == 1 else rng.randf_range(14.0, 21.0)}); for q in l: take.call(q, 17.0)
			break
	for i in (2 if area < 2 else 1): var p: Vector2 = find.call(16.0, 58.0, 0.0, 1.0); if p != Vector2.INF and off_road.call(p, 12.0): def.fields.append(p); take.call(p, 14.0)
	return def

static func _box(p: Vector2, lim: float) -> Vector2: var m := maxf(absf(p.x), absf(p.y)); return p * (lim / m)

## Quick sketch for the menu, before the real ground is built.
static func sketch(id: String) -> Image:
	var d := plan(id); var im := Image.create_empty(160, 160, false, Image.FORMAT_RGB8); var hf: float = d.half; var k := 80.0 / hf
	var no := FastNoiseLite.new(); no.seed = d.seed; no.frequency = 0.012; var base := Color(0.34, 0.38, 0.22) if d.biome == "green" else Color(0.52, 0.45, 0.32); var wood := Color(0.20, 0.27, 0.13)
	var tr: float = clampf(d.trees / (760.0 if d.biome == "green" else 420.0) / (hf * hf / 40000.0), 0.0, 1.0)
	for y in 160: for x in 160: var v := no.get_noise_2d(x / k - hf, y / k - hf); im.set_pixel(x, y, base.lightened(v * 0.10).lerp(wood, clampf(no.get_noise_2d((x / k - hf) * 1.6 + 900.0, (y / k - hf) * 1.6) * 3.0, 0.0, 1.0) * tr))
	var dot := func(p: Vector2, r: float, c: Color) -> void:
		var q := (p + Vector2(hf, hf)) * k; var n := ceili(r * k)
		for y in range(-n, n + 1): for x in range(-n, n + 1): if Vector2(x, y).length() <= maxf(r * k, 0.6): var i := Vector2i(q) + Vector2i(x, y); if Rect2i(0, 0, 160, 160).has_point(i): im.set_pixelv(i, c)
	for r in d.get("rivers", []): for p in Maps.smooth_line(r.pts, 2.0): dot.call(p, r.w, Color(0.10, 0.25, 0.34) if r.w < 30.0 else Color(0.06, 0.16, 0.28))
	for q in Maps.all(d, "ponds"): dot.call(q.p, q.r, Color(0.10, 0.25, 0.34))
	for m in Maps.all(d, "mesas"): dot.call(m.p, m.r, base.lightened(0.22))
	for r in Maps.all(d, "ridges"): for p in Maps.smooth_line(r.pts, 2.0): dot.call(p, r.w * 0.8, Color(0.50, 0.48, 0.44)); dot.call(p + Vector2(-2, -2), r.w * 0.4, Color(0.66, 0.64, 0.60))
	for r in Maps.all(d, "roads"): for p in Maps.smooth_line(r, 1.5): dot.call(p, 1.6, Color(0.27, 0.26, 0.25) if d.paved else Color(0.38, 0.31, 0.23))
	for b in Maps.all(d, "bridges"): for i in range(-10, 11): dot.call(b.p + b.along * b.len * i / 20.0, 3.0, Color(0.85, 0.85, 0.82))
	var rng := RandomNumberGenerator.new(); rng.seed = 4
	for t in Maps.all(d, "towns"): for i in t.n: dot.call(t.p + Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * (10.0 + t.n * 1.4), 4.0 if not t.get("works", false) else 6.0, Color(0.74, 0.62, 0.48) if not t.get("works", false) else Color(0.55, 0.60, 0.64))
	return im
