class_name Art
## Shared textures, materials and every model in the game. All of it is generated here; no outside files.
static var noise: ImageTexture
static var surface: ShaderMaterial
static var drape: ShaderMaterial                           # the same, laid over the ground: trenches
static var foliage: ShaderMaterial
static var plants: ImageTexture
static var puff: ImageTexture
static var glow: ImageTexture
static var ring: ImageTexture
static var winter := false
static var biome := "desert"
static var season := "summer"
static var ground_a: Texture2DArray
static var ground_n: Texture2DArray
static var made := ""
static var cache := {}

static func _array(path: String) -> Texture2DArray:
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD); var o: Dictionary = f.get_var(); var l: Array[Image] = []
	for d in o.d: l.append(Image.create_from_data(o.w, o.w, true, o.f, d))
	var t := Texture2DArray.new(); t.create_from_images(l); return t

static func picture(path: String) -> ImageTexture:
	var o: Dictionary = FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD).get_var(); return ImageTexture.create_from_image(Image.create_from_data(o.w, o.h, true, o.f, o.d))

static func setup(is_winter: bool, bio := "desert", sea := "summer") -> void:
	if noise == null:
		_noise(); _puff()
		surface = ShaderMaterial.new(); surface.shader = load("res://shaders/surface.gdshader")
		surface.set_shader_parameter("noise_tex", noise); foliage = ShaderMaterial.new(); foliage.shader = load("res://shaders/foliage.gdshader"); foliage.set_shader_parameter("noise_tex", noise)
		if not Cfg.headless: plants = picture("res://art/plants.tex"); foliage.set_shader_parameter("tex", plants)
		if not Cfg.headless: ground_a = _array("res://art/ground_a.tex"); ground_n = _array("res://art/ground_n.tex"); surface.set_shader_parameter("tex_a", ground_a); surface.set_shader_parameter("tex_n", ground_n)
	winter = is_winter; biome = bio; season = sea
	surface.set_shader_parameter("snow", 1.0 if winter else 0.0); foliage.set_shader_parameter("snow", 1.0 if winter else 0.0)
	surface.set_shader_parameter("dust", Color(0.72, 0.74, 0.78) if winter else (Color(0.62, 0.47, 0.30) if bio == "desert" else Color(0.34, 0.27, 0.19)))
	surface.set_shader_parameter("moss", 0.0 if bio == "desert" else (0.35 if winter else 1.0))
	surface.set_shader_parameter("dust_amount", 0.4 if winter else (0.55 if bio == "desert" else 0.45))
	var k := bio + sea; if k != made: made = k; cache.clear()
	Men.ready()

static func _noise() -> void:
	var n := 256
	var im: Array[Image] = []
	for k in 4:
		var f := FastNoiseLite.new(); f.seed = 11 + k
		f.noise_type = FastNoiseLite.TYPE_CELLULAR if k == 2 else FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		f.frequency = [0.012, 0.09, 0.03, 0.025][k]
		f.fractal_octaves = [5, 3, 1, 4][k]
		if k == 2: f.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB; f.fractal_type = FastNoiseLite.FRACTAL_NONE
		var g := f.get_seamless_image(n, n); g.convert(Image.FORMAT_L8); im.append(g)
	var d := PackedByteArray(); d.resize(n * n * 4)
	var s: Array[PackedByteArray] = []
	for g in im: s.append(g.get_data())
	for i in n * n:
		d[i * 4] = s[0][i]; d[i * 4 + 1] = s[1][i]; d[i * 4 + 2] = s[2][i]; d[i * 4 + 3] = s[3][i]
	var out := Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, d)
	out.generate_mipmaps(); noise = ImageTexture.create_from_image(out)

## Four smoke puffs, lit from the upper left like the sun, so flat particles read as volume.
static func _puff() -> void:
	var n := 96
	var im := Image.create(n * 4, n, false, Image.FORMAT_RGBA8)
	var f := FastNoiseLite.new(); f.frequency = 0.022; f.fractal_octaves = 3
	for k in 4:
		f.seed = 40 + k
		for y in n:
			for x in n:
				var p := Vector2(x + 0.5, y + 0.5) / n * 2.0 - Vector2.ONE
				var w := f.get_noise_2d(x, y); var w2 := f.get_noise_2d(x - 3, y - 4)
				var r := p.length() + w * 0.55
				var a := smoothstep(0.95, 0.15, r)
				var z := sqrt(maxf(0.0, 1.0 - minf(1.0, p.length_squared())))
				var l := clampf(0.60 + (-p.x * 0.42 - p.y * 0.52) * 0.62 + z * 0.12 + (w2 - w) * 1.5, 0.18, 1.0)
				im.set_pixel(k * n + x, y, Color(l, l, l, a))
	im.generate_mipmaps(); puff = ImageTexture.create_from_image(im)
	var g := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var q := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var r := (Vector2(x + 0.5, y + 0.5) / 32.0 - Vector2.ONE).length()
			g.set_pixel(x, y, Color(1, 1, 1, pow(clampf(1.0 - r, 0, 1), 2.0)))
	for y in 128:
		for x in 128:
			var r := (Vector2(x + 0.5, y + 0.5) / 64.0 - Vector2.ONE).length()
			q.set_pixel(x, y, Color(1, 1, 1, smoothstep(0.92, 0.94, r) * smoothstep(0.99, 0.97, r) + 0.08 * smoothstep(0.99, 0.2, r) * (1.0 if r < 0.97 else 0.0)))
	g.generate_mipmaps(); glow = ImageTexture.create_from_image(g)
	q.generate_mipmaps(); ring = ImageTexture.create_from_image(q)

