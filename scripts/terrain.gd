class_name Terrain
extends Node3D
## The battlefield: ground that can be blown up, water, bridges, plants, path grids and fog of war.
## Loads a ready map file made by Maps.bake.
const CELL := 1.6
const WATER := -0.8
const NC := 2.0
static var HALF := 160.0
var gh := 200.0
var gn := 251
var sn := 512
var fn := 80
var ncell := 160
var id := ""
var season := "summer"
var biome := "desert"
var winter := false
var ice := false                 # rivers frozen: everyone may walk on them
var mud := 1.0
var BASES: Array[Vector2] = []
var hgt := PackedFloat32Array()
var himg: Image
var htex: ImageTexture
var splat: Image
var stex: ImageTexture
var s2 := PackedByteArray()
var stex2: ImageTexture
var fog: Array[PackedByteArray] = []
var side_of := PackedInt32Array([0, 1, 2, 3, 4, 5, 6, 7, 8])
var eye_side := 0
var seen := PackedByteArray()
var ftex: ImageTexture
var nav := AStarGrid2D.new()
var sea := AStarGrid2D.new()
var has_sea := false
var mat: ShaderMaterial
var col_shape: HeightMapShape3D
var trees := []                  # {p, mm, i, tr, alive, kind}
var tree_grid := {}
var plant_chunks := []           # {c, near, far}
var dumps_at: Array[Vector2] = []
var towns_at: Array[Vector2] = []
var houses_at := []
var bridges := []
var brid := PackedByteArray()    # bridge number + 1 for each path cell
var noise := FastNoiseLite.new()
var hdirty := false
var sdirty := false
var cdirty := false
var up_t := 0.0
var stones: MultiMeshInstance3D
var grass: MultiMeshInstance3D
var tracks: Tracks

func setup(map_id: String, sea_son: String, look_only := false) -> void:
	var d := Maps.load_map(map_id); if d.biome == "green": Maps.farm(d)
	id = map_id; season = sea_son; biome = d.biome; winter = season == "winter"
	HALF = d.half; gh = HALF + 40.0; gn = d.gn; sn = d.sn; fn = int(HALF / 2.0); ncell = int(HALF)
	hgt = d.hgt; s2 = d.s2; bridges = d.bridges; has_sea = d.sea; ice = winter and d.water and not has_sea; mud = Seasons.RULES[season].mud
	BASES.assign(d.starts); dumps_at.assign(d.dumps); towns_at.assign(d.towns); houses_at = d.houses
	noise.seed = 21; noise.frequency = 0.012; noise.fractal_octaves = 3
	himg = Image.create_from_data(gn, gn, false, Image.FORMAT_RF, hgt.to_byte_array()); htex = ImageTexture.create_from_image(himg)
	splat = Image.create_from_data(sn, sn, false, Image.FORMAT_RGBA8, d.s1); stex = ImageTexture.create_from_image(splat)
	var i2 := Image.create_from_data(sn, sn, false, Image.FORMAT_RGBA8, s2); i2.generate_mipmaps(); stex2 = ImageTexture.create_from_image(i2)
	_ground(); if d.water: _water()
	_bridges(); _nav(d.water); _junk(d.props); _plants(d.props); _fog()
	if not Cfg.headless and Cfg.v.quality > 0: _grass()
	if not Cfg.headless: tracks = Tracks.new(); add_child(tracks); tracks.setup(self); for x: ShaderMaterial in [mat, dug_mat] + ([grass.material_override] if grass else []): x.set_shader_parameter("track_tex", tracks.get_texture()); x.set_shader_parameter("track_px", 1.0 / tracks.size.x)

func ground(x: float, z: float) -> float:
	var fx := clampf((x + gh) / CELL, 0.0, gn - 1.001); var fz := clampf((z + gh) / CELL, 0.0, gn - 1.001)
	var i := int(fx); var j := int(fz); fx -= i; fz -= j; var k := j * gn + i
	return lerpf(lerpf(hgt[k], hgt[k + 1], fx), lerpf(hgt[k + gn], hgt[k + gn + 1], fx), fz)

## Holes of the trenches: distance to the nearest trench wall, one byte for each half metre (-1 to 3 m).
var pit := PackedByteArray()
var pn := 0
var pimg: Image
var ptex: ImageTexture
var chunks := []                                           # [node, middle] of every square of ground
var dug_mat: ShaderMaterial
func wall_gap(x: float, z: float) -> float:
	if pit.is_empty(): return 3.0
	var a := (x + HALF) * 2.0 - 0.5; var b := (z + HALF) * 2.0 - 0.5; var i := int(a); var j := int(b); if a < 0.0 or b < 0.0 or i >= pn - 1 or j >= pn - 1: return 3.0
	var k := j * pn + i; return lerpf(lerpf(pit[k], pit[k + 1], a - i), lerpf(pit[k + pn], pit[k + pn + 1], a - i), b - j) / 63.75 - 1.0
## Height of a soldier's boots: like height(), but down in a trench.
func foot(x: float, z: float) -> float:
	if pit.is_empty(): return height(x, z)
	return height(x, z) - 1.24 * clampf(-wall_gap(x, z) / 0.22, 0.0, 1.0)
func foot3(p: Vector2) -> Vector3: return Vector3(p.x, foot(p.x, p.y), p.y)
func in_dig(p: Vector2) -> bool: return not pit.is_empty() and wall_gap(p.x, p.y) < -0.1

## Draws the holes again inside these rectangles. all: [{s: [[from, to, half width]], r: rectangle}]
func stamp(where: Array[Rect2], all: Array) -> void:
	if pit.is_empty():
		pn = int(HALF * 4.0); pit.resize(pn * pn); pit.fill(255)
	for w in where:
		var i0 := maxi(0, int((w.position.x + HALF) * 2.0)); var i1 := mini(pn - 1, int((w.end.x + HALF) * 2.0)); var j0 := maxi(0, int((w.position.y + HALF) * 2.0)); var j1 := mini(pn - 1, int((w.end.y + HALF) * 2.0)); var l := []
		for x in all: if w.intersects(x.r): l.append_array(x.s)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				var p := Vector2((i + 0.5) * 0.5 - HALF, (j + 0.5) * 0.5 - HALF); var d := 3.0
				for s in l: d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, s[0], s[1])) - s[2])
				pit[j * pn + i] = clampi(int((d + 1.0) * 63.75), 0, 255)
		if not Cfg.headless and mat: for c in chunks: if Rect2(c[1] - Vector2(CELL, CELL) * 25.0, Vector2(CELL, CELL) * 50.0).intersects(w): c[0].material_override = dug_mat
	if Cfg.headless: return
	pit_new = true; if Dig.waiting == 0: show_pit()

