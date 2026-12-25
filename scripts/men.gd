class_name Men
## Soldiers: a real human body, clothes and kit on 22 bones, moved by recordings of real people (tools/men).
enum {HIPS, SPINE, CHEST, NECK, HEAD, CLAVL, ARML, FOREL, HANDL, CLAVR, ARMR, FORER, HANDR, THIGHL, SHINL, FOOTL, TOEL, THIGHR, SHINR, FOOTR, TOER, GUN}
static var bodies := []          # near and far: V, N, bones, faces
static var moves: ImageTexture
static var clips := {}
static var raw := PackedFloat32Array()   # the same movements for the processor (one pose at a time)
static var rows := 1

static func ready() -> void:
	if not bodies.is_empty(): return
	var f := FileAccess.open("res://art/man.bin", FileAccess.READ)
	for i in f.get_32():
		var nv := f.get_32(); var nt := f.get_32(); bodies.append({"v": f.get_buffer(nv * 12).to_float32_array(), "n": f.get_buffer(nv * 12).to_float32_array(), "b": f.get_buffer(nv * 16).to_float32_array(), "t": f.get_buffer(nt * 12).to_int32_array()})
	clips = JSON.parse_string(FileAccess.get_file_as_string("res://art/moves.json"))
	f = FileAccess.open("res://art/moves.bin", FileAccess.READ); var w := f.get_32(); rows = f.get_32(); var im := Image.create_from_data(w, rows, false, Image.FORMAT_RGBAH, f.get_buffer(w * rows * 8))
	if not Cfg.headless: moves = ImageTexture.create_from_image(im); Art.surface.set_shader_parameter("moves", moves); Art.surface.set_shader_parameter("moves_n", float(rows))
	im.convert(Image.FORMAT_RGBAF); raw = im.get_data().to_float32_array()

const HATS := {"us_recon": "boonie", "us_raven": "cap", "cn_lin": "cap", "nu_marksman": "hood", "nu_eira": "wool", "uz_tomaris": "wrap"}
const ARMS := {"us_recon": "sniper", "nu_marksman": "sniper", "nu_eira": "sniper", "uz_tomaris": "sniper", "us_raven": "short", "medic": "short", "bearer": "none", "cn_rifles": "pup", "cn_lin": "pup", "us_rifles": "scoped", "nu_jaeger": "scoped", "us_javelin": "jav", "cn_at": "arrow", "nu_at": "gustav"}
static func nat(n: String) -> String: return {"us": "usa", "cn": "china", "nu": "nordic"}.get(n.get_slice("_", 0), "" if n == "medic" else "uz")
static func hold(k: String) -> String: return {"rpg": "rpg", "us_javelin": "rpg", "cn_at": "rpg", "nu_at": "rpg", "droneop": "pad"}.get(k, "rifle")
static func clip(k: String, n: String) -> Array: return clips[hold(k) + "_" + n]
## Row in the picture for a moment of a movement. at = seconds, or steps for walking (1 = both feet once).
static func row(c: Array, at: float) -> float:
	if c[4]: return c[0] + minf(at * c[3], c[1] - 1)
	return c[0] + (fposmod(at, 1.0) * c[1] if c[2] > 0.0 else fposmod(at * c[3], c[1]))
static func bone(r: int, b: int) -> Transform3D:
	var i := (r * 66 + b * 3) * 4; return Transform3D(Vector3(raw[i], raw[i + 4], raw[i + 8]), Vector3(raw[i + 1], raw[i + 5], raw[i + 9]), Vector3(raw[i + 2], raw[i + 6], raw[i + 10]), Vector3(raw[i + 3], raw[i + 7], raw[i + 11]))

## Every army has its own cloth: tan for the USA, blue-green for China, dark forest for the north, warm sand for Uzbekistan.
static func pal(n: String) -> Dictionary:
	var c := _pal(); var f := 0.16 if Art.winter else 0.55; var q: Color = {"usa": Color(0.37, 0.32, 0.22), "china": Color(0.19, 0.27, 0.20), "nordic": Color(0.12, 0.175, 0.115), "uz": Color(0.36, 0.30, 0.18)}.get(nat(n), Color(0.27, 0.27, 0.21))
	c.cloth = c.cloth.lerp(q, f); c.vest = c.vest.lerp({"usa": Color(0.30, 0.245, 0.155), "china": Color(0.13, 0.17, 0.125), "nordic": Color(0.095, 0.125, 0.085), "uz": Color(0.17, 0.165, 0.10)}.get(nat(n), Color(0.17, 0.17, 0.13)), f); c.helmet = c.helmet.lerp(q.darkened(0.12), f); return c
static func _pal() -> Dictionary:
	var w := Art.winter; var d := Art.biome == "desert"
	return {"cloth": Color(0.56, 0.57, 0.56) if w else (Color(0.43, 0.36, 0.25) if d else Color(0.265, 0.275, 0.175)), "vest": Color(0.36, 0.37, 0.35) if w else (Color(0.33, 0.275, 0.185) if d else Color(0.175, 0.185, 0.12)),
		"helmet": Color(0.60, 0.61, 0.60) if w else (Color(0.38, 0.32, 0.22) if d else Color(0.205, 0.215, 0.14)), "skin": Color(0.50, 0.33, 0.24), "boot": Color(0.17, 0.125, 0.085) if d and not w else Color(0.055, 0.048, 0.042), "glove": Color(0.10, 0.09, 0.075), "black": Color(0.035, 0.035, 0.036)}

static func on(m: MeshKit, b: int, b2 := -1, w := 1.0) -> MeshKit: m.turn(9, Vector3(b, b2 if b2 >= 0 else b, w)); return m

static func build(n: String, l: int) -> ArrayMesh:
	ready(); var m := MeshKit.new(l); m.men = true; var c := pal(n); skin(m, bodies[mini(l, 1)], c); kit(m, n, c, l == 0); on(m, GUN)
	match ARMS.get(n, hold(n)):
		"none": pass
		"jav", "arrow", "gustav": tube(m, c, l == 0, ARMS[n])
		"sniper": sniper(m, c, l == 0)
		"pup": pup(m, c, l == 0)
		"short", "scoped": rifle(m, c, l == 0, ARMS[n])
		"rpg": launcher(m, c, l == 0)
		"pad": pad(m, c, l == 0)
		_: rifle(m, c, l == 0)
	gear(m, n, c, l == 0); if n in ["us_recon", "nu_marksman"]: ghillie(m, bodies[mini(l, 1)], 340 if l == 0 else 90)
	m.still(); return m.done()

