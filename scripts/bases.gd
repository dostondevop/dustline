class_name Bases
## Player buildings.
static func build(n: String, l: int) -> Dictionary:
	if n in Forts.FIELD: return Forts.field(n, l)
	var ct := ""; if n.contains("_") and n.get_slice("_", 0) in Forts.SHARED: ct = n.get_slice("_", 1); n = n.get_slice("_", 0)
	var m := MeshKit.new(l); var c := Models.body(); var conc := Models.CONC; var steel := Models.STEEL
	var s: Vector2 = Data.BUILDINGS[n].size
	if n == "trench": return trench(m, s)
	conc = Color(0.36, 0.345, 0.32) if Art.biome == "desert" else Color(0.30, 0.295, 0.28); m.still(4); m.paint(conc, 0.95).box(Vector3(0, 0.08, 0), Vector3(s.x, 0.36, s.y), 0.06); m.still()
	if l == 0:
		m.paint(conc.darkened(0.45), 0.95)
		for i in range(1, int(s.x / 3)): m.box(Vector3(-s.x * 0.5 + i * 3.0, 0.262, 0), Vector3(0.05, 0.01, s.y))
	var out := {}
	match n:
		"hq":
			hall(m, Vector3(-2.5, 0.25, 0.8), 10.5, 9.5, 4.4, c)
			box_office(m, Vector3(5.2, 0.25, -0.7), c, 3); box_office(m, Vector3(5.2, 0.25, 1.9), c.darkened(0.12), 0); box_office(m, Vector3(5.2, 2.87, -0.7), c.lightened(0.06), 4); box_office(m, Vector3(5.2, 0.25, 4.5), Color(0.33, 0.29, 0.21), 0)
			stairs(m, Vector3(2.0, 0.25, -2.6), Vector3(3.9, 2.87, -2.6)); m.paint(steel, 0.6, 0.5); mast(m, Vector3(7.4, 2.85, 2.2), 8.5); dish(m, Vector3(3.6, 5.45, -0.6), 1.35, 0.7, -0.9); dish(m, Vector3(4.9, 2.85, 4.4), 0.75, 0.9, 0.5)
			net(m, Vector3(5.2, 0.25, 4.6), 6.4, 4.2, 3.9)
			hesco(m, Vector3(-8.3, 0.25, -6.0), Vector3(-1.4, 0.25, -6.0), 1); hesco(m, Vector3(3.0, 0.25, -6.0), Vector3(8.3, 0.25, -6.0), 1); bags(m, Vector3(-1.2, 0.25, -5.8), Vector3(0.2, 0.25, -5.2), 3); bags(m, Vector3(2.9, 0.25, -5.8), Vector3(1.6, 0.25, -5.2), 3)
			m.team().box(Vector3(-2.5, 3.75, -4.05), Vector3(2.2, 0.34, 0.10)); banner(m, Vector3(8.3, 0.25, -4.6), 4.4)
			for i in 3: Models.crate(m, Vector3(7.2 - i * 1.1, 0.7, -3.4), 1.0)
		"generator":
			for k in 2:                                    # two diesel sets in containers
				var z := -1.5 + k * 2.9; container(m, Vector3(-1.4, 0.25, z), c if k == 0 else c.darkened(0.1)); m.paint(Color(0.05, 0.05, 0.05), 0.8).box(Vector3(-3.1, 1.6, z - 1.235), Vector3(1.8, 1.7, 0.05)); m.paint(steel, 0.6, 0.5)
				for i in (11 if l == 0 else 3): m.xf = Transform3D(Basis(Vector3.RIGHT, 0.6), Vector3(-3.1, 0.85 + i * (0.15 if l == 0 else 0.55), z - 1.27)); m.box(Vector3.ZERO, Vector3(1.8, 0.02, 0.12))
				m.xf = Transform3D.IDENTITY; m.paint(Color(0.17, 0.17, 0.16), 0.6, 0.4).cyl(Vector3(-3.0, 2.85, z), Vector3(-3.0, 3.10, z), 0.85, 0.85, 22); m.paint(Color(0.03, 0.03, 0.03), 0.9).cyl(Vector3(-3.0, 3.10, z), Vector3(-3.0, 3.115, z), 0.76, 0.76, 22); m.paint(steel, 0.5, 0.5)
				if l == 0: for i in 5: m.lathe(Vector3(-3.0, 3.13, z), Vector3.UP, [[0.0, 0.15 * (i + 1)], [0.02, 0.15 * (i + 1) + 0.012], [0.0, 0.15 * (i + 1) + 0.024]], 22)
				m.pipe([Vector3(0.6, 2.8, z), Vector3(0.6, 3.9, z), Vector3(0.78, 4.12, z), Vector3(1.05, 4.2, z)], 0.12, 10); m.paint(Color(0.24, 0.13, 0.08), 0.9, 0.2).cyl(Vector3(0.6, 3.05, z), Vector3(0.6, 3.75, z), 0.21, 0.21, 12)
			m.paint(Color(0.50, 0.49, 0.44), 0.5, 0.2).lathe(Vector3(3.6, 1.35, -2.6), Vector3.BACK, [[0.0, 0.0], [0.03, 0.5], [0.16, 0.78], [0.3, 0.85], [3.5, 0.85], [3.64, 0.78], [3.77, 0.5], [3.8, 0.0]], 22); m.paint(steel, 0.7, 0.4); for z in [-1.8, 0.4]: m.box(Vector3(3.6, 0.5, z), Vector3(1.5, 0.6, 0.16), 0.02); m.lathe(Vector3(3.6, 1.35, z), Vector3.BACK, [[-0.05, 0.86], [-0.05, 0.875], [0.05, 0.875], [0.05, 0.86]], 22)
			for i in 3:                                    # transformers with cooling ribs and insulators
				var q := Vector3(2.9 + i * 0.0 - i * 2.0, 0.25, 3.35); m.paint(Color(0.33, 0.35, 0.33), 0.6, 0.3).box(q + Vector3(0, 0.65, 0), Vector3(1.1, 1.2, 0.7), 0.04); if l == 0: for r in 8: m.box(q + Vector3(-0.49 + r * 0.14, 0.62, -0.42), Vector3(0.03, 0.9, 0.16))
				for t in 3: m.paint(Color(0.30, 0.12, 0.07), 0.35).lathe(q + Vector3(-0.32 + t * 0.32, 1.25, 0), Vector3.UP, [[0, 0.05], [0.04, 0.10], [0.09, 0.05], [0.13, 0.095], [0.18, 0.045], [0.22, 0.085], [0.27, 0.04], [0.42, 0.02], [0.43, 0.0]], 10)
			if l == 0: m.paint(Color(0.04, 0.04, 0.04), 0.8); for i in 4: m.pipe([Vector3(-0.1 + i * 0.16, 0.6, 2.6), Vector3(0.0 + i * 0.18, 0.30, 2.85), Vector3(0.4 + i * 0.3, 0.29, 3.0), Vector3(0.7 + i * 0.5, 0.5, 3.1)], 0.035, 5)
			m.team().box(Vector3(0.6, 2.2, -2.76), Vector3(1.1, 0.34, 0.03))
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
			for i in 2: tent(m, Vector3(-3.4 + i * 6.8, 0.25, 0.6), 5.6, 7.0, 3.1, Color(0.225, 0.225, 0.125) if Art.biome != "desert" else Color(0.44, 0.36, 0.23))
			bags(m, Vector3(-6.5, 0.25, -3.8), Vector3(-4.6, 0.25, -3.8), 3); bags(m, Vector3(-2.2, 0.25, -3.8), Vector3(2.2, 0.25, -3.8), 3); bags(m, Vector3(4.6, 0.25, -3.8), Vector3(6.5, 0.25, -3.8), 3); banner(m, Vector3(0, 0.25, -3.2), 3.8)
		"factory":
			hall(m, Vector3(-1.8, 0.25, 0.8), 12.5, 11.0, 6.0, c.lerp(Color(0.42, 0.43, 0.44), 0.35), 6.5)
			for k in 2: m.xf = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(6.75, 0.25 + k * 2.62, 2.8)); container(m, Vector3.ZERO, [c.darkened(0.1), Color(0.30, 0.17, 0.10)][k]); m.xf = Transform3D.IDENTITY
			for z in [1.0, 4.0]: m.paint(Color(0.20, 0.17, 0.15), 0.8, 0.4).lathe(Vector3(6.75, 5.4, z), Vector3.UP, [[0, 0.36], [2.6, 0.30], [2.6, 0.37], [2.75, 0.37], [2.75, 0.24], [2.2, 0.24]], 16); m.lathe(Vector3(6.75, 6.3, z), Vector3.UP, [[0, 0.33], [0, 0.38], [0.1, 0.38], [0.1, 0.33]], 16)
			net(m, Vector3(6.6, 0.25, -2.9), 3.6, 4.0, 3.0); m.paint(Color(0.20, 0.15, 0.10), 0.9).box(Vector3(7.4, 0.95, -2.6), Vector3(0.8, 0.10, 2.4), 0.02); for z in [-3.6, -1.6]: m.box(Vector3(7.4, 0.6, z), Vector3(0.7, 0.7, 0.1)); m.paint(Color(0.36, 0.08, 0.05), 0.5, 0.3).box(Vector3(7.4, 1.18, -3.1), Vector3(0.45, 0.35, 0.7), 0.03)
			m.team().box(Vector3(-1.8, 5.0, -4.85), Vector3(4.0, 0.6, 0.12)); m.paint(Color(0.75, 0.6, 0.12), 0.7)
			for s2 in [-1.0, 1.0]: m.box(Vector3(-1.8 + s2 * 3.5, 1.4, -5.0), Vector3(0.25, 2.4, 0.25), 0.03)
			for i in 4: m.paint(Color(0.3, 0.12, 0.08), 0.6, 0.2).cyl(Vector3(5.4 + (i % 2) * 0.8, 0.25, -4.6 + (i / 2) * 0.8), Vector3(5.4 + (i % 2) * 0.8, 1.35, -4.6 + (i / 2) * 0.8), 0.36, 0.36, 14)
		"dronepost":
			box_office(m, Vector3(-1.75, 0.25, 0.1), c, 3); container(m, Vector3(-1.75, 0.25, 2.75), c.darkened(0.12)); m.paint(steel, 0.6, 0.5); mast(m, Vector3(-3.9, 2.85, 2.8), 7.0); dish(m, Vector3(-1.2, 2.85, 0.2), 0.6, 0.8, 0.8); net(m, Vector3(-2.1, 0.25, -2.7), 5.0, 3.0, 2.7)
			for k in 3: m.paint(steel, 0.6, 0.4).cyl(Vector3(-0.2 + k * 0.5, 2.85, 2.6), Vector3(-0.2 + k * 0.5, 4.9 - k * 0.5, 2.6), 0.03, 0.02, 6)
			for i in 6:                                    # launch racks with drones ready
				var p := Vector3(1.7 + (i % 2) * 2.0, 1.15, -2.8 + (i / 2) * 2.1)
				m.paint(steel, 0.7, 0.4).box(p - Vector3(0, 0.45, 0), Vector3(1.3, 0.9, 1.3), 0.04); m.paint(Color(0.06, 0.06, 0.07), 0.5, 0.2).box(p + Vector3(0, 0.12, 0), Vector3(0.24, 0.12, 0.5), 0.02)
				for q in 4: m.cyl(p + Vector3((q % 2) * 0.8 - 0.4, 0.18, (q / 2) * 0.8 - 0.4), p + Vector3((q % 2) * 0.8 - 0.4, 0.2, (q / 2) * 0.8 - 0.4), 0.25, 0.25, 12)
			m.team().box(Vector3(-4.0, 2.2, -1.16), Vector3(0.9, 0.34, 0.03))
		"tower":
			m.still(1); m.paint(conc, 0.95).box(Vector3(0, 2.7, 0), Vector3(3.6, 5.0, 3.6), 0.0, Vector2(0.86, 0.86)); m.still(0)
			m.paint(conc.lightened(0.05), 0.9).box(Vector3(0, 5.3, 0), Vector3(4.4, 0.35, 4.4), 0.05); m.paint(Color(0.03, 0.03, 0.03), 0.9)
			for i in 4: m.xf = Transform3D(Basis(Vector3.UP, i * PI * 0.5), Vector3.ZERO); m.box(Vector3(0, 3.6, -1.62), Vector3(1.6, 0.3, 0.1)); bags(m, Vector3(-1.9, 5.45, -1.95), Vector3(1.9, 5.45, -1.95), 2); m.paint(Color(0.03, 0.03, 0.03), 0.9)
			m.xf = Transform3D.IDENTITY; m.team().box(Vector3(0, 4.7, -1.62), Vector3(1.3, 0.4, 0.06))
			var p2 := Models.pickup(l); out["turret"] = p2.turret; out["barrel"] = p2.barrel; out["tp"] = Vector3(0, 6.35, 0); out["bp"] = p2.bp; out["muzzle"] = p2.muzzle
	if n == "bunker": bunker(m)
	Models2.base(m, n, out, l)
	if n in Forts.LIST: Forts.special(m, n, out, l)
	if ct != "": Forts.flavour(m, n, ct, s)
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
	m.team().box(Vector3(0, 2.75, -3.16), Vector3(1.2, 0.30, 0.1)); m.paint(Color(0.30, 0.26, 0.18) if Art.biome == "desert" else Color(0.17, 0.155, 0.085), 1.0).box(Vector3(0, 3.32, 0), Vector3(6.1, 0.34, 5.1), 0.1, Vector2(0.84, 0.82)); for z in [-2.55, 2.55]: bags(m, Vector3(-3.1, 3.18, z), Vector3(3.1, 3.18, z), 1)

