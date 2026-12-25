class_name Maps
## Map plans and the tool that turns a plan into a ready battlefield file (res://maps/NAME.map).
## Layouts are original. Every plan is turned around the centre so each start is equal.
const CELL := 1.6
const WATER := -0.8
const GEN_VER := 1
static var DEFS: Dictionary = BASE.merged(MapPlans.all()).merged(MapZero.DEFS)
const BASE := {
	"river": {"name": "Broken River", "players": 2, "half": 160.0, "sym": 2, "biome": "desert", "seed": 21,
		"about": "Two bridges, one ford and a town on each bank.",
		"starts": [Vector2(-104, 104)], "dumps": [Vector2(-136, 78), Vector2(-78, 134), Vector2(-36, 82)],
		"rivers": [{"pts": [Vector2(-215, -205), Vector2(-150, -120), Vector2(-90, -96), Vector2(-50, -46), Vector2(0, 0), Vector2(50, 46), Vector2(90, 96), Vector2(150, 120), Vector2(215, 205)], "w": 9.5}], "fords": [Vector2.ZERO],
		"bridges": [{"p": Vector2(-70, -72), "yaw": -0.61, "len": 28.0}],
		"towns": [{"p": Vector2(-104, -8), "n": 11}, {"p": Vector2(-22, 48), "n": 5}],
		"roads": [[Vector2(-104, 104), Vector2(-60, 60), Vector2(-22, 30), Vector2.ZERO], [Vector2(-60, 60), Vector2(-104, -8), Vector2(-88, -48), Vector2(-70, -72)]],
		"mesas": [{"p": Vector2(-20, 128), "r": 14.0, "h": 6.0, "ramps": [2.6]}], "fields": [Vector2(-138, 28), Vector2(-60, 20)], "trees": 120, "water_trees": 150},
	"valley": {"name": "Dust Valley", "players": 2, "half": 160.0, "sym": 2, "biome": "desert", "seed": 5,
		"about": "Open desert around one high plateau. Hold it and your guns reach far.",
		"starts": [Vector2(-112, 0)], "dumps": [Vector2(-140, 34), Vector2(-132, -40), Vector2(-62, 98)],
		"towns": [{"p": Vector2(-20, -104), "n": 12}],
		"mesas": [{"p": Vector2.ZERO, "r": 30.0, "h": 9.0, "ramps": [0.0, PI]}, {"p": Vector2(-70, 52), "r": 16.0, "h": 8.0, "ramps": [-0.8]}, {"p": Vector2(-78, -86), "r": 13.0, "h": 10.0, "ramps": []}],
		"ridges": [{"pts": [Vector2(-52, -150), Vector2(-58, -124), Vector2(-66, -112)], "w": 11.0, "h": 12.0}],
		"roads": [[Vector2(-112, 0), Vector2(-62, 6), Vector2(-38, 0), Vector2.ZERO], [Vector2(-112, 0), Vector2(-94, -52), Vector2(-54, -72), Vector2(-20, -104), Vector2(20, -120), Vector2(70, -90)]], "fields": [], "trees": 70},
	"cross": {"name": "Crossroads", "players": 4, "half": 200.0, "sym": 4, "biome": "green", "seed": 33,
		"about": "Four corners and one city in the middle that everybody wants.",
		"starts": [Vector2(-142, 142)], "dumps": [Vector2(-176, 116), Vector2(-112, 176), Vector2(-60, 96)],
		"towns": [{"p": Vector2(0, 0), "n": 26, "city": true, "once": true}, {"p": Vector2(0, 142), "n": 9}],
		"ridges": [{"pts": [Vector2(-52, 168), Vector2(-58, 132), Vector2(-84, 104)], "w": 11.0, "h": 13.0}],
		"ponds": [{"p": Vector2(-92, 34), "r": 17.0}],
		"roads": [[Vector2(-142, 142), Vector2(-100, 78), Vector2(-46, 46), Vector2.ZERO], [Vector2(0, 0), Vector2(0, 60), Vector2(0, 142), Vector2(0, 200)], [Vector2(-142, 142), Vector2(-100, 156), Vector2(-36, 184), Vector2(0, 172)]], "paved": true, "fields": [Vector2(-160, 40), Vector2(-36, 108)], "trees": 420},
	"pass": {"name": "Highland Pass", "players": 4, "half": 200.0, "sym": 4, "biome": "green", "seed": 60,
		"about": "Mountains split the map. Three narrow passes decide the battle.",
		"starts": [Vector2(-146, 0)], "dumps": [Vector2(-180, 30), Vector2(-176, -34), Vector2(-84, -84)],
		"mesas": [{"p": Vector2.ZERO, "r": 34.0, "h": 16.0, "ramps": [0.785, 2.356, 3.927, 5.498]}, {"p": Vector2(-108, -108), "r": 18.0, "h": 11.0, "ramps": [0.785]}],
		"ridges": [{"pts": [Vector2(-86, 52), Vector2(-78, 24), Vector2(-60, 12)], "w": 13.0, "h": 19.0}, {"pts": [Vector2(-152, -78), Vector2(-120, -62), Vector2(-104, -58)], "w": 11.0, "h": 15.0}],
		"towns": [{"p": Vector2(-60, -62), "n": 9}], "roads": [[Vector2(-146, 0), Vector2(-104, -22), Vector2(-66, -40), Vector2(-36, -36)], [Vector2(-146, 0), Vector2(-122, 44), Vector2(-104, 92), Vector2(-60, 62)]], "fields": [], "trees": 560},
	"coast": {"name": "Storm Coast", "players": 4, "half": 200.0, "sym": 2, "biome": "green", "seed": 88,
		"about": "A sea channel between two shores. Ships can shell both.",
		"starts": [Vector2(-116, 142), Vector2(104, 146)], "dumps": [Vector2(-156, 118), Vector2(-86, 178), Vector2(140, 112), Vector2(70, 176), Vector2(-6, 96)],
		"rivers": [{"pts": [Vector2(-262, -30), Vector2(-140, 6), Vector2(-60, -10), Vector2(0, 0), Vector2(60, 10), Vector2(140, -6), Vector2(262, 30)], "w": 33.0, "deep": 5.0}],
		"bridges": [{"p": Vector2(0, 0), "yaw": 0.0, "len": 92.0, "along": Vector2(0, 1), "wide": 10.0, "once": true}, {"p": Vector2(-158, 1), "yaw": 0.0, "len": 88.0, "along": Vector2(0, 1), "wide": 9.0}],
		"towns": [{"p": Vector2(-8, 142), "n": 14}, {"p": Vector2(-96, 70), "n": 9}], "roads": [[Vector2(-116, 142), Vector2(-60, 128), Vector2(-8, 142), Vector2(50, 130), Vector2(104, 146)], [Vector2(-8, 142), Vector2(4, 90), Vector2(0, 46), Vector2.ZERO], [Vector2(-116, 142), Vector2(-108, 96), Vector2(-156, 62), Vector2(-158, 1)]], "paved": true,
		"mesas": [{"p": Vector2(40, 84), "r": 15.0, "h": 8.0, "ramps": [1.57]}], "fields": [Vector2(-52, 90), Vector2(160, 66)], "trees": 430},
	"front": {"name": "The Long Front", "players": 8, "half": 280.0, "sym": 2, "biome": "green", "seed": 12,
		"about": "Four against four across one great river with four bridges.",
		"starts": [Vector2(-214, 206), Vector2(-74, 214), Vector2(70, 206), Vector2(212, 214)],
		"dumps": [Vector2(-252, 180), Vector2(-178, 246), Vector2(-112, 184), Vector2(-40, 250), Vector2(34, 176), Vector2(106, 246), Vector2(174, 182), Vector2(250, 180), Vector2(-150, 116), Vector2(140, 112)],
		"rivers": [{"pts": [Vector2(-345, 26), Vector2(-230, -10), Vector2(-140, 12), Vector2(-60, -8), Vector2(0, 0), Vector2(60, 8), Vector2(140, -12), Vector2(230, 10), Vector2(345, -26)], "w": 21.0, "deep": 4.6}],
		"bridges": [{"p": Vector2(-190, 0), "yaw": 0.0, "len": 62.0, "along": Vector2(0, 1), "wide": 10.0}, {"p": Vector2(-64, -7), "yaw": 0.0, "len": 62.0, "along": Vector2(0, 1), "wide": 10.0}],
		"towns": [{"p": Vector2(-128, 74), "n": 14}, {"p": Vector2(0, 98), "n": 16}, {"p": Vector2(134, 60), "n": 9}],
		"ridges": [{"pts": [Vector2(-146, 206), Vector2(-142, 168), Vector2(-160, 146)], "w": 11.0, "h": 13.0}, {"pts": [Vector2(142, 224), Vector2(140, 176), Vector2(118, 150)], "w": 11.0, "h": 13.0}],
		"mesas": [{"p": Vector2(-240, 88), "r": 18.0, "h": 9.0, "ramps": [1.2]}, {"p": Vector2(226, 82), "r": 17.0, "h": 9.0, "ramps": [1.9]}],
		"roads": [[Vector2(-214, 206), Vector2(-196, 120), Vector2(-190, 0)], [Vector2(-74, 214), Vector2(-78, 130), Vector2(-64, 50), Vector2(-64, -7)], [Vector2(70, 206), Vector2(60, 120), Vector2(64, 50), Vector2(64, 7)], [Vector2(212, 214), Vector2(196, 120), Vector2(190, 0)], [Vector2(-196, 120), Vector2(-128, 74), Vector2(-78, 110), Vector2(0, 98), Vector2(60, 110), Vector2(134, 60), Vector2(196, 110)]], "paved": true,
		"fields": [Vector2(-34, 150), Vector2(110, 148), Vector2(-240, 130)], "trees": 760},
	"ring": {"name": "Iron Ring", "players": 8, "half": 280.0, "sym": 4, "biome": "desert", "seed": 71,
		"about": "Eight bases in a circle around a lake. Good for everyone against everyone.",
		"starts": [Vector2(-224, 92), Vector2(-92, 224)], "dumps": [Vector2(-254, 58), Vector2(-250, 128), Vector2(-128, 250), Vector2(-58, 254), Vector2(-120, 120)],
		"ponds": [{"p": Vector2.ZERO, "r": 62.0, "deep": 4.6, "once": true}],
		"mesas": [{"p": Vector2(-184, 184), "r": 26.0, "h": 12.0, "ramps": [-0.785]}, {"p": Vector2(-116, 40), "r": 16.0, "h": 8.0, "ramps": [3.14]}],
		"ridges": [{"pts": [Vector2(-164, 146), Vector2(-150, 156), Vector2(-142, 168)], "w": 9.0, "h": 12.0}, {"pts": [Vector2(-262, 4), Vector2(-206, 2), Vector2(-178, -6)], "w": 10.0, "h": 13.0}],
		"towns": [{"p": Vector2(-88, 92), "n": 13}, {"p": Vector2(-140, -20), "n": 6}],
		"roads": [[Vector2(-224, 92), Vector2(-160, 78), Vector2(-88, 92), Vector2(-78, 160), Vector2(-92, 224)], [Vector2(-88, 92), Vector2(-66, 44), Vector2(-88, 0), Vector2(-92, -88)]], "fields": [], "trees": 200, "water_trees": 170},
}