## The holes are shown once the walls that belong to them are ready.
var pit_new := false
func show_pit() -> void:
	if not pit_new: return
	pit_new = false; pimg = Image.create_from_data(pn, pn, false, Image.FORMAT_R8, pit)
	if ptex: ptex.update(pimg)
	else: ptex = ImageTexture.create_from_image(pimg); RenderingServer.global_shader_parameter_set("dig_tex", ptex)

## Trees, bushes and grass go before a trench is dug.
func clear_strip(a: Vector2, b: Vector2, half: float) -> void:
	for g in [tree_grid, bush_grid]:
		for j in range(int(floor((minf(a.y, b.y) - 3.0) / 8)), int(floor((maxf(a.y, b.y) + 3.0) / 8)) + 1):
			for i in range(int(floor((minf(a.x, b.x) - 3.0) / 8)), int(floor((maxf(a.x, b.x) + 3.0) / 8)) + 1):
				for t in g.get(Vector2i(i, j), []): if t.alive and t.p.distance_to(Geometry2D.get_closest_point_to_segment(t.p, a, b)) < half + 0.9: drop_tree(t)
	var n := maxi(1, int(a.distance_to(b))); for i in n + 1: paint(a.lerp(b, i / float(n)), half + 1.5, 0, 0.55)

## Where wheels and tracks run: a trench is narrow enough for them to roll across the top.
var cuts := {}                                             # ground heights before a trench was dug
func drive(x: float, z: float) -> float:
	if cuts.is_empty(): return height(x, z)
	var fx := clampf((x + gh) / CELL, 0.0, gn - 1.001); var fz := clampf((z + gh) / CELL, 0.0, gn - 1.001); var i := int(fx); var j := int(fz); fx -= i; fz -= j; var k := j * gn + i
	if not (cuts.has(k) or cuts.has(k + 1) or cuts.has(k + gn) or cuts.has(k + gn + 1)): return height(x, z)
	return lerpf(lerpf(cuts.get(k, hgt[k]), cuts.get(k + 1, hgt[k + 1]), fx), lerpf(cuts.get(k + gn, hgt[k + gn]), cuts.get(k + gn + 1, hgt[k + gn + 1]), fx), fz)
func slope(x: float, z: float, r := 1.5) -> Vector3: return Vector3(drive(x - r, z) - drive(x + r, z), 2.0 * r, drive(x, z - r) - drive(x, z + r)).normalized()

func _bridge(x: float, z: float) -> int:
	var i := int((x + HALF) / NC); var j := int((z + HALF) / NC)
	if i < 0 or j < 0 or i >= ncell or j >= ncell: return -1
	var b := brid[j * ncell + i] - 1
	if b < 0: return -1
	var v: Vector2 = Vector2(x, z) - bridges[b].p; return b if absf(v.dot(bridges[b].along.orthogonal())) < bridges[b].wide * 0.5 and absf(v.dot(bridges[b].along)) < bridges[b].len * 0.5 + 5.0 else -1
func on_bridge(x: float, z: float) -> bool: return _bridge(x, z) >= 0

## Height a unit stands on (bridge decks and ice included).
func height(x: float, z: float) -> float:
	var g := ground(x, z)
	var b := _bridge(x, z)
	if b >= 0:
		var u: float = absf((Vector2(x, z) - bridges[b].p).dot(bridges[b].along)); var l: float = bridges[b].len * 0.5
		var top: float = bridges[b].get("y", 1.25); return maxf(g, lerpf(top, top - 0.9, smoothstep(l - 2.0, l + 5.0, u)))
	return maxf(g, WATER + 0.06) if ice else g

func normal(x: float, z: float, r := 1.5) -> Vector3:
	return Vector3(height(x - r, z) - height(x + r, z), 2.0 * r, height(x, z - r) - height(x, z + r)).normalized()
func pos3(p: Vector2) -> Vector3: return Vector3(p.x, height(p.x, p.y), p.y)

## True on roads and town streets, where mud and snow do not slow anyone.
func on_road(p: Vector2) -> bool:
	var i := int((p.x + HALF) / 0.625); var j := int((p.y + HALF) / 0.625)
	if i < 0 or j < 0 or i >= sn or j >= sn: return false
	return s2[(j * sn + i) * 4] > 120 or splat.get_pixel(i, j).r > 0.45

## Paint a soft spot. Channel 0 = tracks and dirt, 1 = scorch.
func paint(p: Vector2, r: float, ch: int, amount: float) -> void:
	if Cfg.headless: return
	var px := 2.0 * HALF / sn; var c := (p + Vector2(HALF, HALF)) / px; var rr := r / px; var n := int(ceil(rr))
	for j in range(maxi(0, int(c.y) - n), mini(sn, int(c.y) + n + 1)):
		for i in range(maxi(0, int(c.x) - n), mini(sn, int(c.x) + n + 1)):
			var d := Vector2(i + 0.5, j + 0.5).distance_to(c) / rr
			if d >= 1.0: continue
			var v := splat.get_pixel(i, j); var a := amount * (1.0 - d * d)
			v[ch] = minf(1.0, v[ch] + a * (1.0 - v[ch] * 0.6)); v.b *= 1.0 - a * 0.7; splat.set_pixel(i, j, v)
	sdirty = true