## Arched steel hall with ribs, end walls and a roller door facing -Z.
static func hall(m: MeshKit, p: Vector3, w: float, d: float, h: float, c: Color, door := 0.0) -> void:
	m.xf = Transform3D(Basis(), p); var n := 14 if m.lod == 0 else 7; var pts := PackedVector2Array()
	for i in n + 1: pts.append(Vector2(-w * 0.5 * cos(PI * i / n), h * pow(sin(PI * i / n), 0.72)))
	var ribs := int(d / (0.55 if m.lod == 0 else 1.05))
	for k in ribs:
		var z0 := -d * 0.5 + d * k / ribs; var z1 := z0 + d / ribs; var zm := (z0 + z1) * 0.5; var f := 0.970 if m.lod > 0 else 0.982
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
	if n == "hq": for i in 3: o.append([Vector2(3.6 + i * 1.6, -2.1), Vector2(0, -1), 0, 0.5])
	if n in ["us_ops", "us_hub", "cn_robotics", "cn_port", "nu_station", "nu_geo", "uz_observatory", "uz_bozor", "medtent"]:      # light all round the hall
		var s: Vector2 = Data.BUILDINGS[n].size * 0.5 - Vector2(1.6, 1.6)
		for k in int(s.x * 2.0 / 2.4): for d in [-1.0, 1.0]: o.append([Vector2(-s.x + 1.2 + k * 2.4, d * s.y), Vector2(0, d), 0, 0.5])
		for k in int(s.y * 2.0 / 2.4): for d in [-1.0, 1.0]: o.append([Vector2(d * s.x, -s.y + 1.2 + k * 2.4), Vector2(d, 0), 0, 0.5])
	if n == "dronepost": o.append([Vector2(-3.3, -1.3), Vector2(0, -1), 0, 0.5]); o.append([Vector2(-1.4, -1.3), Vector2(0, -1), 0, 0.5])
	return o

