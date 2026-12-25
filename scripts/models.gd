class_name Models
## Original models. Vehicles face -Z. Each returns named parts: hull, turret, barrel (with pivots).
const OLIVE := Color(0.27, 0.27, 0.17)
const SAND := Color(0.58, 0.48, 0.33)
const STEEL := Color(0.20, 0.20, 0.20)
const RUBBER := Color(0.055, 0.052, 0.05)
const GLASS := Color(0.05, 0.08, 0.10)
const WOOD := Color(0.36, 0.25, 0.15)
const CONC := Color(0.55, 0.52, 0.47)

static func body() -> Color: return Color(0.44, 0.46, 0.43) if Art.winter else (Color(0.47, 0.40, 0.27) if Art.biome == "desert" else Color(0.245, 0.27, 0.165))

static func cam_kit(l: int) -> MeshKit: var m := MeshKit.new(l); m.camo = true; m.base = body(); return m

## Shared buildings look different in every country: "hq" of the USA is "hq_usa". Those without an own look use the common one.
const OWN := ["ambulance_usa", "ambulance_china", "ambulance_nordic", "hq_usa", "barracks_usa", "factory_usa", "depot_usa", "airfield_usa", "generator_usa", "dronepost_usa", "hq_china", "barracks_china", "factory_china", "depot_china", "airfield_china", "generator_china", "dronepost_china", "hq_nordic", "barracks_nordic", "factory_nordic", "depot_nordic", "airfield_nordic", "generator_nordic", "dronepost_nordic", "yard_china", "hq_uz", "barracks_uz", "factory_uz", "depot_uz", "airfield_uz", "generator_uz", "dronepost_uz"]
static func look_of(k: String, country: String) -> String:
	var n := k + "_" + country; return n if OWN.has(n) else k
const LIKE := {}                 # models still borrowed from another unit

static func build(n: String, lod: int) -> Dictionary:
	if Armory.has(n): return Armory.build(n, lod)
	if LIKE.has(n): n = LIKE[n]
	if n in Machines.PARTS: return Machines.build(n, lod)
	if Plants.has(n): return {"hull": Plants.build(n, lod)}
	match n:
		_ when Data.UNITS.has(n) and Data.UNITS[n].has("inf"): return {"hull": Men.build(n, lod)}
		"litter": return {"hull": Men.litter(lod)}
		"gun": return pickup(lod)
		"drone": return {"hull": drone(lod)}
		"rock": return {"hull": rock(lod)}
		"pole": return {"hull": pole(lod)}
		"car": return {"hull": car(lod)}
		"supply": return {"hull": supply(lod)}
		"flag": return {"hull": flag(lod)}
		"bomb": return {"hull": bomb()}
		"plane": return {"hull": plane(lod)}
	if Models2.has(n) and not Data.BUILDINGS.has(n): return Models2.build(n, lod)
	if n.begins_with("ruin"): return {"hull": ruin(n.trim_prefix("ruin_"), lod)}
	if n.begins_with("house"): return {"hull": house(int(n.trim_prefix("house")), lod)}
	if n.begins_with("works"): return {"hull": works(int(n.right(1)), lod)}
	if n.begins_with("block"): return {"hull": block(int(n.trim_prefix("block")), lod)}
	return Bases.build(n, lod)

static func wheel(m: MeshKit, p: Vector3, r: float, w: float) -> void:
	var sx := signf(p.x)
	m.turn(1, p)
	m.paint(RUBBER, 0.95).cyl(p - Vector3(w * 0.5, 0, 0), p + Vector3(w * 0.5, 0, 0), r, r, 16)
	if m.lod == 0:
		m.cyl(p + Vector3(sx * w * 0.5, 0, 0), p + Vector3(sx * (w * 0.5 + 0.03), 0, 0), r * 0.92, r * 0.8, 16)
		for i in 12:                                    # tread blocks
			var a := TAU * i / 12
			m.xf = Transform3D(Basis(Vector3.RIGHT, a), p); m.piv = p
			m.box(Vector3(0, r, 0), Vector3(w * 0.96, 0.05, r * 0.26))
		m.xf = Transform3D.IDENTITY
	m.paint(body(), 0.6, 0.3).cyl(p + Vector3(sx * w * 0.5, 0, 0), p + Vector3(sx * (w * 0.5 + 0.05), 0, 0), r * 0.55, r * 0.45, 10)
	if m.lod == 0:
		m.paint(STEEL, 0.4, 0.7).cyl(p + Vector3(sx * (w * 0.5 + 0.04), 0, 0), p + Vector3(sx * (w * 0.5 + 0.1), 0, 0), r * 0.18, r * 0.14, 8)
		for i in 6:
			var b := Vector3(sx * (w * 0.5 + 0.045), cos(TAU * i / 6) * r * 0.36, sin(TAU * i / 6) * r * 0.36)
			m.cyl(p + b, p + b + Vector3(sx * 0.03, 0, 0), 0.025, 0.025, 6)
	m.still()

static func pickup(l: int) -> Dictionary:
	var c := body().lerp(Color(0.55, 0.5, 0.4), 0.4); var m := cam_kit(l)
	for s in [-1.0, 1.0]:
		wheel(m, Vector3(s * 0.88, 0.46, -1.65), 0.46, 0.30); wheel(m, Vector3(s * 0.88, 0.46, 1.55), 0.46, 0.30)
	m.paint(c, 0.45, 0.25)
	m.box(Vector3(0, 0.78, 0), Vector3(1.75, 0.35, 5.0), 0.05)
	m.box(Vector3(0, 1.08, -1.85), Vector3(1.85, 0.36, 1.35), 0.09, Vector2(0.94, 0.94))
	m.box(Vector3(0, 1.12, -0.35), Vector3(1.88, 0.46, 1.75), 0.05)
	m.box(Vector3(0, 1.62, -0.25), Vector3(1.72, 0.56, 1.6), 0.07, Vector2(0.86, 0.72), Vector2(0, 0.08))
	m.paint(GLASS, 0.08, 0.3)
	m.xf = Transform3D(Basis(Vector3.RIGHT, 0.56), Vector3(0, 1.62, -0.96)); m.box(Vector3.ZERO, Vector3(1.42, 0.54, 0.04), 0.01); m.xf = Transform3D.IDENTITY
	for s in [-1.0, 1.0]:
		m.xf = Transform3D(Basis(Vector3.BACK, s * 0.21), Vector3(s * 0.815, 1.63, -0.25)); m.box(Vector3.ZERO, Vector3(0.04, 0.38, 1.05), 0.01); m.xf = Transform3D.IDENTITY
	m.paint(c, 0.5, 0.25)
	for s in [-1.0, 1.0]: m.box(Vector3(s * 0.92, 1.16, 1.5), Vector3(0.08, 0.5, 1.95), 0.03)
	m.box(Vector3(0, 1.16, 2.48), Vector3(1.85, 0.5, 0.08), 0.03); m.box(Vector3(0, 0.95, 1.5), Vector3(1.8, 0.06, 1.95))
	if l == 0:
		m.paint(STEEL, 0.6, 0.6)
		m.cyl(Vector3(-0.85, 0.82, -2.68), Vector3(0.85, 0.82, -2.68), 0.05, 0.05, 8); m.cyl(Vector3(-0.7, 1.22, -2.68), Vector3(0.7, 1.22, -2.68), 0.04, 0.04, 8)
		for s in [-1.0, 1.0]:
			m.paint(STEEL, 0.6, 0.6).cyl(Vector3(s * 0.7, 0.75, -2.68), Vector3(s * 0.7, 1.22, -2.68), 0.04, 0.04, 8)
			m.still(3); m.paint(Color(0.85, 0.85, 0.75), 0.1, 0.3).cyl(Vector3(s * 0.68, 1.06, -2.5), Vector3(s * 0.68, 1.06, -2.56), 0.12, 0.12, 12); m.still()
			m.paint(Color(0.5, 0.05, 0.03), 0.3).box(Vector3(s * 0.8, 1.15, 2.53), Vector3(0.14, 0.2, 0.03), 0.01)
			m.paint(STEEL, 0.5, 0.3).box(Vector3(s * 1.05, 1.42, -0.85), Vector3(0.2, 0.18, 0.08), 0.03)
			m.paint(OLIVE, 0.95).box(Vector3(s * 0.55, 1.18, 0.95), Vector3(0.5, 0.34, 0.5), 0.05)
		m.paint(Color(0.35, 0.33, 0.24), 0.9).box(Vector3(0, 1.96, -0.1), Vector3(1.1, 0.14, 0.8), 0.05)
		m.paint(STEEL, 0.6, 0.4).cyl(Vector3(0.8, 1.35, -1.2), Vector3(0.82, 2.7, -1.1), 0.012, 0.006, 5)
		m.paint(STEEL, 0.8, 0.2)
		for i in 6: m.box(Vector3(-0.5 + i * 0.2, 1.1, -2.54), Vector3(0.05, 0.2, 0.03))
	m.paint(STEEL, 0.6, 0.5).cyl(Vector3(0, 0.95, 1.45), Vector3(0, 1.72, 1.45), 0.09, 0.06, 10)
	m.team().box(Vector3(0, 1.275, -1.85), Vector3(0.6, 0.02, 0.6))
	var t := cam_kit(l)
	t.paint(body(), 0.7, 0.2)
	t.xf = Transform3D(Basis(Vector3.RIGHT, 0.1), Vector3(0, 0.12, -0.35)); t.box(Vector3(-0.36, 0, 0), Vector3(0.44, 0.62, 0.05), 0.02); t.box(Vector3(0.36, 0, 0), Vector3(0.44, 0.62, 0.05), 0.02); t.xf = Transform3D.IDENTITY
	Men.gunner(t, Vector3(0, -0.92, 0.62), l)
	var g := cam_kit(l); g.paint(STEEL, 0.45, 0.6)
	g.box(Vector3(0, 0, 0.1), Vector3(0.16, 0.2, 0.8), 0.03); g.cyl(Vector3(0, 0.02, -0.3), Vector3(0, 0.02, -1.45), 0.045, 0.035, 10); g.cyl(Vector3(0, 0.02, -1.45), Vector3(0, 0.02, -1.6), 0.055, 0.055, 10)
	g.paint(OLIVE, 0.8, 0.1).box(Vector3(0.22, -0.02, 0.0), Vector3(0.24, 0.24, 0.32), 0.03)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.72, 1.45), "bp": Vector3(0, 0.1, -0.1), "muzzle": 1.6}

static func crate(m: MeshKit, p: Vector3, s: float) -> void:
	m.paint(WOOD, 0.9).box(p, Vector3(s, s * 0.8, s), 0.01)
	if m.lod > 0: return
	m.paint(WOOD.lightened(0.12), 0.9)
	for k in [-1.0, 1.0]:
		m.box(p + Vector3(0, k * s * 0.36, 0), Vector3(s * 1.04, s * 0.1, s * 1.04), 0.01)
		for q in [-1.0, 1.0]: m.box(p + Vector3(k * s * 0.47, 0, q * s * 0.47), Vector3(s * 0.12, s * 0.8, s * 0.12), 0.01)

