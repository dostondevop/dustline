class_name Terrain
extends Node3D
## The battlefield: ground that can be blown up, river, bridges, trees, houses, path grid and fog of war.
## The map is point-symmetric so both sides get the same start.
const HALF := 160.0
const GH := 200.0
const CELL := 1.6
const GN := 251
const WATER := -0.8
const NAV := 160
const NC := 2.0
const FN := 80
const SN := 512
const R2 := 0.70710678
const BASES := [Vector2(-104, 104), Vector2(104, -104)]
const BRIDGE_T := [-80.0, 80.0]

var hgt := PackedFloat32Array()
var himg: Image
var htex: ImageTexture
var splat: Image
var stex: ImageTexture
var fog: Array[PackedByteArray] = [PackedByteArray(), PackedByteArray()]
var seen := PackedByteArray()
var ftex: ImageTexture
var nav := AStarGrid2D.new()
var mat: ShaderMaterial
var col_shape: HeightMapShape3D
var trees := []            # {p, mm:[near, far], i, r, alive}
var tree_grid := {}
var dumps_at: Array[Vector2] = []
var towns_at: Array[Vector2] = []
var houses_at := []        # {p, kind, rot, town}
var noise := FastNoiseLite.new()
var hdirty := false
var sdirty := false
var cdirty := false
var up_t := 0.0
var winter := false

static func st(x: float, z: float) -> Vector2: return Vector2((x - z) * R2, (x + z) * R2)
static func xz(s: float, t: float) -> Vector2: return Vector2((s + t) * R2, (t - s) * R2)
static func river_mid(t: float) -> float: return 14.0 * sin(t * 0.03)
static func river_w(t: float) -> float: return 9.0 + 1.5 * cos(t * 0.06)

func setup(is_winter: bool) -> void:
	winter = is_winter
	noise.seed = 21; noise.frequency = 0.012; noise.fractal_octaves = 3
	for sg in [1.0, -1.0]:
		dumps_at.append(Vector2(-136, 78) * sg); dumps_at.append(Vector2(-78, 134) * sg); dumps_at.append(Vector2(-36, 82) * sg)
		towns_at.append(xz(-44.0 * sg, -58.0 * sg))
	_heights(); _splat(); _ground(); _river(); _bridges(); _houses(); _nav(); _plants(); _fog()

func base_h(x: float, z: float) -> float:
	var h := noise.get_noise_2d(x, z) * 4.2 + noise.get_noise_2d(x * 3.1, z * 3.1) * 0.9 + 0.7
	for b in BASES: h = lerpf(h, 0.5, smoothstep(62.0, 40.0, Vector2(x, z).distance_to(b)))
	for b in towns_at: h = lerpf(h, 0.6, smoothstep(44.0, 24.0, Vector2(x, z).distance_to(b)))
	for b in dumps_at: h = lerpf(h, 0.6, smoothstep(20.0, 8.0, Vector2(x, z).distance_to(b)))
	var q := st(x, z); var d := absf(q.x - river_mid(q.y)); var w := river_w(q.y)
	h = lerpf(h, 0.5, smoothstep(34.0, 16.0, d) * 0.85)
	for bt in BRIDGE_T: h = lerpf(h, 0.35, smoothstep(16.0, 7.0, absf(q.y - bt)) * smoothstep(34.0, 20.0, d))
	var depth := lerpf(3.4, 1.62, smoothstep(15.0, 8.0, absf(q.y)))
	h -= depth * smoothstep(w + 4.5, w - 3.5, d)
	var e := maxf(absf(x), absf(z)) - HALF
	if e > -6.0 and d > w + 3.0: h += smoothstep(-6.0, 40.0, e) * (7.0 + noise.get_noise_2d(x * 2.0, z * 2.0) * 9.0) * smoothstep(w + 3.0, w + 22.0, d)
	return h

func _heights() -> void:
	hgt.resize(GN * GN)
	for j in GN:
		for i in GN: hgt[j * GN + i] = base_h(i * CELL - GH, j * CELL - GH)
	himg = Image.create_from_data(GN, GN, false, Image.FORMAT_RF, hgt.to_byte_array())
	htex = ImageTexture.create_from_image(himg)

func ground(x: float, z: float) -> float:
	var fx := clampf((x + GH) / CELL, 0.0, GN - 1.001); var fz := clampf((z + GH) / CELL, 0.0, GN - 1.001)
	var i := int(fx); var j := int(fz); fx -= i; fz -= j; var k := j * GN + i
	return lerpf(lerpf(hgt[k], hgt[k + 1], fx), lerpf(hgt[k + GN], hgt[k + GN + 1], fx), fz)

