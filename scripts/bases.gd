class_name Bases
## Player buildings.
static func build(n: String, l: int) -> Dictionary:
	var m := MeshKit.new(l); var c := Models.body(); var conc := Models.CONC; var steel := Models.STEEL
	var s: Vector2 = Data.BUILDINGS[n].size
	if n == "trench": return trench(m, s)
	m.paint(conc, 0.95).box(Vector3(0, 0.08, 0), Vector3(s.x, 0.36, s.y), 0.06)
	if l == 0:
		m.paint(conc.darkened(0.3), 0.95)
		for i in range(1, int(s.x / 3)): m.box(Vector3(-s.x * 0.5 + i * 3.0, 0.262, 0), Vector3(0.05, 0.01, s.y))
	var out := {}
	match n:
		"hq":
			hall(m, Vector3(-2.5, 0.25, 0.8), 10.5, 9.5, 4.4, c)
			m.paint(c, 0.8, 0.1).box(Vector3(5.2, 2.0, 1.5), Vector3(5.2, 3.6, 7.0), 0.08); m.box(Vector3(5.2, 4.9, 2.5), Vector3(4.2, 2.3, 4.2), 0.08)
			m.still(2); m.paint(Models.GLASS, 0.06, 0.3).box(Vector3(5.2, 5.1, 2.5), Vector3(4.3, 0.8, 4.3), 0.03); for i in 3: m.box(Vector3(3.6 + i * 1.6, 1.7, -2.03), Vector3(0.9, 0.8, 0.06)); m.box(Vector3(7.83, 2.3, -0.6 + i * 1.9), Vector3(0.06, 0.8, 1.0))
			m.still(); m.paint(c.darkened(0.2), 0.7, 0.2).box(Vector3(5.2, 3.86, 1.5), Vector3(5.4, 0.16, 7.2), 0.03); m.box(Vector3(5.2, 6.1, 2.5), Vector3(4.5, 0.16, 4.5), 0.03); for i in 2: m.paint(Color(0.58, 0.58, 0.54), 0.6, 0.15).box(Vector3(3.6 + i * 1.4, 4.35, -0.9), Vector3(1.0, 0.75, 0.8), 0.06)
			m.paint(steel, 0.6, 0.5); mast(m, Vector3(7.0, 6.0, 4.0), 6.5)
			m.paint(Color(0.72, 0.72, 0.68), 0.5, 0.1); m.xf = Transform3D(Basis(Vector3.RIGHT, -0.8), Vector3(4.6, 7.0, 2.4)); m.cyl(Vector3.ZERO, Vector3(0, 0.5, 0), 0.3, 1.5, 20); m.cyl(Vector3(0, 0.45, 0), Vector3(0, 1.4, 0), 0.04, 0.04, 6); m.xf = Transform3D.IDENTITY
			m.paint(steel, 0.7, 0.4).cyl(Vector3(4.6, 6.0, 2.4), Vector3(4.6, 7.0, 2.4), 0.16, 0.12, 10)
			bags(m, Vector3(-7.5, 0.25, -5.8), Vector3(-2.0, 0.25, -5.8), 3); bags(m, Vector3(2.5, 0.25, -5.8), Vector3(7.8, 0.25, -5.8), 3)
			m.team().box(Vector3(5.2, 3.0, -2.03), Vector3(2.4, 1.0, 0.06)); m.box(Vector3(-2.5, 3.75, -4.05), Vector3(3.0, 0.5, 0.12))
			for i in 3: Models.crate(m, Vector3(7.2 - i * 1.1, 0.7, -3.4), 1.0)
		"generator":
			m.paint(c, 0.7, 0.2).box(Vector3(-1.2, 1.6, 0), Vector3(5.5, 2.7, 3.4), 0.1); m.paint(steel, 0.6, 0.5)
			for i in (12 if l == 0 else 4): m.box(Vector3(-3.6 + i * (0.42 if l == 0 else 1.3), 1.6, -1.74), Vector3(0.1, 1.9, 0.08), 0.02)
			for x in [-2.6, 0.2]: m.paint(steel, 0.6, 0.5).cyl(Vector3(x, 2.9, 0), Vector3(x, 3.2, 0), 0.95, 0.95, 20); m.paint(Color(0.05, 0.05, 0.05), 0.8).cyl(Vector3(x, 3.2, 0), Vector3(x, 3.22, 0), 0.8, 0.8, 20)
			m.paint(steel, 0.7, 0.5).cyl(Vector3(2.4, 0.3, 1.2), Vector3(2.4, 6.2, 1.2), 0.28, 0.24, 14); m.cyl(Vector3(2.4, 5.9, 1.2), Vector3(2.4, 6.3, 1.2), 0.34, 0.34, 14)
			m.paint(Color(0.70, 0.68, 0.62), 0.5, 0.2).cyl(Vector3(3.6, 1.2, -2.2), Vector3(3.6, 1.2, 1.4), 0.85, 0.85, 18)
			for i in 3: m.paint(Color(0.45, 0.42, 0.36), 0.7, 0.2).box(Vector3(-3.0 + i * 1.7, 1.0, 2.9), Vector3(1.2, 1.5, 0.9), 0.05); m.paint(Color(0.4, 0.2, 0.12), 0.4).cyl(Vector3(-3.0 + i * 1.7, 1.7, 2.9), Vector3(-3.0 + i * 1.7, 2.4, 2.9), 0.09, 0.05, 8)
			m.team().box(Vector3(-1.2, 2.3, -1.79), Vector3(1.6, 0.5, 0.04))
		"depot":
			hall(m, Vector3(-2.6, 0.25, 1.0), 7.5, 8.5, 4.2, c.lerp(Color(0.5, 0.5, 0.5), 0.3))
			m.paint(conc.lightened(0.05), 0.9).box(Vector3(4.2, 0.5, 0.5), Vector3(4.6, 0.6, 8.0), 0.06)
			for i in 9: Models.crate(m, Vector3(3.0 + (i % 3) * 1.25, 1.25 + (0.9 if i > 6 else 0.0), -2.0 + (i / 3) * 1.7), 1.05)
			m.paint(Color(0.66, 0.45, 0.12), 0.5, 0.3)      # gantry crane
			for x in [2.0, 6.4]:
				for z in [-3.6, 4.4]: m.box(Vector3(x, 2.9, z), Vector3(0.28, 5.4, 0.28), 0.04)
				m.box(Vector3(x, 5.6, 0.4), Vector3(0.32, 0.4, 8.6), 0.04)
			m.box(Vector3(4.2, 5.95, 0.8), Vector3(5.0, 0.4, 0.6), 0.04); m.paint(steel, 0.5, 0.6).cyl(Vector3(4.2, 5.7, 0.8), Vector3(4.2, 3.4, 0.8), 0.03, 0.03, 6); m.box(Vector3(4.2, 3.3, 0.8), Vector3(0.3, 0.3, 0.3), 0.05)
			m.team().box(Vector3(-2.6, 3.6, -3.35), Vector3(2.4, 0.45, 0.12))
		"barracks":
			for i in 2: hall(m, Vector3(-3.4 + i * 6.8, 0.25, 0.6), 5.6, 7.0, 2.9, Color(0.42, 0.42, 0.30).lerp(c, 0.4))
			bags(m, Vector3(-6.5, 0.25, -3.7), Vector3(-1.2, 0.25, -3.7), 2); bags(m, Vector3(1.2, 0.25, -3.7), Vector3(6.5, 0.25, -3.7), 2)
			m.team(); for i in 2: m.box(Vector3(-3.4 + i * 6.8, 2.62, -3.0), Vector3(1.5, 0.32, 0.12))
		"factory":
			hall(m, Vector3(-1.8, 0.25, 0.8), 12.5, 11.0, 6.0, c.lerp(Color(0.42, 0.43, 0.44), 0.35), 6.5)
			m.paint(c.darkened(0.1), 0.8, 0.1).box(Vector3(6.6, 1.9, 2.5), Vector3(3.6, 3.4, 6.0), 0.08); m.paint(Models.GLASS, 0.06, 0.3).box(Vector3(6.6, 2.4, -0.52), Vector3(2.4, 0.9, 0.05))
			for z in [1.0, 4.0]: m.paint(steel, 0.7, 0.5).cyl(Vector3(6.6, 3.5, z), Vector3(6.6, 7.6, z), 0.35, 0.3, 14)
			m.team().box(Vector3(-1.8, 5.0, -4.85), Vector3(4.0, 0.6, 0.12)); m.paint(Color(0.75, 0.6, 0.12), 0.7)
			for s2 in [-1.0, 1.0]: m.box(Vector3(-1.8 + s2 * 3.5, 1.4, -5.0), Vector3(0.25, 2.4, 0.25), 0.03)
			for i in 4: m.paint(Color(0.3, 0.12, 0.08), 0.6, 0.2).cyl(Vector3(5.4 + (i % 2) * 0.8, 0.25, -4.6 + (i / 2) * 0.8), Vector3(5.4 + (i % 2) * 0.8, 1.35, -4.6 + (i / 2) * 0.8), 0.36, 0.36, 14)
		"dronepost":
			m.paint(c, 0.8, 0.1).box(Vector3(-1.8, 1.7, 1.2), Vector3(4.6, 3.0, 4.6), 0.08); m.paint(Models.GLASS, 0.06, 0.3).box(Vector3(-1.8, 2.2, -1.13), Vector3(3.4, 0.9, 0.05))
			m.paint(steel, 0.6, 0.5); mast(m, Vector3(-3.0, 3.2, 2.6), 7.0)
			for i in 6:                                    # launch racks with drones ready
				var p := Vector3(1.7 + (i % 2) * 2.0, 1.15, -2.8 + (i / 2) * 2.1)
				m.paint(steel, 0.7, 0.4).box(p - Vector3(0, 0.45, 0), Vector3(1.3, 0.9, 1.3), 0.04); m.paint(Color(0.06, 0.06, 0.07), 0.5, 0.2).box(p + Vector3(0, 0.12, 0), Vector3(0.24, 0.12, 0.5), 0.02)
				for q in 4: m.cyl(p + Vector3((q % 2) * 0.8 - 0.4, 0.18, (q / 2) * 0.8 - 0.4), p + Vector3((q % 2) * 0.8 - 0.4, 0.2, (q / 2) * 0.8 - 0.4), 0.25, 0.25, 12)
			m.team().box(Vector3(-1.8, 1.1, -1.13), Vector3(2.0, 0.5, 0.05))
		"tower":
			m.still(1); m.paint(conc, 0.95).box(Vector3(0, 2.7, 0), Vector3(3.6, 5.0, 3.6), 0.0, Vector2(0.86, 0.86)); m.still(0)
			m.paint(conc.lightened(0.05), 0.9).box(Vector3(0, 5.3, 0), Vector3(4.4, 0.35, 4.4), 0.05); m.paint(Color(0.03, 0.03, 0.03), 0.9)
			for i in 4: m.xf = Transform3D(Basis(Vector3.UP, i * PI * 0.5), Vector3.ZERO); m.box(Vector3(0, 3.6, -1.62), Vector3(1.6, 0.3, 0.1)); bags(m, Vector3(-1.9, 5.45, -1.95), Vector3(1.9, 5.45, -1.95), 2); m.paint(Color(0.03, 0.03, 0.03), 0.9)
			m.xf = Transform3D.IDENTITY; m.team().box(Vector3(0, 4.7, -1.62), Vector3(1.3, 0.4, 0.06))
			var p2 := Models.pickup(l); out["turret"] = p2.turret; out["barrel"] = p2.barrel; out["tp"] = Vector3(0, 6.35, 0); out["bp"] = p2.bp; out["muzzle"] = p2.muzzle
	if n == "bunker": bunker(m)
	Models2.base(m, n, out, l)
	if l == 0: dress(m, s, n)
	out["hull"] = m.done()
	return out