static func drone(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var k := Color(0.06, 0.06, 0.065)
	m.paint(k, 0.5, 0.2).box(Vector3.ZERO, Vector3(0.16, 0.07, 0.36), 0.02)
	m.paint(Color(0.12, 0.14, 0.30), 0.5).box(Vector3(0, 0.07, 0.03), Vector3(0.12, 0.08, 0.24), 0.02)
	m.paint(Color(0.30, 0.32, 0.20), 0.6, 0.2).cyl(Vector3(0, -0.09, 0.22), Vector3(0, -0.09, -0.28), 0.06, 0.06, 12); m.cyl(Vector3(0, -0.09, -0.28), Vector3(0, -0.09, -0.46), 0.06, 0.01, 12)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			var p := Vector3(x * 0.27, 0.02, z * 0.25)
			m.paint(k, 0.5, 0.2).cyl(Vector3(x * 0.05, 0, z * 0.06), p, 0.022, 0.018, 6); m.paint(STEEL, 0.4, 0.7).cyl(p, p + Vector3(0, 0.06, 0), 0.035, 0.03, 10)
			m.paint(Color(0.16, 0.16, 0.16), 0.6).cyl(p + Vector3(0, 0.065, 0), p + Vector3(0, 0.07, 0), 0.17, 0.17, 16)
	return m.done()

static func bomb() -> ArrayMesh:
	var m := MeshKit.new(0); m.paint(OLIVE, 0.6, 0.2).cyl(Vector3(0, 0, 0.5), Vector3(0, 0, -0.5), 0.2, 0.2, 10); m.ball(Vector3(0, 0, -0.5), Vector3(0.2, 0.2, 0.45), 10)
	for i in 4: m.xf = Transform3D(Basis(Vector3.BACK, PI * 0.5 * i), Vector3.ZERO); m.box(Vector3(0, 0.22, 0.65), Vector3(0.02, 0.24, 0.3))
	return m.done()

static func plane(l: int) -> ArrayMesh:
	var m := cam_kit(l); var c := Color(0.38, 0.40, 0.42)
	m.paint(c, 0.5, 0.2).cyl(Vector3(0, 0, 5.5), Vector3(0, 0, -4), 0.9, 0.85, 16); m.cyl(Vector3(0, 0, -4), Vector3(0, -0.1, -8.5), 0.85, 0.08, 16)
	m.paint(GLASS, 0.05, 0.4).ball(Vector3(0, 0.6, -4.2), Vector3(0.45, 0.6, 1.4), 12)
	m.paint(c, 0.5, 0.2)
	for s in [-1.0, 1.0]:
		m.quad(Vector3(s * 0.7, 0, -1.5), Vector3(s * 6.2, 0, 2.6), Vector3(s * 6.2, 0, 3.8), Vector3(s * 0.7, 0, 3.6), Vector3.UP); m.quad(Vector3(s * 0.7, -0.05, -1.5), Vector3(s * 6.2, -0.05, 2.6), Vector3(s * 6.2, -0.05, 3.8), Vector3(s * 0.7, -0.05, 3.6), Vector3.DOWN)
		m.quad(Vector3(s * 0.6, 0.1, 4.0), Vector3(s * 2.8, 0.1, 5.8), Vector3(s * 2.8, 0.1, 6.6), Vector3(s * 0.6, 0.1, 6.0), Vector3.UP)
		m.box(Vector3(s * 0.7, 1.3, 5.2), Vector3(0.1, 2.0, 1.8), 0.0, Vector2(1, 0.5), Vector2(s * 0.4, 0.5)); m.cyl(Vector3(s * 2.6, -0.4, 0), Vector3(s * 2.6, -0.4, 2.6), 0.16, 0.16, 10)
	return m.done()

## Boulder: a ball cut by many planes, so it has broken faces and soft edges, half sunk into the ground.
static func rock(l: int, sd := 0.0) -> ArrayMesh:
	var m := MeshKit.new(l); var g := RandomNumberGenerator.new(); g.seed = 41 + int(sd * 7.0); var cuts := []; var f := FastNoiseLite.new(); f.frequency = 2.6; f.seed = int(sd)
	for i in 15: cuts.append([Vector3(g.randfn(), g.randfn() * 0.8 + 0.15, g.randfn()).normalized(), g.randf_range(0.66, 0.95)])
	m.still(4); m.paint(Color(0.40, 0.385, 0.36) if Art.winter or Art.biome == "green" else Color(0.50, 0.40, 0.29), 0.95); m.ball(Vector3.ZERO, Vector3.ONE, 24 if l == 0 else 10)
	for i in m.V.size():
		var d := m.V[i].normalized(); var r := 1.0
		for c in cuts: var k: float = d.dot(c[0]); if k > 0.05: r = minf(r, c[1] / k)
		var n := f.get_noise_3dv(d.snapped(Vector3.ONE * 0.002)); r *= 1.0 + 0.10 * n; m.V[i] = Vector3(d.x * 1.25, d.y * 0.85, d.z) * r; m.C[i] = m.C[i].darkened(clampf(0.18 - n * 0.5, 0.0, 0.4))
	for i in range(0, m.V.size(), 3):
		var n := (m.V[i + 2] - m.V[i]).cross(m.V[i + 1] - m.V[i]); n = n.normalized() if n.length_squared() > 1e-12 else Vector3.UP
		m.N[i] = n; m.N[i + 1] = n; m.N[i + 2] = n
	m.smooth(0, 0.86); return m.done()

static func pole(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); m.paint(WOOD.darkened(0.2), 0.95).cyl(Vector3.ZERO, Vector3(0, 8, 0), 0.13, 0.09, 8); m.box(Vector3(0, 7.3, 0), Vector3(2.0, 0.12, 0.12)); m.box(Vector3(0, 6.6, 0), Vector3(1.4, 0.12, 0.12))
	m.paint(Color(0.35, 0.45, 0.42), 0.2)
	for x in [-0.9, -0.4, 0.4, 0.9]: m.cyl(Vector3(x, 7.36, 0), Vector3(x, 7.55, 0), 0.05, 0.03, 6)
	return m.done()

## Civilian car: 0 saloon, 1 hatchback, 2 van. Old, dusty, some with flat colours.
static func car(l: int, k := 0) -> ArrayMesh:
	var m := MeshKit.new(l); var c: Color = [Color(0.36, 0.34, 0.29), Color(0.22, 0.055, 0.035), Color(0.075, 0.13, 0.19)][k]; var W := 0.84; var van := k == 2; var hz: float = [2.15, 1.85, 2.2][k]; var wz: float = [1.32, 1.2, 1.4][k]; var top: float = [1.40, 1.42, 1.95][k]
	for s in [-1.0, 1.0]: for z in [-wz, wz]: m.paint(Color(0.008, 0.008, 0.008), 1.0).cyl(Vector3(s * (W - 0.22), 0.36, z), Vector3(s * (W + 0.006), 0.36, z), 0.385, 0.385, 18); wheel(m, Vector3(s * 0.75, 0.31, z), 0.31, 0.19)
	var st: Array = [[-hz, 0.74, 0.34, 0.60], [-hz + 0.07, 0.86, 0.26, 0.70], [-hz + 0.45, 0.95, 0.22, 0.77], [-1.0, 1.0, 0.21, 0.87], [-0.7, 1.0, 0.21, 0.90], [0.9, 1.0, 0.21, 0.92], [1.35, 1.0, 0.22, 0.92 if k > 0 else 0.90], [hz - 0.4, 0.96, 0.24, 0.90 if k > 0 else 0.87], [hz - 0.06, 0.88, 0.28, 0.84], [hz, 0.80, 0.36, 0.76]]
	if van: for q in st: if q[0] > -1.2: q[3] = 1.06
	var rings := []
	for q in st: rings.append(_ring8(q[0], W * q[1], q[2], q[3]))
	m.paint(c, 0.38, 0.25).loft(rings)
	var cab: Array = [[-0.95, 0.88, 0.42, 1.36, 0.95], [-0.95, 0.88, 0.75, 1.72, 1.45], [-1.55, 1.04, -0.95, 2.05, 2.12]][k]; var y0: float = cab[1]; var a0: float = cab[0]; var a1: float = cab[2]; var b1: float = cab[3]; var b0: float = cab[4]      # windscreen foot and top, rear foot and top
	if not van: a1 = -0.28; b0 = [0.92, 1.45, 0][k]; b1 = [1.45, 1.74, 0][k]
	var xb := W - 0.115; var xt := W - 0.22; var g := Color(0.018, 0.024, 0.028)
	m.paint(g, 0.07, 0.2).loft([[Vector3(-xb, y0, a0), Vector3(xb, y0, a0), Vector3(xb, y0, b1), Vector3(-xb, y0, b1)], [Vector3(-xt, top, a1), Vector3(xt, top, a1), Vector3(xt, top, b0), Vector3(-xt, top, b0)]])
	m.paint(c, 0.38, 0.25); m.loft([[Vector3(-xt - 0.015, top - 0.03, a1 - 0.03), Vector3(xt + 0.015, top - 0.03, a1 - 0.03), Vector3(xt + 0.015, top - 0.03, b0 + 0.03), Vector3(-xt - 0.015, top - 0.03, b0 + 0.03)], [Vector3(-xt + 0.06, top + 0.035, a1 + 0.08), Vector3(xt - 0.06, top + 0.035, a1 + 0.08), Vector3(xt - 0.06, top + 0.035, b0 - 0.08), Vector3(-xt + 0.06, top + 0.035, b0 - 0.08)]])
	for s in [-1.0, 1.0]:                                  # pillars
		for q in [[a0, a1, 0.035], [b1, b0, 0.04], [lerpf(a0, b1, 0.52), lerpf(a1, b0, 0.48), 0.032]]: m.pipe([Vector3(s * xb, y0 - 0.02, q[0]), Vector3(s * xt, top, q[1])], q[2], 6)
		if van: m.loft([[Vector3(s * (xb + 0.012), y0, 0.25), Vector3(s * (xb + 0.012), y0, b1), Vector3(s * (xb - 0.05), y0, b1), Vector3(s * (xb - 0.05), y0, 0.25)], [Vector3(s * (xt + 0.012), top, 0.25), Vector3(s * (xt + 0.012), top, b0), Vector3(s * (xt - 0.05), top, b0), Vector3(s * (xt - 0.05), top, 0.25)]])
	if l == 0:
		m.paint(Color(0.05, 0.05, 0.05), 0.7); m.box(Vector3(0, 0.40, -hz - 0.02), Vector3(1.56, 0.15, 0.14), 0.04); m.box(Vector3(0, 0.42, hz + 0.02), Vector3(1.56, 0.15, 0.14), 0.04); m.box(Vector3(0, 0.60, -hz - 0.005), Vector3(0.74, 0.14, 0.03), 0.01)
		for s in [-1.0, 1.0]:
			m.paint(Color(0.55, 0.56, 0.54), 0.12, 0.3).box(Vector3(s * 0.53, 0.61, -hz - 0.01), Vector3(0.27, 0.14, 0.05), 0.02); m.paint(Color(0.32, 0.025, 0.02), 0.25).box(Vector3(s * 0.55, 0.68, hz + 0.005), Vector3(0.24, 0.15, 0.05), 0.02)
			m.paint(c.darkened(0.2), 0.5, 0.2).box(Vector3(s * (W + 0.09), 0.98, a0 + 0.28), Vector3(0.17, 0.11, 0.08), 0.02); m.paint(c.darkened(0.6), 0.8)
			for z in [a0 + 0.12, lerpf(a0, b1, 0.52), b1 - 0.1]: m.box(Vector3(s * (W + 0.001), 0.60, z), Vector3(0.012, 0.50, 0.012))
			m.box(Vector3(s * W, 0.27, 0), Vector3(0.03, 0.05, wz * 1.4)); m.paint(Color(0.3, 0.3, 0.29), 0.35, 0.6); for z in [0.05, 0.95]: m.box(Vector3(s * (W + 0.012), 0.80, z), Vector3(0.025, 0.025, 0.14))
		m.paint(Color(0.5, 0.5, 0.47), 0.6); for s in [-1.0, 1.0]: m.box(Vector3(0, 0.46, s * (hz + 0.095)), Vector3(0.48, 0.11, 0.01))
		m.paint(Color(0.03, 0.03, 0.03), 0.7); for s in [-0.3, 0.3]: m.box(Vector3(s, y0 + 0.04, a0 - 0.01), Vector3(0.5, 0.012, 0.02))
	return m.done()
static func _ring8(z: float, w: float, y0: float, y1: float) -> Array:
	var ym := lerpf(y0, y1, 0.55); return [Vector3(-w * 0.80, y0, z), Vector3(w * 0.80, y0, z), Vector3(w * 0.97, y0 + 0.08, z), Vector3(w, ym, z), Vector3(w * 0.955, y1 - 0.07, z), Vector3(w * 0.86, y1, z), Vector3(0, y1 + 0.025, z), Vector3(-w * 0.86, y1, z), Vector3(-w * 0.955, y1 - 0.07, z), Vector3(-w, ym, z), Vector3(-w * 0.97, y0 + 0.08, z)]

static func supply(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 8
	for x in 4:
		for z in 3:
			for y in rng.randi_range(1, 3):
				m.xf = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.12, 0.12)), Vector3(-2.4 + x * 1.6, 0.55 + y * 1.02, -1.7 + z * 1.7))
				if rng.randf() < 0.65: crate(m, Vector3.ZERO, 1.25)
				else: m.paint(OLIVE, 0.8, 0.1).box(Vector3.ZERO, Vector3(1.4, 0.95, 1.1), 0.06); m.paint(STEEL, 0.6, 0.4).box(Vector3(0, 0.1, 0), Vector3(1.43, 0.06, 1.13), 0.01)
	m.xf = Transform3D.IDENTITY
	return m.done()