## Things people leave around a building: oil drums, crates, sandbags, a lamp post, cables, tyres.
static func dress(m: MeshKit, s: Vector2, n: String) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = hash(n) + 3; var hx := s.x * 0.5 - 0.7; var hz := s.y * 0.5 - 0.7; var y := 0.26
	var p := Vector3(hx, y, hz); m.paint(Models.STEEL.lightened(0.1), 0.6, 0.4).cyl(p, p + Vector3(0, 6.2, 0), 0.07, 0.05, 8); m.box(p + Vector3(-0.4, 6.2, 0), Vector3(1.1, 0.12, 0.3), 0.03); m.still(6); m.paint(Color(0.9, 0.82, 0.66), 0.3).box(p + Vector3(-0.55, 6.11, 0), Vector3(0.7, 0.06, 0.24)); m.still()
	if n in ["airfield", "sam", "tower", "yard", "bunker", "us_shield", "cn_dome", "nu_rock", "uz_burj", "uz_bozor"]: return
	for k in 4:
		var q := Vector3(-hx + 0.2 + (k % 2) * 0.75, y, hz - (k / 2) * 0.75)
		m.paint([Color(0.16, 0.22, 0.13), Color(0.30, 0.11, 0.07), Color(0.13, 0.17, 0.24), Color(0.32, 0.26, 0.10)][rng.randi() % 4], 0.55, 0.25).cyl(q, q + Vector3(0, 0.92, 0), 0.31, 0.31, 14); for r in 3: m.cyl(q + Vector3(0, 0.04 + r * 0.42, 0), q + Vector3(0, 0.09 + r * 0.42, 0), 0.335, 0.335, 14)
	for k in 5: var q := Vector3(hx - 0.2, y + 0.13 + (k % 3) * 0.24, -hz + 0.5 + (k / 3) * 0.95); m.paint(Models.RUBBER.lightened(0.03), 0.95).cyl(q - Vector3(0, 0.11, 0), q + Vector3(0, 0.11, 0), 0.46, 0.46, 16); m.paint(Color(0.02, 0.02, 0.02), 1.0).cyl(q + Vector3(0, 0.10, 0), q + Vector3(0, 0.115, 0), 0.24, 0.24, 12)
	for k in 3: Models.crate(m, Vector3(-hx + 0.3 + k * 0.95, y + 0.42, -hz + 0.2), 0.8)
	m.paint(Models.OLIVE, 0.8, 0.1); for k in 3: m.box(Vector3(-hx + 0.1, y + 0.2 + k * 0.33, -hz + 1.5), Vector3(0.6, 0.3, 1.1), 0.04)
	var c := Vector3(hx - 1.6, y, hz - 0.1); m.paint(Color(0.05, 0.05, 0.05), 0.8)
	for k in 9: m.cyl(c + Vector3(-k * 0.6, 0.03, sin(k * 1.3) * 0.25), c + Vector3(-(k + 1) * 0.6, 0.03, sin((k + 1) * 1.3) * 0.25), 0.03, 0.03, 5, false)