## Revetment of planks and sandbags around a cut in the ground. The cut itself is made in the terrain.
static func trench(m: MeshKit, s: Vector2) -> Dictionary:
	var h := s.x * 0.5; var wood := Color(0.30, 0.22, 0.14); var n := int(s.x / 0.75) if m.lod == 0 else 4; var step := s.x / n
	for z in [-1.0, 1.0]:
		for i in n:
			var x := -h + (i + 0.5) * step
			for k in (3 if m.lod == 0 else 1): m.paint(wood.lightened(0.05 * ((i * 3 + k) % 4)), 0.95).box(Vector3(x, -0.1 - k * 0.36 if m.lod == 0 else -0.45, z * 1.02), Vector3(step * 0.98, 0.33 if m.lod == 0 else 1.05, 0.07), 0.01)
			if i % 2 == 0: m.paint(wood.darkened(0.15), 0.95).box(Vector3(x - step * 0.5, -0.35, z * 0.94), Vector3(0.12, 1.5, 0.12), 0.02)
		bags(m, Vector3(-h, 0.24, z * 1.36), Vector3(h, 0.24, z * 1.36), 2 if z < 0.0 else 1)
		bank(m, -h - 0.5, h + 0.5, z)
	m.paint(wood, 0.95)
	for i in n: m.box(Vector3(-h + (i + 0.5) * step, -0.98, 0), Vector3(step * 0.82, 0.06, 1.7), 0.01)                # duckboards
	if m.lod == 0:
		for k in 3: Models.crate(m, Vector3(h - 0.8 - k * 0.65, -0.68, 0.62), 0.5)
		m.paint(Models.OLIVE, 0.8, 0.1); for k in 2: m.box(Vector3(-h + 1.0, -0.8 + k * 0.28, 0.6), Vector3(0.9, 0.26, 0.45), 0.03)
		m.team().box(Vector3(-h + 0.3, 0.95, 1.42), Vector3(0.05, 0.34, 0.6)); m.paint(wood, 0.9).cyl(Vector3(-h + 0.3, 0.2, 1.75), Vector3(-h + 0.3, 1.3, 1.75), 0.03, 0.03, 6)
	return {"hull": m.done()}