static func flag(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); m.paint(CONC, 0.9).box(Vector3(0, 0.2, 0), Vector3(1.6, 0.5, 1.6), 0.06, Vector2(0.8, 0.8)); m.paint(STEEL, 0.5, 0.5).cyl(Vector3.ZERO, Vector3(0, 9, 0), 0.08, 0.05, 8)
	m.team()
	for i in 8:
		var a := Vector3(0.05 + i * 0.35, 8.8, sin(i * 0.9) * 0.18); var b := Vector3(0.05 + (i + 1) * 0.35, 8.8, sin((i + 1) * 0.9) * 0.18); var d := Vector3(0, -1.7, 0)
		m.quad(a, b, b + d, a + d, Vector3(0, 0, 1)); m.quad(a, b, b + d, a + d, Vector3(0, 0, -1))
	return m.done()

# --- civilian buildings -------------------------------------------------------------------------

## Every window has its own number, so the glow in the glass and the light it throws outside always agree.
static func win_id(d: Vector3, f: int, i: int) -> float:
	var side := (0 if d.x > 0.0 else 1) if absf(d.x) > 0.5 else (2 if d.z > 0.0 else 3); return 0.002 + fmod((f * 7 + i * 3 + side * 5 + 1) * 0.618034, 0.99)
## Windows of a house or block: [place on the wall, direction outside, floor, number].
static func panes(kind: String) -> Array:
	var o := []; var sd := int(kind.right(1)); var blk := kind.begins_with("block"); var wk := kind.begins_with("works"); if not blk and not wk and not kind.begins_with("house"): return o
	if kind == "works2": return o
	if wk: return _panes(o, 10.0, 6.0, 2 if sd == 3 else 1, 5)
	var x := 13.0 if blk else (9.0 + sd % 3 * 1.5) * 0.5; var z := 5.5 if blk else (8.0 + sd % 2 * 1.5) * 0.5; var fl := 4 if blk else (1 if sd % 3 else 2); return _panes(o, x, z, fl, 9 if blk else 3)

static func _panes(o: Array, x: float, z: float, fl: int, long: int) -> Array:
	for q in [[Vector3(-x, 0, -z), Vector3(x, 0, -z), long, true], [Vector3(x, 0, z), Vector3(-x, 0, z), long, false], [Vector3(x, 0, -z), Vector3(x, 0, z), 2, false], [Vector3(-x, 0, z), Vector3(-x, 0, -z), 2, false]]:
		var d: Vector3 = (q[1] - q[0]).normalized(); var ln: float = (q[1] - q[0]).length()
		for f in fl:
			for i in q[2]:
				if q[3] and f == 0 and i == q[2] / 2: continue
				var p: Vector3 = (q[0] + q[1]) * 0.5 + d * ((i + 0.5) / q[2] * ln - ln * 0.5); o.append([Vector2(p.x, p.z) + Vector2(d.z, -d.x) * 0.2, Vector2(d.z, -d.x), f, win_id(d, f, i)])
	return o

## Wall panel from a to b with recessed windows and an optional door.
## Black marks of a fire around and above an opening: one patch that melts into the colour of the wall.
static func soot(m: MeshKit, p: Vector3, w: float, c: Color, top := 3.0) -> void:
	var gx := [-1.05, -0.62, -0.42, 0.0, 0.42, 0.62, 1.05]; var gy := [0.0, 1.35, 1.75, 2.3, 3.0]; if top < 3.0: gy = [0.0, minf(1.35, top), lerpf(1.35, maxf(top, 1.36), 0.4), lerpf(1.35, maxf(top, 1.37), 0.7), maxf(top, 1.38)]
	var dk := [[0, 0.25, 0.7, 0.8, 0.7, 0.25, 0], [0, 0.55, 0.92, 0.95, 0.92, 0.5, 0], [0, 0.6, 0.93, 0.97, 0.9, 0.45, 0], [0, 0.35, 0.65, 0.78, 0.55, 0.2, 0], [0, 0, 0, 0, 0, 0, 0]]
	for j in 4: for i in 6:
		var q := []; for e in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]: q.append([p + Vector3((gx[e[0]] * (1.0 - 0.06 * e[1]) + 0.05 * e[1]) * w, gy[e[1]], 0), c.lerp(Color(0.02, 0.018, 0.016), dk[e[1]][e[0]])])
		for t in [[0, 1, 2], [0, 2, 3]]:
			var n0 := m.C.size(); m.tri3(q[t[0]][0], q[t[1]][0], q[t[2]][0], Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1), c)
			for k in 3: var v: Vector3 = m.V[n0 + k]; for z in t: if v.distance_squared_to(m.xf * q[z][0]) < 0.0001: m.C[n0 + k] = q[z][1]

static func wall(m: MeshKit, a: Vector3, b: Vector3, h: float, th: float, plaster: Color, wins: int, floors: int, door: bool, rng: RandomNumberGenerator, mat := 1) -> void:
	var d := (b - a); var ln := d.length(); d /= ln; var out := Vector3(d.z, 0, -d.x)
	m.xf = Transform3D(Basis(d, Vector3.UP, -out), (a + b) * 0.5)
	m.still(mat); m.paint(plaster, 0.95); m.box(Vector3(0, h * 0.5, 0), Vector3(ln + th, h, th))
	m.still(0)
	var fh := h / floors
	for f in floors:
		for i in wins:
			var x := (i + 0.5) / wins * ln - ln * 0.5
			if door and f == 0 and i == wins / 2:
				m.paint(Color(0.13, 0.17, 0.20), 0.6, 0.1).box(Vector3(x, 1.1, -th * 0.5), Vector3(1.2, 2.2, 0.08), 0.02); m.paint(plaster.lightened(0.1), 0.9).box(Vector3(x, 2.28, -th * 0.5 - 0.08), Vector3(1.6, 0.14, 0.3), 0.02); continue
			var y := f * fh + fh * 0.55
			var burnt := rng.randf() < (0.10 if mat != 7 else 0.04); var trim := Color(0.60, 0.60, 0.57) if rng.randf() < (0.65 if mat != 7 else 0.9) else Color(0.34, 0.25, 0.17); var o := -th * 0.5; var ww := 1.42; var wh := 1.50
			m.paint(Color(0.05, 0.048, 0.045) if burnt else (trim if mat == 7 else plaster.darkened(0.25)), 0.9).box(Vector3(x, y, o), Vector3(ww + (0.24 if mat == 7 else 0.10), wh + (0.24 if mat == 7 else 0.10), 0.07), 0.015)
			m.still(2); m.piv.y = win_id(d, f, i); m.paint(Color(0.012, 0.012, 0.012) if burnt else Color(0.030, 0.038, 0.045).lerp(Color(0.16, 0.15, 0.13), 0.7 * float(rng.randf() < 0.3)), 0.9 if burnt else 0.08, 0.0).box(Vector3(x, y, o - 0.02), Vector3(ww - 0.06, wh - 0.06, 0.05)); m.still(0)
			if burnt:                                        # soot above a burnt-out window
				m.still(mat); m.paint(plaster, 0.95); soot(m, Vector3(x, y - wh * 0.45, o - 0.012), ww, plaster, minf(3.0, h - 0.95 - (y - wh * 0.45))); m.still(0)
			else:
				m.paint(trim, 0.7); for q in [-0.5, 0.5]: m.box(Vector3(x + q * (ww - 0.05), y, o - 0.045), Vector3(0.07, wh, 0.05)); m.box(Vector3(x, y + q * (wh - 0.05), o - 0.045), Vector3(ww, 0.07, 0.05))
				m.box(Vector3(x + 0.16, y, o - 0.045), Vector3(0.055, wh, 0.045)); if m.lod == 0: m.box(Vector3(x - 0.28, y + 0.36, o - 0.045), Vector3(ww * 0.56, 0.05, 0.045))
			if m.lod == 0:
				m.paint(Color(0.33, 0.34, 0.34), 0.5, 0.4).box(Vector3(x, y - wh * 0.5 - 0.06, o - 0.10), Vector3(ww + 0.16, 0.035, 0.22))
				if rng.randf() < 0.16 and mat != 7: m.paint(Color(0.55, 0.55, 0.52), 0.6, 0.1).box(Vector3(x + 1.08, y - 0.3, o - 0.22), Vector3(0.62, 0.48, 0.36), 0.03); m.paint(Color(0.08, 0.08, 0.08), 0.7).cyl(Vector3(x + 1.08, y - 0.3, o - 0.39), Vector3(x + 1.08, y - 0.3, o - 0.405), 0.18, 0.18, 12)
	if mat == 7: _carve(m, ln, h, th, plaster, wins, floors, door)
	if mat < 7: _dress(m, ln, h, th, plaster, wins, floors, door, int(a.x * 7.0 + a.z * 13.0))
	else: m.paint(CONC.darkened(0.3) if mat == 12 else plaster.darkened(0.4) if mat == 8 else Color(0.33, 0.31, 0.29), 0.95).box(Vector3(0, 0.30, -th * 0.5 - 0.03), Vector3(ln + th + 0.10, 0.60, 0.10), 0.02)
	m.xf = Transform3D.IDENTITY