static func skin(m: MeshKit, o: Dictionary, c: Dictionary) -> void:
	var col := [c.skin, c.cloth, c.cloth.darkened(0.04), c.glove, c.boot]; var ro := [0.62, 0.96, 0.96, 0.88, 0.72]
	for i in range(0, o.t.size(), 3):
		var reg := int(o.b[o.t[i] * 4 + 3]); var a: Color = col[reg]; if reg == 0 and o.v[o.t[i] * 3 + 1] > 1.74 and o.v[o.t[i] * 3 + 2] > -0.05: a = Color(0.05, 0.04, 0.03)
		m.paint(a, ro[reg])
		for k in 3:
			var j: int = o.t[i + k]; var y: float = o.v[j * 3 + 1]; var q := a
			var nm := Vector3(o.n[j * 3], o.n[j * 3 + 1], o.n[j * 3 + 2])
			if reg == 4 and y < 0.03: q = a.darkened(0.5)
			elif reg == 4 and y > 0.21: q = c.cloth.darkened(0.06)
			m.V.append(Vector3(o.v[j * 3], y, o.v[j * 3 + 2])); m.N.append(nm); m.C.append(q); m.U.append(Vector2(ro[reg], 0)); m.X.append(Vector2(1.0, 2.0 if reg == 1 or reg == 2 else 0.0)); m.K.append_array([o.b[j * 4], o.b[j * 4 + 1], o.b[j * 4 + 2], 9.0])

## Half width, half depth and middle of the trunk at a height, measured on the body.
static func girth(y: float) -> Vector3:
	var o: Dictionary = bodies[0]; var hx := 0.0; var a := 9.0; var b := -9.0
	for i in o.v.size() / 3:
		if absf(o.v[i * 3 + 1] - y) > 0.02 or o.b[i * 4] > 2.5: continue
		hx = maxf(hx, absf(o.v[i * 3])); a = minf(a, o.v[i * 3 + 2]); b = maxf(b, o.v[i * 3 + 2])
	return Vector3(hx, (b - a) * 0.5, (a + b) * 0.5)
static func hug(m: MeshKit, ys: Array, gap: float, seg := 20) -> void:
	var r := []; for y in ys: var g := girth(y); r.append([Vector3(0, y, g.z), minf(g.x, 0.19) + gap, g.y + gap])
	m.tube(r, seg)

static func pouch(m: MeshKit, p: Vector3, s: Vector3, c: Color, yaw := 0.0) -> void:
	m.xf = Transform3D(Basis(Vector3.UP, yaw), p); m.paint(c, 0.95).box(Vector3.ZERO, s, 0.012, Vector2(0.94, 0.88)); m.paint(c.lightened(0.05), 0.95).box(Vector3(0, s.y * 0.33, -s.z * 0.10), Vector3(s.x * 1.04, s.y * 0.34, s.z * 1.02), 0.010); m.paint(c.darkened(0.35), 0.8).box(Vector3(0, s.y * 0.14, -s.z * 0.62), Vector3(s.x * 0.28, s.y * 0.20, 0.006)); m.xf = Transform3D.IDENTITY