## Plan of a ready or invented map.
static func def(id: String) -> Dictionary: return MapGen.plan(id) if MapGen.is_gen(id) else DEFS[id]
static func valid(id: String) -> bool: return DEFS.has(id) or not MapGen.parts(id).is_empty()

static func preview(id: String, season := "summer") -> Image:
	var gen := MapGen.is_gen(id); var f := FileAccess.open(("user://gen/%s.pre" if gen else "res://maps/%s.pre") % id, FileAccess.READ); var im := Image.new()
	if f == null and gen: im = MapGen.sketch(id)
	elif f == null or im.load_webp_from_buffer(f.get_buffer(f.get_length())) != OK: return Image.create_empty(320, 320, false, Image.FORMAT_RGB8)
	im.convert(Image.FORMAT_RGB8)
	if season == "winter": im.adjust_bcs(1.35, 0.8, 0.25)
	elif season == "autumn": im.adjust_bcs(1.0, 1.0, 0.8)
	return im

static func rot(p: Vector2, k: int, n: int) -> Vector2: return p.rotated(-TAU * k / n) if n > 2 else (p if k == 0 else -p)

static func load_map(id: String) -> Dictionary:
	if MapGen.is_gen(id): return _made(id)
	var f := FileAccess.open_compressed("res://maps/%s.map" % id, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	return f.get_var() if f else bake(id)

## An invented map is built once and kept in the user folder; only the newest dozen stay.
static func _made(id: String) -> Dictionary:
	var p := "user://gen/%s.map" % id; var f := FileAccess.open_compressed(p, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f: var d: Variant = f.get_var(); if d is Dictionary and d.get("ver", 0) == GEN_VER: return d
	var o := bake(id); o["ver"] = GEN_VER; DirAccess.make_dir_recursive_absolute("user://gen")
	var l := Array(DirAccess.get_files_at("user://gen")).filter(func(n): return n.begins_with("gen-")); l.sort_custom(func(a, b): return FileAccess.get_modified_time("user://gen/" + a) > FileAccess.get_modified_time("user://gen/" + b))
	for n in l.slice(22): DirAccess.remove_absolute("user://gen/" + n)
	f = FileAccess.open_compressed(p, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); if f: f.store_var(o); f.close()
	var pf := FileAccess.open("user://gen/%s.pre" % id, FileAccess.WRITE); if pf: pf.store_buffer(picture(o).save_webp_to_buffer(true, 0.85)); pf.close()
	return o

## Farm land for green maps: strips of ploughed earth (255) and crops (130) side by side, a row of trees along one edge. Added when a map is loaded, the same on every PC.
static func farm(d: Dictionary) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = hash(str(d.id)) & 0xffffff; var half: float = d.half; var sn: int = d.sn; var gn: int = d.gn; var gh := half + 40.0; var px := 2.0 * half / sn
	var s1: PackedByteArray = d.s1; var s2: PackedByteArray = d.s2; var h: PackedFloat32Array = d.hgt; var along := Vector2(0.94386, -0.33035); var over := Vector2(0.33035, 0.94386); var woods := {}; var pr: Dictionary = d.props
	for k in ["tree", "pine", "rock"]: for t in pr.get(k, []): if k != "rock" or t[3] > 0.75: woods.get_or_add(Vector2i(int(floor(t[0] / 4.0)), int(floor(t[1] / 4.0))), []).append(Vector2(t[0], t[1]))
	var hh := func(p: Vector2) -> float: return h[clampi(int(round((p.y + gh) / CELL)), 0, gn - 1) * gn + clampi(int(round((p.x + gh) / CELL)), 0, gn - 1)]
	var free := func(p: Vector2) -> bool:
		if maxf(absf(p.x), absf(p.y)) > half - 5.0: return false
		var o := (int((p.y + half) / px) * sn + int((p.x + half) / px)) * 4; if s1[o] > 45 or s1[o + 3] > 0 or s2[o + 1] > 12 or s2[o + 3] > 0 or s2[o + 2] < 178: return false
		return hh.call(p) > 0.42 and absf(hh.call(p + Vector2(2.4, 0)) - hh.call(p - Vector2(2.4, 0))) < 0.85 and absf(hh.call(p + Vector2(0, 2.4)) - hh.call(p - Vector2(0, 2.4))) < 0.85
	var tree_near := func(p: Vector2, r: float) -> bool:
		var c := Vector2i(int(floor(p.x / 4.0)), int(floor(p.y / 4.0)))
		for j in range(-1, 2): for i in range(-1, 2): for q in woods.get(c + Vector2i(i, j), []): if q.distance_squared_to(p) < r * r: return true
		return false
	var left := int(half * half / 4200.0); var tries := 0
	while left > 0 and tries < 900:
		tries += 1; var c := Vector2(rng.randf_range(-half, half), rng.randf_range(-half, half)) * 0.88; var ln := rng.randf_range(24.0, 44.0); var strips := []; var wide := 0.0
		for i in rng.randi_range(2, 4): var sw := snappedf(rng.randf_range(8.0, 15.0), 1.4118); strips.append([wide, sw, [255, 130, 255, 130, 0][rng.randi() % 5]]); wide += sw + 1.4118
		var bad := 0; var most := 10 if tries < 450 else 18                             # of 45 places looked at
		for i in 45:
			var p: Vector2 = c + along * ln * (i * 4 % 9 / 4.0 - 1.0) + over * wide * (i * 2 % 5 / 4.0); bad += int(not free.call(p) or tree_near.call(p, 3.0)); if bad > most: break
		if bad > most: continue
		left -= 1; var used := false; var last := -1
		for s in strips:
			if s[2] == last and last == 255: s[2] = 130
			last = s[2]; if s[2] == 0: continue
			var e0 := rng.randf_range(-3.0, 3.0); var e1 := rng.randf_range(-3.0, 3.0)
			for a in int((2.0 * ln + e0 + e1) / px * 1.15):
				for b in int(s[1] / px * 1.15):
					var p: Vector2 = c + along * (a * px / 1.15 - ln - e0) + over * (s[0] + b * px / 1.15); if not free.call(p) and s1[(clampi(int((p.y + half) / px), 0, sn - 1) * sn + clampi(int((p.x + half) / px), 0, sn - 1)) * 4 + 3] == 0 or tree_near.call(p, 2.3): continue
					s1[(int((p.y + half) / px) * sn + int((p.x + half) / px)) * 4 + 3] = s[2]; used = true
		if not used: continue
		var edge: float = -4.0 if rng.randf() < 0.5 else wide + 2.6; var x := -ln; var kind := "pine" if rng.randf() < 0.25 else "tree"       # wind-break
		while x < ln:
			x += rng.randf_range(5.0, 8.5); var p: Vector2 = c + along * x + over * (edge + rng.randf_range(-0.5, 0.5)); if rng.randf() < 0.16 or not free.call(p) or tree_near.call(p, 3.2): continue
			pr[kind].append([p.x, p.y, rng.randf() * TAU, rng.randf_range(0.8, 1.2)]); woods.get_or_add(Vector2i(int(floor(p.x / 4.0)), int(floor(p.y / 4.0))), []).append(p)
			for q in 2: if rng.randf() < 0.6: var b: Vector2 = p + along * rng.randf_range(1.2, 4.0) + over * rng.randf_range(-0.8, 0.8); if free.call(b): pr.bush.append([b.x, b.y, rng.randf() * TAU, rng.randf_range(0.7, 1.3)])
	var on_field := func(t: Array) -> bool: return maxf(absf(t[0]), absf(t[1])) < half and s1[(int((t[1] + half) / px) * sn + int((t[0] + half) / px)) * 4 + 3] > 0
	pr["bush"] = pr.bush.filter(func(t): return not on_field.call(t)); pr["rock"] = pr.rock.filter(func(t): return t[3] > 0.75 or not on_field.call(t)); d["s1"] = s1

static func picture(d: Dictionary) -> Image:
	var im := Image.create_empty(d.sn / 2, d.sn / 2, false, Image.FORMAT_RGB8); var gh: float = d.half + 40.0
	for j in d.sn / 2: for i in d.sn / 2:
		var x: float = (i + 0.5) * 1.25 - d.half; var z: float = (j + 0.5) * 1.25 - d.half; var k := int((z + gh) / 1.6) * int(d.gn) + int((x + gh) / 1.6); var y: float = d.hgt[k]; var s: float = y - d.hgt[k + 2]
		var c := Color(0.5, 0.45, 0.32) * (1.0 + s * 0.25 + y * 0.03); var q: int = (j * 2 * d.sn + i * 2) * 4
		c = c.lerp(Color(0.3, 0.38, 0.2), d.s1[q + 2] / 400.0).lerp(Color(0.35, 0.27, 0.2), d.s1[q] / 300.0).lerp(Color(0.25, 0.25, 0.26), d.s2[q] / 255.0)
		if y < -0.8: c = Color(0.1, 0.27, 0.35) if y > -2.2 else Color(0.05, 0.15, 0.28)
		im.set_pixel(i, j, c)
	for h in d.houses: im.fill_rect(Rect2i(Vector2i((h.p + Vector2(d.half, d.half)) / 1.25) - Vector2i(3, 3), Vector2i(6, 6)), Color(0.75, 0.6, 0.45))
	for b in d.bridges: for q in range(-20, 21): im.fill_rect(Rect2i(Vector2i((b.p + b.along * q / 40.0 * b.len + Vector2(d.half, d.half)) / 1.25) - Vector2i(3, 3), Vector2i(6, 6)), Color.WHITE)
	im.resize(320, 320, Image.INTERPOLATE_LANCZOS); return im

static func smooth_line(pts: Array, step := 1.5) -> PackedVector2Array:
	var o := PackedVector2Array(); var n := pts.size()
	for i in n - 1:
		var a: Vector2 = pts[maxi(0, i - 1)]; var b: Vector2 = pts[i]; var c: Vector2 = pts[i + 1]; var d: Vector2 = pts[mini(n - 1, i + 2)]; var s := maxi(1, int(b.distance_to(c) / step))
		for k in s: o.append(b.cubic_interpolate(c, a, d, float(k) / s))
	o.append(pts[n - 1]); return o

## Distance to the nearest line, for every ground point, up to reach.
static func field(lines: Array, gn: int, gh: float, reach: float) -> PackedFloat32Array:
	var f := PackedFloat32Array(); f.resize(gn * gn); f.fill(1e6)
	for ln in lines:
		var w: float = ln[1]
		for p in ln[0]:
			var ci := int((p.x + gh) / CELL); var cj := int((p.y + gh) / CELL); var n := int((reach + w) / CELL) + 1
			for j in range(maxi(0, cj - n), mini(gn, cj + n + 1)):
				var dz: float = j * CELL - gh - p.y
				for i in range(maxi(0, ci - n), mini(gn, ci + n + 1)):
					var dx: float = i * CELL - gh - p.x; var d := sqrt(dx * dx + dz * dz) - w; var k := j * gn + i
					if d < f[k]: f[k] = d
	return f

static func all(def: Dictionary, key: String) -> Array:
	var o := []; var n: int = def.sym
	for k in n:
		for x in def.get(key, []):
			if x is Dictionary:
				if k > 0 and x.get("once", false): continue
				var c: Dictionary = x.duplicate(true)
				if c.has("p"): c.p = rot(c.p, k, n)
				if c.has("along"): c.along = rot(c.along, k, n)
				if c.has("pts"): c.pts = c.pts.map(func(q): return rot(q, k, n))
				if c.has("ramps"): c.ramps = c.ramps.map(func(a): return a - TAU * k / n)
				if c.has("yaw"): c.yaw = c.yaw - TAU * k / n
				o.append(c)
			elif x is Array: o.append(x.map(func(q): return rot(q, k, n)))
			else: o.append(rot(x, k, n))
	return o

static func bake(id: String) -> Dictionary:
	if Maps.def(id).get("ready", false): return load_map(id)          # converted maps have no plan, only a file
	var def: Dictionary = Maps.def(id); var half: float = def.half; var gh := half + 40.0; var gn := int(round(2 * gh / CELL)) + 1
	var noise := FastNoiseLite.new(); noise.seed = def.seed; noise.frequency = 0.012; noise.fractal_octaves = 3
	var rng := RandomNumberGenerator.new(); rng.seed = def.seed * 7 + 1
	# starts: one per side of the symmetry, ordered so that neighbours get different numbers
	var starts := all(def, "starts"); var dumps := all(def, "dumps"); var towns := all(def, "towns"); var mesas := all(def, "mesas"); var ponds := all(def, "ponds")
	var rl := []
	for r in def.get("rivers", []): rl.append([smooth_line(r.pts), r.w])
	var deep: float = def.rivers[0].get("deep", 3.4) if def.has("rivers") else 3.4
	var rf := field(rl, gn, gh, 40.0)
	var gl := []
	for r in all(def, "ridges"): gl.append([smooth_line(r.pts), 0.0, r])
	var gf := field(gl, gn, gh, 34.0)
	var bridges := []
	for b in all(def, "bridges"):
		var al: Vector2 = b.along if b.has("along") else Vector2(cos(b.yaw), sin(b.yaw)); bridges.append({"p": b.p, "along": al.normalized(), "len": b.len, "wide": b.get("wide", 9.0)})
	var flat := []
	for s in starts: flat.append([s, 34.0, 60.0, 0.6])
	for t in towns: flat.append([t.p, 14.0 + t.n * 1.3, 30.0 + t.n * 1.5, 0.7])
	for d in dumps: flat.append([d, 8.0, 20.0, 0.6])
	var h := PackedFloat32Array(); h.resize(gn * gn)
	for j in gn:
		for i in gn:
			var x := i * CELL - gh; var z := j * CELL - gh; var p := Vector2(x, z); var k := j * gn + i
			var y := noise.get_noise_2d(x, z) * 5.0 + noise.get_noise_2d(x * 3.1, z * 3.1) * 1.1 + 0.9
			if y < 0.5: y = 0.5 + (y - 0.5) * 0.12              # no accidental puddles
			var free := 1.0                                     # 0 = must stay flat
			for f in flat:
				var d := p.distance_to(f[0]); if d < f[2]: var a := smoothstep(f[2], f[1], d); y = lerpf(y, f[3], a); free = minf(free, 1.0 - a)
			var wob := noise.get_noise_2d(x * 4.0, z * 4.0) * 5.0
			for m in mesas:
				var v: Vector2 = p - m.p; var d := v.length() + wob
				if d < m.r + 40.0:
					var run := 5.0
					for a in m.ramps: run = maxf(run, 32.0 * smoothstep(0.42, 0.24, absf(angle_difference(v.angle(), a))))
					y = maxf(y, lerpf(y, m.h + noise.get_noise_2d(x * 2.0, z * 2.0) * 1.2, smoothstep(m.r + run, m.r, d) if run < 6.0 else clampf((m.r + run - d) / run, 0.0, 1.0)))
			if gf[k] < 34.0:
				var rd := 1e6; var best := {}
				for g in gl:                                    # which ridge is it
					var c: Vector2 = g[0][0]; if c.distance_to(p) < 130.0:
						for q in range(0, g[0].size(), 6): var dd: float = g[0][q].distance_to(p); if dd < rd: rd = dd; best = g[2]
				if not best.is_empty(): y += best.h * pow(smoothstep(best.w * 1.35, 1.0, gf[k] + wob * 0.8), 0.9) * (0.8 + 0.5 * noise.get_noise_2d(x * 7.0, z * 7.0)) * clampf(free * 2.0, 0.0, 1.0)
			var wet := rf[k] + wob * 0.35
			for q in ponds: wet = minf(wet, p.distance_to(q.p) - q.r + wob * 0.8)
			var near_bridge := 0.0
			for b in bridges:
				var v: Vector2 = p - b.p; var u: float = absf(v.dot(b.along)); var s: float = absf(v.dot(b.along.orthogonal()))
				near_bridge = maxf(near_bridge, smoothstep(b.wide * 0.5 + 9.0, b.wide * 0.5 + 2.0, s) * smoothstep(b.len * 0.5 + 24.0, b.len * 0.5 + 4.0, u))
			y = lerpf(y, 0.5, smoothstep(26.0, 8.0, wet) * 0.88 * float(wet < 26.0)); y = lerpf(y, 0.55, near_bridge * smoothstep(-2.0, 1.0, wet))
			var dp := deep
			for q in ponds: if p.distance_to(q.p) < q.r + 12.0: dp = q.get("deep", 2.6)
			for q in def.get("fords", []): dp = lerpf(dp, 1.62, smoothstep(17.0, 9.0, p.distance_to(q)))
			y -= dp * smoothstep(3.0, -6.0, wet)
			var e := maxf(absf(x), absf(z)) - half
			if e > -5.0: y += smoothstep(-5.0, 40.0, e) * (9.0 + noise.get_noise_2d(x * 2.0, z * 2.0) * 10.0) * smoothstep(3.0, 24.0, wet)
			h[k] = y
	var g := func(p: Vector2) -> float: return h[clampi(int(round((p.y + gh) / CELL)), 0, gn - 1) * gn + clampi(int(round((p.x + gh) / CELL)), 0, gn - 1)]
	# --- paint -------------------------------------------------------------------------------------------
	var px := 0.625; var sn := int(round(2 * half / px)); var s1 := PackedByteArray(); s1.resize(sn * sn * 4); var s2 := PackedByteArray(); s2.resize(sn * sn * 4)
	var roads := all(def, "roads"); var paved: bool = def.get("paved", false); var rp := []
	for r in roads: rp.append([smooth_line(r, 1.0), 0.0])
	for t in towns:                                             # streets
		var a: float = noise.get_noise_2d(t.p.x, t.p.y) * 2.0; t["yaw"] = 0.0 if t.get("city", false) else a; var l: float = 12.0 + t.n * 1.7
		for u in ([-1, 0, 1] if t.n > 12 else [0]):
			var v := Vector2.RIGHT.rotated(t.yaw); rp.append([smooth_line([t.p - v * l + v.orthogonal() * u * 27.0, t.p + v * l + v.orthogonal() * u * 27.0], 1.0), 0.0])
			if t.n > 7: rp.append([smooth_line([t.p - v.orthogonal() * l + v * u * 38.0, t.p + v.orthogonal() * l + v * u * 38.0], 1.0), 0.0])
	var rd := PackedFloat32Array(); rd.resize(sn * sn); rd.fill(1e6)
	for r in rp:
		for q in r[0]:
			var ci := int((q.x + half) / px); var cj := int((q.y + half) / px)
			for j in range(maxi(0, cj - 12), mini(sn, cj + 13)):
				for i in range(maxi(0, ci - 12), mini(sn, ci + 13)):
					var d := Vector2((i + 0.5) * px - half, (j + 0.5) * px - half).distance_to(q); if d < rd[j * sn + i]: rd[j * sn + i] = d
	var green: bool = def.biome == "green"
	for j in sn:
		for i in sn:
			var x := (i + 0.5) * px - half; var z := (j + 0.5) * px - half; var p := Vector2(x, z); var k := (j * sn + i) * 4; var n := noise.get_noise_2d(x * 4.0 + 300.0, z * 4.0); var n2 := noise.get_noise_2d(x * 14.0, z * 14.0)
			var gk := clampi(int((z + gh) / CELL), 0, gn - 1) * gn + clampi(int((x + gh) / CELL), 0, gn - 1); var wet := rf[gk]
			for q in ponds: wet = minf(wet, p.distance_to(q.p) - q.r)
			var veg := clampf(0.72 + n * 1.3, 0.0, 1.0) if green else maxf(smoothstep(20.0, 3.0, wet) * smoothstep(1.0, 4.0, wet) * clampf(0.75 + n * 1.6, 0, 1), smoothstep(0.16, 0.42, n) * 0.5)
			if green: veg *= smoothstep(2.0, 7.0, wet)
			var tr := 0.0; var road := rd[j * sn + i]
			var edge := 3.1 + n2 * 1.3
			if paved: s2[k] = int(255.0 * smoothstep(3.4, 2.9, road)); tr = 0.75 * smoothstep(5.6, 3.0, road + n2 * 1.5)
			else: tr = 0.85 * smoothstep(edge + 1.4, edge - 1.2, road)
			s2[k + 2] = int(clampf(road / 8.0, 0.0, 1.0) * 255.0)                         # distance to the middle of the road: lines, kerbs and ruts
			if paved: for t in towns: if p.distance_to(t.p) < 15.0 + t.n * 1.75: s2[k + 3] = 255
			for s in starts: tr = maxf(tr, 0.55 * smoothstep(36.0, 14.0, p.distance_to(s) + n2 * 9.0))
			for t in towns: tr = maxf(tr, 0.5 * smoothstep(20.0 + t.n * 1.4, 8.0, p.distance_to(t.p) + n2 * 12.0))
			for d in dumps: tr = maxf(tr, 0.7 * smoothstep(11.0, 5.0, p.distance_to(d) + n2 * 4.0))
			s1[k] = int(tr * 255.0); s1[k + 2] = int(veg * (1.0 - tr * 0.8) * 255.0)
			s2[k + 1] = int(255.0 * smoothstep(8.0, 1.0, wet + n2 * 3.0))                   # beach
	for c in all(def, "fields"):
		var yaw := noise.get_noise_2d(c.x, c.y) * 3.0
		for j in range(-40, 41):
			for i in range(-40, 41):
				var gi := int((c.x + half) / px) + i; var gj := int((c.y + half) / px) + j; if gi < 0 or gj < 0 or gi >= sn or gj >= sn: continue
				var l := (Vector2(i, j) * px).rotated(yaw); if absf(l.x) > 17.0 or absf(l.y) > 13.0 or rd[gj * sn + gi] < 4.0: continue
				s1[(gj * sn + gi) * 4 + 3] = 255
	# --- houses and things ----------------------------------------------------------------------------------
	var houses := []; var props := {"tree": [], "pine": [], "bush": [], "rock": [], "wall": [], "pole": [], "car": [], "lamp": [], "hedgehog": [], "reed": []}
	var road_at := func(p: Vector2) -> float: return rd[clampi(int((p.y + half) / px), 0, sn - 1) * sn + clampi(int((p.x + half) / px), 0, sn - 1)] if maxf(absf(p.x), absf(p.y)) < half else 99.0
	var ok := func(p: Vector2, r: float) -> bool:
		if maxf(absf(p.x), absf(p.y)) > half - r - 3.0 or g.call(p) < 0.0 or absf(g.call(p + Vector2(r, 0)) - g.call(p - Vector2(r, 0))) > 1.4 or absf(g.call(p + Vector2(0, r)) - g.call(p - Vector2(0, r))) > 1.4: return false
		for s in starts: if p.distance_to(s) < 46.0: return false
		for d in dumps: if p.distance_to(d) < 11.0 + r: return false
		for q in houses: if p.distance_to(q.p) < r + q.r + 1.0: return false
		for b in bridges: if p.distance_to(b.p + b.along * b.len * 0.5) < 14.0 or p.distance_to(b.p - b.along * b.len * 0.5) < 14.0: return false
		return true
	for ti in towns.size():
		var t: Dictionary = towns[ti]; var left: int = t.n; var tries := 0
		while left > 0 and tries < 900:
			tries += 1; var big: bool = t.n > 8 and rng.randf() < (0.42 if t.get("city", false) else 0.22); var kind := "block%d" % (rng.randi() % 4) if big else "house%d" % (rng.randi() % 8)
			if t.get("works", false): big = rng.randf() < 0.7; kind = "works%d" % (rng.randi() % 4) if big else kind.replace("block", "house")
			var v: Vector2 = Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * (14.0 + t.n * 1.7); var p: Vector2 = (t.p + v.rotated(t.yaw)).round(); var r := 14.6 if big else 7.6
			if p.distance_to(t.p) < 9.0 + r * 0.5: continue
			var q90 := rng.randi() % 4; var yaw: float = -t.yaw + q90 * PI * 0.5; var sz := Maps.house_size(kind); var clear := true
			for a in [-0.5, 0.0, 0.5]:
				for b in [-0.5, 0.0, 0.5]: if road_at.call(p + Vector2(a * sz.x, b * sz.y).rotated(-yaw)) < 4.4: clear = false
			if not clear or not ok.call(p, r): continue
			houses.append({"p": p, "kind": kind, "rot": yaw, "r": r}); left -= 1
			if not big and rng.randf() < 0.75:                   # yard walls, broken here and there
				var hw := sz.x * 0.5 + 3.2; var hd := sz.y * 0.5 + 3.8
				for e in [[Vector2(-hw, -hd), Vector2(hw, -hd)], [Vector2(hw, -hd), Vector2(hw, hd)], [Vector2(hw, hd), Vector2(-hw, hd)], [Vector2(-hw, hd), Vector2(-hw, -hd)]]:
					var dd: Vector2 = e[1] - e[0]; var cnt := int(dd.length() / 2.0)
					for c in cnt:
						if rng.randf() < 0.16 or absi(c - cnt / 2) < 1: continue
						var w: Vector2 = p + (e[0] + dd * (c + 0.5) / cnt).rotated(-yaw); if road_at.call(w) < 3.6 or g.call(w) < 0: continue
						props.wall.append([w.x, w.y, yaw - dd.angle(), 1.0])
	for r in rp:
		var ln: PackedVector2Array = r[0]; var side := 1.0
		for i in range(8, ln.size() - 1, 26):
			var dir := (ln[i + 1] - ln[i]).normalized(); side = -side; var q := ln[i] + dir.orthogonal() * 5.2
			if maxf(absf(q.x), absf(q.y)) > half - 4 or g.call(q) < 0.1 or road_at.call(q) < 4.2: continue
			var in_town := towns.any(func(t): return t.p.distance_to(q) < 18.0 + t.n * 1.6); var hit := houses.any(func(o): return o.p.distance_to(q) < o.r * 0.8); if hit: continue
			props["lamp" if in_town else "pole"].append([q.x, q.y, -dir.angle(), 1.0])
			var c := ln[i] + dir.orthogonal() * 4.3 * side + dir * 8.0
			if in_town and rng.randf() < 0.75 and g.call(c) > 0.1 and not houses.any(func(o): return o.p.distance_to(c) < o.r * 0.9): props.car.append([c.x, c.y, -dir.angle() + PI * 0.5 + rng.randf_range(-0.15, 0.15), 1.0])
	for b in bridges:
		for e in [-1.0, 1.0]:
			for s in [-1.0, 1.0]:
				for i in 3: var q: Vector2 = b.p + b.along * e * (b.len * 0.5 + 9.0 + i * 1.5) + b.along.orthogonal() * s * (7.5 + i * 2.6); if g.call(q) > 0.1: props.hedgehog.append([q.x, q.y, rng.randf() * TAU, 1.0])
	var plant := func(p: Vector2, r: float) -> bool:
		if maxf(absf(p.x), absf(p.y)) > gh - 6.0 or g.call(p) < WATER + 0.55: return false
		for s in starts: if p.distance_to(s) < 42.0: return false
		for d in dumps: if p.distance_to(d) < 11.0: return false
		for t in towns: if p.distance_to(t.p) < 6.0: return false
		for q in houses: if p.distance_to(q.p) < q.r + r: return false
		for b in bridges: if absf((p - b.p).dot(b.along.orthogonal())) < 7.0 and absf((p - b.p).dot(b.along)) < b.len * 0.5 + 12: return false
		return road_at.call(p) > 3.4 + r
	var tn: int = def.trees; var tries2 := 0
	while props.tree.size() + props.pine.size() < tn and tries2 < 60000:
		tries2 += 1; var p := Vector2(rng.randf_range(-gh, gh), rng.randf_range(-gh, gh)); if noise.get_noise_2d(p.x * 1.6 + 900.0, p.y * 1.6) < (0.08 if green else -0.1) and rng.randf() < 0.86: continue
		for k in (rng.randi_range(2, 6) if green else rng.randi_range(1, 4)):
			var q := p + Vector2(rng.randf_range(-7, 7), rng.randf_range(-7, 7)); if not plant.call(q, 1.6): continue
			var hi: bool = g.call(q) > 6.0; props["pine" if hi or (green and noise.get_noise_2d(q.x * 2.0, q.y * 2.0 + 400.0) > 0.12) else "tree"].append([q.x, q.y, rng.randf() * TAU, rng.randf_range(0.75, 1.25)])
	tries2 = 0; var got := 0
	while got < def.get("water_trees", 60 if green else 0) and tries2 < 90000:
		tries2 += 1; var p := Vector2(rng.randf_range(-gh, gh), rng.randf_range(-gh, gh)); var gk := clampi(int((p.y + gh) / CELL), 0, gn - 1) * gn + clampi(int((p.x + gh) / CELL), 0, gn - 1); var wet := rf[gk]
		for q in ponds: wet = minf(wet, p.distance_to(q.p) - q.r)
		if wet > 2.0 and wet < 15.0 and plant.call(p, 1.2): props.tree.append([p.x, p.y, rng.randf() * TAU, rng.randf_range(0.8, 1.25)]); got += 1
		elif wet > 0.4 and wet < 3.2 and g.call(p) > WATER - 0.3: props.reed.append([p.x, p.y, rng.randf() * TAU, rng.randf_range(0.8, 1.4)])
	var area := (gh * gh) / 40000.0
	for i in int(1500 * area):
		var p := Vector2(rng.randf_range(-gh, gh), rng.randf_range(-gh, gh)); if plant.call(p, 0.3) and noise.get_noise_2d(p.x * 3, p.y * 3) > -0.12: props.bush.append([p.x, p.y, rng.randf() * TAU, rng.randf_range(0.8, 1.9)])
	for i in int(520 * area):
		var p := Vector2(rng.randf_range(-gh, gh), rng.randf_range(-gh, gh)); if not plant.call(p, 1.0): continue
		var steep := absf(g.call(p + Vector2(3, 0)) - g.call(p - Vector2(3, 0))) + absf(g.call(p + Vector2(0, 3)) - g.call(p - Vector2(0, 3)))
		props.rock.append([p.x, p.y, rng.randf() * TAU, rng.randf_range(0.2, 0.6) if steep < 3.0 and rng.randf() < 0.85 else rng.randf_range(0.9, 2.1)])
	for m in all(def, "ridges"):                                # boulders at the foot of mountains
		for q in smooth_line(m.pts, 5.0): for k in 5: var a := rng.randf() * TAU; var p: Vector2 = q + Vector2(cos(a), sin(a)) * m.w * rng.randf_range(0.6, 1.5); if plant.call(p, 1.0): props.rock.append([p.x, p.y, a, rng.randf_range(0.6, 1.8)])
	var order := []; var per: int = def.starts.size()           # 0 and 1 face each other, and so on
	for i in per: for k in int(def.sym): order.append(starts[k * per + i])
	if per > 1 and def.sym == 2: order = []; for i in per: order.append(starts[i]); order.append(starts[per + i])
	return {"id": id, "half": half, "gn": gn, "sn": sn, "hgt": h, "s1": s1, "s2": s2, "starts": order, "dumps": dumps, "towns": towns.map(func(t): return t.p), "houses": houses, "props": props, "bridges": bridges, "biome": def.biome, "water": def.has("rivers") or not ponds.is_empty(), "sea": deep > 4.0 or ponds.any(func(q): return q.get("deep", 0.0) > 4.0)}

static func house_size(kind: String) -> Vector2:
	var n := int(kind.right(1)); return Vector2(26, 11) if kind.begins_with("block") else Vector2(22, 14) if kind.begins_with("works") else Vector2(9.0 + n % 3 * 1.5, 8.0 + n % 2 * 1.5)