## Wooden houses: carved white frames and dark shutters round the windows, a frame round the door.
static func _carve(m: MeshKit, ln: float, h: float, th: float, c: Color, wins: int, floors: int, door: bool) -> void:
	var o := -th * 0.5; var fh := h / floors; var near := m.lod == 0; var white := Color(0.66, 0.66, 0.62); var g := RandomNumberGenerator.new(); g.seed = int(ln * 100.0 + c.r * 900.0) + (7 if door else 0)
	var sh: Color = [Color(0.10, 0.17, 0.13), Color(0.09, 0.13, 0.19), Color(0.17, 0.10, 0.07), Color(0.13, 0.13, 0.12)][int(c.g * 97.0) % 4]
	for f in floors:
		for i in wins:
			var x := (i + 0.5) / wins * ln - ln * 0.5; var y := f * fh + fh * 0.55
			if door and f == 0 and i == wins / 2:
				m.paint(white, 0.8); for s in [-1.0, 1.0]: m.box(Vector3(x + s * 0.72, 1.15, o - 0.05), Vector3(0.18, 2.3, 0.10))
				m.box(Vector3(x, 2.42, o - 0.05), Vector3(1.75, 0.22, 0.12)); if near: m.paint(sh.lightened(0.08), 0.75); for q in 2: m.box(Vector3(x, 0.62 + q * 0.95, o - 0.05), Vector3(0.80, 0.70, 0.03))
				if near: m.paint(STEEL, 0.4, 0.6).box(Vector3(x + 0.44, 1.05, o - 0.09), Vector3(0.05, 0.16, 0.05))
				continue
			if not near:                                       # far away: flat faces only
				var F := func(c0: Vector2, c1: Vector2, wt: float, zz: float): m.quad(Vector3(c0.x, c0.y, zz), Vector3(c1.x, c0.y, zz), Vector3((c0.x + c1.x) * 0.5 + wt, c1.y, zz), Vector3((c0.x + c1.x) * 0.5 - wt, c1.y, zz), Vector3(0, 0, -1))
				m.paint(white, 0.8); F.call(Vector2(x - 0.97, y + 0.86), Vector2(x + 0.97, y + 1.20), 0.45, o - 0.10); m.paint(sh, 0.8); if ln / wins >= 2.6: for s in [-1.0, 1.0]: F.call(Vector2(x + s * 1.13 - 0.28, y - 0.75), Vector2(x + s * 1.13 + 0.28, y + 0.75), 0.28, o - 0.07)
				continue
			m.paint(white, 0.8).box(Vector3(x, y + 0.93, o - 0.05), Vector3(1.95, 0.13, 0.17)); m.box(Vector3(x, y + 1.10, o - 0.04), Vector3(1.60, 0.24, 0.08), 0.0, Vector2(0.18, 1.0)); m.box(Vector3(x, y - 0.93, o - 0.04), Vector3(1.40, 0.16, 0.07), 0.0)
			if near:
				for q in 5: m.box(Vector3(x - 0.56 + q * 0.28, y - 1.05, o - 0.04), Vector3(0.10, 0.12, 0.05))
				m.paint(sh, 0.8).box(Vector3(x, y + 1.08, o - 0.085), Vector3(0.16, 0.12, 0.02))
			if ln / wins < 2.6: continue
			for s in [-1.0, 1.0]:                              # shutters: one of them sometimes hangs loose or is gone
				var k := g.randf(); if k < 0.08: continue
				var at := Vector3(x + s * 1.13, y, o - 0.045); var keep := m.xf; if k < 0.16: m.xf = keep * Transform3D(Basis(Vector3.BACK, s * 0.13), Vector3(at.x, at.y + 0.6, 0)); at = Vector3(0, -0.6, at.z)
				m.paint(sh, 0.8).box(at, Vector3(0.56, 1.50, 0.05))
				if near: m.paint(sh.lightened(0.10), 0.8); for q in 2: m.box(at + Vector3(0, -0.36 + q * 0.72, -0.03), Vector3(0.38, 0.54, 0.02))
				m.xf = keep

## Round a wooden house: attic windows, white edge boards on the roof, steps and a rail at the porch, a wood pile, a bench, icicles.
static func _izba(m: MeshKit, x: float, z: float, h: float, y: float, c: Color, sd: int) -> void:
	var near := m.lod == 0; var white := Color(0.66, 0.66, 0.62); var g := RandomNumberGenerator.new(); g.seed = 40 + sd; var an := atan2(z * 0.75 + 0.05, z + 0.6); var sl := Vector2(z + 0.6, z * 0.75 + 0.05).length()
	for e in [-1.0, 1.0]:
		var gx: float = e * (x + 0.02)
		m.paint(white, 0.8).box(Vector3(gx, y + z * 0.26, 0), Vector3(0.10, 1.15, 1.10)); m.box(Vector3(gx, y + z * 0.26 + 0.68, 0), Vector3(0.14, 0.24, 1.35), 0.0, Vector2(1.0, 0.2))
		m.paint(Color(0.03, 0.038, 0.045), 0.1).box(Vector3(gx + e * 0.03, y + z * 0.26, 0), Vector3(0.08, 0.92, 0.86)); m.paint(white, 0.8); if near: m.box(Vector3(gx + e * 0.05, y + z * 0.26, 0), Vector3(0.07, 0.92, 0.05)); m.box(Vector3(gx + e * 0.05, y + z * 0.26, 0), Vector3(0.07, 0.05, 0.86))
		for s in [-1.0, 1.0]:                                  # edge boards that meet under a point
			m.xf = Transform3D(Basis(Vector3.RIGHT, s * an), Vector3(e * (x + 0.43), y + z * 0.375 + 0.02, s * (z + 0.6) * 0.5)); m.box(Vector3.ZERO, Vector3(0.06, 0.26, sl))
		m.xf = Transform3D.IDENTITY; m.box(Vector3(e * (x + 0.46), y + z * 0.75 - 0.05, 0), Vector3(0.05, 0.75, 0.30))
	m.paint(Color(0.24, 0.20, 0.16), 0.9); for i in 2 if near else 0: m.box(Vector3(0, 0.06 + i * 0.10, -z - 1.95 + i * 0.24), Vector3(1.5, 0.12 + i * 0.10, 0.30))
	m.paint(white.darkened(0.12), 0.8); for s in [-1.0, 1.0]:
		m.box(Vector3(s * 1.15, 1.08, -z - 0.80), Vector3(0.07, 0.08, 1.35)); m.box(Vector3(s * 1.15, 0.45, -z - 0.80), Vector3(0.05, 0.06, 1.35))
		if near: for q in 5: m.box(Vector3(s * 1.15, 0.76, -z - 0.30 - q * 0.25), Vector3(0.05, 0.60, 0.05))
	var bz := z + 0.55; var wx := x * (0.45 if sd % 2 else -0.45)      # wood pile under a small lean-to
	if near:
		for r in 5: for i in 9 - r % 2: var p := Vector3(wx - 0.95 + i * 0.235 + (r % 2) * 0.117, 0.12 + r * 0.205, bz); m.paint(Color(0.30, 0.22, 0.14).lerp(Color(0.46, 0.36, 0.23), g.randf()), 0.95).cyl(p - Vector3(0, 0, 0.32), p + Vector3(0, 0, g.randf_range(0.28, 0.40)), 0.115, 0.105, 5)
	else: m.paint(Color(0.34, 0.26, 0.17), 0.95).box(Vector3(wx, 0.55, bz), Vector3(2.1, 1.1, 0.68))
	m.paint(Color(0.21, 0.18, 0.15), 0.9); for s in [-1.0, 1.0]: m.box(Vector3(wx + s * 1.18, 0.68, bz + 0.3), Vector3(0.09, 1.36, 0.09))
	m.prism(PackedVector2Array([Vector2(z + 0.16, 1.62), Vector2(bz + 0.55, 1.32), Vector2(bz + 0.55, 1.38), Vector2(z + 0.16, 1.69)]), wx - 1.35, wx + 1.35)
	var bx := -x - 0.62 if sd % 3 else x + 0.62; m.paint(Color(0.17, 0.25, 0.30), 0.85).box(Vector3(bx, 0.46, 0.0), Vector3(0.40, 0.06, 1.7)); for s in [-0.6, 0.6]: m.box(Vector3(bx, 0.22, s), Vector3(0.34, 0.44, 0.08))
	if Art.winter:
		m.paint(Color(0.70, 0.74, 0.80), 0.9).box(Vector3(0, y + z * 0.75 + 0.30, 0), Vector3(x * 2 + 0.80, 0.12, 0.42), 0.05); m.box(Vector3(x * 0.5, y + z * 0.7 + 1.14, z * 0.3), Vector3(0.94, 0.12, 0.94), 0.04)
		if near:
			m.paint(Color(0.60, 0.70, 0.78), 0.12)
			for s in [-1.0, 1.0]: for i in 22: if g.randf() < 0.7: var p := Vector3(-x + (i + g.randf()) * x / 11.0, y + 0.01, s * (z + 0.70)); m.cyl(p, p - Vector3(0, g.randf_range(0.12, 0.55), 0), 0.028, 0.004, 4, false)