## Thrown-up earth along one side: rough, highest beside the trench and running out flat.
static func bank(m: MeshKit, x0: float, x1: float, side: float) -> void:
	var earth := Color(0.30, 0.25, 0.20) if Art.winter else (Color(0.34, 0.285, 0.21) if Art.biome == "desert" else Color(0.23, 0.18, 0.12)); var rng := RandomNumberGenerator.new(); rng.seed = 5 + int(side)
	var pro := [Vector2(1.05, 0.12), Vector2(1.35, 0.30), Vector2(2.1, 0.34), Vector2(3.1, 0.16), Vector2(4.3, -0.30)]; var n := int((x1 - x0) / 0.7) if m.lod == 0 else 5; var rows := []
	for i in n + 1:
		var row := []; var end := smoothstep(0.0, 0.14, minf(i, n - i) / float(n))
		for q: Vector2 in pro: var j := 0.13 if m.lod == 0 and q.x > 1.2 else 0.0; row.append(Vector3(lerpf(x0, x1, i / float(n)) + rng.randf_range(-j, j), lerpf(-0.35, q.y, end) + rng.randf_range(-j, j) * 0.7, (q.x + rng.randf_range(-j, j)) * side))
		rows.append(row)
	for i in n:
		for k in pro.size() - 1:
			var a: Vector3 = rows[i][k]; var b: Vector3 = rows[i + 1][k]; var c: Vector3 = rows[i + 1][k + 1]; var d: Vector3 = rows[i][k + 1]
			m.paint(earth.darkened(rng.randf() * 0.12), 0.98); m.quad(a, b, c, d, ((b - a).cross(d - a) * -side).normalized())
	for i in (26 if m.lod == 0 else 0): m.paint(earth.darkened(rng.randf() * 0.25), 0.98).ball(Vector3(rng.randf_range(x0 + 1.0, x1 - 1.0), 0.2, rng.randf_range(1.9, 3.3) * side), Vector3(0.1, 0.08, 0.1) * rng.randf_range(0.7, 2.0), 6)

