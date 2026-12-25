class_name Models2
## Second set of original models: aircraft, boats, air defence, their buildings, trees and street furniture.
const DARK := Color(0.05, 0.05, 0.05)
static func has(n: String) -> bool: return n in ["boat", "ship", "sam", "airfield", "yard", "rock0", "rock1", "car0", "car1", "car2", "lamp", "wall", "hedgehog", "junk0", "junk1", "junk2", "junk3", "junk4", "junk5", "junk6", "junk7", "junk8"]

static func build(n: String, l: int) -> Dictionary:
	match n:
		"boat": return boat(l)
		"ship": return ship(l)
		"rock0": return {"hull": Models.rock(l)}
		"rock1": return {"hull": Models.rock(l, 4.0)}
		"lamp": return {"hull": lamp(l)}
		"wall": return {"hull": yard_wall(l)}
		"hedgehog": return {"hull": hedgehog(l)}
	if n.begins_with("junk"): return {"hull": junk(int(n.right(1)), l)}
	if n.begins_with("car"): return {"hull": Models.car(l, int(n.right(1)))}
	return {}

static func lamps(m: MeshKit, p: Vector3, r := 0.13) -> void:
	m.paint(Color(0.85, 0.85, 0.75), 0.1, 0.0); m.still(3); for s in [-1.0, 1.0]: m.cyl(Vector3(s * p.x, p.y, p.z), Vector3(s * p.x, p.y, p.z - 0.05), r, r, 12)
	m.still()

static func boat(l: int) -> Dictionary:
	var m := MeshKit.new(l); var c := Color(0.33, 0.37, 0.39)
	hull(m, 9.6, 2.5, 1.35, c, Color(0.30, 0.09, 0.07)); m.paint(Color(0.24, 0.25, 0.25), 0.9).box(Vector3(0, 1.28, 0.7), Vector3(2.1, 0.06, 6.6))
	m.paint(c.lightened(0.08), 0.6, 0.1).box(Vector3(0, 1.95, 0.5), Vector3(1.7, 1.35, 2.6), 0.08, Vector2(0.88, 0.8), Vector2(0, 0.15)); m.paint(Models.GLASS, 0.05, 0.3).box(Vector3(0, 2.2, 0.42), Vector3(1.66, 0.42, 2.5), 0.02, Vector2(0.94, 0.92), Vector2(0, 0.05))
	m.paint(Models.STEEL, 0.6, 0.5).cyl(Vector3(0, 2.6, 1.0), Vector3(0, 4.4, 1.2), 0.07, 0.04, 8); m.box(Vector3(0, 3.7, 1.1), Vector3(1.3, 0.12, 0.18), 0.02); m.cyl(Vector3(0.5, 2.6, 1.2), Vector3(0.55, 4.9, 1.4), 0.015, 0.008, 5)
	m.team().box(Vector3(0, 2.66, 0.55), Vector3(0.9, 0.03, 0.9)); lamps(m, Vector3(0.45, 2.75, -0.5), 0.12)
	if l == 0:
		m.paint(Models.STEEL, 0.6, 0.5)
		for s in [-1.0, 1.0]: for i in 7: m.cyl(Vector3(s * 1.05, 1.3, -1.6 + i * 0.95), Vector3(s * 1.05, 2.0, -1.6 + i * 0.95), 0.018, 0.018, 5); m.cyl(Vector3(s * 1.05, 2.0, -1.6), Vector3(s * 1.05, 2.0, 4.1), 0.018, 0.018, 5)
		Models.crate(m, Vector3(0.5, 1.6, 3.2), 0.6); m.paint(Color(0.75, 0.30, 0.06), 0.7).cyl(Vector3(-0.6, 1.55, 2.6), Vector3(-0.6, 1.55, 3.7), 0.26, 0.26, 12)
	var p := Models.pickup(l); return {"hull": m.done(), "turret": p.turret, "barrel": p.barrel, "tp": Vector3(0, 2.1, -2.0), "bp": p.bp, "muzzle": p.muzzle}