static func kit(m: MeshKit, n: String, c: Dictionary, hi: bool) -> void:
	var v: Color = c.vest; var g := girth(1.27); var fz := g.z - g.y; var bz := g.z + g.y; on(m, CHEST)
	# plate carrier
	m.paint(v, 0.94); hug(m, [1.13, 1.17, 1.24, 1.30, 1.345], 0.012)
	m.box(Vector3(0, 1.275, fz - 0.020), Vector3(0.275, 0.31, 0.045), 0.022, Vector2(0.80, 1.0)); m.box(Vector3(0, 1.285, bz + 0.016), Vector3(0.28, 0.33, 0.042), 0.022, Vector2(0.82, 1.0))
	for s in [-1.0, 1.0]:
		m.xf = Transform3D(Basis(Vector3(0, 0, 1), s * -0.22), Vector3(s * 0.105, 1.478, g.z)); m.paint(v.darkened(0.06), 0.94).box(Vector3.ZERO, Vector3(0.058, 0.026, 0.16), 0.010); m.xf = Transform3D.IDENTITY
		m.cyl(Vector3(s * 0.100, 1.468, g.z - 0.07), Vector3(s * 0.098, 1.40, fz - 0.014), 0.024, 0.024, 8); m.cyl(Vector3(s * 0.100, 1.468, g.z + 0.07), Vector3(s * 0.098, 1.40, bz + 0.012), 0.024, 0.024, 8)
	on(m, HIPS, SPINE, 0.6); m.paint(v.darkened(0.15), 0.9); hug(m, [1.005, 1.055], 0.014)
	if hi:
		on(m, CHEST)
		for i in 3: pouch(m, Vector3(-0.088 + i * 0.088, 1.185, fz - 0.062), Vector3(0.078, 0.145, 0.044), v.darkened(0.05))
		m.paint(v.darkened(0.18), 0.95); for i in 4: m.box(Vector3(0, 1.285 + i * 0.034, fz - 0.045), Vector3(0.20, 0.013, 0.006))
		m.team().box(Vector3(0.065, 1.375, fz - 0.047), Vector3(0.06, 0.036, 0.008)); pouch(m, Vector3(-0.075, 1.345, fz - 0.060), Vector3(0.070, 0.085, 0.030), v.darkened(0.12))
		m.paint(c.black, 0.6).box(Vector3(-0.155, 1.32, fz + 0.035), Vector3(0.045, 0.13, 0.05), 0.012); m.cyl(Vector3(-0.160, 1.38, fz + 0.04), Vector3(-0.185, 1.62, fz + 0.09), 0.0055, 0.004, 5)                     # radio
		on(m, HIPS, SPINE, 0.6); var h := girth(1.03)
		pouch(m, Vector3(-h.x - 0.030, 1.0, h.z + 0.02), Vector3(0.12, 0.14, 0.065), v.darkened(0.1), PI * 0.5); pouch(m, Vector3(-0.10, 1.005, h.z + h.y + 0.03), Vector3(0.13, 0.115, 0.06), v.darkened(0.06), PI); pouch(m, Vector3(0.09, 1.0, h.z + h.y + 0.028), Vector3(0.10, 0.13, 0.055), v.darkened(0.14), PI)
		m.paint(v.darkened(0.45), 0.7).box(Vector3(0, 1.03, h.z - h.y - 0.018), Vector3(0.055, 0.042, 0.012), 0.004)
		on(m, THIGHR); m.paint(c.black.lightened(0.03), 0.65).box(Vector3(0.225, 0.835, 0.045), Vector3(0.040, 0.17, 0.085), 0.014); m.box(Vector3(0.232, 0.93, 0.055), Vector3(0.028, 0.075, 0.042), 0.010); m.cyl(Vector3(0.14, 0.80, 0.045), Vector3(0.14, 0.822, 0.045), 0.100, 0.102, 14, false)      # pistol
		for s in [-1.0, 1.0]:                               # knee pads
			on(m, SHINL if s < 0 else SHINR, THIGHL if s < 0 else THIGHR, 0.6); m.paint(v.darkened(0.30), 0.75).ball(Vector3(s * 0.157, 0.515, -0.032), Vector3(0.058, 0.078, 0.040), 12); m.paint(v.darkened(0.45), 0.6).ball(Vector3(s * 0.157, 0.515, -0.045), Vector3(0.036, 0.050, 0.034), 10)
			on(m, FOREL if s < 0 else FORER, ARML if s < 0 else ARMR, 0.6); m.paint(v.darkened(0.25), 0.8).ball(Vector3(s * 0.376, 1.236, 0.092), Vector3(0.046, 0.056, 0.030), 10)
	# pack
	if n != "droneop":
		on(m, CHEST); var p: Color = v.lerp(c.cloth, 0.30); m.paint(p, 0.96).box(Vector3(0, 1.285, bz + 0.105), Vector3(0.275, 0.36, 0.145), 0.050, Vector2(0.86, 0.78))
		if hi:
			m.box(Vector3(0, 1.225, bz + 0.19), Vector3(0.215, 0.18, 0.05), 0.022, Vector2(0.92, 0.7)); m.paint(p.darkened(0.08), 0.96).box(Vector3(0, 1.462, bz + 0.09), Vector3(0.25, 0.05, 0.145), 0.022, Vector2(0.85, 0.8))
			for s in [-1.0, 1.0]: m.paint(p.darkened(0.06), 0.96).box(Vector3(s * 0.155, 1.21, bz + 0.10), Vector3(0.045, 0.17, 0.10), 0.018); m.paint(p.darkened(0.4), 0.8).box(Vector3(s * 0.070, 1.32, bz + 0.180), Vector3(0.016, 0.19, 0.010))
			m.paint(c.cloth.darkened(0.15), 0.97).cyl(Vector3(-0.155, 1.085, bz + 0.085), Vector3(0.155, 1.085, bz + 0.085), 0.050, 0.050, 12)
	# helmet with cover, goggles and headset
	on(m, HEAD); var he: Color = c.helmet; var o := Vector3(0, 1.735, 0.020)
	if HATS.has(n): hat(m, HATS[n], c, o, hi)
	else: helmet(m, he, v, c, o, hi)
	if hi:
		on(m, NECK, CHEST, 0.6); m.paint(Color(0.05, 0.20, 0.24) if nat(n) == "uz" and not Art.winter else (c.cloth.lerp(v, 0.4)), 0.98).tube([[Vector3(0, 1.478, 0.040), 0.092, 0.088], [Vector3(0, 1.515, 0.030), 0.082, 0.084], [Vector3(0, 1.550, 0.018), 0.068, 0.074]], 16)                       # scarf
		m.paint(c.black, 0.5, 0.2); on(m, HEAD); m.box(o + Vector3(0.0, 0.062, 0.128), Vector3(0.050, 0.030, 0.022), 0.006)
	for s in [-1.0, 1.0]:                                      # coloured bands show whose soldier it is
		on(m, ARML if s < 0 else ARMR); var a := Vector3(s * 0.194, 1.441, 0.051); var b := Vector3(s * 0.366, 1.244, 0.053); m.team().cyl(a.lerp(b, 0.40), a.lerp(b, 0.62), 0.078, 0.073, 14, false)
	if n in ["rpg", "nu_at"] and hi:
		on(m, CHEST); for i in 3: var x := -0.085 + i * 0.085; m.paint(Color(0.20, 0.23, 0.12), 0.6, 0.2).cyl(Vector3(x, 1.40, bz + 0.16), Vector3(x, 1.66, bz + 0.17), 0.020, 0.040, 10); m.cyl(Vector3(x, 1.66, bz + 0.17), Vector3(x, 1.82, bz + 0.175), 0.040, 0.010, 10)
	if n == "droneop":
		on(m, CHEST); m.paint(v.darkened(0.1), 0.9).box(Vector3(0, 1.29, bz + 0.125), Vector3(0.32, 0.46, 0.20), 0.045, Vector2(0.92, 0.85))
		if hi:
			m.paint(c.black, 0.55, 0.15)
			for q in 4: var p := Vector3(-0.085 + (q % 2) * 0.17, 1.21 + (q / 2) * 0.17, bz + 0.235); m.cyl(p, p + Vector3(0, 0, 0.010), 0.070, 0.070, 14); m.cyl(p + Vector3(0, 0, 0.01), p + Vector3(0, 0, 0.022), 0.014, 0.012, 8)
			m.box(Vector3(0, 1.295, bz + 0.245), Vector3(0.075, 0.13, 0.045), 0.012); m.paint(Color(0.16, 0.16, 0.16), 0.5, 0.4).cyl(Vector3(0.13, 1.50, bz + 0.18), Vector3(0.15, 2.05, bz + 0.21), 0.007, 0.004, 5)
			on(m, HEAD); m.paint(c.black, 0.45, 0.1).box(o + Vector3(0, -0.058, -0.135), Vector3(0.165, 0.080, 0.070), 0.022); m.paint(c.black, 0.85).tube([[o + Vector3(0, -0.066, 0), 0.108, 0.128], [o + Vector3(0, -0.046, 0), 0.112, 0.134]], 18)
			for s in [-1.0, 1.0]: m.cyl(o + Vector3(s * 0.06, -0.02, -0.155), o + Vector3(s * 0.085, 0.07, -0.155), 0.006, 0.006, 6); m.ball(o + Vector3(s * 0.085, 0.075, -0.155), Vector3(0.015, 0.015, 0.015), 8)

static func helmet(m: MeshKit, he: Color, v: Color, c: Dictionary, o: Vector3, hi: bool) -> void:
	m.paint(he, 0.92).ball(o, Vector3(0.112, 0.112, 0.136), 20, true); m.tube([[o + Vector3(0, -0.035, 0.012), 0.1135, 0.128], [o + Vector3(0, -0.010, 0.003), 0.1145, 0.137], [o + Vector3(0, 0.004, 0), 0.112, 0.136]], 20)
	if hi:
		m.paint(he.darkened(0.12), 0.92).box(o + Vector3(0, -0.055, 0.105), Vector3(0.15, 0.06, 0.05), 0.020); m.paint(he.darkened(0.25), 0.9).tube([[o + Vector3(0, 0.030, 0), 0.1125, 0.1355], [o + Vector3(0, 0.050, 0), 0.105, 0.127]], 20)
		m.paint(c.black, 0.6, 0.1).box(o + Vector3(0, 0.050, -0.128), Vector3(0.040, 0.044, 0.026), 0.007)
		for s in [-1.0, 1.0]: m.box(o + Vector3(s * 0.112, 0.008, 0.0), Vector3(0.012, 0.018, 0.085), 0.004); m.cyl(o + Vector3(s * 0.080, -0.068, 0.012), o + Vector3(s * 0.106, -0.068, 0.012), 0.036, 0.031, 12); m.cyl(o + Vector3(s * 0.086, -0.07, -0.02), o + Vector3(s * 0.030, -0.158, -0.075), 0.0045, 0.0045, 4, false)
		m.cyl(o + Vector3(-0.095, -0.085, -0.01), o + Vector3(-0.036, -0.128, -0.108), 0.0045, 0.0045, 5); m.ball(o + Vector3(-0.030, -0.128, -0.110), Vector3(0.010, 0.008, 0.008), 6)
		m.paint(Color(0.02, 0.02, 0.022), 0.12, 0.2); for s in [-1.0, 1.0]: m.xf = Transform3D(Basis(Vector3.UP, s * -0.30), o + Vector3(s * 0.034, -0.058, -0.106)); m.box(Vector3.ZERO, Vector3(0.062, 0.036, 0.012), 0.006); m.xf = Transform3D.IDENTITY                                     # ballistic glasses