static func bunker(m: MeshKit) -> void:
	var c := Models.CONC; m.still(4)
	m.paint(c, 0.95).box(Vector3(0, 0.75, 0), Vector3(7.4, 1.3, 6.4), 0.12, Vector2(0.96, 0.96)); m.box(Vector3(0, 2.75, 0), Vector3(7.6, 0.9, 6.6), 0.16, Vector2(0.86, 0.84))
	for p in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(0, -1), Vector2(0, 1)]: m.box(Vector3(p.x * 3.1, 1.85, p.y * 2.65), Vector3(1.0, 1.0, 0.9), 0.05)
	m.still(); m.paint(Color(0.02, 0.02, 0.02), 0.95).box(Vector3(0, 1.8, 0), Vector3(6.3, 1.0, 5.3))
	m.paint(Color(0.16, 0.16, 0.15), 0.6, 0.4).box(Vector3(0, 1.1, 3.22), Vector3(1.2, 1.9, 0.12), 0.03)
	for z in [-3.75, 3.75]: bags(m, Vector3(-3.7, 0.1, z), Vector3(-0.9 if z > 0 else 3.7, 0.1, z), 3)
	for x in [-4.15, 4.15]: bags(m, Vector3(x, 0.1, -3.2), Vector3(x, 0.1, 3.2), 3)
	m.paint(Color(0.05, 0.05, 0.05), 0.5, 0.4); for x in [-1.6, 1.6]: m.cyl(Vector3(x, 1.85, -2.4), Vector3(x, 1.85, -3.7), 0.05, 0.04, 8)
	m.team().box(Vector3(0, 2.75, -3.16), Vector3(1.6, 0.42, 0.1))