## Trodden earth under a building: nothing grows through its floor.
func pave(p: Vector2, size: Vector2, yaw: float) -> void:
	if Cfg.headless: return
	var px := 2.0 * HALF / sn; var h := size * 0.5 + Vector2(0.6, 0.6); var n := int(ceil(h.length() / px)); var c := (p + Vector2(HALF, HALF)) / px
	for j in range(maxi(0, int(c.y) - n), mini(sn, int(c.y) + n + 1)):
		for i in range(maxi(0, int(c.x) - n), mini(sn, int(c.x) + n + 1)):
			var l := ((Vector2(i + 0.5, j + 0.5) - c) * px).rotated(yaw).abs() - h; var a := clampf(1.0 - maxf(l.x, l.y) / 1.6, 0.0, 1.0)
			if a > 0.0: var v := splat.get_pixel(i, j); v.r = maxf(v.r, a); v.b *= 1.0 - a; v.a *= 1.0 - a; splat.set_pixel(i, j, v)
	sdirty = true

func _ground() -> void:
	mat = ShaderMaterial.new(); mat.shader = load("res://shaders/terrain.gdshader"); var k := Seasons.look(biome, season)
	mat.set_shader_parameter("splat", stex); mat.set_shader_parameter("splat2", stex2); mat.set_shader_parameter("noise_tex", Art.noise)
	if Art.surface: Art.surface.set_shader_parameter("grid_half", gh)
	mat.set_shader_parameter("tex_a", Art.ground_a); mat.set_shader_parameter("tex_n", Art.ground_n); mat.set_shader_parameter("grid_half", gh)
	mat.set_shader_parameter("lay", Vector4(k.a, k.b, k.veg, k.road)); mat.set_shader_parameter("col_a", k.ca); mat.set_shader_parameter("col_b", k.cb); mat.set_shader_parameter("col_v", k.cv)
	mat.set_shader_parameter("green", 1.0 if biome == "green" and not winter else 0.0); mat.set_shader_parameter("snow", 1.0 if winter else 0.0); mat.set_shader_parameter("wet", 0.35 if season == "spring" else 0.0)
	RenderingServer.global_shader_parameter_set("height_tex", htex)
	if Art.surface: Art.drape = Art.surface.duplicate(); Art.drape.set_shader_parameter("drape", 1.0)
	_meadow(mat, k); mat.set_shader_parameter("earth", Forts.earth())
	if not Cfg.headless: var none := Image.create(1, 1, false, Image.FORMAT_R8); none.fill(Color.WHITE); RenderingServer.global_shader_parameter_set("dig_tex", ImageTexture.create_from_image(none)); dug_mat = mat.duplicate(); dug_mat.shader = load("res://shaders/terrain_dug.gdshader"); dug_mat.set_shader_parameter("earth", Forts.earth()); _warm_dug()
	var step_n := 50; var count := (gn - 1) / step_n
	for cj in count:
		for ci in count:
			var v := PackedVector3Array(); var nn := PackedVector3Array(); var ix := PackedInt32Array(); var w := step_n + 1; var lo := 1e9; var hi := -1e9
			for j in w:
				for i in w: v.append(Vector3((ci * step_n + i) * CELL - gh, 0, (cj * step_n + j) * CELL - gh)); nn.append(Vector3.UP); var y := hgt[(cj * step_n + j) * gn + ci * step_n + i]; lo = minf(lo, y); hi = maxf(hi, y)
			for j in step_n:
				for i in step_n:
					var a := j * w + i; ix.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
			var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_INDEX] = ix
			var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.surface_set_material(0, mat)
			var mi := MeshInstance3D.new(); mi.mesh = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if hi > 6.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; chunks.append([mi, Vector2(v[0].x, v[0].z) + Vector2(step_n, step_n) * CELL * 0.5])
			mi.custom_aabb = AABB(v[0] + Vector3(0, lo - 4.0, 0), Vector3(step_n * CELL, hi - lo + 8.0, step_n * CELL)); add_child(mi)
	if Cfg.headless: return
	var body := StaticBody3D.new(); body.collision_layer = 1; body.collision_mask = 0
	var cs := CollisionShape3D.new(); col_shape = HeightMapShape3D.new(); col_shape.map_width = gn; col_shape.map_depth = gn
	_push_col(); cs.shape = col_shape; cs.scale = Vector3.ONE * CELL; body.add_child(cs); add_child(body)

## The ground with holes has its own shader. It is drawn once, out of sight, so the first trench costs no pause.
func _warm_dug() -> void:
	var q := PlaneMesh.new(); q.size = Vector2(0.1, 0.1); var n := MeshInstance3D.new(); n.mesh = q; n.material_override = dug_mat; n.custom_aabb = AABB(Vector3(-900, -90, -900), Vector3(1800, 180, 1800)); n.position.y = -40.0; add_child(n)
	get_tree().create_timer(4.0).timeout.connect(n.queue_free)

func _push_col() -> void:
	if col_shape == null: return
	var d := hgt.duplicate()
	for i in d.size(): d[i] /= CELL
	col_shape.map_data = d

func _water() -> void:
	var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/water.gdshader"); sm.set_shader_parameter("noise_tex", Art.noise); sm.set_shader_parameter("ice", 1.0 if ice else 0.0); sm.set_shader_parameter("grid_half", gh)
	if winter: sm.set_shader_parameter("shallow", Color(0.10, 0.20, 0.24)); sm.set_shader_parameter("deep", Color(0.02, 0.07, 0.10))
	elif biome == "green": sm.set_shader_parameter("shallow", Color(0.13, 0.24, 0.18)); sm.set_shader_parameter("deep", Color(0.02, 0.09, 0.11))
	var c := 16.0; var n := int(2 * gh / c)                     # only tiles that really have water
	var v := PackedVector3Array(); var nn := PackedVector3Array(); var ix := PackedInt32Array()
	for j in n:
		for i in n:
			var x := i * c - gh; var z := j * c - gh; var wet := false
			for b in 9: for a in 9: if ground(x + a * 2.0, z + b * 2.0) < WATER + 0.1: wet = true
			if not wet: continue
			var k := v.size(); for q in [Vector2(0, 0), Vector2(c, 0), Vector2(c, c), Vector2(0, c)]: v.append(Vector3(x + q.x, WATER, z + q.y)); nn.append(Vector3.UP)
			ix.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
	if v.is_empty(): return
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_INDEX] = ix
	var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); me.surface_set_material(0, sm)
	var mi := MeshInstance3D.new(); mi.mesh = me; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)