## Small things on a wall: shutters, awnings, pipes, a darker foot, patches of bare brick, a cap on top. The same near and far, only finer near.
static func _dress(m: MeshKit, ln: float, h: float, th: float, plaster: Color, wins: int, floors: int, door: bool, sd: int) -> void:
	var g := RandomNumberGenerator.new(); g.seed = 9000 + sd; var o := -th * 0.5; var fh := h / floors; var tone: Color = [Color(0.16, 0.30, 0.38), Color(0.30, 0.20, 0.12), Color(0.20, 0.32, 0.24), Color(0.42, 0.38, 0.30)][g.randi() % 4]; var near := m.lod == 0
	m.paint(plaster.darkened(0.28), 0.95).box(Vector3(0, 0.28, o - 0.02), Vector3(ln + th + 0.06, 0.56, 0.08), 0.02)
	m.paint(plaster.lightened(0.16), 0.9).box(Vector3(0, h + 0.05, 0), Vector3(ln + th + 0.12, 0.12, th + 0.14), 0.03)
	for i in g.randi_range(1, 3):                             # plaster fallen off
		var p := Vector3(g.randf_range(-ln * 0.42, ln * 0.42), g.randf_range(0.8, h - 0.5), o - 0.012); var s := Vector2(g.randf_range(0.5, 1.3), g.randf_range(0.35, 0.8)); var br := plaster.lerp(Color(0.30, 0.19, 0.14), 0.62); m.paint(br, 0.95).box(p, Vector3(s.x, s.y * 0.7, 0.03)); m.box(p + Vector3(s.x * 0.12, s.y * 0.1, 0.001), Vector3(s.x * 0.6, s.y, 0.03)); m.box(p + Vector3(-s.x * 0.2, -s.y * 0.12, 0.002), Vector3(s.x * 0.4, s.y * 1.05, 0.03))
		if near:
			m.paint(plaster.darkened(0.12), 0.95)
			for k in 4: m.box(p + Vector3(0, (k - 1.5) * s.y * 0.25, -0.012), Vector3(s.x * 0.58, 0.018, 0.02))
			for k in 3: m.box(p + Vector3((k - 1) * s.x * 0.22, 0, -0.012), Vector3(0.018, s.y * 0.66, 0.02))
	for f in floors:
		for i in wins:
			var x := (i + 0.5) / wins * ln - ln * 0.5; var y := f * fh + fh * 0.55; var k := g.randf()
			if door and f == 0 and i == wins / 2:
				m.paint(Color(0.50, 0.48, 0.44), 0.95).box(Vector3(x, 0.09, o - 0.45), Vector3(1.9, 0.18, 0.9), 0.02); if near: m.paint(STEEL, 0.4, 0.6).cyl(Vector3(x + 0.42, 1.05, o - 0.05), Vector3(x + 0.42, 1.05, o - 0.13), 0.04, 0.04, 8); m.paint(Color(0.09, 0.12, 0.14), 0.6, 0.1); for q in 2: m.box(Vector3(x, 0.62 + q * 0.95, o - 0.05), Vector3(0.85, 0.72, 0.03), 0.01)
			elif k < 0.38:                                    # shutters, open
				for s in [-1.0, 1.0]:
					var c := Vector3(x + s * 0.93, y, o - 0.05); m.paint(tone, 0.8).box(c, Vector3(0.52, 1.22, 0.06), 0.01)
					if near: m.paint(tone.darkened(0.3), 0.85); for q in 7: m.box(c + Vector3(0, -0.48 + q * 0.16, -0.035), Vector3(0.42, 0.05, 0.03))
			elif k < 0.52:                                    # cloth over the window
				m.paint([Color(0.52, 0.16, 0.11), Color(0.58, 0.50, 0.36), Color(0.16, 0.27, 0.34)][g.randi() % 3], 0.95).prism(PackedVector2Array([Vector2(o, y + 0.95), Vector2(o - 0.95, y + 0.58), Vector2(o - 0.95, y + 0.53), Vector2(o, y + 0.88)]), x - 0.8, x + 0.8)
	var px := ln * 0.5 - 0.22; m.paint(Color(0.42, 0.42, 0.40), 0.7, 0.3).cyl(Vector3(px, 0.2, o - 0.09), Vector3(px, h - 0.6, o - 0.09), 0.055, 0.055, 6, false)
	if near:
		for i in 1 + int(h / 3.0): m.box(Vector3(px, 0.7 + i * 2.6, o - 0.07), Vector3(0.18, 0.05, 0.12))
		m.paint(Color(0.45, 0.46, 0.44), 0.6, 0.2).box(Vector3(-px + 0.35, 1.5, o - 0.08), Vector3(0.36, 0.5, 0.15), 0.02); m.paint(Color(0.05, 0.05, 0.05), 0.8).cyl(Vector3(-px + 0.35, 1.75, o - 0.08), Vector3(-px + 0.35, h - 0.3, o - 0.05), 0.014, 0.014, 4, false)

## Flat roofs: washing on a line, a rug, solar panels, steel rods for a floor never built, a low vent.
static func _roof_life(m: MeshKit, w: float, d: float, h: float, sd: int) -> void:
	var g := RandomNumberGenerator.new(); g.seed = 500 + sd; var a := Vector3(-w * 0.40, h, -d * 0.40); var b := Vector3(w * 0.15, h, -d * 0.40)
	m.paint(STEEL, 0.8, 0.3); for p in [a, b]: m.cyl(p, p + Vector3(0, 1.9, 0), 0.035, 0.035, 5)
	m.paint(Color(0.1, 0.1, 0.1), 0.8).cyl(a + Vector3(0, 1.8, 0), b + Vector3(0, 1.8, 0), 0.012, 0.012, 4, false)
	for i in 5: m.paint([Color(0.72, 0.70, 0.66), Color(0.45, 0.14, 0.12), Color(0.18, 0.28, 0.42), Color(0.60, 0.52, 0.30)][g.randi() % 4], 0.95).box(a.lerp(b, 0.12 + i * 0.19) + Vector3(0, 1.8 - 0.36, 0), Vector3(0.62, g.randf_range(0.6, 0.85), 0.025))
	var rug := Vector3(-w * 0.18, h + 0.012, d * 0.18); m.paint(Color(0.42, 0.11, 0.09), 0.98).box(rug, Vector3(2.0, 0.025, 1.3)); m.paint(Color(0.66, 0.55, 0.36), 0.98).box(rug + Vector3(0, 0.006, 0), Vector3(1.6, 0.025, 0.9)); m.paint(Color(0.14, 0.19, 0.30), 0.98).box(rug + Vector3(0, 0.012, 0), Vector3(1.2, 0.025, 0.55))
	m.xf = Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(w * 0.02, h + 0.55, d * 0.36)); m.paint(Color(0.02, 0.035, 0.08), 0.12, 0.3).box(Vector3.ZERO, Vector3(1.9, 0.05, 1.0), 0.01); m.paint(Color(0.6, 0.6, 0.6), 0.5, 0.5); if m.lod == 0: for i in 5: m.box(Vector3(-0.9 + i * 0.45, 0.03, 0), Vector3(0.02, 0.012, 1.0))
	m.xf = Transform3D.IDENTITY; m.paint(Color(0.32, 0.17, 0.10), 0.8, 0.3)
	for c in [Vector3(-w * 0.5, h + 0.8, d * 0.5), Vector3(-w * 0.5, h + 0.8, -d * 0.5)]: for i in 4: var q: Vector3 = c + Vector3((i % 2 - 0.5) * 0.2, 0, (i / 2 - 0.5) * 0.2); m.cyl(q, q + Vector3(g.randf_range(-0.08, 0.08), g.randf_range(0.5, 0.9), g.randf_range(-0.08, 0.08)), 0.018, 0.018, 4, false)

static func roof_clutter(m: MeshKit, w: float, d: float, h: float, r0: RandomNumberGenerator) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = int(w * 31.0 + d * 17.0 + h * 7.0) + int(r0.seed)
	for i in 5:
		var p := Vector3(rng.randf_range(-w * 0.36, w * 0.36), h, rng.randf_range(-d * 0.36, d * 0.36))
		match rng.randi() % 4:
			0: m.paint(Color(0.75, 0.75, 0.72), 0.6).cyl(p + Vector3(0, 0.4, 0), p + Vector3(0, 1.5, 0), 0.5, 0.5, 14); m.cyl(p + Vector3(0, 1.5, 0), p + Vector3(0, 1.65, 0), 0.5, 0.2, 14); m.paint(STEEL, 0.8, 0.3).box(p + Vector3(0, 0.2, 0), Vector3(0.9, 0.4, 0.9))
			1: m.paint(Color(0.55, 0.55, 0.52), 0.6, 0.1).box(p + Vector3(0, 0.4, 0), Vector3(1.1, 0.7, 0.6), 0.04); m.paint(STEEL, 0.7, 0.3).cyl(p + Vector3(0, 0.4, -0.3), p + Vector3(0, 0.4, -0.33), 0.26, 0.26, 12)
			2: m.paint(Color(0.7, 0.7, 0.68), 0.5, 0.1).cyl(p + Vector3(0, 0, 0), p + Vector3(0, 0.6, 0), 0.05, 0.05, 6); m.xf = Transform3D(Basis(Vector3.RIGHT, 0.9), p + Vector3(0, 0.8, 0)); m.cyl(Vector3.ZERO, Vector3(0, 0.16, 0), 0.15, 0.55, 14); m.xf = Transform3D.IDENTITY
			3: crate(m, p + Vector3(0, 0.3, 0), 0.7)

## Colour and material of the walls; ruins use the same.
static func house_look(sd: int) -> Array:
	var tones: Array[Color] = [Color(0.66, 0.58, 0.46), Color(0.60, 0.52, 0.42), Color(0.70, 0.65, 0.56), Color(0.58, 0.49, 0.39)]
	if Art.winter or Art.biome == "green": tones = [Color(0.20, 0.33, 0.41), Color(0.50, 0.40, 0.18), Color(0.42, 0.23, 0.19), Color(0.25, 0.34, 0.24), Color(0.50, 0.48, 0.42), Color(0.46, 0.31, 0.29), Color(0.17, 0.27, 0.37), Color(0.36, 0.28, 0.20)]
	var green: bool = Art.winter or Art.biome == "green"; var mt := 7 if green and sd % 4 != 0 else 1; var c: Color = tones[sd % tones.size()] if mt == 7 or not green else [Color(0.58, 0.55, 0.48), Color(0.56, 0.47, 0.34)][sd / 4 % 2]
	return [c, mt, green]