static func hull(m: MeshKit, ln: float, w: float, h: float, c: Color, red: Color) -> void:
	var n := 14 if m.lod == 0 else 8; var prof := func(t: float) -> float: return w * 0.5 * (1.0 - pow(clampf(1.0 - t * 2.2, 0.0, 1.0), 2.2)) * (1.0 - 0.14 * pow(t, 4.0))
	for i in n:
		var t0 := float(i) / n; var t1 := float(i + 1) / n; var z0 := -ln * 0.5 + ln * t0; var z1 := -ln * 0.5 + ln * t1; var a: float = prof.call(t0); var b: float = prof.call(t1); var y0 := h * (1.0 + 0.45 * pow(1.0 - t0, 2.5)); var y1 := h * (1.0 + 0.45 * pow(1.0 - t1, 2.5))
		for s in [-1.0, 1.0]:
			var nn := Vector3(s, -0.15, -(b - a) / (z1 - z0) * 1.0).normalized()
			m.paint(c, 0.55, 0.15).quad(Vector3(s * a, y0, z0), Vector3(s * b, y1, z1), Vector3(s * b * 0.86, 0.12, z1), Vector3(s * a * 0.80, 0.12, z0), nn); m.paint(red, 0.7).quad(Vector3(s * a * 0.80, 0.12, z0), Vector3(s * b * 0.86, 0.12, z1), Vector3(s * b * 0.6, -1.0, z1), Vector3(s * a * 0.5, -1.0, z0), nn)
		m.paint(c.darkened(0.25), 0.9).quad(Vector3(-a, y0 - 0.06, z0), Vector3(-b, y1 - 0.06, z1), Vector3(b, y1 - 0.06, z1), Vector3(a, y0 - 0.06, z0), Vector3.UP)
	var e: float = prof.call(1.0); m.paint(c, 0.6, 0.1).quad(Vector3(-e, h, ln * 0.5), Vector3(e, h, ln * 0.5), Vector3(e * 0.6, -1.0, ln * 0.5), Vector3(-e * 0.6, -1.0, ln * 0.5), Vector3(0, 0, 1))