func _bridges() -> void:
	brid.resize(ncell * ncell)
	for bi in bridges.size():
		var b: Dictionary = bridges[bi]; var ln: float = b.len; var wd: float = b.wide; var m := MeshKit.new(0); var c := Color(0.50, 0.48, 0.45)
		m.still(4); m.paint(c, 0.9).box(Vector3(0, -0.32, 0), Vector3(ln, 0.6, wd + 0.6), 0.05); m.still()
		for s in [-1.0, 1.0]:
			m.xf = Transform3D(Basis(Vector3.BACK, -s * 0.13), Vector3(s * (ln * 0.5 + 2.4), -0.64, 0)); m.box(Vector3.ZERO, Vector3(5.2, 0.6, wd + 0.6), 0.05); m.xf = Transform3D.IDENTITY
			for i in int(ln / 2.1): m.paint(c.lightened(0.06), 0.9).box(Vector3(-ln * 0.5 + 1.0 + i * 2.1, 0.45, s * wd * 0.5), Vector3(0.26, 1.0, 0.26), 0.03)
			m.box(Vector3(0, 0.98, s * wd * 0.5), Vector3(ln, 0.18, 0.34), 0.03); m.box(Vector3(0, 0.55, s * wd * 0.5), Vector3(ln, 0.1, 0.16), 0.02)
			m.paint(c.darkened(0.25), 0.8, 0.2).box(Vector3(0, -0.85, s * wd * 0.32), Vector3(ln, 0.75, 0.5), 0.03)
		for i in range(1, int(ln / 12.0)):
			var x := -ln * 0.5 + i * ln / int(ln / 12.0); m.still(4); m.paint(c.darkened(0.1), 0.95).box(Vector3(x, -3.6, 0), Vector3(1.3, 6.2, wd * 0.8)); m.box(Vector3(x, -0.95, 0), Vector3(2.0, 0.8, wd)); m.still()
		m.still(5); m.paint(Color(0.24, 0.235, 0.23), 0.95).box(Vector3(0, -0.01, 0), Vector3(ln, 0.03, wd - 1.0)); m.still()
		for i in int(ln / 4.0): m.paint(Color(0.62, 0.60, 0.52), 0.9).box(Vector3(-ln * 0.5 + 2.0 + i * 4.0, 0.012, 0), Vector3(1.8, 0.01, 0.16))
		var mi := MeshInstance3D.new(); mi.mesh = m.done(); mi.position = Vector3(b.p.x, b.get("y", 1.25), b.p.y); mi.rotation.y = -b.along.angle(); add_child(mi)
		var r: float = ln * 0.5 + 8.0; var lo := cell(b.p - Vector2(r, r)); var hi := cell(b.p + Vector2(r, r))
		for j in range(lo.y, hi.y + 1):
			for i in range(lo.x, hi.x + 1):
				var q: Vector2 = cell_mid(Vector2i(i, j)) - b.p; if absf(q.dot(b.along)) < ln * 0.5 + 7.0 and absf(q.dot(b.along.orthogonal())) < wd * 0.5 + 2.0: brid[j * ncell + i] = bi + 1

func cell(p: Vector2) -> Vector2i: return Vector2i(clampi(int((p.x + HALF) / NC), 0, ncell - 1), clampi(int((p.y + HALF) / NC), 0, ncell - 1))
func cell_mid(c: Vector2i) -> Vector2: return Vector2(c.x + 0.5, c.y + 0.5) * NC - Vector2(HALF, HALF)
func clamp_in(p: Vector2, m := 5.0) -> Vector2: return p.clamp(Vector2(m - HALF, m - HALF), Vector2(HALF - m, HALF - m))

func _nav(water: bool) -> void:
	for g in ([nav, sea] if has_sea else [nav]):
		g.region = Rect2i(0, 0, ncell, ncell); g.cell_size = Vector2(NC, NC); g.offset = Vector2(NC * 0.5 - HALF, NC * 0.5 - HALF); g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		g.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE; g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE; g.update()
	var wade := WATER - (0.62 if season != "spring" else 1.0 - 0.62)       # spring floods the fords
	for j in ncell:
		for i in ncell:
			var c := Vector2i(i, j); var p := cell_mid(c); var edge := i < 2 or j < 2 or i > ncell - 3 or j > ncell - 3; var y := ground(p.x, p.y); var b := brid[j * ncell + i] > 0
			var solid := edge
			if not solid and not b:
				if y < wade: solid = not ice
				elif maxf(absf(ground(p.x + 1.6, p.y) - ground(p.x - 1.6, p.y)), absf(ground(p.x, p.y + 1.6) - ground(p.x, p.y - 1.6))) > 2.3: solid = true
			elif b and not solid:
				solid = y < wade and not on_bridge(p.x, p.y) and not ice
				if not solid and bridges[brid[j * ncell + i] - 1].has("y") and not on_bridge(p.x, p.y): solid = maxf(absf(ground(p.x + 1.6, p.y) - ground(p.x - 1.6, p.y)), absf(ground(p.x, p.y + 1.6) - ground(p.x, p.y - 1.6))) > 2.3 or bridges[brid[j * ncell + i] - 1].y - y > 2.3       # nobody climbs a high bridge from the side
			if solid: nav.set_point_solid(c)
			if has_sea and (edge or y > WATER - 2.0): sea.set_point_solid(c)
	if has_sea:                                                 # keep big hulls off the banks and bridge piers
		var bad := []
		for j in range(1, ncell - 1): for i in range(1, ncell - 1): if not sea.is_point_solid(Vector2i(i, j)): for q in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: if sea.is_point_solid(Vector2i(i, j) + q): bad.append(Vector2i(i, j)); break
		for c in bad: sea.set_point_solid(c)