static func house(sd: int, l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 100 + sd
	var w := 9.0 + sd % 3 * 1.5; var d := 8.0 + sd % 2 * 1.5; var h := 3.6 if sd % 3 else 6.6; var fl := 1 if h < 5 else 2
	var lk := house_look(sd); var green: bool = lk[2]; var mt: int = lk[1]; var c: Color = lk[0]; var x := w * 0.5; var z := d * 0.5
	var pr := 0.8                                          # parapet
	wall(m, Vector3(-x, 0, -z), Vector3(x, 0, -z), h + pr, 0.35, c, 3, fl, true, rng, mt); wall(m, Vector3(x, 0, z), Vector3(-x, 0, z), h + pr, 0.35, c, 3, fl, false, rng, mt)
	wall(m, Vector3(x, 0, -z), Vector3(x, 0, z), h + pr, 0.35, c, 2, fl, false, rng, mt); wall(m, Vector3(-x, 0, z), Vector3(-x, 0, -z), h + pr, 0.35, c, 2, fl, false, rng, mt)
	m.still(9 if green else 4); m.paint([Color(0.36, 0.325, 0.27), Color(0.30, 0.285, 0.26), Color(0.40, 0.35, 0.28)][sd % 3], 0.95).box(Vector3(0, h - 0.1, 0), Vector3(w, 0.2, d)); m.still()
	if Art.winter or Art.biome == "green":                  # pitched roof
		var tl: Color = [Color(0.19, 0.19, 0.205), Color(0.33, 0.135, 0.085), Color(0.38, 0.195, 0.10), Color(0.15, 0.215, 0.15), Color(0.24, 0.10, 0.085), Color(0.155, 0.20, 0.25), Color(0.30, 0.155, 0.10)][sd % 7]
		m.still(13); m.paint(tl.lightened(0.10), 0.8)
		var y := h + 0.75; m.prism(PackedVector2Array([Vector2(-z - 0.6, y), Vector2(0, y + z * 0.75), Vector2(z + 0.6, y), Vector2(z + 0.6, y + 0.15), Vector2(0, y + z * 0.75 + 0.2), Vector2(-z - 0.6, y + 0.15)]), -x - 0.4, x + 0.4)
		m.still(1); m.paint(c, 0.95).prism(PackedVector2Array([Vector2(-z, y - 0.1), Vector2(0, y + z * 0.72), Vector2(z, y - 0.1)]), -x, x); m.still(0)
		if mt == 7:                                         # white corner boards, a carved frieze and a porch
			m.paint(Color(0.62, 0.62, 0.58), 0.8); for sx in [-1.0, 1.0]: for sz in [-1.0, 1.0]: m.box(Vector3(sx * (x + 0.16), h * 0.5 + 0.4, sz * (z + 0.16)), Vector3(0.24, h + 0.8, 0.24), 0.02)
			for sz in [-1.0, 1.0]: m.box(Vector3(0, h + 0.62, sz * (z + 0.20)), Vector3(w + 0.3, 0.22, 0.06), 0.01)
			var px := (x / 3.0) * 0.0; m.paint(Color(0.20, 0.17, 0.14), 0.9).box(Vector3(px, 0.14, -z - 0.85), Vector3(2.6, 0.28, 1.5), 0.02); m.paint(Color(0.50, 0.50, 0.47), 0.8); for sx in [-1.15, 1.15]: m.cyl(Vector3(px + sx, 0.2, -z - 1.45), Vector3(px + sx, 2.55, -z - 1.45), 0.07, 0.07, 6)
			m.paint(tl.darkened(0.05), 0.8).prism(PackedVector2Array([Vector2(-z - 1.75, 2.50), Vector2(-z, 3.05), Vector2(-z, 3.13), Vector2(-z - 1.75, 2.58)]), px - 1.5, px + 1.5)
			_izba(m, x, z, h, y, c, sd)
		m.paint(Color(0.36, 0.2, 0.15), 0.95).box(Vector3(x * 0.5, y + z * 0.7, z * 0.3), Vector3(0.8, 2.0, 0.8), 0.03); m.paint(CONC, 0.9).box(Vector3(x * 0.5, y + z * 0.7 + 1.03, z * 0.3), Vector3(1.0, 0.12, 1.0), 0.02); m.paint(Color(0.45, 0.22, 0.14), 0.9); for k in 2: m.cyl(Vector3(x * 0.5 - 0.2 + k * 0.4, y + z * 0.7 + 1.05, z * 0.3), Vector3(x * 0.5 - 0.2 + k * 0.4, y + z * 0.7 + 1.45, z * 0.3), 0.13, 0.11, 8)
		var sl := Vector2(z + 0.6, z * 0.75 + 0.05).length(); var an := atan2(z * 0.75 + 0.05, z + 0.6)
		for s in [-1.0, 1.0]:                               # rows of tiles, gutters and a ridge
			m.still(13); if l == 0: for k in 9: var u: float = (k + 0.5) / 9.0; m.xf = Transform3D(Basis(Vector3.RIGHT, s * an), Vector3(0, y + 0.2 + (1.0 - u) * z * 0.75, s * u * (z + 0.6))); m.paint(tl, 0.85).box(Vector3.ZERO, Vector3(x * 2 + 0.84, 0.03, 0.09))
			m.still(0)
			m.xf = Transform3D.IDENTITY; m.paint(Color(0.38, 0.38, 0.37), 0.6, 0.4).box(Vector3(0, y + 0.06, s * (z + 0.68)), Vector3(x * 2 + 0.8, 0.12, 0.14), 0.02)
		m.paint(tl.lightened(0.05), 0.8).box(Vector3(0, y + z * 0.75 + 0.2, 0), Vector3(x * 2 + 0.86, 0.14, 0.26), 0.03)
		m.paint(c.lightened(0.15), 0.9).box(Vector3(x * -0.35, y + z * 0.42, -z * 0.55), Vector3(1.7, 1.5, 1.6), 0.02); m.paint(Color(0.025, 0.03, 0.035), 0.15).box(Vector3(x * -0.35, y + z * 0.44, -z * 0.55 - 0.82), Vector3(0.95, 0.85, 0.05)); m.paint(tl, 0.85).box(Vector3(x * -0.35, y + z * 0.42 + 0.82, -z * 0.55 - 0.06), Vector3(2.0, 0.12, 1.9), 0.02)
	else:
		m.still(1); m.paint(c.lightened(0.05), 0.95); m.box(Vector3(x - 1.6, h + 1.1, z - 1.6), Vector3(2.8, 2.2, 2.8)); m.still(0)
		m.paint(Color(0.12, 0.16, 0.18), 0.7).box(Vector3(x - 3.02, h + 0.95, z - 1.6), Vector3(0.06, 1.8, 0.9)); m.paint(CONC, 0.9).box(Vector3(x - 1.6, h + 2.25, z - 1.6), Vector3(3.1, 0.15, 3.1), 0.02)
		roof_clutter(m, w * 0.7, d * 0.7, h, rng); _roof_life(m, w, d, h, sd)
	return m.done()

static func block_look(sd: int) -> Array:
	var c: Color = ([Color(0.60, 0.52, 0.41), Color(0.55, 0.52, 0.47), Color(0.62, 0.55, 0.46), Color(0.52, 0.46, 0.38)] if Art.biome == "desert" and not Art.winter else [Color(0.50, 0.49, 0.46), Color(0.53, 0.48, 0.40), Color(0.44, 0.46, 0.47), Color(0.52, 0.50, 0.44)])[sd % 4]; var wm := 12 if sd % 4 == 1 and (Art.biome != "desert" or Art.winter) else 8; if wm == 12: c = Color(0.315, 0.180, 0.135)
	return [c, wm]

static func block(sd: int, l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 300 + sd; var w := 26.0; var d := 11.0; var h := 13.5; var x := w * 0.5; var z := d * 0.5; var hi := l == 0
	var lk := block_look(sd); var c: Color = lk[0]; var wm: int = lk[1]
	var ac: Color = [Color(0.22, 0.32, 0.40), Color(0.45, 0.27, 0.17), Color(0.30, 0.38, 0.30), Color(0.46, 0.36, 0.17)][sd % 4]
	wall(m, Vector3(-x, 0, -z), Vector3(x, 0, -z), h + 0.7, 0.4, c, 9, 4, true, rng, wm); wall(m, Vector3(x, 0, z), Vector3(-x, 0, z), h + 0.7, 0.4, c, 9, 4, false, rng, wm); wall(m, Vector3(x, 0, -z), Vector3(x, 0, z), h + 0.7, 0.4, c, 2, 4, false, rng, wm); wall(m, Vector3(-x, 0, z), Vector3(-x, 0, -z), h + 0.7, 0.4, c, 2, 4, false, rng, wm)
	for s in [-1.0, 1.0]: m.still(8); m.paint(ac, 0.9).box(Vector3(s * (x + 0.205), h * 0.5 + 0.35, 0), Vector3(0.03, h - 0.9, 1.5)); m.still(4); m.paint(CONC.darkened(0.35), 0.9).box(Vector3(0, h + 0.74, s * z), Vector3(w + 0.6, 0.10, 0.56), 0.02); m.box(Vector3(s * x, h + 0.74, 0), Vector3(0.56, 0.10, d + 0.5), 0.02); m.still(0)
	m.still(9); m.paint(Color(0.115, 0.112, 0.110), 0.95).box(Vector3(0, h - 0.1, 0), Vector3(w, 0.2, d)); for i in 9: m.paint(Color(0.13, 0.128, 0.125).lerp(Color(0.21, 0.20, 0.19), rng.randf()), 0.95).box(Vector3(rng.randf_range(-x + 2, x - 2), h + 0.008, rng.randf_range(-z + 1.5, z - 1.5)), Vector3(rng.randf_range(1, 5), 0.02, rng.randf_range(0.8, 2.6)))      # tarred roof with patches
	m.still(0)
	for f in range(1, 4):                                  # balconies: open, glazed or boarded up by the people who live there
		for i in [1, 4, 7]:
			var p := Vector3((i + 0.5) / 9.0 * w - x, f * h / 4.0 + 0.62, -z - 0.78); var kind := rng.randf(); if kind < 0.10: continue
			m.paint(CONC.darkened(0.1), 0.9).box(p, Vector3(2.7, 0.15, 1.2), 0.02); var pc: Color = [ac, c.lightened(0.06), Color(0.36, 0.40, 0.40), Color(0.40, 0.30, 0.20)][rng.randi() % 4]; m.paint(pc, 0.85); m.box(p + Vector3(0, 0.52, -0.57), Vector3(2.7, 0.92, 0.05)); for s in [-1.0, 1.0]: m.box(p + Vector3(s * 1.32, 0.52, 0), Vector3(0.05, 0.92, 1.15))
			if hi: m.paint(pc.darkened(0.3), 0.85); for k in 9: m.box(p + Vector3(-1.2 + k * 0.3, 0.52, -0.605), Vector3(0.025, 0.90, 0.02))
			if kind > 0.45:
				m.paint(Color(0.05, 0.06, 0.07) if kind < 0.85 else Color(0.33, 0.27, 0.20), 0.1 if kind < 0.85 else 0.9).box(p + Vector3(0, 1.62, 0), Vector3(2.62, 1.30, 1.10)); m.paint(Color(0.58, 0.58, 0.55), 0.7); for k in 5: m.box(p + Vector3(-1.32 + k * 0.66, 1.62, -0.57), Vector3(0.06, 1.32, 0.05))
				for y in [1.0, 2.27]: m.box(p + Vector3(0, y, -0.57), Vector3(2.7, 0.06, 0.06)); for s in [-1.0, 1.0]: m.box(p + Vector3(s * 1.32, y, 0), Vector3(0.06, 0.06, 1.15))
				m.paint(Color(0.24, 0.23, 0.22), 0.7, 0.3).box(p + Vector3(0, 2.36, -0.08), Vector3(2.85, 0.05, 1.35))
			elif hi: for k in 3: m.paint([Color(0.55, 0.53, 0.50), Color(0.40, 0.13, 0.11), Color(0.18, 0.25, 0.36)][rng.randi() % 3], 0.95).box(p + Vector3(-0.8 + k * 0.7, 0.92, -0.62), Vector3(0.5, 0.55, 0.03))
	m.paint(CONC.darkened(0.1), 0.9).box(Vector3(0, 2.75, -z - 0.9), Vector3(3.0, 0.16, 1.7), 0.02); m.box(Vector3(0, 0.12, -z - 0.9), Vector3(3.0, 0.24, 1.7), 0.02); for s in [-1.35, 1.35]: m.box(Vector3(s, 1.4, -z - 1.55), Vector3(0.16, 2.7, 0.16))
	for s in [-0.3, 0.3]:
		m.still(1); m.paint(c.darkened(0.12), 0.95).box(Vector3(w * s, h + 1.1, 0.6), Vector3(3.2, 2.2, 3.0)); m.still(0); m.still(9); m.paint(Color(0.12, 0.118, 0.115), 0.95).box(Vector3(w * s, h + 2.24, 0.6), Vector3(3.5, 0.14, 3.3), 0.02); m.still(0); m.paint(Color(0.17, 0.15, 0.13), 0.7, 0.3).box(Vector3(w * s, h + 0.95, -0.92), Vector3(0.95, 1.85, 0.05))
	for i in 7: var p := Vector3(-x + 2.4 + i * 3.55, h, z - 2.2); m.paint(CONC.darkened(0.2), 0.9).box(p + Vector3(0, 0.55, 0), Vector3(0.62, 1.1, 0.62), 0.02); m.paint(Color(0.22, 0.21, 0.20), 0.7, 0.3).box(p + Vector3(0, 1.20, 0), Vector3(0.85, 0.06, 0.85))
	m.paint(Color(0.24, 0.235, 0.23), 0.6, 0.4); for sx in [-1.0, 1.0]: for sz in [-1.0, 1.0]: m.cyl(Vector3(sx * (x - 0.35), 0.1, sz * (z + 0.30)), Vector3(sx * (x - 0.35), h + 0.5, sz * (z + 0.30)), 0.07, 0.07, 6, false)      # rain pipes
	if hi: for i in 7: var a := Vector3(-x + 1.4 + (rng.randi() % 9) * 2.889 + 1.05, 1.9 + (rng.randi() % 4) * 3.375 + 0.4, z + 0.42); m.paint(Color(0.60, 0.60, 0.57), 0.5, 0.1); m.xf = Transform3D(Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.FORWARD, 0.4), a); m.cyl(Vector3.ZERO, Vector3(0, 0, 0.10), 0.12, 0.42, 12); m.xf = Transform3D.IDENTITY; m.paint(STEEL, 0.6, 0.4).cyl(a, a - Vector3(0, 0, 0.4), 0.02, 0.02, 4, false)      # dishes
	if hi: for i in 5: var p := Vector3(-x + 3.0 + i * 5.0, h, -z + 1.5); m.paint(STEEL, 0.6, 0.5).cyl(p, p + Vector3(0, 2.6, 0), 0.025, 0.02, 5); for k in 5: m.box(p + Vector3(0, 2.5 - k * 0.16, 0), Vector3(1.0 - k * 0.13, 0.018, 0.018))
	roof_clutter(m, w * 0.8, d * 0.3, h, rng); return m.done()

## Industry: 0 warehouse with a saw-tooth roof, 1 factory hall with chimneys, 2 fuel tanks, 3 office with containers.
static func works(sd: int, l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 700 + sd; var x := 10.0; var z := 6.0; var rust := Color(0.34, 0.20, 0.13)
	m.paint(CONC.darkened(0.15), 0.95).box(Vector3(0, 0.05, 0), Vector3(22, 0.24, 14), 0.03)
	if sd == 2:
		for i in 3:
			var c := Vector3(-6.8 + i * 6.8, 0, 1.2); var r := 2.9; var h := 5.4 + (i % 2) * 1.2; m.paint(Color(0.70, 0.69, 0.64) if i != 1 else Color(0.56, 0.60, 0.60), 0.55, 0.25)
			m.cyl(c + Vector3(0, 0.15, 0), c + Vector3(0, h, 0), r, r, 28 if l == 0 else 12); m.cyl(c + Vector3(0, h, 0), c + Vector3(0, h + 0.7, 0), r, 0.3, 28 if l == 0 else 12)
			if l == 0:
				m.paint(rust, 0.8, 0.3); for k in 4: m.cyl(c + Vector3(0, 0.3 + k * h * 0.27, 0), c + Vector3(0, 0.38 + k * h * 0.27, 0), r + 0.03, r + 0.03, 28, false)
				m.paint(STEEL, 0.6, 0.5); for k in 15: m.box(c + Vector3(0, 0.4 + k * h / 15.0, -r - 0.18), Vector3(0.5, 0.04, 0.04)); for s in [-0.27, 0.27]: m.box(c + Vector3(s, h * 0.5, -r - 0.18), Vector3(0.05, h, 0.05))
				for k in 16: var a := TAU * k / 16; var q := c + Vector3(cos(a) * r, h, sin(a) * r); m.cyl(q, q + Vector3(0, 0.9, 0), 0.03, 0.03, 4, false); var b := TAU * (k + 1) / 16; m.cyl(q + Vector3(0, 0.9, 0), c + Vector3(cos(b) * r, h + 0.9, sin(b) * r), 0.03, 0.03, 4, false)
		m.paint(Color(0.62, 0.52, 0.16), 0.6, 0.3); for y in [0.7, 1.1]: m.cyl(Vector3(-9.5, y, -3.6), Vector3(9.5, y, -3.6), 0.14, 0.14, 10)
		for i in 5: m.paint(STEEL, 0.7, 0.4).box(Vector3(-8.6 + i * 4.3, 0.45, -3.6), Vector3(0.2, 0.9, 0.5)); 
		for i in 3: m.paint(Color(0.55, 0.12, 0.08), 0.6, 0.2).cyl(Vector3(-6.8 + i * 6.8, 1.1, -3.6), Vector3(-6.8 + i * 6.8, 1.5, -3.6), 0.3, 0.3, 12)
		m.paint(Color(0.60, 0.54, 0.44), 0.95).box(Vector3(7.6, 1.2, -5.2), Vector3(3.4, 2.2, 2.2), 0.04)
		return m.done()
	var h: float = [6.2, 7.4, 0.0, 6.8][sd]; var c: Color = [Color(0.46, 0.27, 0.20), Color(0.55, 0.52, 0.46), Color.WHITE, Color(0.62, 0.60, 0.55)][sd]; var fl := 2 if sd == 3 else 1
	wall(m, Vector3(-x, 0, -z), Vector3(x, 0, -z), h, 0.4, c, 5, fl, true, rng); wall(m, Vector3(x, 0, z), Vector3(-x, 0, z), h, 0.4, c, 5, fl, false, rng); wall(m, Vector3(x, 0, -z), Vector3(x, 0, z), h, 0.4, c, 2, fl, false, rng); wall(m, Vector3(-x, 0, z), Vector3(-x, 0, -z), h, 0.4, c, 2, fl, false, rng)
	m.paint(CONC.darkened(0.2), 0.95).box(Vector3(0, h - 0.1, 0), Vector3(x * 2, 0.2, z * 2))
	if l == 0: m.paint(c.darkened(0.2), 0.95); for i in 6: for s in [-1.0, 1.0]: m.box(Vector3(-x + i * 4.0, h * 0.5, s * (z + 0.24)), Vector3(0.45, h, 0.2), 0.02)
	if sd == 0:
		for i in 4:                                        # saw-tooth roof with glass to the north
			var q := -x + i * 5.0; m.paint(Color(0.36, 0.36, 0.35), 0.6, 0.35); m.xf = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO)
			m.prism(PackedVector2Array([Vector2(q, h), Vector2(q + 5.0, h), Vector2(q + 0.15, h + 2.3)]), -z, z); m.still(2); m.piv.y = 0.62; m.paint(Color(0.04, 0.05, 0.06), 0.15, 0.1).box(Vector3(0, h + 1.15, q + 0.02), Vector3(z * 1.8, 1.5, 0.12)); m.still()
		m.xf = Transform3D.IDENTITY; m.paint(Color(0.20, 0.28, 0.30), 0.6, 0.3).box(Vector3(-6.0, 1.7, -z - 0.28), Vector3(3.6, 3.4, 0.12), 0.02); if l == 0: for i in 9: m.box(Vector3(-6.0, 0.3 + i * 0.36, -z - 0.36), Vector3(3.6, 0.05, 0.05))
		for i in 5: crate(m, Vector3(4.0 + (i % 3) * 1.2, 0.6 + (i / 3) * 0.95, -6.4), 0.95)
	elif sd == 1:
		for i in 2:
			var q := Vector3(6.0 - i * 3.2, 0, 3.2); m.paint(Color(0.45, 0.24, 0.17), 0.9).cyl(q + Vector3(0, h - 0.5, 0), q + Vector3(0, 15.0 - i * 2.0, 0), 0.85, 0.55, 18)
			for k in 2: m.paint(Color(0.85, 0.83, 0.78) if k else Color(0.6, 0.12, 0.08), 0.8).cyl(q + Vector3(0, 13.2 - i * 2.0 + k * 0.7, 0), q + Vector3(0, 13.9 - i * 2.0 + k * 0.7, 0), 0.66 - k * 0.04, 0.62 - k * 0.04, 18)
		roof_clutter(m, 12.0, 7.0, h, rng); m.paint(rust, 0.7, 0.4); for k in 2: m.cyl(Vector3(-9.0, h + 0.6 + k * 0.5, -2.0), Vector3(5.0, h + 0.6 + k * 0.5, -2.0), 0.2, 0.2, 10)
		m.paint(Color(0.50, 0.48, 0.42), 0.7, 0.2).box(Vector3(-6.4, h + 0.9, 2.0), Vector3(4.2, 1.8, 4.0), 0.05); m.paint(Color(0.16, 0.17, 0.17), 0.7, 0.3).box(Vector3(6.0, 2.1, -z - 0.28), Vector3(4.0, 4.2, 0.12), 0.02)
	else:
		roof_clutter(m, 16.0, 9.0, h, rng); var tones := [Color(0.40, 0.13, 0.08), Color(0.10, 0.22, 0.34), Color(0.22, 0.30, 0.16)]
		for i in 3:
			var q := Vector3(-6.6 + i * 6.4, 1.35, -6.45 if i < 2 else 6.5); m.paint(tones[i], 0.65, 0.3).box(q, Vector3(5.6, 2.4, 1.2), 0.04); if l == 0: for k in 14: m.box(q + Vector3(-2.6 + k * 0.4, 0, -0.62 if i < 2 else 0.62), Vector3(0.12, 2.1, 0.06), 0.01)
	return m.done()

## Burnt-out shell left after a collapse. Size comes from the building it replaces.
## What is left of a house people lived in: ragged walls with window holes, floors that hang out, rooms with their own wallpaper.
static func ruin_home(of: String, l: int) -> ArrayMesh:
	var sd := int(of.right(1)); var flats := of.begins_with("block"); var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = hash(of) + 3
	var lk := block_look(sd) if flats else house_look(sd); var c: Color = lk[0].lerp(Color(0.13, 0.115, 0.10), 0.22); var mt: int = lk[1]; var w := 26.0 if flats else 9.0 + sd % 3 * 1.5; var d := 11.0 if flats else 8.0 + sd % 2 * 1.5; var fl := 3.375 if flats else 3.3; var nf := 3 if flats else (2 if sd % 3 == 0 else 1); var nx := 9 if flats else 3; var nz := 4 if flats else 3; var x := w * 0.5; var z := d * 0.5
	var top := []; var hole := Vector2(rng.randf_range(0.2, 0.8) * nx, rng.randf_range(-0.2, 1.2) * nz)      # where the shell went in: everything is lower there
	for j in nz + 1:
		top.append([]); for i in nx + 1: top[j].append(clampf((Vector2(i, j * float(nx) / nz * 0.5) - Vector2(hole.x, hole.y * float(nx) / nz * 0.5)).length() * (0.85 if flats else 1.1) * fl * 0.55 + rng.randf_range(-1.3, 1.0), 0.5, nf * fl))
	var wallp := [Color(0.42, 0.50, 0.44), Color(0.55, 0.45, 0.30), Color(0.34, 0.44, 0.52), Color(0.52, 0.34, 0.29), Color(0.56, 0.54, 0.46), Color(0.46, 0.40, 0.50)]
	for side in 4:                                         # outer walls, one field with a window at a time
		var n := nx if side < 2 else nz; var ln := (w if side < 2 else d) / n; var sg := -1.0 if side % 2 == 0 else 1.0
		m.xf = Transform3D(Basis.IDENTITY if side < 2 else Basis(Vector3.UP, PI * 0.5), Vector3.ZERO)
		for i in n:
			var h0: float = top[0 if side == 0 else nz][i] if side < 2 else top[nz - i][0 if side == 2 else nx]; var h1: float = top[0 if side == 0 else nz][i + 1] if side < 2 else top[nz - i - 1][0 if side == 2 else nx]
			var cx := (i + 0.5) * ln - (w if side < 2 else d) * 0.5; var pz := sg * (z if side < 2 else x); var hw := 0.72; var pw := ln * 0.5 - hw
			for f in nf:
				var y := f * fl
				for q in 3:                                # left post, the part under and over the window, right post
					var hh := lerpf(h0, h1, [0.15, 0.5, 0.85][q]) + rng.randf_range(-0.35, 0.35) - y; if hh < 0.25: continue
					hh = minf(hh, fl); m.still(mt)
					if q == 1:
						m.paint(c, 0.95).box(Vector3(cx, y + minf(hh, 1.05) * 0.5, pz), Vector3(hw * 2, minf(hh, 1.05), 0.32)); if hh > 2.75: m.box(Vector3(cx, y + (2.6 + hh) * 0.5, pz), Vector3(hw * 2, hh - 2.6, 0.32))
						continue
					m.paint(c.darkened(rng.randf() * 0.22), 0.95).box(Vector3(cx + (q - 1) * (hw + pw * 0.5), y + hh * 0.5, pz), Vector3(pw + 0.01, hh, 0.32), 0.0, Vector2(1.0 if hh >= fl else rng.randf_range(0.35, 0.95), 1.0), Vector2(rng.randf_range(-0.2, 0.2) if hh < fl else 0.0, 0))
				if lerpf(h0, h1, 0.5) > y + 2.8: soot(m, Vector3(cx, y + 1.0, pz + sg * 0.175), hw * 2, c, minf(2.2, lerpf(h0, h1, 0.5) - y - 1.2)) if sg < 0.0 and side < 2 and rng.randf() < 0.6 else null
	m.xf = Transform3D.IDENTITY; m.still(4); m.paint(Color(0.20, 0.185, 0.165), 0.95).box(Vector3(0, 0.06, 0), Vector3(w - 0.3, 0.22, d - 0.3))
	for f in range(1, nf + 1): for j in nz: for i in nx:   # floors that are still up
		var hh: float = minf(minf(top[j][i], top[j + 1][i]), minf(top[j][i + 1], top[j + 1][i + 1])); if hh < f * fl - 0.35: continue
		var gone := rng.randf() < 0.10; if not gone: m.paint(CONC.darkened(0.30 + rng.randf() * 0.15), 0.95).box(Vector3((i + 0.5) / nx * w - x, f * fl - 0.1, (j + 0.5) / nz * d - z), Vector3(w / nx + 0.02, 0.2, d / nz + 0.02))
	m.still(1); var room := 0
	for f in nf:                                           # walls between the rooms, each in its own colour
		for i in range(1, nx): for j in nz:
			if flats and i % 2 == 1 and j != 1: continue
			if not flats and i != 1: continue
			var hh := minf((top[j][i] + top[j + 1][i]) * 0.5 - f * fl + rng.randf_range(-0.3, 0.3), fl - 0.1); if hh < 0.4: continue
			room += 1; m.paint(wallp[(f * 5 + i / 2 + sd) % wallp.size()].darkened(rng.randf() * 0.2), 0.95).box(Vector3(i / float(nx) * w - x, f * fl + hh * 0.5, (j + 0.5) / nz * d - z), Vector3(0.16, hh, d / nz + 0.02), 0.0, Vector2(1.0, 1.0 if hh > fl - 0.2 else rng.randf_range(0.5, 1.0)))
		for i in nx:
			var j := nz / 2; var hh := minf((top[j][i] + top[j][i + 1]) * 0.5 - f * fl + rng.randf_range(-0.3, 0.3), fl - 0.1); if hh < 0.4 or rng.randf() < 0.25: continue
			m.paint(wallp[(f * 5 + i / 2 + sd + 1) % wallp.size()].darkened(rng.randf() * 0.2), 0.95).box(Vector3((i + 0.5) / nx * w - x, f * fl + hh * 0.5, j / float(nz) * d - z), Vector3(w / nx + 0.02, hh, 0.16))
	m.still(0); var hp := Vector2(hole.x / nx * w - x, hole.y / nz * d - z)
	for i in int(w * d * (0.55 if l == 0 else 0.16)):      # rubble, highest where the walls came down
		var a := rng.randf() * TAU; var r := pow(rng.randf(), 0.6); var p := Vector3(hp.x + cos(a) * r * x * 1.1, 0, hp.y + sin(a) * r * z * 1.5) if i % 3 else Vector3(rng.randf_range(-x, x) * 1.08, 0, rng.randf_range(-z, z) * 1.12); var s := rng.randf_range(0.25, 1.35)
		p.y = maxf(0.0, 1.0 - Vector2(p.x - hp.x, p.z - hp.y).length() / (x * 0.7)) * (2.0 if flats else 1.2) * rng.randf_range(0.3, 1.0); m.xf = Transform3D(Basis.from_euler(Vector3(rng.randf() * 0.9, rng.randf() * TAU, rng.randf() * 0.9)), p)
		m.paint([c.darkened(0.35) if mt != 8 else CONC.darkened(0.35), CONC.darkened(0.40), Color(0.24, 0.12, 0.085), Color(0.15, 0.14, 0.13), Color(0.22, 0.16, 0.11)][rng.randi() % 5], 0.95).box(Vector3.ZERO, Vector3(s, s * rng.randf_range(0.15, 0.5), s * rng.randf_range(0.5, 1.2)))
	if not flats: for i in 9: m.xf = Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.6, 0.6), rng.randf() * TAU, 0)), Vector3(rng.randf_range(-x, x) * 0.7, rng.randf_range(0.5, 1.7), rng.randf_range(-z, z) * 0.7)); m.paint(Color(0.10, 0.075, 0.055), 0.95).box(Vector3.ZERO, Vector3(0.16, 0.18, rng.randf_range(2.5, 5.5)))      # burnt rafters
	m.xf = Transform3D.IDENTITY; m.paint(Color(0.24, 0.13, 0.08), 0.7, 0.4)
	for i in (22 if flats else 8) if l == 0 else 0: var p := Vector3(rng.randf_range(-x, x), rng.randi_range(0, nf - 1) * fl * float(flats) + 0.3, rng.randf_range(-z, z)); m.cyl(p, p + Vector3(rng.randf_range(-1, 1), rng.randf_range(0.6, 1.6), rng.randf_range(-1, 1)), 0.022, 0.022, 4, false)
	return m.done()