static func ship(l: int) -> Dictionary:
	var m := MeshKit.new(l); var c := Color(0.40, 0.43, 0.455); var d := c.darkened(0.12)
	hull(m, 34.0, 5.4, 2.2, c, Color(0.30, 0.09, 0.07))
	m.paint(d, 0.6, 0.1).box(Vector3(0, 2.75, 2.5), Vector3(4.2, 1.3, 15.0), 0.1, Vector2(0.92, 0.97)); m.paint(c, 0.6, 0.1).box(Vector3(0, 4.2, -2.2), Vector3(3.8, 1.8, 4.6), 0.1, Vector2(0.86, 0.84), Vector2(0, 0.2)); m.box(Vector3(0, 5.7, -1.9), Vector3(3.4, 1.3, 3.0), 0.08, Vector2(0.9, 0.8), Vector2(0, 0.2))
	m.paint(Models.GLASS, 0.05, 0.3).box(Vector3(0, 5.85, -1.95), Vector3(3.36, 0.42, 2.9), 0.02)
	m.paint(d, 0.6, 0.1).box(Vector3(0, 4.5, 4.6), Vector3(2.5, 2.4, 3.4), 0.12, Vector2(0.75, 0.75), Vector2(0, 0.3)); m.paint(DARK, 0.8).box(Vector3(0, 5.75, 4.9), Vector3(1.6, 0.2, 2.2), 0.04)
	m.paint(Models.STEEL, 0.6, 0.5); Bases.mast(m, Vector3(0, 6.3, -0.8), 5.0); m.paint(c.lightened(0.1), 0.5, 0.2).box(Vector3(0, 9.4, -0.8), Vector3(3.0, 0.5, 0.18), 0.04); m.ball(Vector3(0, 7.1, 0.9), Vector3(0.7, 0.8, 0.7), 14)
	m.paint(Color(0.27, 0.28, 0.28), 0.95).box(Vector3(0, 2.28, 13.2), Vector3(4.2, 0.05, 6.4)); m.paint(Color(0.8, 0.8, 0.78), 0.9)
	for i in (18 if l == 0 else 8): var a := TAU * i / (18.0 if l == 0 else 8.0); m.box(Vector3(cos(a) * 1.6, 2.32, 13.2 + sin(a) * 1.6), Vector3(0.3, 0.02, 0.3))
	for i in 8: m.paint(d.darkened(0.2), 0.6, 0.2).box(Vector3(-0.75 + (i % 2) * 1.5, 2.35, -5.6 - (i / 2) * 0.95), Vector3(1.2, 0.18, 0.75), 0.03)
	m.team().box(Vector3(0, 6.4, -1.8), Vector3(1.7, 0.04, 1.5)); for s in [-1.0, 1.0]: m.box(Vector3(s * 2.02, 3.0, 3.0), Vector3(0.06, 0.6, 3.0))
	lamps(m, Vector3(1.0, 6.6, -3.2), 0.18)
	if l == 0:
		m.paint(Models.STEEL, 0.6, 0.5)
		for s in [-1.0, 1.0]:
			for i in 15: m.cyl(Vector3(s * 2.45, 2.2, -4.0 + i * 1.4), Vector3(s * 2.42, 3.1, -4.0 + i * 1.4), 0.025, 0.025, 5)
			m.cyl(Vector3(s * 2.43, 3.08, -4.0), Vector3(s * 2.3, 3.08, 15.8), 0.025, 0.025, 5); m.cyl(Vector3(s * 2.43, 2.7, -4.0), Vector3(s * 2.3, 2.7, 15.8), 0.02, 0.02, 5); m.paint(Color(0.75, 0.30, 0.06), 0.7); for i in 3: m.cyl(Vector3(s * 1.95, 3.7, 0.9 + i * 1.3), Vector3(s * 1.95, 3.7, 1.8 + i * 1.3), 0.3, 0.3, 12)
			m.paint(Models.STEEL, 0.6, 0.5); m.box(Vector3(s * 1.9, 4.6, 7.2), Vector3(0.6, 1.0, 0.6), 0.08); m.cyl(Vector3(s * 1.9, 4.8, 7.2), Vector3(s * 2.9, 5.1, 7.2), 0.07, 0.06, 8)
		for i in 9: m.paint(Models.GLASS, 0.1, 0.2).box(Vector3(-1.93, 4.3, -3.6 + i * 0.4), Vector3(0.04, 0.25, 0.22)); m.box(Vector3(1.93, 4.3, -3.6 + i * 0.4), Vector3(0.04, 0.25, 0.22))
	var t := MeshKit.new(l); t.paint(c, 0.6, 0.15).cyl(Vector3(0, -0.2, 0), Vector3(0, 0.1, 0), 1.3, 1.3, 22); t.box(Vector3(0, 0.85, 0.2), Vector3(2.4, 1.6, 3.2), 0.14, Vector2(0.62, 0.66), Vector2(0, 0.25)); t.team().box(Vector3(0, 1.67, 0.45), Vector3(0.8, 0.03, 0.9))
	var g := MeshKit.new(l); g.paint(c.darkened(0.1), 0.5, 0.3).box(Vector3(0, 0, 0), Vector3(0.7, 0.6, 0.8), 0.08); g.cyl(Vector3(0, 0, -0.3), Vector3(0, 0, -4.6), 0.17, 0.12, 14); g.cyl(Vector3(0, 0, -0.3), Vector3(0, 0, -1.6), 0.24, 0.22, 14)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 2.75, -11.0), "bp": Vector3(0, 0.8, -1.2), "muzzle": 4.7}

# --- buildings --------------------------------------------------------------------------------------------