static func bags(m: MeshKit, a: Vector3, b: Vector3, rows: int) -> void:
	var d := b - a; var n := int(d.length() / 0.62); d = d.normalized(); var old := m.xf; var sg := 10
	for r in rows:
		for i in n - (r % 2):
			var q := i * 7.3 + r * 3.1 + a.x + a.z; m.xf = old * Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x) + sin(q) * 0.13) * Basis(Vector3.RIGHT, sin(q * 1.7) * 0.06), a + d * (i + 0.5 + 0.5 * (r % 2)) * 0.62 + Vector3(0, 0.12 + r * 0.205 + sin(q * 2.3) * 0.012, sin(q * 3.1) * 0.03))
			m.paint(Color(0.40, 0.335, 0.225).darkened(0.09 * (int(q * 5.0) % 4)).lerp(Color(0.24, 0.25, 0.16), 0.5 * float(int(absf(q) * 3.0) % 5 == 0)), 0.98)
			if m.lod > 0: m.box(Vector3.ZERO, Vector3(0.64, 0.23, 0.38)); continue
			for k in 4:                                     # a filled sack: flat below, round above, pinched at the ends
				for e in sg:
					var p := []; for w in [[k, e], [k, e + 1], [k + 1, e + 1], [k + 1, e]]: p.append(_sack(w[0] / 4.0, TAU * w[1] / sg))
					m.tri3(p[0][0], p[1][0], p[2][0], p[0][1], p[1][1], p[2][1], m.col); m.tri3(p[0][0], p[2][0], p[3][0], p[0][1], p[2][1], p[3][1], m.col)
	m.xf = old