## Arched steel hall with ribs, end walls and a roller door facing -Z.
static func hall(m: MeshKit, p: Vector3, w: float, d: float, h: float, c: Color, door := 0.0) -> void:
	m.xf = Transform3D(Basis(), p); var n := 14 if m.lod == 0 else 7; var pts := PackedVector2Array()
	for i in n + 1: pts.append(Vector2(-w * 0.5 * cos(PI * i / n), h * pow(sin(PI * i / n), 0.72)))
	var ribs := int(d / 0.55) if m.lod == 0 else 1
	for k in ribs:
		var z0 := -d * 0.5 + d * k / ribs; var z1 := z0 + d / ribs; var zm := (z0 + z1) * 0.5; var f := 1.0 if m.lod > 0 else 0.982
		for i in n:
			var a := pts[i]; var b := pts[i + 1]; var na := Vector3(a.x / w * 2.0, a.y / h + 0.05, 0).normalized(); var nb := Vector3(b.x / w * 2.0, b.y / h + 0.05, 0).normalized()
			m.paint(c.lightened(0.05), 0.55, 0.25)
			var A := Vector3(a.x, a.y, z0); var B := Vector3(b.x, b.y, z0); var Am := Vector3(a.x * f, a.y * f, zm); var Bm := Vector3(b.x * f, b.y * f, zm); var A1 := Vector3(a.x, a.y, z1); var B1 := Vector3(b.x, b.y, z1)
			var t0 := Vector3(0, 0, 0.45); var t1 := Vector3(0, 0, -0.45)
			m.tri3(A, B, Bm, na + t0, nb + t0, nb + t0, m.col); m.tri3(A, Bm, Am, na + t0, nb + t0, na + t0, m.col); m.tri3(Am, Bm, B1, na + t1, nb + t1, nb + t1, m.col); m.tri3(Am, B1, A1, na + t1, nb + t1, na + t1, m.col)
	for s in [-1.0, 1.0]:
		m.paint(c.darkened(0.08), 0.7, 0.15)
		for i in n: m.tri(Vector3(0, 0, s * d * 0.49), Vector3(pts[i].x, pts[i].y, s * d * 0.49), Vector3(pts[i + 1].x, pts[i + 1].y, s * d * 0.49), Vector3(0, 0, s))
	if m.lod == 0:
		var top := h + 0.02
		for k in int(d / 2.6): m.paint(Color(0.34, 0.34, 0.33), 0.6, 0.4).cyl(Vector3(0, top - 0.1, -d * 0.5 + 1.4 + k * 2.6), Vector3(0, top + 0.4, -d * 0.5 + 1.4 + k * 2.6), 0.26, 0.26, 12); m.cyl(Vector3(0, top + 0.4, -d * 0.5 + 1.4 + k * 2.6), Vector3(0, top + 0.58, -d * 0.5 + 1.4 + k * 2.6), 0.40, 0.12, 12)
		for s in [-1.0, 1.0]:
			for k in int(d / 2.2):                           # side windows in frames
				var z := -d * 0.5 + 1.3 + k * 2.2; m.paint(c.darkened(0.25), 0.7, 0.25).box(Vector3(s * w * 0.485, h * 0.33, z), Vector3(0.26, 0.95, 1.25), 0.04); m.still(2); m.paint(Color(0.04, 0.05, 0.06), 0.12, 0.1).box(Vector3(s * w * 0.489, h * 0.33, z), Vector3(0.28, 0.72, 1.02)); m.still()
			m.paint(Color(0.30, 0.28, 0.25), 0.8, 0.2).box(Vector3(s * w * 0.5, 0.18, 0), Vector3(0.35, 0.36, d), 0.05)
			for k in 2: m.paint(c.darkened(0.3), 0.7, 0.3).box(Vector3(s * w * (0.30 + k * 0.09), h * 0.30, -d * 0.5 - 0.02), Vector3(0.07, h * 0.6, 0.12))
			m.still(6); m.paint(Color(0.9, 0.8, 0.6), 0.3).box(Vector3(s * ((door if door > 0.0 else w * 0.42) * 0.5 + 0.12), h * 0.66 + 0.42, -d * 0.5 - 0.28), Vector3(0.3, 0.14, 0.3)); m.still()
		m.still(2); m.paint(Color(0.04, 0.05, 0.06), 0.12, 0.1).box(Vector3(0, h * 0.83, -d * 0.5 - 0.03), Vector3(w * 0.22, h * 0.09, 0.08)); m.still()
	var dw := door if door > 0.0 else w * 0.42; var dh := h * 0.66
	m.paint(Color(0.16, 0.16, 0.15), 0.7, 0.3).box(Vector3(0, dh * 0.5, -d * 0.5), Vector3(dw, dh, 0.12)); m.paint(Color(0.24, 0.24, 0.23), 0.6, 0.35)
	for i in (int(dh / 0.35) if m.lod == 0 else 0): m.box(Vector3(0, 0.2 + i * 0.35, -d * 0.5 - 0.07), Vector3(dw, 0.05, 0.05))
	m.paint(c.lightened(0.1), 0.7, 0.2).box(Vector3(0, dh + 0.12, -d * 0.5 - 0.05), Vector3(dw + 0.5, 0.25, 0.3), 0.03)
	for s in [-1.0, 1.0]: m.box(Vector3(s * (dw * 0.5 + 0.12), dh * 0.5, -d * 0.5 - 0.05), Vector3(0.25, dh, 0.3), 0.03)
	m.xf = Transform3D.IDENTITY