static func base(m: MeshKit, n: String, out: Dictionary, l: int) -> void:
	var c := Models.body(); var conc := Models.CONC; var steel := Models.STEEL
	match n:
		"sam":
			for i in 4: m.xf = Transform3D(Basis(Vector3.UP, i * PI * 0.5), Vector3.ZERO); Bases.bags(m, Vector3(-3.0, 0.25, -3.05), Vector3(3.0 if i > 0 else -0.8, 0.25, -3.05), 3)
			m.xf = Transform3D.IDENTITY; m.paint(conc, 0.9).cyl(Vector3(0, 0.2, 0), Vector3(0, 0.75, 0), 1.7, 1.5, 24); Models.crate(m, Vector3(2.2, 0.7, 2.0), 0.9); m.team().box(Vector3(1.9, 0.9, -3.3), Vector3(1.6, 0.4, 0.06)); var a := Machines.aa(l); out["turret"] = a.turret; out["barrel"] = a.barrel; out["tp"] = Vector3(0, 0.75, 0); out["bp"] = a.bp; out["muzzle"] = a.muzzle
		"airfield":
			m.still(5); m.paint(Color(0.30, 0.30, 0.30), 0.95).box(Vector3(-2.2, 0.27, 0), Vector3(33.8, 0.05, 31.0)); m.still(); m.paint(Color(0.78, 0.76, 0.68), 0.9)
			for i in 6:
				var p := Vector3(-13.4 + (i % 3) * 11.2, 0.31, -7.7 + (i / 3) * 15.4)
				for s in [-1.0, 1.0]: m.box(p + Vector3(s * 5.2, 0, 0), Vector3(0.18, 0.01, 14.0)); m.box(p + Vector3(0, 0, s * 7.0), Vector3(10.4, 0.01, 0.18))
				for k in 4: m.box(p + Vector3(0, 0, -5.4 + k * 3.6), Vector3(0.22, 0.01, 2.0))
			for k in 2: m.xf = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(17.9, 0.25 + k * 2.62, 4.6)); Bases.container(m, Vector3.ZERO, [c.darkened(0.1), c][k])
			m.xf = Transform3D(Basis(), Vector3(17.9, 5.5, 5.6)); m.paint(Color(0.42, 0.42, 0.39), 0.7, 0.1).box(Vector3(0, 0.35, 0), Vector3(2.5, 0.7, 2.5), 0.03); m.still(2); m.paint(Color(0.03, 0.045, 0.05), 0.06, 0.2).box(Vector3(0, 1.15, 0), Vector3(2.4, 1.0, 2.4), 0.0, Vector2(1.16, 1.16)); m.still(); m.paint(Color(0.42, 0.42, 0.39), 0.7, 0.1).box(Vector3(0, 1.75, 0), Vector3(3.1, 0.18, 3.1), 0.03)
			for q in 4: for t in 3: var e := Transform3D(Basis(Vector3.UP, q * PI * 0.5), Vector3.ZERO); m.cyl(e * Vector3(-1.2 + t * 1.2, 0.7, -1.22), e * Vector3(-1.39 + t * 1.39, 1.68, -1.41), 0.035, 0.035, 5)
			m.xf = Transform3D.IDENTITY; m.paint(steel, 0.6, 0.5); Bases.mast(m, Vector3(17.9, 7.3, 5.6), 3.5); Bases.windsock(m, Vector3(18.4, 0.25, 0.2)); Bases.hesco(m, Vector3(17.9, 0.25, 15.0), Vector3(17.9, 0.25, 9.6), 1)
			for i in 2: m.paint(Color(0.50, 0.49, 0.44), 0.5, 0.2).lathe(Vector3(17.2 + i * 1.3, 0.95, -14.6), Vector3.BACK, [[0, 0], [0.03, 0.35], [0.14, 0.55], [0.25, 0.6], [3.6, 0.6], [3.72, 0.55], [3.82, 0.35], [3.85, 0]], 18)
			m.team().box(Vector3(17.9, 4.4, 1.56), Vector3(1.2, 0.5, 0.05)); m.still(6); m.paint(Color(0.4, 0.6, 0.9), 0.3); for i in 13: m.box(Vector3(-19.0 + i * 2.8, 0.42, 15.75), Vector3(0.16, 0.2, 0.16)); m.box(Vector3(-19.0 + i * 2.8, 0.42, -15.75), Vector3(0.16, 0.2, 0.16))
			m.still()
		"yard":
			Bases.hall(m, Vector3(-3.4, 0.25, 1.5), 8.4, 9.5, 6.4, c.lerp(Color(0.42, 0.45, 0.48), 0.5), 5.5); m.paint(conc.darkened(0.1), 0.95).box(Vector3(4.6, 0.5, 0), Vector3(5.6, 0.7, 12.6), 0.06)
			m.paint(Color(0.66, 0.45, 0.12), 0.5, 0.3); m.box(Vector3(4.6, 4.6, 1.0), Vector3(0.9, 8.0, 0.9), 0.05); m.box(Vector3(4.6, 8.6, -2.4), Vector3(0.7, 0.7, 11.0), 0.05); m.box(Vector3(4.6, 8.0, 3.0), Vector3(1.4, 1.2, 1.4), 0.06); m.paint(steel, 0.5, 0.5).cyl(Vector3(4.6, 8.3, -6.8), Vector3(4.6, 4.2, -6.8), 0.03, 0.03, 5); Models.crate(m, Vector3(4.6, 3.6, -6.8), 1.2)
			m.xf = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(6.6, 0.85, 2.6)); Bases.container(m, Vector3.ZERO, Color(0.36, 0.13, 0.08)); Bases.container(m, Vector3(-0.1, 2.62, 0.04), Color(0.10, 0.19, 0.28)); m.xf = Transform3D.IDENTITY
			m.team().box(Vector3(-3.4, 5.4, -3.4), Vector3(3.0, 0.55, 0.12))