static func _sack(t: float, e: float) -> Array:
	var x := t * 2.0 - 1.0; var f := pow(1.0 - pow(absf(x), 3.2), 0.42); var cy := cos(e); var sy := sin(e); var o := Vector3(x * 0.335, sy * 0.128 * f, signf(cy) * pow(absf(cy), 0.62) * 0.205 * lerpf(0.72, 1.0, f)); return [o, Vector3(x * x * x * 1.2, sy, cy * 0.8).normalized()]

## Shipping container, 6 m long along x, standing on p. Corrugated walls, corner posts, doors at +x.
static func container(m: MeshKit, p: Vector3, c: Color, plain := false) -> void:
	var L := 6.0; var W := 2.44; var H := 2.6; var fr := c.darkened(0.12); var old := m.xf; m.xf = old * Transform3D(Basis(), p); var n := 21 if m.lod == 0 else 9
	m.paint(fr, 0.6, 0.25); for sx in [-1.0, 1.0]: for sz in [-1.0, 1.0]: m.box(Vector3(sx * (L * 0.5 - 0.08), H * 0.5, sz * (W * 0.5 - 0.08)), Vector3(0.16, H, 0.16), 0.01)
	for sz in [-1.0, 1.0]: for y in [0.08, H - 0.06]: m.box(Vector3(0, y, sz * (W * 0.5 - 0.06)), Vector3(L - 0.3, 0.13, 0.12))
	m.paint(c, 0.62, 0.22); m.box(Vector3(0, H - 0.04, 0), Vector3(L - 0.2, 0.05, W - 0.2))
	for sz in [-1.0, 1.0]:
		var w := (L - 0.32) / n
		for i in n:                                          # trapezium corrugation
			var x := -L * 0.5 + 0.16 + i * w; var zo: float = sz * (W * 0.5 - 0.02); var zi: float = sz * (W * 0.5 - 0.065)
			var pr := [Vector2(x, zo), Vector2(x + w * 0.32, zo), Vector2(x + w * 0.5, zi), Vector2(x + w * 0.82, zi), Vector2(x + w, zo)]
			for k in 4: var a: Vector2 = pr[k]; var b: Vector2 = pr[k + 1]; var nn := Vector3(-(b.y - a.y), 0, b.x - a.x).normalized(); m.quad(Vector3(a.x, 0.12, a.y), Vector3(b.x, 0.12, b.y), Vector3(b.x, H - 0.1, b.y), Vector3(a.x, H - 0.1, a.y), nn if nn.z * sz > 0.0 else -nn)
	for sx in [-1.0, 1.0]: m.box(Vector3(sx * (L * 0.5 - 0.06), H * 0.5, 0), Vector3(0.06, H - 0.1, W - 0.3))
	if m.lod == 0 and not plain:
		m.paint(Color(0.36, 0.36, 0.34), 0.5, 0.5); for z in [-0.85, -0.35, 0.35, 0.85]: m.cyl(Vector3(L * 0.5 + 0.02, 0.15, z), Vector3(L * 0.5 + 0.02, H - 0.15, z), 0.02, 0.02, 6); m.box(Vector3(L * 0.5 + 0.045, 1.15, z + 0.12), Vector3(0.03, 0.04, 0.3))
		for i in 6: m.paint(c.darkened(0.1), 0.65, 0.2).box(Vector3(-2.4 + i * 0.95, H - 0.01, 0), Vector3(0.06, 0.03, W - 0.3))
		m.paint(Color(0.21, 0.10, 0.055), 0.95); var rng := RandomNumberGenerator.new(); rng.seed = int(p.x * 91.0 + p.z * 37.0 + p.y * 11.0)
		for i in 7: var h := rng.randf_range(0.05, 0.35); m.box(Vector3(rng.randf_range(-2.7, 2.7), H - 0.12 - h * 0.5, (rng.randi() % 2 * 2 - 1) * (W * 0.5 + 0.001)), Vector3(rng.randf_range(0.02, 0.07), h, 0.012))
	m.xf = old

## Container used as an office: windows and a door on the -z side, a cooler, a lamp.
static func box_office(m: MeshKit, p: Vector3, c: Color, wins: int) -> void:
	container(m, p, c); if wins == 0: return
	var z := p.z - 1.22
	for i in wins:
		var x := p.x - 1.6 + i * 1.6 - (0.8 if wins > 3 else 0.0); if i == wins - 1 and wins == 3: x += 0.35
		m.paint(Color(0.46, 0.46, 0.43), 0.6, 0.2).box(Vector3(x, p.y + 1.55, z), Vector3(1.12, 0.86, 0.10), 0.01); m.still(2); m.paint(Color(0.03, 0.04, 0.05), 0.08, 0.1).box(Vector3(x, p.y + 1.55, z - 0.02), Vector3(0.98, 0.72, 0.09)); m.still(); m.paint(Color(0.46, 0.46, 0.43), 0.6, 0.2).box(Vector3(x, p.y + 1.55, z - 0.06), Vector3(0.04, 0.72, 0.03))
	m.paint(c.darkened(0.35), 0.6, 0.2).box(Vector3(p.x - 2.45, p.y + 1.15, z), Vector3(0.85, 2.0, 0.08), 0.01); m.paint(Color(0.5, 0.5, 0.48), 0.4, 0.5).box(Vector3(p.x - 2.15, p.y + 1.1, z - 0.06), Vector3(0.04, 0.12, 0.05))
	m.paint(Color(0.50, 0.50, 0.46), 0.6, 0.15).box(Vector3(p.x + 2.55, p.y + 1.9, z - 0.17), Vector3(0.7, 0.52, 0.34), 0.03); m.paint(Color(0.06, 0.06, 0.06), 0.8).cyl(Vector3(p.x + 2.55, p.y + 1.9, z - 0.34), Vector3(p.x + 2.55, p.y + 1.9, z - 0.352), 0.19, 0.19, 14)
	m.still(6); m.paint(Color(0.9, 0.82, 0.66), 0.3).box(Vector3(p.x - 2.45, p.y + 2.35, z - 0.10), Vector3(0.26, 0.09, 0.14)); m.still()