## Hall windows that throw light outside at night, in the same form as Models.panes.
static func panes(n: String) -> Array:
	var o := []
	for h in {"hq": [[-2.5, 0.8, 10.5, 9.5]], "depot": [[-2.6, 1.0, 7.5, 8.5]], "barracks": [[-3.4, 0.6, 5.6, 7.0], [3.4, 0.6, 5.6, 7.0]], "factory": [[-1.8, 0.8, 12.5, 11.0]]}.get(n, []):
		for s in [-1.0, 1.0]: for k in int(h[3] / 2.2): o.append([Vector2(h[0] + s * h[2] * 0.5, h[1] - h[3] * 0.5 + 1.3 + k * 2.2), Vector2(s, 0), 0, 0.5])
	if n == "hq": for i in 3: o.append([Vector2(3.6 + i * 1.6, -2.1), Vector2(0, -1), 0, 0.5]); o.append([Vector2(7.9, -0.6 + i * 1.9), Vector2(1, 0), 0, 0.5])
	if n == "dronepost": o.append([Vector2(-2.6, -1.2), Vector2(0, -1), 0, 0.5]); o.append([Vector2(-1.0, -1.2), Vector2(0, -1), 0, 0.5])
	return o

## Things people leave around a building: oil drums, crates, sandbags, a lamp post, cables, tyres.
static func dress(m: MeshKit, s: Vector2, n: String) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = hash(n) + 3; var hx := s.x * 0.5 - 0.7; var hz := s.y * 0.5 - 0.7; var y := 0.26
	var p := Vector3(hx, y, hz); m.paint(Models.STEEL.lightened(0.1), 0.6, 0.4).cyl(p, p + Vector3(0, 6.2, 0), 0.07, 0.05, 8); m.box(p + Vector3(-0.4, 6.2, 0), Vector3(1.1, 0.12, 0.3), 0.03); m.still(6); m.paint(Color(0.9, 0.82, 0.66), 0.3).box(p + Vector3(-0.55, 6.11, 0), Vector3(0.7, 0.06, 0.24)); m.still()
	if n in ["airfield", "sam", "tower", "yard", "bunker"]: return
	for k in 4:
		var q := Vector3(-hx + 0.2 + (k % 2) * 0.75, y, hz - (k / 2) * 0.75)
		m.paint([Color(0.16, 0.22, 0.13), Color(0.30, 0.11, 0.07), Color(0.13, 0.17, 0.24), Color(0.32, 0.26, 0.10)][rng.randi() % 4], 0.55, 0.25).cyl(q, q + Vector3(0, 0.92, 0), 0.31, 0.31, 14); for r in 3: m.cyl(q + Vector3(0, 0.04 + r * 0.42, 0), q + Vector3(0, 0.09 + r * 0.42, 0), 0.335, 0.335, 14)
	for k in 5: var q := Vector3(hx - 0.2, y + 0.13 + (k % 3) * 0.24, -hz + 0.5 + (k / 3) * 0.95); m.paint(Models.RUBBER.lightened(0.03), 0.95).cyl(q - Vector3(0, 0.11, 0), q + Vector3(0, 0.11, 0), 0.46, 0.46, 16); m.paint(Color(0.02, 0.02, 0.02), 1.0).cyl(q + Vector3(0, 0.10, 0), q + Vector3(0, 0.115, 0), 0.24, 0.24, 12)
	for k in 3: Models.crate(m, Vector3(-hx + 0.3 + k * 0.95, y + 0.42, -hz + 0.2), 0.8)
	m.paint(Models.OLIVE, 0.8, 0.1); for k in 3: m.box(Vector3(-hx + 0.1, y + 0.2 + k * 0.33, -hz + 1.5), Vector3(0.6, 0.3, 1.1), 0.04)
	var c := Vector3(hx - 1.6, y, hz - 0.1); m.paint(Color(0.05, 0.05, 0.05), 0.8)
	for k in 9: m.cyl(c + Vector3(-k * 0.6, 0.03, sin(k * 1.3) * 0.25), c + Vector3(-(k + 1) * 0.6, 0.03, sin((k + 1) * 1.3) * 0.25), 0.03, 0.03, 5, false)