# --- plants and street furniture ----------------------------------------------------------------------------

## Street clutter: crates and drums, rubble, a market stall, concrete barriers, a sand pile with boards.
static func junk(k: int, l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 70 + k; var wall := Color(0.60, 0.49, 0.35) if Art.biome == "desert" else Color(0.46, 0.43, 0.39)
	match k:
		0:
			for i in 5: m.xf = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.4, 0.4)), Vector3((i % 3) * 1.05 - 1.0, 0.42 + (0.82 if i > 2 else 0.0), rng.randf_range(-0.2, 0.2))); Models.crate(m, Vector3.ZERO, 0.8)
			m.xf = Transform3D.IDENTITY
			for i in 3: var q := Vector3(1.9 + (i % 2) * 0.35, 0, -0.6 + i * 0.7); m.paint([Color(0.12, 0.24, 0.34), Color(0.40, 0.14, 0.07), Color(0.42, 0.36, 0.12)][i], 0.5, 0.25).cyl(q, q + Vector3(0, 0.9, 0), 0.3, 0.3, 14)
		1:
			for i in (46 if l == 0 else 14): var a := rng.randf() * TAU; var r := pow(rng.randf(), 0.7) * 2.0; var s := rng.randf_range(0.18, 0.7); m.xf = Transform3D(Basis.from_euler(Vector3(rng.randf() * 3, rng.randf() * 3, rng.randf() * 3)), Vector3(cos(a) * r, maxf(0.05, 0.75 - r * 0.36), sin(a) * r)); m.paint(wall.darkened(rng.randf() * 0.35) if i % 4 else Color(0.33, 0.17, 0.11), 0.95).box(Vector3.ZERO, Vector3(s, s * 0.45, s * 0.7))
			for i in 4: m.xf = Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.4, 0.4), rng.randf() * 3, rng.randf_range(-0.3, 0.3))), Vector3(rng.randf_range(-0.8, 0.8), 0.65, rng.randf_range(-0.8, 0.8))); m.paint(Models.WOOD, 0.9).box(Vector3.ZERO, Vector3(0.14, 0.06, 2.4))
			m.xf = Transform3D.IDENTITY
		2:
			var cl: Color = Color(0.45, 0.16, 0.10)
			for sx in [-1.4, 1.4]: for z in [-0.9, 0.9]: m.paint(Models.WOOD, 0.9).cyl(Vector3(sx, 0, z), Vector3(sx, 2.3 + (0.35 if z > 0 else 0.0), z), 0.05, 0.05, 6)
			for i in 8: m.paint(cl if i % 2 else Color(0.66, 0.61, 0.50), 0.95).quad(Vector3(-1.6 + i * 0.4, 2.25, -1.25), Vector3(-1.2 + i * 0.4, 2.25, -1.25), Vector3(-1.2 + i * 0.4, 2.72, 1.05), Vector3(-1.6 + i * 0.4, 2.72, 1.05), Vector3.UP); m.quad(Vector3(-1.6 + i * 0.4, 2.23, -1.25), Vector3(-1.2 + i * 0.4, 2.23, -1.25), Vector3(-1.2 + i * 0.4, 2.70, 1.05), Vector3(-1.6 + i * 0.4, 2.70, 1.05), Vector3.DOWN); m.quad(Vector3(-1.6 + i * 0.4, 2.25, -1.25), Vector3(-1.2 + i * 0.4, 2.25, -1.25), Vector3(-1.2 + i * 0.4, 1.95, -1.27), Vector3(-1.6 + i * 0.4, 1.95, -1.27), Vector3(0, 0.2, -1).normalized())
			m.paint(Models.WOOD.lightened(0.1), 0.9).box(Vector3(0, 0.85, -0.5), Vector3(2.7, 0.08, 0.9), 0.01); for sx in [-1.2, 1.2]: m.box(Vector3(sx, 0.42, -0.5), Vector3(0.1, 0.84, 0.8))
			for i in 5: m.paint([Color(0.6, 0.30, 0.05), Color(0.22, 0.33, 0.08), Color(0.50, 0.10, 0.05), Color(0.62, 0.52, 0.12), Color(0.35, 0.22, 0.12)][i], 0.8).box(Vector3(-1.05 + i * 0.52, 0.98, -0.5), Vector3(0.44, 0.2, 0.6), 0.04)
			Models.crate(m, Vector3(1.0, 0.35, 0.5), 0.65)
		3:
			for i in 2: m.xf = Transform3D(Basis(Vector3.UP, 0.12 - i * 0.3), Vector3(-1.2 + i * 2.5, 0, i * 0.25)); m.still(4); m.paint(Models.CONC, 0.9).prism(PackedVector2Array([Vector2(-0.34, 0), Vector2(-0.30, 0.22), Vector2(-0.13, 0.42), Vector2(-0.10, 0.98), Vector2(0.10, 0.98), Vector2(0.13, 0.42), Vector2(0.30, 0.22), Vector2(0.34, 0)]), -1.15, 1.15); m.still()
			m.xf = Transform3D.IDENTITY; for i in 3: m.paint(Models.RUBBER.lightened(0.02), 0.95).cyl(Vector3(0.2, 0.02 + i * 0.23, -1.0), Vector3(0.2, 0.23 + i * 0.23, -1.0), 0.45, 0.45, 16)
		5:                                                     # vegetable garden: beds of dark earth in rows, some planted
			for i in 8:
				var c := Vector3(-1.95 + (i % 4) * 1.30, 0.06, -1.15 + (i / 4) * 2.3); m.still(11); m.paint(Color(0.155, 0.105, 0.065), 0.97).box(c, Vector3(0.95, 0.22, 2.0), 0.05); m.still()
				if Art.winter or i in [2, 5]: continue
				var cb := i in [0, 3, 6]; for j in (10 if l == 0 else 6):
					var u := c + Vector3(-0.22 + (j % 2) * 0.44, 0.14, -0.80 + (j / 2) * (0.40 if l == 0 else 0.7))
					if cb: m.paint(Color(0.17, 0.27, 0.13).lightened(rng.randf() * 0.12), 0.8).ball(u, Vector3(0.17, 0.13, 0.17) * rng.randf_range(0.8, 1.15), 7 if l == 0 else 5)
					else: m.paint(Color(0.24, 0.26, 0.08) if Art.season != "autumn" else Color(0.36, 0.28, 0.10), 0.9).cyl(u, u + Vector3(rng.randf_range(-0.08, 0.08), rng.randf_range(0.35, 0.7), rng.randf_range(-0.08, 0.08)), 0.05, 0.015, 4, false)
		6:                                                     # two metres of picket fence
			var w := Color(0.21, 0.175, 0.145); m.paint(w.darkened(0.15), 0.92); for sx in [-1.0, 1.0]: m.box(Vector3(sx, 0.62, 0), Vector3(0.11, 1.24, 0.11), 0.01)
			for y in [0.35, 0.85]: m.box(Vector3(0, y, 0.03), Vector3(2.0, 0.07, 0.035))
			for i in (9 if l == 0 else 5): if rng.randf() > 0.08: m.paint(w.lightened(rng.randf() * 0.10), 0.92).box(Vector3(-0.86 + i * (0.215 if l == 0 else 0.43), 0.56 + rng.randf_range(-0.04, 0.05), -0.02), Vector3(0.10 if l == 0 else 0.16, 1.02, 0.025), 0.0, Vector2(0.55, 1.0))
		7:                                                     # playground: swing, slide, roundabout
			var red := Color(0.42, 0.10, 0.07); var blu := Color(0.10, 0.22, 0.36)
			for sz in [-1.3, 1.3]: for sx in [-0.55, 0.55]: m.paint(blu, 0.55, 0.3).cyl(Vector3(-2.0 + sx, 0, sz), Vector3(-2.0, 2.3, sz), 0.045, 0.045, 6)
			m.cyl(Vector3(-2.0, 2.3, -1.4), Vector3(-2.0, 2.3, 1.4), 0.045, 0.045, 6); for z in [-0.6, 0.6]: m.paint(Models.STEEL, 0.6, 0.4); for q in [-0.2, 0.2]: m.cyl(Vector3(-2.0, 2.3, z + q), Vector3(-1.9, 0.55, z + q), 0.012, 0.012, 4, false); m.paint(Models.WOOD, 0.9).box(Vector3(-1.9, 0.53, z), Vector3(0.24, 0.04, 0.5))
			m.paint(red, 0.55, 0.25).cyl(Vector3(1.0, 0.32, 1.7), Vector3(1.0, 0.38, 1.7), 1.05, 1.05, 16); m.paint(Models.STEEL, 0.5, 0.5); for i in 6: var a := TAU * i / 6; m.cyl(Vector3(1.0 + cos(a) * 0.9, 0.35, 1.7 + sin(a) * 0.9), Vector3(1.0 + cos(a) * 0.45, 1.05, 1.7 + sin(a) * 0.45), 0.025, 0.025, 5, false)
			m.quad(Vector3(0.5, 1.75, -1.55), Vector3(0.5, 1.75, -1.05), Vector3(3.0, 0.25, -1.05), Vector3(3.0, 0.25, -1.55), Vector3(0.5, 0.86, 0)); m.paint(red, 0.6, 0.2); for z in [-1.58, -1.02]: m.cyl(Vector3(0.5, 1.85, z), Vector3(3.0, 0.35, z), 0.05, 0.05, 5); m.cyl(Vector3(0.2, 0, z), Vector3(0.4, 2.4, z), 0.04, 0.04, 5)
			m.box(Vector3(0.2, 1.72, -1.3), Vector3(0.7, 0.06, 0.6)); for i in 5: m.box(Vector3(-0.15 + i * 0.03, 0.3 + i * 0.3, -1.3), Vector3(0.05, 0.05, 0.5))
		8:                                                     # shed of old boards with a pile of logs
			m.still(7); m.paint(Color(0.24, 0.20, 0.165), 0.92).box(Vector3(0, 1.05, 0), Vector3(2.8, 2.1, 2.2)); m.still(); m.paint(Color(0.13, 0.11, 0.09), 0.92).box(Vector3(0.3, 0.92, -1.12), Vector3(0.95, 1.8, 0.05), 0.01)
			m.paint(Color(0.30, 0.15, 0.10) if Art.season != "winter" else Color(0.22, 0.20, 0.19), 0.75, 0.25).prism(PackedVector2Array([Vector2(-1.5, 2.35), Vector2(1.45, 1.98), Vector2(1.45, 2.05), Vector2(-1.5, 2.43)]), -1.65, 1.65)
			if l == 0: for i in 8: m.box(Vector3(-1.5 + i * 0.43, 2.24, 0), Vector3(0.05, 0.05, 2.7))
			for i in (13 if l == 0 else 6): var y := i / 5; m.paint(Models.WOOD.lightened(rng.randf() * 0.15), 0.9).cyl(Vector3(1.75, 0.14 + y * 0.25, -0.8 + (i % 5) * 0.29 + (y % 2) * 0.14), Vector3(2.65, 0.14 + y * 0.25, -0.8 + (i % 5) * 0.29 + (y % 2) * 0.14), 0.13, 0.13, 7)
			for i in 2: m.paint(Color(0.16, 0.20, 0.22), 0.5, 0.3).cyl(Vector3(-1.75, 0, -0.7 + i * 0.75), Vector3(-1.75, 0.88, -0.7 + i * 0.75), 0.29, 0.29, 12)
		4:
			m.paint((Color(0.60, 0.50, 0.36) if Art.biome == "desert" else Color(0.40, 0.33, 0.24)), 0.98).ball(Vector3(0, -0.1, 0), Vector3(1.7, 1.05, 1.4), 16, true)
			for i in 6: m.paint(Models.WOOD.lightened(0.08 * (i % 3)), 0.9).box(Vector3(2.3, 0.08 + i * 0.09, (i % 2) * 0.1), Vector3(0.7 - 0.05 * (i % 2), 0.07, 2.8))
			for i in 7: m.paint(Color(0.55, 0.53, 0.50), 0.95).box(Vector3(-2.2 + (i % 2) * 0.42, 0.11 + (i / 4) * 0.21, -0.6 + (i % 4) * 0.4), Vector3(0.4, 0.2, 0.36), 0.02)
	return m.done()