## Mark a rotated rectangle as blocked or free.
func block_rect(p: Vector2, size: Vector2, rot: float, solid: bool, margin := 1.0) -> void:
	var r := size.length() * 0.5 + margin + NC; var a := cell(p - Vector2(r, r)); var b := cell(p + Vector2(r, r))
	for j in range(a.y, b.y + 1):
		for i in range(a.x, b.x + 1):
			var l := (cell_mid(Vector2i(i, j)) - p).rotated(rot)
			if absf(l.x) < size.x * 0.5 + margin and absf(l.y) < size.y * 0.5 + margin:
				if solid or not (i < 2 or j < 2 or i > ncell - 3 or j > ncell - 3): nav.set_point_solid(Vector2i(i, j), solid)

func free_cell(c: Vector2i, g: AStarGrid2D = nav) -> Vector2i:
	if not g.is_point_solid(c): return c
	for r in range(1, 30):
		var best := Vector2i(-1, -1); var bd := 1e9
		for j in range(-r, r + 1):
			for i in (range(-r, r + 1) if absi(j) == r else [-r, r]):
				var q := c + Vector2i(i, j)
				if q.x < 0 or q.y < 0 or q.x >= ncell or q.y >= ncell or g.is_point_solid(q): continue
				var d := Vector2(i, j).length_squared()
				if d < bd: bd = d; best = q
		if best.x >= 0: return best
	return c

func clear_line(a: Vector2, b: Vector2, g: AStarGrid2D = nav) -> bool:
	var n := int(a.distance_to(b) / 0.9) + 1; var off := (b - a).orthogonal().normalized() * (0.9 if g == nav else 3.0)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if g.is_point_solid(cell(p + off)) or g.is_point_solid(cell(p - off)): return false
	return true

## Groups going the same way share one search: the first unit's way is reused by those starting beside it.
var routes := {}
func way(a: Vector2, b: Vector2, g: AStarGrid2D, now: float) -> PackedVector2Array:
	var k := "%d %d %d %d %s" % [floori(a.x / 14.0), floori(a.y / 14.0), floori(b.x / 14.0), floori(b.y / 14.0), g == nav]; var c: Variant = routes.get(k)
	if c != null and now - c[0] < 3.0 and c[1].size() > 1 and not g.is_point_solid(cell(b)):
		var p: PackedVector2Array = c[1].duplicate(); p[p.size() - 1] = b
		if clear_line(a, p[0], g) and clear_line(p[p.size() - 2], b, g): return p
	var out := path(a, b, g)
	if routes.size() > 400: routes.clear()
	routes[k] = [now, out]; return out

func path(a: Vector2, b: Vector2, g: AStarGrid2D = nav) -> PackedVector2Array:
	var ca := free_cell(cell(a), g); var cb := free_cell(cell(b), g)
	var end := b if cb == cell(b) else cell_mid(cb)
	if clear_line(a, end, g): return PackedVector2Array([end])
	var raw := g.get_point_path(ca, cb, true)
	var out := PackedVector2Array(); if raw.is_empty(): return out
	var at := a; var i := 0
	while i < raw.size():
		var j := mini(raw.size() - 1, i + 24)
		while j > i and not clear_line(at, raw[j], g): j -= 2
		j = maxi(i, j); out.append(raw[j]); at = raw[j]; i = j + 1
	if cb == cell(b): out.append(b)
	return out

## Clutter in the streets: only for the eye, so it is made here and not stored in the map.
func _junk(props: Dictionary) -> void:
	for k in 9: props["junk%d" % k] = []
	var rng := RandomNumberGenerator.new(); rng.seed = hash(id); var spots := []
	for h in houses_at: for i in 3: var a := rng.randf() * TAU; spots.append([h.p + Vector2.from_angle(a) * (Maps.house_size(h.kind).length() * 0.5 + rng.randf_range(0.5, 4.0)), rng.randi() % 5 if rng.randf() < 0.75 else 1])
	for t in towns_at: for i in 9: var a := i * TAU / 9 + rng.randf() * 0.3; spots.append([t + Vector2.from_angle(a) * rng.randf_range(9.0, 15.0), 2 if i % 2 else rng.randi() % 5])
	for s in spots:
		var p: Vector2 = s[0]
		if nav.is_point_solid(cell(p)) or s2[(clampi(int((p.y + HALF) / 0.625), 0, sn - 1) * sn + clampi(int((p.x + HALF) / 0.625), 0, sn - 1)) * 4] > 100 or ground(p.x, p.y) < WATER + 0.4 or houses_at.any(func(h): var q: Vector2 = (p - h.p).rotated(h.rot).abs(); var z := Maps.house_size(h.kind); return q.x < z.x * 0.5 + 1.2 and q.y < z.y * 0.5 + 1.2): continue
		props["junk%d" % s[1]].append([p.x, p.y, rng.randf() * TAU, 1.0])
	_yards(props); if not yards.is_empty(): stex.update(splat)

var yards := []                    # places of gardens and sheds, for the picture tests
## No grass where people dig or play.
func _bare(p: Vector2, size: Vector2, yaw: float) -> void:
	var r := int(size.length() * 0.5 / 0.625) + 2; var ci := int((p.x + HALF) / 0.625); var cj := int((p.y + HALF) / 0.625)
	for j in range(maxi(cj - r, 0), mini(cj + r + 1, sn)): for i in range(maxi(ci - r, 0), mini(ci + r + 1, sn)):
		var l: Vector2 = (Vector2(i + 0.5, j + 0.5) * 0.625 - Vector2(HALF, HALF) - p).rotated(yaw).abs() - size * 0.5; var k := smoothstep(0.9, 0.0, maxf(l.x, l.y)); if k <= 0.0: continue
		var c := splat.get_pixel(i, j); c.b *= 1.0 - k; c.r = maxf(c.r, k * 0.44); splat.set_pixel(i, j, c)