## Soft hats: sun hat, field cap, hood, wool hat, and a wrapped cloth that also hides the face.
static func hat(m: MeshKit, k: String, c: Dictionary, o: Vector3, hi: bool) -> void:
	var h: Color = c.cloth.darkened(0.10); var ear := func(): m.paint(c.black, 0.6, 0.1); for s in [-1.0, 1.0]: m.cyl(o + Vector3(s * 0.076, -0.060, 0.012), o + Vector3(s * 0.108, -0.060, 0.012), 0.040, 0.034, 14)
	match k:
		"boonie": m.paint(h, 0.97).lathe(o + Vector3(0, -0.030, 0.0), Vector3.UP, [[-0.012, 0.0], [-0.022, 0.215], [-0.016, 0.222], [0.004, 0.150], [0.010, 0.112], [0.075, 0.104], [0.098, 0.070], [0.103, 0.0]], 24); m.paint(h.darkened(0.25), 0.97).cyl(o + Vector3(0, -0.012, 0), o + Vector3(0, 0.012, 0), 0.1125, 0.1110, 24, false)
		"cap":
			m.paint(h, 0.95).ball(o + Vector3(0, -0.030, 0.004), Vector3(0.106, 0.122, 0.126), 20, true); m.xf = Transform3D(Basis(Vector3.RIGHT, 0.16), o + Vector3(0, -0.024, -0.135)); m.box(Vector3.ZERO, Vector3(0.150, 0.010, 0.115), 0.004, Vector2(0.9, 0.9)); m.xf = Transform3D.IDENTITY; ear.call()
			if hi: m.cyl(o + Vector3(-0.107, -0.06, 0.012), o + Vector3(0.0, 0.098, 0.012), 0.009, 0.009, 6); m.cyl(o + Vector3(0.107, -0.06, 0.012), o + Vector3(0.0, 0.098, 0.012), 0.009, 0.009, 6); m.cyl(o + Vector3(-0.10, -0.085, -0.01), o + Vector3(-0.036, -0.132, -0.112), 0.005, 0.005, 5); m.ball(o + Vector3(-0.030, -0.132, -0.114), Vector3(0.012, 0.009, 0.009), 6); m.team().box(o + Vector3(0, 0.020, -0.124), Vector3(0.05, 0.030, 0.008))
		"hood": m.paint(h, 0.98).ball(o + Vector3(0, -0.035, 0.050), Vector3(0.124, 0.146, 0.128), 18, true); m.tube([[o + Vector3(0, -0.040, 0.050), 0.124, 0.127], [o + Vector3(0, -0.12, 0.066), 0.118, 0.108], [o + Vector3(0, -0.20, 0.050), 0.135, 0.115]], 18)
		"wool":
			m.paint(Color(0.10, 0.13, 0.16) if not Art.winter else Color(0.60, 0.62, 0.64), 0.98).ball(o + Vector3(0, -0.040, 0.006), Vector3(0.106, 0.138, 0.128), 20, true); m.tube([[o + Vector3(0, -0.052, 0.006), 0.110, 0.131], [o + Vector3(0, -0.010, 0.006), 0.112, 0.133], [o + Vector3(0, 0.0, 0.006), 0.107, 0.128]], 20); ear.call(); m.paint(Color(0.52, 0.36, 0.17), 0.8); if hi: m.pipe([o + Vector3(0.02, -0.07, 0.125), o + Vector3(0.035, -0.16, 0.135), o + Vector3(0.055, -0.27, 0.120), o + Vector3(0.060, -0.36, 0.125)], 0.017, 7)
		"wrap":
			var ad := [Color(0.035, 0.085, 0.095), Color(0.045, 0.10, 0.11), Color(0.21, 0.165, 0.09), Color(0.040, 0.09, 0.10)]        # adras silk
			for i in 7: var y := 0.070 - i * 0.026; var q: float = [0.070, 0.096, 0.108, 0.112, 0.112, 0.110, 0.106][i]; m.paint(ad[i % 4], 0.85).tube([[o + Vector3(0, y - 0.017, 0.004), q + 0.004, q + 0.024], [o + Vector3(0, y, 0.004), q + 0.010, q + 0.030], [o + Vector3(0, y + 0.017, 0.004), q, q + 0.018]], 20)
			m.paint(ad[0], 0.9).tube([[o + Vector3(0, -0.105, -0.006), 0.080, 0.106], [o + Vector3(0, -0.150, 0.000), 0.082, 0.104], [o + Vector3(0, -0.205, 0.025), 0.090, 0.092]], 18); if hi: for i in 4: m.paint(ad[i], 0.9).box(o + Vector3(0.045 + i * 0.012, -0.16 - i * 0.05, 0.125 + i * 0.004), Vector3(0.060, 0.060, 0.012), 0.004)