func on_bridge(x: float, z: float) -> bool:
	var q := st(x, z)
	for bt in BRIDGE_T:
		if absf(q.y - bt) < 4.6 and absf(q.x - river_mid(bt)) < 18.0: return true
	return false

## Height a unit stands on (bridge decks included).
func height(x: float, z: float) -> float:
	var g := ground(x, z)
	if absf(absf((x + z) * R2) - 80.0) < 4.6 and on_bridge(x, z):
		var q := st(x, z); var e := absf(q.x - river_mid(80.0 if q.y > 0 else -80.0))
		return maxf(g, lerpf(0.95, 0.30, smoothstep(12.0, 18.0, e)))
	return g

func normal(x: float, z: float, r := 1.5) -> Vector3:
	return Vector3(height(x - r, z) - height(x + r, z), 2.0 * r, height(x, z - r) - height(x, z + r)).normalized()

func pos3(p: Vector2) -> Vector3: return Vector3(p.x, height(p.x, p.y), p.y)

func _splat() -> void:
	var by := PackedByteArray(); by.resize(SN * SN * 4)
	var roads: Array[PackedVector2Array] = []
	for sg in [1.0, -1.0]:
		var b: Vector2 = BASES[0] * sg; var tn := xz(-44.0 * sg, -58.0 * sg)
		roads.append(PackedVector2Array([b, xz(-90.0 * sg, 8.0 * sg), xz(-45.0 * sg, -4.0 * sg), Vector2.ZERO]))
		roads.append(PackedVector2Array([xz(-90.0 * sg, 8.0 * sg), tn, xz((river_mid(-80.0) - 22.0) * sg, -80.0 * sg), xz(river_mid(-80.0) * sg, -80.0 * sg)]))
		roads.append(PackedVector2Array([xz(-90.0 * sg, 8.0 * sg), xz(-60.0 * sg, 66.0 * sg), xz((river_mid(80.0) - 22.0) * sg, 80.0 * sg), xz(river_mid(80.0) * sg, 80.0 * sg)]))
	var px := 2.0 * HALF / SN
	for j in SN:
		for i in SN:
			var x := (i + 0.5) * px - HALF; var z := (j + 0.5) * px - HALF
			var q := st(x, z); var d := absf(q.x - river_mid(q.y)) - river_w(q.y)
			var n := noise.get_noise_2d(x * 4.0 + 300.0, z * 4.0)
			var veg := smoothstep(20.0, 3.0, d) * smoothstep(1.0, 4.0, d) * clampf(0.75 + n * 1.6, 0, 1)
			veg = maxf(veg, smoothstep(0.16, 0.42, n) * 0.5)
			if winter: veg *= 0.5
			by[(j * SN + i) * 4 + 2] = int(veg * 255.0)
	splat = Image.create_from_data(SN, SN, false, Image.FORMAT_RGBA8, by)
	for r in roads:
		for k in r.size() - 1:
			var ln := r[k].distance_to(r[k + 1]); var dir := (r[k + 1] - r[k]) / ln
			for s in int(ln / 1.2):
				var p := r[k] + dir * s * 1.2 + Vector2(-dir.y, dir.x) * noise.get_noise_1d(s * 6.0 + k * 90.0) * 3.0
				paint(p, 2.7, 0, 0.5)
	for b in BASES: paint(b, 30.0, 0, 0.42)
	for b in towns_at: paint(b, 24.0, 0, 0.45)
	for b in dumps_at: paint(b, 9.0, 0, 0.55)
	for sg in [1.0, -1.0]:                                # ploughed fields
		for f in [Vector2(-90, -58), Vector2(-52, -52), Vector2(-20, 118)]:
			var c: Vector2 = f * sg
			for j in range(-22, 22):
				for i in range(-26, 26):
					var g := Vector2i(int((c.x + HALF) / px) + i, int((c.y + HALF) / px) + j)
					if g.x < 0 or g.y < 0 or g.x >= SN or g.y >= SN: continue
					var v := splat.get_pixelv(g); v.a = 1.0; v.b = maxf(v.b, 0.55); splat.set_pixelv(g, v)
	stex = ImageTexture.create_from_image(splat)