static func stairs(m: MeshKit, a: Vector3, b: Vector3) -> void:
	m.paint(Color(0.17, 0.17, 0.165), 0.7, 0.4); var n := 11 if m.lod == 0 else 5; for i in n: m.box(a.lerp(b, (i + 1.0) / n), Vector3(absf(b.x - a.x) / n + 0.06, 0.04, 0.85))
	for z in [-0.42, 0.42]: m.cyl(a + Vector3(0, 0, z), b + Vector3(0, 0, z), 0.05, 0.05, 5); m.cyl(a + Vector3(0, 1.0, z), b + Vector3(0, 1.0, z), 0.025, 0.025, 5); for i in 5: var q := a.lerp(b, i / 4.0) + Vector3(0, 0, z); m.cyl(q, q + Vector3(0, 1.0, 0), 0.02, 0.02, 5)
	m.box(b + Vector3(1.9, 0, 0), Vector3(3.8, 0.06, 1.0)); for i in 5: m.cyl(b + Vector3(i * 0.95, 0, -0.45), b + Vector3(i * 0.95, 1.0, -0.45), 0.02, 0.02, 5)
	m.cyl(b + Vector3(0, 1.0, -0.45), b + Vector3(3.8, 1.0, -0.45), 0.025, 0.025, 5); for i in 3: m.cyl(b + Vector3(i * 1.9, -2.6, -0.45), b + Vector3(i * 1.9, 0, -0.45), 0.045, 0.045, 6)

## Dish on a post: r radius, el how far it looks up, turn around y.
static func dish(m: MeshKit, p: Vector3, r: float, el: float, yaw: float) -> void:
	var old := m.xf; m.paint(Models.STEEL, 0.7, 0.4).cyl(p, p + Vector3(0, r * 0.85, 0), r * 0.10, r * 0.08, 10); m.xf = old * Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, el - PI * 0.5), p + Vector3(0, r * 0.95, 0)); var pr := []; for i in 8: var x := i / 7.0; pr.append([x * x * r * 0.28, maxf(x * r, 0.001)])
	m.paint(Color(0.47, 0.47, 0.43), 0.55, 0.15).lathe(Vector3.ZERO, Vector3.UP, pr, 26); pr.reverse(); var inn := []; for q in pr: inn.append([q[0] + r * 0.02, q[1] * 0.985])
	m.lathe(Vector3.ZERO, Vector3.UP, inn, 26); m.paint(Models.STEEL, 0.6, 0.5); for i in 3: var a := TAU * i / 3; m.cyl(Vector3(cos(a) * r * 0.85, r * 0.2, sin(a) * r * 0.85), Vector3(0, r * 0.75, 0), r * 0.014, r * 0.014, 5)
	m.cyl(Vector3(0, r * 0.62, 0), Vector3(0, r * 0.82, 0), r * 0.07, r * 0.09, 10); m.xf = old

static func _ring(y: float, e: float) -> Array:
	var o := []
	for q in [Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 1), Vector2(-1, 0)]: var bul: float = 1.0 + e * float(q.x == 0 or q.y == 0) * 1.6; o.append(Vector3(q.x * 0.51 * bul, y, q.y * 0.51 * bul))
	return o

## Wire baskets filled with earth, one metre cubes.
static func hesco(m: MeshKit, a: Vector3, b: Vector3, rows: int) -> void:
	var d := b - a; var n := maxi(1, int(d.length() / 1.06)); d = d.normalized(); var old := m.xf; var rng := RandomNumberGenerator.new(); rng.seed = int(a.x * 31.0 + a.z * 7.0)
	for r in rows:
		for i in n:
			m.xf = old * Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x) + rng.randf_range(-0.03, 0.03)), a + d * (i + 0.5) * 1.06 + Vector3(0, r * 1.15, 0)); var cl := Color(0.36, 0.305, 0.215).darkened(rng.randf() * 0.18); m.paint(cl, 0.98)
			var f := 0.0 if m.lod > 0 else 0.055;
			m.loft([_ring(0.0, 0.0), _ring(0.35, f), _ring(0.8, f * 0.8), _ring(1.12, 0.0)], true, false); m.paint(cl.darkened(0.30), 1.0).box(Vector3(0, 1.05, 0), Vector3(0.98, 0.10, 0.98)); if m.lod == 0: m.ball(Vector3(rng.randf_range(-0.1, 0.1), 1.08, 0), Vector3(0.46, 0.13, 0.42), 8, true)
			if m.lod == 0:
				m.paint(Color(0.30, 0.30, 0.29), 0.5, 0.5); for s in [-1.0, 1.0]: for k in 5: m.box(Vector3(-0.42 + k * 0.21, 0.56, s * 0.575), Vector3(0.012, 1.12, 0.012)); m.box(Vector3(0, 0.10 + k * 0.23, s * 0.575), Vector3(1.04, 0.012, 0.012))
	m.xf = old