## Things only one kind of soldier carries.
static func gear(m: MeshKit, n: String, c: Dictionary, hi: bool) -> void:
	var g := girth(1.27); var bz := g.z + g.y; var fz := g.z - g.y; var white := Color(0.60, 0.59, 0.56); var red := Color(0.02, 0.25, 0.08)
	match n:
		"bearer":                                              # white cloth with a green cross on chest and back
			on(m, CHEST); for s in [-1.0, 1.0]: var z: float = bz + 0.20 if s > 0.0 else fz - 0.105; m.paint(white, 0.95).box(Vector3(0, 1.31, z), Vector3(0.30, 0.34, 0.014), 0.004); m.paint(red, 0.85).box(Vector3(0, 1.31, z + s * 0.009), Vector3(0.21, 0.062, 0.008)); m.box(Vector3(0, 1.31, z + s * 0.009), Vector3(0.062, 0.21, 0.008))
			on(m, HEAD); var o := Vector3(0, 1.735, 0.020); m.paint(white, 0.9).box(o + Vector3(0, 0.137, 0.0), Vector3(0.105, 0.012, 0.105), 0.004); m.paint(red, 0.8).box(o + Vector3(0, 0.145, 0.0), Vector3(0.082, 0.006, 0.024)); m.box(o + Vector3(0, 0.145, 0.0), Vector3(0.024, 0.006, 0.082))
			for a in [[ARML, -1.0], [ARMR, 1.0]]: on(m, a[0]); m.paint(white, 0.95).cyl(Vector3(a[1] * 0.262, 1.363, 0.030), Vector3(a[1] * 0.305, 1.314, 0.030), 0.078, 0.076, 12, false)
			on(m, HIPS, SPINE, 0.6); m.paint(Color(0.16, 0.18, 0.10), 0.9).box(Vector3(0.20, 0.98, 0.05), Vector3(0.10, 0.17, 0.20), 0.03)
		"medic":
			on(m, CHEST); m.paint(white, 0.9).box(Vector3(0, 1.30, bz + 0.182), Vector3(0.15, 0.15, 0.012), 0.004); m.paint(red, 0.8).box(Vector3(0, 1.30, bz + 0.190), Vector3(0.10, 0.034, 0.008)); m.box(Vector3(0, 1.30, bz + 0.190), Vector3(0.034, 0.10, 0.008))
			on(m, HEAD); var o := Vector3(0, 1.735, 0.020); for s in [-1.0, 1.0]: m.paint(white, 0.9).ball(o + Vector3(s * 0.092, 0.040, 0.0), Vector3(0.026, 0.034, 0.036), 10); m.paint(red, 0.8).box(o + Vector3(s * 0.116, 0.042, 0.0), Vector3(0.008, 0.012, 0.038)); m.box(o + Vector3(s * 0.116, 0.042, 0.0), Vector3(0.008, 0.038, 0.012))
			on(m, HIPS, SPINE, 0.6); m.paint(Color(0.40, 0.06, 0.04), 0.9).box(Vector3(0.20, 0.98, 0.05), Vector3(0.10, 0.17, 0.20), 0.03); m.paint(white, 0.9).box(Vector3(0.253, 0.99, 0.05), Vector3(0.008, 0.08, 0.08), 0.002); m.paint(red, 0.8).box(Vector3(0.259, 0.99, 0.05), Vector3(0.006, 0.018, 0.055)); m.box(Vector3(0.259, 0.99, 0.05), Vector3(0.006, 0.055, 0.018))
			if hi: on(m, CHEST); m.paint(c.cloth.darkened(0.3), 0.9).cyl(Vector3(-0.13, 1.51, bz + 0.09), Vector3(0.13, 1.51, bz + 0.09), 0.055, 0.055, 12)      # rolled stretcher
		"us_raven":
			on(m, CHEST); m.paint(c.black, 0.6, 0.2).box(Vector3(0, 1.33, bz + 0.21), Vector3(0.20, 0.26, 0.07), 0.015); m.cyl(Vector3(0.09, 1.45, bz + 0.2), Vector3(0.12, 2.25, bz + 0.25), 0.008, 0.004, 6); m.cyl(Vector3(-0.08, 1.45, bz + 0.2), Vector3(-0.16, 1.72, bz + 0.22), 0.012, 0.012, 6); if hi: m.paint(Color(0.02, 0.05, 0.06), 0.1, 0.2).box(Vector3(-0.10, 1.25, fz - 0.095), Vector3(0.12, 0.17, 0.014), 0.004); m.paint(Color(0.10, 0.30, 0.24), 0.2).box(Vector3(-0.10, 1.25, fz - 0.103), Vector3(0.10, 0.15, 0.003))
		"cn_lin":
			on(m, CHEST); m.paint(Color(0.45, 0.20, 0.02), 0.7).box(Vector3(0, 1.29, bz + 0.12), Vector3(0.30, 0.40, 0.17), 0.03); m.paint(c.black, 0.5, 0.3).cyl(Vector3(0.10, 1.50, bz + 0.1), Vector3(0.17, 1.95, bz + 0.1), 0.02, 0.012, 8); if hi: for s in [-1.0, 1.0]: m.pipe([Vector3(s * 0.12, 1.42, bz + 0.17), Vector3(s * 0.24, 1.55, bz + 0.12), Vector3(s * 0.27, 1.42, bz - 0.02)], 0.012, 6)      # folded tool arms
			on(m, HIPS, SPINE, 0.6); m.paint(Color(0.16, 0.10, 0.06), 0.85).box(Vector3(-0.19, 0.97, 0.03), Vector3(0.09, 0.15, 0.17), 0.015); m.paint(Models.STEEL, 0.4, 0.6); for i in 3: m.cyl(Vector3(-0.19, 1.03, -0.02 + i * 0.05), Vector3(-0.19, 1.12 + 0.02 * i, -0.02 + i * 0.05), 0.010, 0.012, 6)
		"nu_eira", "nu_marksman", "us_recon":
			on(m, CHEST); if hi: m.paint(c.vest.darkened(0.2), 0.8).box(Vector3(0.085, 1.27, fz - 0.09), Vector3(0.10, 0.075, 0.06), 0.015); m.paint(Color(0.02, 0.02, 0.025), 0.08, 0.3); for s in [-0.024, 0.024]: m.cyl(Vector3(0.085 + s, 1.27, fz - 0.12), Vector3(0.085 + s, 1.27, fz - 0.128), 0.020, 0.020, 12)      # field glasses
		"us_javelin", "cn_at":
			on(m, CHEST); m.paint(Color(0.13, 0.145, 0.085), 0.65, 0.2).cyl(Vector3(-0.30, 1.16, bz + 0.17), Vector3(0.30, 1.40, bz + 0.17), 0.065, 0.065, 16); m.paint(c.black, 0.8); for s in [-1.0, 1.0]: m.cyl(Vector3(s * 0.30, 1.28 + s * 0.12, bz + 0.17), Vector3(s * 0.33, 1.28 + s * 0.132, bz + 0.17), 0.078, 0.078, 16)      # spare missile
		"nu_jaeger":
			on(m, CHEST); if hi: m.paint(Color(0.30, 0.21, 0.12), 0.9).cyl(Vector3(-0.20, 1.09, bz + 0.17), Vector3(0.20, 1.09, bz + 0.17), 0.045, 0.045, 12); m.paint(wood_(), 0.8).cyl(Vector3(0.12, 1.12, bz + 0.20), Vector3(0.12, 1.52, bz + 0.20), 0.013, 0.013, 6); m.paint(Models.STEEL, 0.4, 0.6).box(Vector3(0.09, 1.50, bz + 0.20), Vector3(0.10, 0.06, 0.02), 0.006)      # mat and axe
		"us_rifles", "cn_rifles", "rifle":
			on(m, HIPS, SPINE, 0.6); if hi: var h := girth(1.03); m.paint(Color(0.12, 0.14, 0.08), 0.6, 0.2); for i in 2: m.cyl(Vector3(-h.x + 0.03 + i * 0.05, 0.96, h.z - h.y - 0.04), Vector3(-h.x + 0.03 + i * 0.05, 1.04, h.z - h.y - 0.04), 0.022, 0.022, 10)      # grenades
			on(m, CHEST); if hi and n == "rifle": m.paint(Color(0.05, 0.20, 0.24), 0.95).box(Vector3(0.0, 1.475, bz + 0.03), Vector3(0.16, 0.05, 0.05), 0.02)