## What people have around their houses: a fenced vegetable garden, a shed, a playground between the blocks of flats.
func _yards(props: Dictionary) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = hash(id) + 9; var used := []
	var free := func(p: Vector2, size: Vector2, yaw: float) -> bool:
		var y0 := ground(p.x, p.y); if y0 < WATER + 0.6: return false
		for o in used: if o[0].distance_to(p) < o[1] + size.length() * 0.5: return false
		for q in 25:
			var c := p + (Vector2(q % 5 - 2, q / 5 - 2) * 0.25 * size).rotated(-yaw); var i := int((c.x + HALF) / 0.625); var j := int((c.y + HALF) / 0.625)
			if i < 1 or j < 1 or i >= sn - 1 or j >= sn - 1 or nav.is_point_solid(cell(c)) or absf(ground(c.x, c.y) - y0) > 0.28: return false
			var k := (j * sn + i) * 4; if s2[k] > 60 or s2[k + 1] > 60 or s2[k + 2] < 172: return false              # not on a road or pavement
		for h in houses_at: var z := (Maps.house_size(h.kind) * 0.5 + Vector2.ONE * 0.8); var l: Vector2 = (p - h.p).rotated(h.rot).abs() - z; if maxf(l.x, l.y) < size.length() * 0.42: return false
		for kk in props: for e in props[kk]: if absf(e[0] - p.x) < 9.0 and absf(e[1] - p.y) < 9.0 and Vector2(e[0], e[1]).distance_to(p) < size.length() * 0.42 + (e[3] * 1.6 if kk == "rock" else 0.6): return false
		for t in towns_at + dumps_at: if t.distance_to(p) < 13.0: return false
		for t in BASES: if t.distance_to(p) < 55.0: return false
		return true
	for h in houses_at:
		var flats: bool = h.kind.begins_with("block"); if h.kind.begins_with("works"): continue
		var want := ["7", "5"] if flats else (["5", "8"] if biome == "green" else ["8"])
		for k: String in want:
			if not flats and rng.randf() < 0.3: continue
			var size: Vector2 = {"5": Vector2(6.6, 5.6), "7": Vector2(8.2, 8.2), "8": Vector2(4.6, 3.2)}[k]
			for n in (14 if k != "7" else 40):
				var yaw: float = h.rot + (rng.randi() % 4) * PI * 0.5; var p: Vector2 = h.p + Vector2.from_angle(rng.randf() * TAU) * (Maps.house_size(h.kind).length() * 0.5 + size.length() * 0.5 + rng.randf_range(0.0, 5.0 if k != "7" else 11.0)); if not free.call(p, size, yaw): continue
				if k != "8": _bare(p, size, yaw)
				used.append([p, size.length() * 0.5]); yards.append([k, p]); props["junk" + k].append([p.x, p.y, yaw, 1.0])
				if k == "5":
					for e in [[Vector2(0, -2.8), 0.0, 3], [Vector2(0, 2.8), 0.0, 3], [Vector2(-3.05, 0), PI * 0.5, 3], [Vector2(3.05, 0), PI * 0.5, 3]]:
						for i in e[2]: if e[0].y != -2.8 or i != 1: var q: Vector2 = p + (e[0] + Vector2((i - 1) * 2.0, 0).rotated(-e[1]) * (0.98 if e[1] == 0.0 else 0.93)).rotated(-yaw); props.junk6.append([q.x, q.y, yaw + e[1], 1.0])
				break

const FELL := ["junk0", "junk1", "junk2", "junk3", "junk4", "junk6", "junk8", "tree", "pine", "wall", "pole", "lamp", "car", "hedgehog"]
func _models(k: String) -> Array:
	match k:
		"tree": return ["palm0", "palm1"] if biome == "desert" and not Art.winter else ["leaf0", "leaf1", "leaf2"]
		"rock": return ["rock0", "rock1"]
		"car": return ["car0", "car1", "car2"]
	return [k]

func _plants(props: Dictionary) -> void:
	var ch := 58.0 if HALF < 170 else 72.0
	for k in props:
		var ms := _models(k); var lists := []; for m in ms: lists.append({})
		for i in props[k].size():
			var e: Array = props[k][i]; var c := Vector2i(int((e[0] + gh) / ch), int((e[1] + gh) / ch)); var l: Dictionary = lists[(i * 7 + int(absf(e[0]))) % ms.size()]
			if not l.has(c): l[c] = []
			l[c].append(e)
			if k == "rock" and e[3] > 1.0: block_rect(Vector2(e[0], e[1]), Vector2.ONE * e[3] * 1.3, 0.0, true, 0.2)
		for mi_n in ms.size():
			for c in lists[mi_n]:
				var pts: Array = lists[mi_n][c]; var mms := []; var nodes := []; var ct := Vector3(c.x * ch - gh + ch * 0.5, 0, c.y * ch - gh + ch * 0.5)
				if not Cfg.headless:
					for l in 2:
						var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Art.get_model(ms[mi_n], l).hull; mm.instance_count = pts.size(); mms.append(mm)
						var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; mi.position = ct; add_child(mi); nodes.append(mi)
						if k == "bush" or k == "reed": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						mi.custom_aabb = AABB(Vector3(-ch * 0.5 - 5, -4, -ch * 0.5 - 5), Vector3(ch + 10, 40, ch + 10))
					plant_chunks.append({"c": ct, "near": nodes[0], "far": nodes[1], "small": k.begins_with("junk") or k in ["bush", "reed", "wall", "rock", "car", "lamp", "pole", "hedgehog"]})
				for i in pts.size():
					var e: Array = pts[i]; var p := Vector2(e[0], e[1]); var tr := Transform3D(Basis(Vector3.UP, e[2]).scaled(Vector3.ONE * e[3]), Vector3(p.x, ground(p.x, p.y) - 0.05, p.y) - ct)
					for mm in mms: mm.set_instance_transform(i, tr)
					if k in FELL:
						var td := {"p": p, "mm": mms, "i": i, "tr": Transform3D(tr.basis, tr.origin + ct), "alive": true, "kind": ms[mi_n], "k": k}
						trees.append(td); var g := Vector2i(int(floor(p.x / 8)), int(floor(p.y / 8)))
						if not tree_grid.has(g): tree_grid[g] = []
						tree_grid[g].append(td)
					elif k == "bush" or (k == "rock" and e[3] <= 1.0):
						var g2 := Vector2i(int(floor(p.x / 8)), int(floor(p.y / 8))); if not bush_grid.has(g2): bush_grid[g2] = []
						bush_grid[g2].append({"p": p, "mm": mms, "i": i, "alive": true})