## Army tent with straight walls, a sagging roof, guy ropes and an open front at -z.
static func tent(m: MeshKit, p: Vector3, w: float, d: float, h: float, c: Color) -> void:
	var old := m.xf; m.xf = old * Transform3D(Basis(), p); var x := w * 0.5; var z := d * 0.5; var wh := h * 0.56; var nz := 12 if m.lod == 0 else 4; var nx := 5 if m.lod == 0 else 2; m.paint(c, 0.95); var pt := func(i: float, k: float, s: float) -> Vector3: var bay := absf(sin(PI * k * 4.0)); var sag := sin(PI * i) * (0.13 + 0.07 * bay); return Vector3(s * lerpf(0.0, x + 0.22, i), lerpf(h, wh - 0.06, i) - sag - bay * 0.035 * (1.0 - i), lerpf(-z - 0.15, z + 0.15, k))
	for s in [-1.0, 1.0]:
		var rings := []
		for k in nz + 1:
			var row := []; for i in nx + 1: row.append(pt.call(float(i) / nx, float(k) / nz, s))
			rings.append(row)
		for k in nz: for i in nx: var a: Vector3 = rings[k][i]; var b: Vector3 = rings[k][i + 1]; var e: Vector3 = rings[k + 1][i + 1]; var g: Vector3 = rings[k + 1][i]; var nn := (b - a).cross(g - a).normalized(); nn = nn if nn.y > 0.0 else -nn; m.paint(c.darkened(0.05 * ((k * 3 + i) % 3)), 0.95); m.quad(a, b, e, g, nn)
		var fr := m.V.size() - nz * nx * 6; m.smooth(fr, 0.6); m.paint(c.darkened(0.12), 0.95); m.box(Vector3(s * x, wh * 0.5, 0), Vector3(0.05, wh, d)); m.box(Vector3(s * (x + 0.20), wh - 0.17, 0), Vector3(0.03, 0.24, d + 0.3))
		if m.lod == 0:
			for k in int(d / 2.2): var wz := -z + 1.3 + k * 2.2; m.paint(c.darkened(0.35), 0.95).box(Vector3(s * (x + 0.02), wh * 0.52, wz), Vector3(0.05, 0.82, 1.1)); m.still(2); m.paint(Color(0.05, 0.05, 0.05), 0.5).box(Vector3(s * (x + 0.03), wh * 0.52, wz), Vector3(0.05, 0.66, 0.92)); m.still(); m.paint(c.lightened(0.04), 0.95).cyl(Vector3(s * (x + 0.06), wh * 0.52 + 0.46, wz - 0.52), Vector3(s * (x + 0.06), wh * 0.52 + 0.46, wz + 0.52), 0.06, 0.06, 7)
			m.paint(Color(0.42, 0.38, 0.28), 0.9); for k in 5: var gz := -z + k * d / 4.0; m.cyl(Vector3(s * (x + 0.2), wh - 0.05, gz), Vector3(s * (x + 0.75), 0.0, gz), 0.014, 0.014, 4, false); m.box(Vector3(s * (x + 0.75), 0.08, gz), Vector3(0.05, 0.22, 0.05))
	for sz in [-1.0, 1.0]:
		m.paint(c.darkened(0.10), 0.95); var g := 1.05 if sz < 0.0 else 0.0
		for s in [-1.0, 1.0]: m.quad(Vector3(s * g, 0, sz * z), Vector3(s * x, 0, sz * z), Vector3(s * x, wh, sz * z), Vector3(s * g, lerpf(h, wh, g / x) - 0.05, sz * z), Vector3(0, 0, sz)); if g > 0.0: m.paint(c.lightened(0.05), 0.95).cyl(Vector3(s * g, 0.05, -z - 0.05), Vector3(s * (g - 0.05), wh + 0.5, -z - 0.05), 0.12, 0.09, 8); m.paint(c.darkened(0.10), 0.95)
	m.paint(Color(0.012, 0.012, 0.011), 1.0).quad(Vector3(-1.05, 0, -z + 0.25), Vector3(1.05, 0, -z + 0.25), Vector3(1.05, h * 0.75, -z + 0.25), Vector3(-1.05, h * 0.75, -z + 0.25), Vector3(0, 0, -1)); m.paint(c.darkened(0.10), 0.95).tri(Vector3(-1.05, h * 0.74, -z), Vector3(1.05, h * 0.74, -z), Vector3(0, h - 0.05, -z), Vector3(0, 0, -1)); m.xf = old