## Stretcher: two poles, cloth, straps. Lies along Z, the cloth at height 0.
static func litter(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var cloth := Color(0.30, 0.31, 0.20) if not Art.winter else Color(0.44, 0.44, 0.38)
	for s in [-1.0, 1.0]:
		m.paint(Color(0.33, 0.24, 0.14), 0.75).cyl(Vector3(s * 0.285, 0.0, -1.22), Vector3(s * 0.285, 0.0, 1.22), 0.020, 0.020, 8); m.paint(Color(0.05, 0.05, 0.05), 0.8); for z in [-1.0, 1.0]: m.cyl(Vector3(s * 0.285, 0.0, z * 1.06), Vector3(s * 0.285, 0.0, z * 1.23), 0.025, 0.025, 8); m.paint(Models.STEEL, 0.5, 0.6).box(Vector3(s * 0.285, -0.065, z * 0.72), Vector3(0.03, 0.12, 0.06), 0.008); m.paint(Color(0.05, 0.05, 0.05), 0.8)
	var n := 8 if l == 0 else 3; var dip := func(i: int) -> float: var x := (float(i) / n - 0.5) * 2.0; return -0.055 * (1.0 - x * x) + 0.012
	for i in n: m.paint(cloth.darkened(0.05 * (i % 2)), 0.96).quad(Vector3((float(i) / n - 0.5) * 0.57, dip.call(i), -0.93), Vector3((float(i + 1) / n - 0.5) * 0.57, dip.call(i + 1), -0.93), Vector3((float(i + 1) / n - 0.5) * 0.57, dip.call(i + 1), 0.93), Vector3((float(i) / n - 0.5) * 0.57, dip.call(i), 0.93), Vector3.UP)
	m.paint(cloth.darkened(0.25), 0.96).box(Vector3(0, -0.062, 0), Vector3(0.50, 0.006, 1.84)); m.paint(Color(0.60, 0.17, 0.025), 0.85); for z in [-0.42, 0.40]: m.box(Vector3(0, -0.020, z), Vector3(0.60, 0.012, 0.055), 0.004)
	m.paint(cloth.lightened(0.18), 0.96).box(Vector3(0, 0.012, 0.74), Vector3(0.40, 0.05, 0.26), 0.02); m.paint(Color(0.60, 0.59, 0.56), 0.9).box(Vector3(0, -0.036, -0.72), Vector3(0.17, 0.008, 0.17)); m.paint(Color(0.02, 0.25, 0.08), 0.8).box(Vector3(0, -0.030, -0.72), Vector3(0.125, 0.006, 0.040)); m.box(Vector3(0, -0.030, -0.72), Vector3(0.040, 0.006, 0.125))
	return m.done()
static func wood_() -> Color: return Color(0.20, 0.13, 0.075)

## Suit of torn cloth and grass: scraps hang from the body and move with it.
static func ghillie(m: MeshKit, o: Dictionary, n: int) -> void:
	var g := RandomNumberGenerator.new(); g.seed = 77; var nv: int = o.v.size() / 3; var pal2 := [Color(0.58, 0.59, 0.58), Color(0.40, 0.40, 0.37), Color(0.62, 0.63, 0.65)] if Art.winter else ([Color(0.42, 0.35, 0.22), Color(0.33, 0.27, 0.16), Color(0.26, 0.25, 0.13)] if Art.biome == "desert" else [Color(0.16, 0.20, 0.075), Color(0.23, 0.22, 0.10), Color(0.12, 0.135, 0.06)]); var made := 0; var tries := 0
	while made < n and tries < n * 12:
		tries += 1; var j := g.randi() % nv; var y: float = o.v[j * 3 + 1]; var nn := Vector3(o.n[j * 3], o.n[j * 3 + 1], o.n[j * 3 + 2]); if y < 0.75 or (y > 1.52 and nn.z < 0.1) or (nn.z < -0.35 and absf(o.v[j * 3]) < 0.2): continue
		made += 1; var p := Vector3(o.v[j * 3], y, o.v[j * 3 + 2]) + nn * (0.012 if y < 1.1 or absf(o.v[j * 3]) > 0.17 else 0.05); var w := nn.cross(Vector3.UP).normalized() * g.randf_range(0.010, 0.026); var d := (Vector3.DOWN + nn * g.randf_range(0.2, 0.9) + Vector3(g.randfn(), g.randfn(), g.randfn()) * 0.25).normalized() * g.randf_range(0.07, 0.17)
		m.turn(9, Vector3(o.b[j * 4], o.b[j * 4 + 1], o.b[j * 4 + 2])); m.paint(pal2[g.randi() % 3].darkened(g.randf() * 0.3), 1.0); m.tri(p - w, p + w, p + d, nn); m.tri(p + w, p - w, p + d, nn)

## Weapons: the grip is at 0, the barrel points to -Z.
static func rifle(m: MeshKit, c: Dictionary, hi: bool, kind := "") -> void:
	var g := Color(0.034, 0.034, 0.035) if Art.biome != "desert" or Art.winter else Color(0.13, 0.108, 0.075); var k: Color = c.black; m.paint(g, 0.48, 0.45)
	m.box(Vector3(0, 0.072, -0.075), Vector3(0.036, 0.058, 0.215), 0.009); m.box(Vector3(0, 0.080, -0.315), Vector3(0.042, 0.050, 0.27), 0.013); m.paint(k, 0.42, 0.6).cyl(Vector3(0, 0.082, -0.44), Vector3(0, 0.082, -0.665), 0.0095, 0.009, 8); m.paint(g, 0.55, 0.3).box(Vector3(0, 0.055, 0.170), Vector3(0.032, 0.098, 0.115), 0.012, Vector2(1.0, 0.92)); m.paint(k, 0.5, 0.4).cyl(Vector3(0, 0.074, 0.03), Vector3(0, 0.074, 0.15), 0.016, 0.016, 8)
	m.paint(k, 0.55, 0.35); m.xf = Transform3D(Basis(Vector3.RIGHT, 0.32), Vector3(0, 0.0, 0.012)); m.box(Vector3.ZERO, Vector3(0.028, 0.098, 0.040), 0.010); m.xf = Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, -0.018, -0.128)); m.box(Vector3.ZERO, Vector3(0.024, 0.135, 0.056), 0.006); m.xf = Transform3D.IDENTITY
	if hi:
		m.paint(k, 0.42, 0.55).cyl(Vector3(0, 0.082, -0.655), Vector3(0, 0.082, -0.735), 0.0165, 0.0165, 10); m.box(Vector3(0, 0.108, -0.21), Vector3(0.020, 0.009, 0.46)); for i in 12: m.box(Vector3(0, 0.1145, 0.0 - i * 0.036), Vector3(0.020, 0.006, 0.014))
		m.box(Vector3(0, 0.026, -0.052), Vector3(0.010, 0.006, 0.070)); m.box(Vector3(0, 0.040, -0.300), Vector3(0.022, 0.030, 0.10), 0.006); m.box(Vector3(0, 0.125, -0.435), Vector3(0.010, 0.030, 0.012), 0.002)
		m.cyl(Vector3(0, 0.148, -0.015), Vector3(0, 0.148, -0.125), 0.021, 0.025, 12); m.box(Vector3(0, 0.124, -0.07), Vector3(0.020, 0.018, 0.050)); m.paint(Color(0.10, 0.04, 0.09), 0.05, 0.4).cyl(Vector3(0, 0.148, -0.124), Vector3(0, 0.148, -0.127), 0.020, 0.020, 12)
		m.paint(c.vest.darkened(0.25), 0.9).box(Vector3(0.027, 0.092, -0.345), Vector3(0.022, 0.026, 0.055), 0.004); m.cyl(Vector3(0, 0.04, 0.205), Vector3(0.02, -0.07, 0.03), 0.006, 0.006, 4, false); m.cyl(Vector3(0.02, -0.07, 0.03), Vector3(0, 0.05, -0.40), 0.006, 0.006, 4, false)
	if kind == "scoped" and hi: m.paint(k, 0.45, 0.5).cyl(Vector3(0, 0.150, 0.03), Vector3(0, 0.150, -0.17), 0.018, 0.018, 12); m.cyl(Vector3(0, 0.150, -0.15), Vector3(0, 0.150, -0.20), 0.018, 0.026, 12); m.cyl(Vector3(0, 0.082, -0.64), Vector3(0, 0.082, -0.82), 0.019, 0.019, 12); m.box(Vector3(0, 0.005, -0.36), Vector3(0.022, 0.085, 0.026), 0.007)      # telescope, silencer, front grip
	if kind == "short" and hi: m.paint(k, 0.45, 0.5).box(Vector3(0, 0.158, -0.06), Vector3(0.040, 0.044, 0.070), 0.006); m.paint(Color(0.05, 0.10, 0.11), 0.05, 0.4).box(Vector3(0, 0.160, -0.097), Vector3(0.030, 0.030, 0.003))