## Swap near and far models. Called a few times a second.
func plant_lod(eye: Vector3) -> void:
	var r: float = [48.0, 85.0, 125.0, 190.0][Cfg.v.quality]
	for c in plant_chunks:
		var d: float = eye.distance_to(c.c); var n: bool = d < (r * 0.8 if c.small else r) + 30.0; c.near.visible = n; c.far.visible = not n

func trees_near(p: Vector2, r: float) -> Array:
	var out := []; var a := Vector2i(int(floor((p.x - r) / 8)), int(floor((p.y - r) / 8))); var b := Vector2i(int(floor((p.x + r) / 8)), int(floor((p.y + r) / 8)))
	for j in range(a.y, b.y + 1):
		for i in range(a.x, b.x + 1):
			for t in tree_grid.get(Vector2i(i, j), []):
				if t.alive and t.p.distance_squared_to(p) < r * r: out.append(t)
	return out

func drop_tree(t: Dictionary) -> void:
	t.alive = false
	for mm in t.mm: mm.set_instance_transform(t.i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3(0, -50, 0)))

## Grass that follows the camera. All of it is one draw call and is placed by the graphics card.
## Colours of grass and crops, the same for the ground and for what grows on it.
const MEADOW := {"mead": "mead_mix", "mg": "mead_g", "my": "mead_y", "crop": "crop"}
func _meadow(m: ShaderMaterial, k: Dictionary) -> void:
	for x in MEADOW: if k.has(x): m.set_shader_parameter(MEADOW[x], k[x])
	if biome == "desert" and not winter: m.set_shader_parameter("crop", Vector3(0.115, 0.145, 0.042))
func _grass() -> void:
	var q: int = Cfg.v.quality; var r: float = [0.0, 46.0, 64.0, 90.0][q]; var n: int = [0, 18000, 48000, 110000][q]; var k := Seasons.look(biome, season)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = Models.grass_clump(3 if q < 2 else 4); mm.instance_count = n; var rng := RandomNumberGenerator.new(); rng.seed = 3
	var buf := PackedFloat32Array(); buf.resize(n * 16)
	for i in n:
		var o := i * 16; buf[o] = 1; buf[o + 5] = 1; buf[o + 10] = 1; buf[o + 3] = rng.randf_range(-r, r); buf[o + 11] = rng.randf_range(-r, r); for c in 4: buf[o + 12 + c] = rng.randf()
	mm.buffer = buf; var m := ShaderMaterial.new(); m.shader = load("res://shaders/grass.gdshader"); m.set_shader_parameter("size", r); m.set_shader_parameter("tex", Art.plants); m.set_shader_parameter("grid_half", gh); m.set_shader_parameter("splat", stex); m.set_shader_parameter("splat2", stex2); m.set_shader_parameter("noise_tex", Art.noise)
	m.set_shader_parameter("c1", k.grass); m.set_shader_parameter("c2", k.grass2); m.set_shader_parameter("amount", k.amount); m.set_shader_parameter("green", 1.0 if biome == "green" and not winter else 0.0); m.set_shader_parameter("snow", 1.0 if winter else 0.0); var ga: Color = Seasons.MEAN[k.a] * k.ca; var gb: Color = Seasons.MEAN[k.b] * k.cb; m.set_shader_parameter("ground_a", Vector3(ga.r, ga.g, ga.b)); m.set_shader_parameter("ground_b", Vector3(gb.r, gb.g, gb.b))
	_meadow(m, k)
	var st := m.duplicate() as ShaderMaterial; st.set_shader_parameter("stone", 1.0); st.set_shader_parameter("amount", 0.05 if winter else 0.22); st.set_shader_parameter("splat", stex); var sc := Color(0.40, 0.36, 0.30) if biome == "desert" and not winter else Color(0.32, 0.32, 0.31); st.set_shader_parameter("c1", sc); st.set_shader_parameter("c2", sc.lightened(0.18))
	var sm := MultiMesh.new(); sm.transform_format = MultiMesh.TRANSFORM_3D; sm.use_custom_data = true; sm.mesh = Models.pebble(); sm.instance_count = n / 4; sm.buffer = buf.slice(0, (n / 4) * 16); stones = MultiMeshInstance3D.new(); stones.multimesh = sm; stones.material_override = st; stones.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stones.custom_aabb = AABB(Vector3(-400, -20, -400), Vector3(800, 60, 800)); stones.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(stones)
	grass = MultiMeshInstance3D.new(); grass.multimesh = mm; grass.material_override = m; grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; grass.custom_aabb = AABB(Vector3(-400, -20, -400), Vector3(800, 60, 800)); grass.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(grass)

## Builders clear and level the ground first: plants and poles go, the floor is flat, its edge runs out softly.
var bush_grid := {}
func level(p: Vector2, size: Vector2, yaw: float) -> void:
	var h := size * 0.5 + Vector2(0.8, 0.8); var soft := 5.0; var r := h.length() + soft; var y := ground(p.x, p.y)
	if y < WATER + 0.5: return
	var a := ((p - Vector2(r, r) + Vector2(gh, gh)) / CELL).floor(); var b := ((p + Vector2(r, r) + Vector2(gh, gh)) / CELL).ceil()
	for j in range(maxi(1, int(a.y)), mini(gn - 1, int(b.y) + 1)):
		for i in range(maxi(1, int(a.x)), mini(gn - 1, int(b.x) + 1)):
			var q := Vector2(i * CELL - gh, j * CELL - gh); var l := (q - p).rotated(yaw).abs() - h; var out := Vector2(maxf(l.x, 0.0), maxf(l.y, 0.0)).length()
			var k := j * gn + i; if out >= soft or hgt[k] < WATER + 0.4 or cuts.has(k) or (out > 0.0 and nav.is_point_solid(cell(q))): continue
			hgt[k] = lerpf(y, hgt[k], smoothstep(0.0, soft, out)); himg.set_pixel(i, j, Color(hgt[k], 0, 0))
	hdirty = true; cdirty = true
	for g in [tree_grid, bush_grid]:
		for j in range(int(floor((p.y - r) / 8)), int(floor((p.y + r) / 8)) + 1):
			for i in range(int(floor((p.x - r) / 8)), int(floor((p.x + r) / 8)) + 1):
				for t in g.get(Vector2i(i, j), []): if t.alive and (t.p - p).rotated(yaw).abs().x < h.x + 0.6 and (t.p - p).rotated(yaw).abs().y < h.y + 0.6: drop_tree(t)