## Paint a soft spot. Channel 0 = tracks and dirt, 1 = scorch.
func paint(p: Vector2, r: float, ch: int, amount: float) -> void:
	var px := 2.0 * HALF / SN; var c := (p + Vector2(HALF, HALF)) / px; var rr := r / px; var n := int(ceil(rr))
	for j in range(maxi(0, int(c.y) - n), mini(SN, int(c.y) + n + 1)):
		for i in range(maxi(0, int(c.x) - n), mini(SN, int(c.x) + n + 1)):
			var d := Vector2(i + 0.5, j + 0.5).distance_to(c) / rr
			if d >= 1.0: continue
			var v := splat.get_pixel(i, j); var a := amount * (1.0 - d * d)
			v[ch] = minf(1.0, v[ch] + a * (1.0 - v[ch] * 0.6))
			if ch < 2: v.b *= 1.0 - a * 0.7
			splat.set_pixel(i, j, v)
	sdirty = true

func _ground() -> void:
	mat = ShaderMaterial.new(); mat.shader = load("res://shaders/terrain.gdshader")
	mat.set_shader_parameter("height_tex", htex); mat.set_shader_parameter("splat", stex); mat.set_shader_parameter("noise_tex", Art.noise)
	mat.set_shader_parameter("cell", CELL); mat.set_shader_parameter("grid_half", GH)
	if winter:
		mat.set_shader_parameter("snow", 1.0)
		mat.set_shader_parameter("col_a", Color(0.60, 0.645, 0.72)); mat.set_shader_parameter("col_b", Color(0.49, 0.54, 0.63))
		mat.set_shader_parameter("col_road", Color(0.30, 0.265, 0.235)); mat.set_shader_parameter("col_veg", Color(0.52, 0.50, 0.44)); mat.set_shader_parameter("col_deep", Color(0.33, 0.29, 0.26))
	var step_n := 50
	for cj in 5:
		for ci in 5:
			var v := PackedVector3Array(); var nn := PackedVector3Array(); var ix := PackedInt32Array(); var w := step_n + 1
			for j in w:
				for i in w: v.append(Vector3((ci * step_n + i) * CELL - GH, 0, (cj * step_n + j) * CELL - GH)); nn.append(Vector3.UP)
			for j in step_n:
				for i in step_n:
					var a := j * w + i
					ix.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
			var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_INDEX] = ix
			var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.surface_set_material(0, mat)
			var mi := MeshInstance3D.new(); mi.mesh = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.custom_aabb = AABB(v[0] - Vector3(0, 8, 0), Vector3(step_n * CELL, 30, step_n * CELL)); add_child(mi)
	var body := StaticBody3D.new(); body.collision_layer = 1; body.collision_mask = 0
	var cs := CollisionShape3D.new(); col_shape = HeightMapShape3D.new(); col_shape.map_width = GN; col_shape.map_depth = GN
	_push_col(); cs.shape = col_shape; cs.scale = Vector3.ONE * CELL; body.add_child(cs); add_child(body)

func _push_col() -> void:
	var d := hgt.duplicate()
	for i in d.size(): d[i] /= CELL
	col_shape.map_data = d

func _river() -> void:
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var nn := PackedVector3Array(); var ix := PackedInt32Array(); var k := 0
	for i in range(-72, 73):
		var t := i * 4.0; var m := river_mid(t); var w := river_w(t) + 4.0
		for e in 3:
			var p := xz(m + (e - 1) * w, t); v.append(Vector3(p.x, WATER, p.y)); uv.append(Vector2(e * 0.5, t * 0.1)); nn.append(Vector3.UP)
		if i > -72:
			for e in 2:
				var a := k - 3 + e; ix.append_array([a, a + 1, a + 3, a + 1, a + 4, a + 3])
		k += 3
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = ix
	var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/water.gdshader"); sm.set_shader_parameter("noise_tex", Art.noise); sm.set_shader_parameter("ice", 1.0 if winter else 0.0)
	me.surface_set_material(0, sm)
	var mi := MeshInstance3D.new(); mi.mesh = me; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)