static func get_model(n: String, lod := 0) -> Dictionary:
	var key := "%s_%d" % [n, lod]
	if not cache.has(key):
		var f := "res://models/%s/%s.mdl" % [look_key(n), key]
		cache[key] = _load(f) if not MeshKit.baking and not Cfg.headless and FileAccess.file_exists(f) else Models.build(n, lod)
	return cache[key]

## Models are made once (tests/model_tool.gd) and stored; the game only reads them.
static func look_key(n: String) -> String:
	if n.begins_with("leaf") or n in ["bush", "reed", "pine"]: return biome + "_" + season
	return "winter" if winter else biome
static func _read(f: String) -> Dictionary: var h := FileAccess.open_compressed(f, FileAccess.READ, FileAccess.COMPRESSION_ZSTD); return h.get_var()

## Everything the armies of this battle can bring, read behind the loading screen on all processor cores, so nothing has to be fetched in the middle of a fight.
static func warm(w: World) -> void:
	var names := {}
	for n in ["drone", "plane", "bomb", "flag", "supply", "bearer", "litter", "medic", "ambulance", "jet", "net", "junk0", "junk1", "junk2", "junk3", "junk4", "junk5", "junk6", "junk7", "junk8", "ruin_factory"]: names[n] = true
	for p in w.players:
		if not p.on: continue
		names[Models.look_of("ambulance", p.d.of)] = true
		for u in p.d.units: names[p.d.units[u].get("mdl", u)] = true
		for b in p.d.buildings.keys() + Army.FIELD: names[Models.look_of(b, p.d.of)] = true; names["ruin_" + b] = true
	for e in w.ents: if e.is_b: names[e.mdl] = true; names["ruin_" + e.kind] = true
	var need := []; for n in names: for l in 2: var key := "%s_%d" % [n, l]; var f := "res://models/%s/%s.mdl" % [look_key(n), key]; if not cache.has(key) and FileAccess.file_exists(f): need.append([key, f, {}])
	if need.is_empty(): return
	var job := WorkerThreadPool.add_group_task(func(i: int): need[i][2] = _read(need[i][1]), need.size(), -1, true)
	while not WorkerThreadPool.is_group_task_completed(job): await w.get_tree().process_frame
	WorkerThreadPool.wait_for_group_task_completion(job); var t := Time.get_ticks_msec()
	for q in need:
		if not cache.has(q[0]): cache[q[0]] = _mesh(q[2])
		if Time.get_ticks_msec() - t > 30: await w.get_tree().process_frame; t = Time.get_ticks_msec()

static func _load(f: String) -> Dictionary: return _mesh(_read(f))
static func _mesh(o: Dictionary) -> Dictionary:
	var out := {}
	for k in o:
		if not o[k] is Array: out[k] = o[k]; continue
		var m := ArrayMesh.new(); out[k] = m
		if o[k].is_empty(): continue
		out["tris"] = out.get("tris", 0) + (o[k][Mesh.ARRAY_INDEX].size() if o[k][Mesh.ARRAY_INDEX] != null else o[k][0].size()) / 3
		var own: bool = o[k][Mesh.ARRAY_CUSTOM0] == null; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o[k], [], {}, 0 if own else Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.surface_set_material(0, foliage if own else surface)
	return out
## Triangles of the detailed model.
static func tris(n: String) -> int: return get_model(n, 0).get("tris", 0)

static func store(n: String, lod: int) -> int:
	var d := Models.build(n, lod); var o := {}; var tris := 0
	for k in d:
		if not d[k] is ArrayMesh: o[k] = d[k]; continue
		if d[k].get_surface_count() == 0: o[k] = []; continue
		var st := SurfaceTool.new(); st.create_from(_round(d[k]), 0); st.index(); st.optimize_indices_for_cache(); o[k] = st.commit_to_arrays(); tris += o[k][Mesh.ARRAY_INDEX].size() / 3
	var dir := "res://models/%s" % look_key(n); DirAccess.make_dir_recursive_absolute(dir); var h := FileAccess.open_compressed("%s/%s_%d.mdl" % [dir, n, lod], FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); h.store_var(o); h.close(); return tris
## Rounds everything to what the eye can still tell apart. Files get three times smaller and more corners can be shared.
static func _round(m: ArrayMesh) -> ArrayMesh:
	var a := m.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	for i in v.size(): v[i] = (v[i] * 1024.0).round() / 1024.0
	for i in n.size(): n[i] = (n[i] * 64.0).round() / 64.0
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n
	if a[Mesh.ARRAY_COLOR] != null:
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for i in c.size(): c[i] = Color(roundf(c[i].r * 128.0) / 128.0, roundf(c[i].g * 128.0) / 128.0, roundf(c[i].b * 128.0) / 128.0, roundf(c[i].a * 128.0) / 128.0)
		a[Mesh.ARRAY_COLOR] = c
	if a[Mesh.ARRAY_CUSTOM0] is PackedFloat32Array:
		var q: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM0]
		for i in q.size(): q[i] = roundf(q[i] * 1024.0) / 1024.0
		a[Mesh.ARRAY_CUSTOM0] = q
	var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, 0 if a[Mesh.ARRAY_CUSTOM0] == null else Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); return o