## Camouflage net held up by poles: a drooping sheet with torn-looking scraps.
static func net(m: MeshKit, p: Vector3, w: float, d: float, h: float) -> void:
	var n := 14 if m.lod == 0 else 9; var rng := RandomNumberGenerator.new(); rng.seed = int(w * 100.0 + d * 7.0); var pal: Array = [Color(0.27, 0.26, 0.21), Color(0.45, 0.45, 0.45), Color(0.36, 0.36, 0.35)] if Art.winter else ([Color(0.37, 0.30, 0.19), Color(0.28, 0.225, 0.14), Color(0.46, 0.385, 0.26)] if Art.biome == "desert" else [Color(0.105, 0.125, 0.050), Color(0.17, 0.165, 0.075), Color(0.075, 0.085, 0.040)])
	var f := func(i: int, k: int) -> Vector3: var u := float(i) / n; var v := float(k) / n; var pole := absf(cos(PI * u)) * absf(cos(PI * v)); var mid := sin(PI * u) * sin(PI * v); return p + Vector3((u - 0.5) * w, h - 0.75 * (1.0 - pole) * (1.0 - mid * 0.75) + sin(u * 23.0 + v * 11.0) * 0.04 + sin(v * 31.0 - u * 9.0) * 0.04, (v - 0.5) * d)
	var from := m.V.size()
	for i in n:
		for k in n:
			if m.lod == 0 and rng.randf() < 0.07: continue
			var a: Vector3 = f.call(i, k); var b: Vector3 = f.call(i + 1, k); var c: Vector3 = f.call(i + 1, k + 1); var e: Vector3 = f.call(i, k + 1); m.paint(pal[rng.randi() % 3].darkened(rng.randf() * 0.2), 0.98)
			var nn := (e - a).cross(b - a).normalized(); nn = nn if nn.y > 0 else -nn; m.quad(a, b, c, e, nn); m.quad(a - nn * 0.02, b - nn * 0.02, c - nn * 0.02, e - nn * 0.02, -nn)
			if m.lod == 0 and rng.randf() < 0.55: var q := (a + c) * 0.5; var t := Vector3(rng.randfn(), 0.3, rng.randfn()).normalized() * 0.22; var o := t.cross(Vector3.UP).normalized() * 0.16; m.tri(q - o, q + o, q + t + Vector3(0, 0.05, 0), (nn + t).normalized()); m.tri(q - o, q + o, q + t + Vector3(0, 0.05, 0), -(nn + t).normalized())
	m.smooth(from, 0.5); m.paint(Color(0.22, 0.17, 0.11), 0.9); for i in [0, 1]: for k in [0, 1]: var q: Vector3 = f.call(i * n, k * n); m.cyl(Vector3(q.x, p.y, q.z), q + Vector3(0, 0.12, 0), 0.05, 0.04, 6)

## Small cloth banner in the player's colour on a pole.
static func banner(m: MeshKit, p: Vector3, h: float) -> void:
	m.paint(Models.STEEL.lightened(0.15), 0.6, 0.4).cyl(p, p + Vector3(0, h, 0), 0.04, 0.03, 7); m.team(); var n := 8 if m.lod == 0 else 2
	for i in n: var x0 := i * 1.3 / n; var x1 := (i + 1) * 1.3 / n; var a := Vector3(x0, -x0 * 0.10, sin(x0 * 5.0) * 0.10 * x0); var b := Vector3(x1, -x1 * 0.10, sin(x1 * 5.0) * 0.10 * x1); var t := p + Vector3(0, h - 0.05, 0); for s in [-1.0, 1.0]: m.quad(t + a, t + b, t + b - Vector3(0, 0.75, 0), t + a - Vector3(0, 0.75, 0), Vector3(0, 0, s))

static func windsock(m: MeshKit, p: Vector3) -> void:
	m.paint(Color(0.5, 0.5, 0.48), 0.5, 0.4).cyl(p, p + Vector3(0, 5.2, 0), 0.06, 0.04, 8); for i in 5: m.paint(Color(0.58, 0.15, 0.03) if i % 2 == 0 else Color(0.62, 0.62, 0.58), 0.9).lathe(p + Vector3(0.1 + i * 0.42, 5.05 - i * i * 0.028, 0), Vector3(1, -0.03 - i * 0.056, 0), [[0, 0.30 - i * 0.032], [0.43, 0.268 - i * 0.032], [0.43, 0.25 - i * 0.032], [0, 0.28 - i * 0.032]], 12)

static func mast(m: MeshKit, p: Vector3, h: float) -> void:
	for i in 3:
		var a := TAU * i / 3; m.cyl(p + Vector3(cos(a), 0, sin(a)) * 0.35, p + Vector3(cos(a) * 0.1, h, sin(a) * 0.1), 0.035, 0.03, 6, false)
	for k in (int(h / 0.7) if m.lod == 0 else 0):
		var f := k * 0.7 / h; var r := lerpf(0.35, 0.1, f)
		for i in 3: m.cyl(p + Vector3(cos(TAU * i / 3) * r, k * 0.7, sin(TAU * i / 3) * r), p + Vector3(cos(TAU * (i + 1) / 3) * r, k * 0.7 + 0.35, sin(TAU * (i + 1) / 3) * r), 0.015, 0.015, 4, false)
	m.cyl(p + Vector3(0, h, 0), p + Vector3(0, h + 1.6, 0), 0.02, 0.01, 5)