static func launcher(m: MeshKit, c: Dictionary, hi: bool) -> void:
	var t := Color(0.13, 0.145, 0.085); var k: Color = c.black; var y := 0.115
	m.paint(t, 0.6, 0.3).cyl(Vector3(0, y, 0.50), Vector3(0, y, -0.44), 0.026, 0.026, 14); m.cyl(Vector3(0, y, 0.62), Vector3(0, y, 0.50), 0.058, 0.027, 14, false); m.paint(Color(0.20, 0.23, 0.12), 0.6, 0.2).cyl(Vector3(0, y, -0.44), Vector3(0, y, -0.60), 0.016, 0.043, 14); m.cyl(Vector3(0, y, -0.60), Vector3(0, y, -0.80), 0.043, 0.012, 14); m.cyl(Vector3(0, y, -0.80), Vector3(0, y, -0.835), 0.012, 0.007, 8)
	m.paint(k, 0.55, 0.35).box(Vector3(0, 0.0, 0.010), Vector3(0.026, 0.115, 0.040), 0.010); m.box(Vector3(0, 0.002, -0.215), Vector3(0.026, 0.110, 0.036), 0.010)
	if hi:
		m.paint(Color(0.20, 0.115, 0.06), 0.75).cyl(Vector3(0, y, 0.02), Vector3(0, y, 0.30), 0.036, 0.036, 14); m.paint(k, 0.5, 0.4).cyl(Vector3(0, y, -0.425), Vector3(0, y, -0.40), 0.032, 0.032, 14); m.box(Vector3(-0.040, y + 0.045, -0.13), Vector3(0.032, 0.062, 0.10), 0.010); m.cyl(Vector3(-0.040, y + 0.055, -0.08), Vector3(-0.040, y + 0.055, -0.03), 0.015, 0.018, 10); m.box(Vector3(0, y + 0.05, -0.38), Vector3(0.006, 0.06, 0.010))
## Bolt rifle with a long barrel, big scope, folded bipod and silencer.
static func sniper(m: MeshKit, c: Dictionary, hi: bool) -> void:
	var g: Color = c.vest.lightened(0.06); var k: Color = c.black; m.paint(g, 0.7, 0.1).box(Vector3(0, 0.060, -0.16), Vector3(0.040, 0.060, 0.62), 0.012); m.box(Vector3(0, 0.050, 0.215), Vector3(0.034, 0.105, 0.20), 0.012); m.box(Vector3(0, 0.010, 0.02), Vector3(0.030, 0.10, 0.042), 0.010); m.paint(k, 0.45, 0.55).cyl(Vector3(0, 0.092, 0.05), Vector3(0, 0.092, -0.95), 0.013, 0.010, 10); m.cyl(Vector3(0, 0.092, -0.90), Vector3(0, 0.092, -1.10), 0.020, 0.020, 12); m.box(Vector3(0, 0.020, -0.12), Vector3(0.026, 0.06, 0.07), 0.004)
	m.cyl(Vector3(0, 0.158, 0.03), Vector3(0, 0.158, -0.26), 0.017, 0.017, 12); m.cyl(Vector3(0, 0.158, -0.24), Vector3(0, 0.158, -0.34), 0.018, 0.029, 14); m.cyl(Vector3(0, 0.158, 0.07), Vector3(0, 0.158, 0.02), 0.022, 0.018, 12); m.paint(Color(0.12, 0.05, 0.11), 0.05, 0.4).cyl(Vector3(0, 0.158, -0.339), Vector3(0, 0.158, -0.342), 0.026, 0.026, 14)
	if hi: m.paint(k, 0.5, 0.4); for z in [-0.03, -0.19]: m.box(Vector3(0, 0.128, z), Vector3(0.020, 0.036, 0.022), 0.003); m.cyl(Vector3(0, 0.178, -0.09), Vector3(0, 0.190, -0.09), 0.011, 0.011, 8); m.cyl(Vector3(0.02, 0.09, 0.0), Vector3(0.060, 0.070, 0.015), 0.005, 0.005, 5); m.ball(Vector3(0.062, 0.068, 0.016), Vector3(0.010, 0.010, 0.010), 8); m.cyl(Vector3(0.012, 0.030, -0.44), Vector3(0.022, 0.018, -0.22), 0.006, 0.006, 6); m.cyl(Vector3(-0.012, 0.030, -0.44), Vector3(-0.022, 0.018, -0.22), 0.006, 0.006, 6)
	if hi: m.paint(c.cloth.darkened(0.1), 0.98); for i in 5: m.box(Vector3(0, 0.092, -0.50 - i * 0.075), Vector3(0.032, 0.032, 0.035), 0.010)