static func ruin(of: String, l: int) -> ArrayMesh:
	if of.begins_with("block") or of.begins_with("house"): return ruin_home(of, l)
	var w := 10.0; var d := 9.0; var h := 3.0; var c := Color(0.62, 0.49, 0.33)
	if of.begins_with("works"): w = 20.0; d = 12.0; h = 4.0; c = Color(0.36, 0.33, 0.30)
	elif Data.BUILDINGS.has(of): w = Data.BUILDINGS[of].size.x * 0.85; d = Data.BUILDINGS[of].size.y * 0.85; h = 2.2; c = Color(0.4, 0.38, 0.34)
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = hash(of); var x := w * 0.5; var z := d * 0.5
	m.still(1)
	for side in 4:
		var ln := w if side < 2 else d; var n := int(ln / 0.9); var hh := h * rng.randf_range(0.5, 1.0)
		for i in n:
			hh = clampf(hh + rng.randf_range(-0.9, 0.9), 0.3, h)
			var t := (i + 0.5) / n * ln - ln * 0.5
			var p := Vector3(t, hh * 0.5, -z if side == 0 else z) if side < 2 else Vector3(-x if side == 2 else x, hh * 0.5, t)
			m.paint(c.darkened(rng.randf() * 0.35), 0.95).box(p, Vector3(ln / n, hh, 0.35) if side < 2 else Vector3(0.35, hh, ln / n), 0.0, Vector2(0.92, 0.92))
	m.still(0)
	for i in int(w * d * (0.7 if l == 0 else 0.22)):
		var s := rng.randf_range(0.25, 1.3); var p := Vector3(rng.randf_range(-x, x) * 1.08, 0, rng.randf_range(-z, z) * 1.08); p.y = maxf(0.0, 1.3 - p.length() / x) * rng.randf() * 1.4
		m.xf = Transform3D(Basis.from_euler(Vector3(rng.randf() * 0.9, rng.randf() * TAU, rng.randf() * 0.9)), p)
		m.paint([c.darkened(0.2), CONC.darkened(0.3), Color(0.24, 0.17, 0.12), Color(0.13, 0.12, 0.11)][rng.randi() % 4], 0.95).box(Vector3.ZERO, Vector3(s, s * rng.randf_range(0.2, 0.6), s * rng.randf_range(0.5, 1.2)))
	m.xf = Transform3D.IDENTITY; m.paint(STEEL, 0.7, 0.5)
	for i in (10 if l == 0 else 0):
		var p := Vector3(rng.randf_range(-x, x), 0.2, rng.randf_range(-z, z)); m.cyl(p, p + Vector3(rng.randf_range(-1, 1), rng.randf_range(0.8, 2.2), rng.randf_range(-1, 1)), 0.03, 0.03, 5, false)
	return m.done()