static func reed(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 12; var c := Color(0.42, 0.38, 0.20) if Art.season in ["autumn", "winter"] else Color(0.27, 0.32, 0.12)
	for i in (30 if l == 0 else 10):
		var a := rng.randf() * TAU; var o := Vector3(cos(a), 0, sin(a)) * rng.randf() * 0.7; var h := rng.randf_range(1.0, 2.1); var t := o + Vector3(rng.randf_range(-0.4, 0.4), h, rng.randf_range(-0.4, 0.4)); var s := Vector3(-sin(a), 0, cos(a)) * (0.035 if l == 0 else 0.07); m.paint(c.lightened(rng.randf() * 0.15), 0.9); m.tri(o - s, o + s, t, Vector3(0, 0.8, 0.6)); m.tri(o - s, o + s, t, Vector3(0, 0.8, -0.6))
		if i % 4 == 0 and l == 0: m.paint(Color(0.25, 0.15, 0.08), 0.95).cyl(t - Vector3(0, 0.25, 0), t, 0.035, 0.03, 5)
	return m.done()

static func lamp(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); m.paint(Models.STEEL.lightened(0.12), 0.6, 0.4).cyl(Vector3.ZERO, Vector3(0, 7.0, 0), 0.10, 0.06, 8); m.cyl(Vector3(0, 6.9, 0), Vector3(0, 7.4, 1.6), 0.045, 0.04, 6); m.box(Vector3(0, 7.42, 1.95), Vector3(0.30, 0.12, 0.8), 0.04); m.paint(Models.CONC, 0.9).box(Vector3(0, 0.15, 0), Vector3(0.45, 0.4, 0.45), 0.04)
	m.still(6); m.paint(Color(0.85, 0.80, 0.68), 0.3).box(Vector3(0, 7.35, 1.98), Vector3(0.22, 0.03, 0.6)); m.still(); return m.done()

static func yard_wall(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var c := Color(0.62, 0.55, 0.45) if Art.biome == "desert" else Color(0.62, 0.60, 0.55); m.still(1); m.paint(c, 0.95).box(Vector3(0, 0.95, 0), Vector3(2.04, 2.1, 0.26)); m.still(); m.paint(c.darkened(0.12), 0.95).box(Vector3(0, 2.04, 0), Vector3(2.08, 0.12, 0.38), 0.02); m.still(1); m.paint(c.lightened(0.04), 0.95).box(Vector3(-1.0, 1.0, 0), Vector3(0.36, 2.25, 0.38)); m.still(); return m.done()

static func hedgehog(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); m.paint(Color(0.24, 0.13, 0.08), 0.8, 0.3)
	for r in [Vector3(0.95, 0.0, 0.0), Vector3(-0.5, 0.0, 0.85), Vector3(-0.5, 0.0, -0.85)]: m.xf = Transform3D(Basis(Quaternion(Vector3.UP, Vector3(r.x, 0.75, r.z).normalized())), Vector3(0, 0.75, 0)); m.box(Vector3.ZERO, Vector3(0.16, 2.3, 0.05)); m.box(Vector3(0, 0, 0.0), Vector3(0.05, 2.3, 0.2))
	m.xf = Transform3D.IDENTITY; return m.done()