static func bags(m: MeshKit, a: Vector3, b: Vector3, rows: int) -> void:
	var d := b - a; var n := int(d.length() / 0.62); d = d.normalized(); var old := m.xf
	for r in rows:
		for i in n:
			m.xf = old * Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x) + sin(i * 7.3 + r) * 0.08), a + d * (i + 0.5 + 0.5 * (r % 2)) * 0.62 + Vector3(0, 0.15 + r * 0.25, 0))
			m.paint(Color(0.52, 0.44, 0.30).darkened(0.06 * ((i + r) % 3)), 0.98).box(Vector3.ZERO, Vector3(0.64, 0.27, 0.38), 0.09)
	m.xf = old

static func mast(m: MeshKit, p: Vector3, h: float) -> void:
	for i in 3:
		var a := TAU * i / 3; m.cyl(p + Vector3(cos(a), 0, sin(a)) * 0.35, p + Vector3(cos(a) * 0.1, h, sin(a) * 0.1), 0.035, 0.03, 6, false)
	for k in (int(h / 0.7) if m.lod == 0 else 0):
		var f := k * 0.7 / h; var r := lerpf(0.35, 0.1, f)
		for i in 3: m.cyl(p + Vector3(cos(TAU * i / 3) * r, k * 0.7, sin(TAU * i / 3) * r), p + Vector3(cos(TAU * (i + 1) / 3) * r, k * 0.7 + 0.35, sin(TAU * (i + 1) / 3) * r), 0.015, 0.015, 4, false)
	m.cyl(p + Vector3(0, h, 0), p + Vector3(0, h + 1.6, 0), 0.02, 0.01, 5)