## Tuft of grass: crossed cards with painted blades (pictures 4 and 5).
static func grass_clump(cards: int) -> ArrayMesh:
	var ix := PackedInt32Array(); var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array()
	for i in cards:
		var a := TAU * i / cards + 0.3; var s := Vector3(cos(a), 0, sin(a)) * 0.46; var o := Vector3(-s.z, 0, s.x) * -0.10; var h := Vector3(0, 0.50, 0) + Vector3(-s.z, 0, s.x) * 0.95; var q := [[o - s, Vector2(0, 1)], [o + s, Vector2(1, 1)], [o + s + h, Vector2(1, 0)], [o - s + h, Vector2(0, 0)]]
		for k in [0, 1, 2, 0, 2, 3]: ix.append(i * 4 + k)
		for k in 4: v.append(q[k][0]); n.append(Vector3.UP); u.append(q[k][1])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_TEX_UV] = u; arr[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

static func pebble() -> ArrayMesh:
	var m := MeshKit.new(1); m.ball(Vector3(0, 0.05, 0), Vector3(0.17, 0.11, 0.13), 6); var rng := RandomNumberGenerator.new(); rng.seed = 6; var sh := {}
	for i in m.V.size():
		var k := m.V[i].snapped(Vector3(0.01, 0.01, 0.01))
		if not sh.has(k): sh[k] = Vector3(rng.randf_range(0.75, 1.25), rng.randf_range(0.8, 1.2), rng.randf_range(0.75, 1.25))
		m.V[i] *= sh[k]
	for i in range(0, m.V.size(), 3):
		var q := (m.V[i + 2] - m.V[i]).cross(m.V[i + 1] - m.V[i]).normalized(); m.N[i] = q; m.N[i + 1] = q; m.N[i + 2] = q
	return m.done()