## Cut a trench into the ground. The earth banks beside it belong to the model.
func dig(p: Vector2, size: Vector2, yaw: float, depth := 1.05) -> void:
	var r := size.length() * 0.5 + 2.0; var a := ((p - Vector2(r, r) + Vector2(gh, gh)) / CELL).floor(); var b := ((p + Vector2(r, r) + Vector2(gh, gh)) / CELL).ceil()
	for j in range(maxi(1, int(a.y)), mini(gn - 1, int(b.y) + 1)):
		for i in range(maxi(1, int(a.x)), mini(gn - 1, int(b.x) + 1)):
			var l := (Vector2(i * CELL - gh, j * CELL - gh) - p).rotated(yaw).abs(); if l.x > size.x * 0.5 + 0.3 or l.y > 2.0: continue
			var k := j * gn + i; if hgt[k] < WATER + 0.8 or cuts.has(k): continue
			cuts[k] = hgt[k]; hgt[k] = maxf(hgt[k] - depth, WATER + 0.3); himg.set_pixel(i, j, Color(hgt[k], 0, 0))
	for i in 9: paint(p + Vector2((i / 8.0 - 0.5) * size.x, 0).rotated(-yaw), 5.0, 0, 0.8)
	hdirty = true; cdirty = true

func crater(p: Vector2, r: float, depth: float) -> void:
	if on_bridge(p.x, p.y): return
	var n := int(ceil(r * 1.7 / CELL)); var ci := int(round((p.x + gh) / CELL)); var cj := int(round((p.y + gh) / CELL))
	for j in range(maxi(1, cj - n), mini(gn - 1, cj + n + 1)):
		for i in range(maxi(1, ci - n), mini(gn - 1, ci + n + 1)):
			var x := i * CELL - gh; var z := j * CELL - gh; var d := Vector2(x, z).distance_to(p) / r
			if d > 1.7 or nav.is_point_solid(cell(Vector2(x, z))): continue
			var k := j * gn + i; var b := hgt[k]
			var dl := -depth * (1.0 - d * d) if d < 1.0 else depth * 0.30 * sin((d - 1.0) / 0.7 * PI)
			if b > WATER + 0.4: hgt[k] = maxf(b + dl, WATER + 0.25)
			himg.set_pixel(i, j, Color(hgt[k], 0, 0))
	hdirty = true; cdirty = true

func _process(dt: float) -> void:
	up_t += dt
	if hdirty: hdirty = false; htex.update(himg)
	if up_t > 0.2:
		up_t = 0.0
		if sdirty: sdirty = false; stex.update(splat)
		elif cdirty: cdirty = false; _push_col()

func _fog() -> void:
	fog.clear()
	for i in 9: var f := PackedByteArray(); f.resize(fn * fn); fog.append(f)
	seen.resize(fn * fn); seen.fill(0)
	ftex = ImageTexture.create_from_image(Image.create_from_data(fn, fn, false, Image.FORMAT_L8, seen))
	RenderingServer.global_shader_parameter_set("fog_tex", ftex); RenderingServer.global_shader_parameter_set("map_half", HALF); RenderingServer.global_shader_parameter_set("view_on", 0.0)

## Marks every 4 m square these eyes can see. eyes = [[place, sight]...]
func look(eyes: Array) -> PackedByteArray:
	var f := PackedByteArray(); f.resize(fn * fn); var done := {}; var q := 1 if eyes.size() > 60 else 0       # big crowds: one look per 8 m square
	for e in eyes:                                         # [Vector2, sight]
		var cx: float = (e[0].x + HALF) * 0.25; var cy: float = (e[0].y + HALF) * 0.25; var r: float = e[1] * 0.25
		var key := ((int(cx) >> q) << 16) | ((int(cy) >> q) << 6) | int(r); if done.has(key): continue
		done[key] = true
		for j in range(maxi(0, int(cy - r)), mini(fn, int(cy + r) + 1)):
			var w := r * r - (j + 0.5 - cy) * (j + 0.5 - cy); if w <= 0.0: continue
			w = sqrt(w); var row := j * fn
			for i in range(row + maxi(0, int(cx - w + 0.5)), row + mini(fn, int(cx + w + 0.5))): f[i] = 255
	return f

func update_fog(side: int, eyes: Array) -> void:
	var f := look(eyes); fog[side] = f
	if side == eye_side and not Cfg.headless:
		var o := PackedByteArray(); o.resize(fn * fn)
		for i in fn * fn:
			if f[i] > 0: seen[i] = 1; o[i] = 255
			elif seen[i] > 0: o[i] = 90
		ftex.update(Image.create_from_data(fn, fn, false, Image.FORMAT_L8, o))

## Colours the ground for the vision view: red channel = seen, green channel = can be shot at. Empty turns it off.
var vtex: ImageTexture
func show_view(sees: PackedByteArray, hits: PackedByteArray) -> void:
	RenderingServer.global_shader_parameter_set("view_on", 0.0 if sees.is_empty() else 1.0)
	if sees.is_empty(): return
	var o := PackedByteArray(); o.resize(fn * fn * 2)
	for i in fn * fn: o[i * 2] = sees[i]; o[i * 2 + 1] = hits[i]
	var im := Image.create_from_data(fn, fn, false, Image.FORMAT_RG8, o)
	if vtex: vtex.update(im)
	else: vtex = ImageTexture.create_from_image(im); RenderingServer.global_shader_parameter_set("view_tex", vtex)

func visible_to_side(s: int, p: Vector2) -> bool:
	var i := int((p.x + HALF) * 0.25); var j := int((p.y + HALF) * 0.25)
	return i >= 0 and j >= 0 and i < fn and j < fn and fog[s][j * fn + i] > 0

func visible_to(team: int, p: Vector2) -> bool:
	var i := int((p.x + HALF) * 0.25); var j := int((p.y + HALF) * 0.25)
	if i < 0 or j < 0 or i >= fn or j >= fn: return false
	return fog[side_of[team]][j * fn + i] > 0