func _bridges() -> void:
	var m := MeshKit.new(0); var c := Color(0.56, 0.53, 0.48)
	m.paint(c, 0.9).box(Vector3(0, -0.32, 0), Vector3(26, 0.6, 9.2), 0.05)
	for s in [-1.0, 1.0]:
		m.xf = Transform3D(Basis(Vector3.BACK, -s * 0.085), Vector3(s * 15.4, -0.60, 0)); m.box(Vector3.ZERO, Vector3(5.6, 0.6, 9.2), 0.05); m.xf = Transform3D.IDENTITY
		for i in 13:
			m.paint(c.lightened(0.08), 0.9).box(Vector3(-12.6 + i * 2.1, 0.45, s * 4.45), Vector3(0.28, 1.0, 0.28), 0.03)
		m.box(Vector3(0, 0.98, s * 4.45), Vector3(26, 0.18, 0.34), 0.03); m.box(Vector3(0, 0.55, s * 4.45), Vector3(26, 0.1, 0.16), 0.02)
	for x in [-7.0, 0.0, 7.0]:
		m.still(1); m.paint(c.darkened(0.1), 0.95).box(Vector3(x, -2.3, 0), Vector3(1.2, 3.8, 8.0)); m.still()
	m.paint(Color(0.30, 0.28, 0.26), 0.95).box(Vector3(0, -0.01, 0), Vector3(26, 0.03, 7.6))
	var mesh := m.done()
	for bt in BRIDGE_T:
		var mi := MeshInstance3D.new(); mi.mesh = mesh; var p := xz(river_mid(bt), bt)
		mi.position = Vector3(p.x, 0.95, p.y); mi.rotation.y = PI * 0.25; add_child(mi)

func _houses() -> void:
	var list := []
	# around the first town (seen from its flag), then along the road at the ford
	for h in [[-17, -9, 0, 0.0], [-16, 6, 1, 0.5], [-4, -19, 2, 1.57], [15, -13, 3, 0.1], [17, 3, 4, 1.57], [-13, 21, 5, 0.0]]:
		list.append([towns_at[0] + Vector2(h[0], h[1]), "house%d" % h[2], h[3], 0])
	list.append([towns_at[0] + Vector2(6, 25), "block0", 0.0, 0])
	for h in [[-28, 13, 3, 0.785], [-29, -14, 1, 0.785], [-42, 15, 5, 0.785], [-43, -17, 4, 0.785], [-58, 36, 2, 0.3], [-56, 17, 0, 0.785]]:
		list.append([xz(h[0], h[1]), "house%d" % h[2], h[3], -1])
	list.append([xz(-36.0, 47.0), "block1", 0.785, -1])
	for e in list:
		houses_at.append({"p": e[0], "kind": e[1], "rot": e[2], "town": e[3]})
		houses_at.append({"p": -e[0], "kind": e[1], "rot": e[2] + PI, "town": 1 if e[3] == 0 else -1})

func cell(p: Vector2) -> Vector2i: return Vector2i(clampi(int((p.x + HALF) / NC), 0, NAV - 1), clampi(int((p.y + HALF) / NC), 0, NAV - 1))
func cell_mid(c: Vector2i) -> Vector2: return Vector2(c.x + 0.5, c.y + 0.5) * NC - Vector2(HALF, HALF)

func _nav() -> void:
	nav.region = Rect2i(0, 0, NAV, NAV); nav.cell_size = Vector2(NC, NC); nav.offset = Vector2(NC * 0.5 - HALF, NC * 0.5 - HALF)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE; nav.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE; nav.update()
	for j in NAV:
		for i in NAV:
			var p := cell_mid(Vector2i(i, j))
			if i < 2 or j < 2 or i > NAV - 3 or j > NAV - 3 or (ground(p.x, p.y) < WATER - 0.62 and not on_bridge(p.x, p.y)): nav.set_point_solid(Vector2i(i, j))

## Mark a rotated rectangle as blocked or free.
func block_rect(p: Vector2, size: Vector2, rot: float, solid: bool, margin := 1.0) -> void:
	var r := size.length() * 0.5 + margin + NC; var a := cell(p - Vector2(r, r)); var b := cell(p + Vector2(r, r))
	for j in range(a.y, b.y + 1):
		for i in range(a.x, b.x + 1):
			var l := (cell_mid(Vector2i(i, j)) - p).rotated(rot)
			if absf(l.x) < size.x * 0.5 + margin and absf(l.y) < size.y * 0.5 + margin:
				if solid or not (i < 2 or j < 2 or i > NAV - 3 or j > NAV - 3): nav.set_point_solid(Vector2i(i, j), solid)

func free_cell(c: Vector2i) -> Vector2i:
	if not nav.is_point_solid(c): return c
	for r in range(1, 14):
		var best := Vector2i(-1, -1); var bd := 1e9
		for j in range(-r, r + 1):
			for i in range(-r, r + 1):
				if maxi(absi(i), absi(j)) != r: continue
				var q := c + Vector2i(i, j)
				if q.x < 0 or q.y < 0 or q.x >= NAV or q.y >= NAV or nav.is_point_solid(q): continue
				var d := Vector2(i, j).length()
				if d < bd: bd = d; best = q
		if best.x >= 0: return best
	return c