## Rifle with the magazine behind the grip.
static func pup(m: MeshKit, c: Dictionary, hi: bool) -> void:
	var g := Color(0.045, 0.055, 0.045); var k: Color = c.black; m.paint(g, 0.55, 0.3).box(Vector3(0, 0.070, 0.10), Vector3(0.040, 0.085, 0.32), 0.012); m.box(Vector3(0, 0.072, -0.20), Vector3(0.040, 0.062, 0.32), 0.014); m.box(Vector3(0, 0.005, 0.0), Vector3(0.028, 0.095, 0.040), 0.010); m.paint(k, 0.42, 0.6).cyl(Vector3(0, 0.078, -0.34), Vector3(0, 0.078, -0.56), 0.0095, 0.009, 8); m.xf = Transform3D(Basis(Vector3.RIGHT, -0.20), Vector3(0, -0.02, 0.150)); m.paint(k, 0.55, 0.35).box(Vector3.ZERO, Vector3(0.024, 0.135, 0.056), 0.006); m.xf = Transform3D.IDENTITY
	if hi: m.paint(k, 0.5, 0.4).box(Vector3(0, 0.138, -0.03), Vector3(0.018, 0.012, 0.28)); for z in [-0.16, 0.10]: m.box(Vector3(0, 0.122, z), Vector3(0.016, 0.036, 0.020)); m.cyl(Vector3(0, 0.165, 0.03), Vector3(0, 0.165, -0.08), 0.022, 0.026, 12); m.cyl(Vector3(0, 0.078, -0.55), Vector3(0, 0.078, -0.61), 0.016, 0.016, 10); m.paint(Color(0.05, 0.10, 0.11), 0.05, 0.4).cyl(Vector3(0, 0.165, -0.079), Vector3(0, 0.165, -0.082), 0.022, 0.022, 12)
## Shoulder tubes: the thick guided missile, the slimmer one with a box sight, and the long recoilless gun.
static func tube(m: MeshKit, c: Dictionary, hi: bool, kind: String) -> void:
	var g := Color(0.135, 0.15, 0.09); var k: Color = c.black; var y := 0.13; var r := 0.072 if kind == "jav" else (0.058 if kind == "arrow" else 0.046); var a := 0.52 if kind != "gustav" else 0.46; var z := -0.60 if kind != "gustav" else -0.62
	m.paint(g, 0.65, 0.2).cyl(Vector3(0, y, a), Vector3(0, y, z), r, r, 18); m.paint(k, 0.5, 0.35).box(Vector3(0, 0.0, 0.010), Vector3(0.028, 0.12, 0.042), 0.010); m.box(Vector3(0, 0.01, -0.215), Vector3(0.028, 0.12, 0.038), 0.010)
	if kind == "gustav": m.paint(g, 0.6, 0.3).cyl(Vector3(0, y, a), Vector3(0, y, a + 0.20), 0.050, 0.085, 18, false); m.paint(k, 0.95).cyl(Vector3(0, y, z), Vector3(0, y, z - 0.004), 0.038, 0.038, 16); m.box(Vector3(-0.065, y + 0.05, -0.12), Vector3(0.036, 0.055, 0.16), 0.010)
	else:
		m.paint(k, 0.85); for e in [a, z]: m.cyl(Vector3(0, y, e - 0.045), Vector3(0, y, e + 0.045), r * 1.22, r * 1.22, 18)
		m.paint(g.darkened(0.25), 0.6, 0.2).box(Vector3(-0.11, y + 0.02, -0.13), Vector3(0.12, 0.17, 0.20), 0.02) if kind == "jav" else m.box(Vector3(-0.09, y + 0.05, -0.16), Vector3(0.09, 0.10, 0.24), 0.015); m.paint(Color(0.10, 0.04, 0.09), 0.05, 0.4).cyl(Vector3(-0.11 if kind == "jav" else -0.09, y + 0.05, -0.23 if kind == "jav" else -0.28), Vector3(-0.11 if kind == "jav" else -0.09, y + 0.05, -0.236 if kind == "jav" else -0.286), 0.036, 0.036, 14)
	if hi: m.paint(Color(0.50, 0.38, 0.04), 0.7).cyl(Vector3(0, y, z + 0.12), Vector3(0, y, z + 0.145), r * 1.01, r * 1.01, 18); m.paint(c.black.lightened(0.04), 0.9).cyl(Vector3(0.02, y - r, a - 0.10), Vector3(0.05, y - r - 0.12, -0.05), 0.007, 0.007, 4, false); m.cyl(Vector3(0.05, y - r - 0.12, -0.05), Vector3(0.02, y - r, z + 0.15), 0.007, 0.007, 4, false)
static func pad(m: MeshKit, c: Dictionary, hi: bool) -> void:
	m.paint(c.black, 0.5, 0.1).box(Vector3.ZERO, Vector3(0.20, 0.045, 0.13), 0.018)
	if hi:
		for s in [-1.0, 1.0]: m.cyl(Vector3(s * 0.058, 0.02, 0.0), Vector3(s * 0.058, 0.052, -0.004), 0.006, 0.006, 6); m.ball(Vector3(s * 0.058, 0.055, -0.004), Vector3(0.010, 0.007, 0.010), 8); m.cyl(Vector3(s * 0.08, 0.01, -0.06), Vector3(s * 0.11, 0.19, -0.09), 0.006, 0.005, 6)
		m.paint(Color(0.10, 0.18, 0.22), 0.1, 0.2).box(Vector3(0, 0.026, -0.03), Vector3(0.075, 0.005, 0.042))

## One soldier frozen in a pose, as ordinary geometry (gunner on a vehicle).
static func gunner(m: MeshKit, p: Vector3, l: int) -> void:
	ready(); var from := m.V.size(); var c := pal("rifle"); m.men = true; skin(m, bodies[mini(l, 1)], c); kit(m, "rifle", c, l == 0); m.men = false; m.still(); var r := int(row(clip("rifle", "aim"), 0.0))
	for i in range(from, m.V.size()):
		var a := bone(r, int(m.K[i * 4])); var b := bone(r, int(m.K[i * 4 + 1])); var w: float = m.K[i * 4 + 2]; m.V[i] = p + (a * m.V[i]) * w + (b * m.V[i]) * (1.0 - w); m.N[i] = ((a.basis * m.N[i]) * w + (b.basis * m.N[i]) * (1.0 - w)).normalized()
		for k in 4: m.K[i * 4 + k] = 0.0