func clear_line(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / 0.9) + 1; var off := (b - a).orthogonal().normalized() * 0.9
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if nav.is_point_solid(cell(p + off)) or nav.is_point_solid(cell(p - off)): return false
	return true

func path(a: Vector2, b: Vector2) -> PackedVector2Array:
	var ca := free_cell(cell(a)); var cb := free_cell(cell(b))
	var end := b if cb == cell(b) else cell_mid(cb)
	if clear_line(a, end): return PackedVector2Array([end])
	var raw := nav.get_point_path(ca, cb, true)
	var out := PackedVector2Array(); if raw.is_empty(): return out
	var at := a; var i := 0
	while i < raw.size():
		var j := mini(raw.size() - 1, i + 24)
		while j > i and not clear_line(at, raw[j]): j -= 1
		out.append(raw[j]); at = raw[j]; i = j + 1
	if cb == cell(b): out.append(b)
	return out

func _plants() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 77
	var kinds := {"palm": [], "bush": [], "rock": []} if not winter else {"pine": [], "bush": [], "rock": []}
	var tk := "pine" if winter else "palm"
	var free := func(p: Vector2, r: float) -> bool:
		for b in BASES: if p.distance_to(b) < 46.0: return false
		for b in dumps_at: if p.distance_to(b) < 11.0: return false
		for b in towns_at: if p.distance_to(b) < 9.0: return false
		for h in houses_at: if p.distance_to(h.p) < (15.0 if h.kind.begins_with("block") else 8.0): return false
		if absf(p.x) < HALF and absf(p.y) < HALF:
			var v := splat.get_pixel(int((p.x + HALF) / (2 * HALF) * SN), int((p.y + HALF) / (2 * HALF) * SN))
			if v.r > 0.3 and r > 0.5: return false
		return ground(p.x, p.y) > WATER + 0.35 and not on_bridge(p.x, p.y)
	var nt := 340 if winter else 170
	while kinds[tk].size() < nt:
		var p := Vector2(rng.randf_range(-190, 190), rng.randf_range(-190, 190))
		if not winter and rng.randf() < 0.62:
			var t := rng.randf_range(-250, 250); p = xz(river_mid(t) + (1.0 if rng.randf() < 0.5 else -1.0) * (river_w(t) + rng.randf_range(4, 17)), t)
		for k in rng.randi_range(1, 4):
			var q := p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-6, 6))
			if maxf(absf(q.x), absf(q.y)) < 194 and free.call(q, 1.0): kinds[tk].append(q)
	for i in 900:
		var p := Vector2(rng.randf_range(-195, 195), rng.randf_range(-195, 195))
		if free.call(p, 0.2) and noise.get_noise_2d(p.x * 3, p.y * 3) > -0.1: kinds.bush.append(p)
	for i in 330:
		var p := Vector2(rng.randf_range(-195, 195), rng.randf_range(-195, 195))
		if free.call(p, 1.0): kinds.rock.append(p)
	for k in kinds:
		var chunks := {}
		for p in kinds[k]:
			var c := Vector2i(int((p.x + 200) / 58), int((p.y + 200) / 58))
			if not chunks.has(c): chunks[c] = []
			chunks[c].append(p)
		for c in chunks:
			var pts: Array = chunks[c]; var mms := []
			for l in 2:
				var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Art.get_model(k, l).hull; mm.instance_count = pts.size(); mms.append(mm)
				var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
				mi.set_meta("lod", l); mi.add_to_group("plants"); add_child(mi)
				if k == "bush": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var ctr := Vector3(c.x * 58 - 200 + 29, 0, c.y * 58 - 200 + 29); mi.position = ctr
				mi.custom_aabb = AABB(Vector3(-34, -4, -34), Vector3(68, 24, 68))
			var ct := Vector3(c.x * 58 - 200 + 29, 0, c.y * 58 - 200 + 29)
			for i in pts.size():
				var p: Vector2 = pts[i]; var s := rng.randf_range(0.8, 1.2)
				if k == "rock": s = rng.randf_range(0.2, 0.7) if rng.randf() < 0.85 else rng.randf_range(0.8, 1.5)
				if k == "bush": s = rng.randf_range(0.9, 2.2)
				var tr := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(p.x, ground(p.x, p.y) - 0.05, p.y) - ct)
				for mm in mms: mm.set_instance_transform(i, tr)
				if k == tk:
					var td := {"p": p, "mm": mms, "i": i, "tr": Transform3D(tr.basis, tr.origin + ct), "alive": true, "kind": k}
					trees.append(td); var g := Vector2i(int(floor(p.x / 8)), int(floor(p.y / 8)))
					if not tree_grid.has(g): tree_grid[g] = []
					tree_grid[g].append(td)

func trees_near(p: Vector2, r: float) -> Array:
	var out := []; var a := Vector2i(int(floor((p.x - r) / 8)), int(floor((p.y - r) / 8))); var b := Vector2i(int(floor((p.x + r) / 8)), int(floor((p.y + r) / 8)))
	for j in range(a.y, b.y + 1):
		for i in range(a.x, b.x + 1):
			for t in tree_grid.get(Vector2i(i, j), []):
				if t.alive and t.p.distance_to(p) < r: out.append(t)
	return out

func drop_tree(t: Dictionary) -> void:
	t.alive = false
	for mm in t.mm: mm.set_instance_transform(t.i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3(0, -50, 0)))

func crater(p: Vector2, r: float, depth: float) -> void:
	if on_bridge(p.x, p.y): return
	var n := int(ceil(r * 1.7 / CELL)); var ci := int(round((p.x + GH) / CELL)); var cj := int(round((p.y + GH) / CELL))
	for j in range(maxi(1, cj - n), mini(GN - 1, cj + n + 1)):
		for i in range(maxi(1, ci - n), mini(GN - 1, ci + n + 1)):
			var x := i * CELL - GH; var z := j * CELL - GH; var d := Vector2(x, z).distance_to(p) / r
			if d > 1.7 or nav.is_point_solid(cell(Vector2(x, z))): continue
			var k := j * GN + i; var b := hgt[k]
			var dl := -depth * (1.0 - d * d) if d < 1.0 else depth * 0.30 * sin((d - 1.0) / 0.7 * PI)
			if b > WATER + 0.4: hgt[k] = maxf(b + dl, WATER + 0.25)
			himg.set_pixel(i, j, Color(hgt[k], 0, 0))
	hdirty = true; cdirty = true

func _process(dt: float) -> void:
	up_t += dt
	if hdirty: hdirty = false; htex.update(himg)
	if up_t > 0.15:
		up_t = 0.0
		if sdirty: sdirty = false; stex.update(splat)
		if cdirty: cdirty = false; _push_col()

func _fog() -> void:
	for i in 2: fog[i].resize(FN * FN)
	seen.resize(FN * FN)
	ftex = ImageTexture.create_from_image(Image.create_from_data(FN, FN, false, Image.FORMAT_L8, seen))
	RenderingServer.global_shader_parameter_set("fog_tex", ftex); RenderingServer.global_shader_parameter_set("map_half", HALF)

func update_fog(team: int, eyes: Array) -> void:
	var f := PackedByteArray(); f.resize(FN * FN); var c := 2.0 * HALF / FN; var done := {}
	for e in eyes:                                         # [Vector2, sight]
		var cx: float = (e[0].x + HALF) / c; var cy: float = (e[0].y + HALF) / c; var r: float = e[1] / c
		var key := Vector3i(int(cx), int(cy), int(r)); if done.has(key): continue
		done[key] = true
		for j in range(maxi(0, int(cy - r)), mini(FN, int(cy + r) + 1)):
			var w := r * r - (j + 0.5 - cy) * (j + 0.5 - cy); if w <= 0.0: continue
			w = sqrt(w)
			for i in range(maxi(0, int(cx - w + 0.5)), mini(FN, int(cx + w + 0.5))): f[j * FN + i] = 255
	fog[team] = f
	if team == 0:
		var o := PackedByteArray(); o.resize(FN * FN)
		for i in FN * FN:
			if f[i] > 0: seen[i] = 1; o[i] = 255
			elif seen[i] > 0: o[i] = 90
		var im := Image.create_from_data(FN, FN, false, Image.FORMAT_L8, o)
		ftex.update(im)

func visible_to(team: int, p: Vector2) -> bool:
	var c := 2.0 * HALF / FN; var i := int((p.x + HALF) / c); var j := int((p.y + HALF) / c)
	if i < 0 or j < 0 or i >= FN or j >= FN: return false
	return fog[team][j * FN + i] > 0
