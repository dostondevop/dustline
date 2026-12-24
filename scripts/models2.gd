class_name Models2
## Second set of original models: aircraft, boats, air defence, their buildings, trees and street furniture.
const DARK := Color(0.05, 0.05, 0.05)
static func has(n: String) -> bool: return n in ["aa", "heli", "jet", "boat", "ship", "sam", "airfield", "yard", "leaf0", "leaf1", "leaf2", "palm0", "palm1", "rock0", "rock1", "car0", "car1", "car2", "lamp", "reed", "wall", "hedgehog", "junk0", "junk1", "junk2", "junk3", "junk4"]

static func build(n: String, l: int) -> Dictionary:
	match n:
		"aa": return aa(l)
		"heli": return {"hull": heli(l)}
		"jet": return {"hull": jet(l)}
		"boat": return boat(l)
		"ship": return ship(l)
		"palm0": return {"hull": Models.palm(l)}
		"palm1": return {"hull": Models.palm(l, 17, 5.4)}
		"rock0": return {"hull": Models.rock(l)}
		"rock1": return {"hull": Models.rock(l, 4.0)}
		"lamp": return {"hull": lamp(l)}
		"reed": return {"hull": reed(l)}
		"wall": return {"hull": yard_wall(l)}
		"hedgehog": return {"hull": hedgehog(l)}
	if n.begins_with("junk"): return {"hull": junk(int(n.right(1)), l)}
	if n.begins_with("leaf"): return {"hull": leaf(int(n.right(1)), l)}
	if n.begins_with("car"): return {"hull": Models.car(l, int(n.right(1)))}
	return {}

static func lamps(m: MeshKit, p: Vector3, r := 0.13) -> void:
	m.paint(Color(0.85, 0.85, 0.75), 0.1, 0.0); m.still(3); for s in [-1.0, 1.0]: m.cyl(Vector3(s * p.x, p.y, p.z), Vector3(s * p.x, p.y, p.z - 0.05), r, r, 12)
	m.still()

static func aa(l: int) -> Dictionary:
	var c := Models.body(); var m := Models.cam_kit(l)
	for s in [-1.0, 1.0]: for z in [-2.6, -1.2, 1.2, 2.6]: Models.wheel(m, Vector3(s * 1.15, 0.58, z), 0.58, 0.4)
	m.paint(c, 0.7, 0.15).box(Vector3(0, 1.0, 0), Vector3(2.5, 0.7, 7.0), 0.07, Vector2(0.98, 0.96)); m.box(Vector3(0, 1.75, -2.6), Vector3(2.45, 0.95, 1.8), 0.08, Vector2(0.86, 0.78), Vector2(0, 0.12))
	m.paint(Models.GLASS, 0.06, 0.3); m.xf = Transform3D(Basis(Vector3.RIGHT, 0.32), Vector3(0, 1.85, -3.36)); m.box(Vector3.ZERO, Vector3(1.8, 0.5, 0.05), 0.01); m.xf = Transform3D.IDENTITY
	for s in [-1.0, 1.0]: m.box(Vector3(s * 1.13, 1.85, -2.6), Vector3(0.05, 0.42, 0.9), 0.01)
	m.paint(c.darkened(0.08), 0.7, 0.2).box(Vector3(0, 1.6, 0.0), Vector3(2.3, 0.5, 2.6), 0.05)
	if l == 0:
		lamps(m, Vector3(0.95, 1.15, -3.5)); m.paint(Models.STEEL, 0.7, 0.4).box(Vector3(0, 0.75, -3.6), Vector3(2.3, 0.25, 0.2), 0.04); m.cyl(Vector3(-1.0, 1.9, 1.5), Vector3(-1.0, 4.2, 1.7), 0.018, 0.008, 5)
		for s in [-1.0, 1.0]: for i in 3: m.paint(c.darkened(0.12), 0.8, 0.1).box(Vector3(s * 1.27, 1.25, -0.9 + i * 0.95), Vector3(0.12, 0.42, 0.8), 0.03)
	m.team().box(Vector3(0, 1.36, 3.0), Vector3(1.4, 0.03, 0.5))
	var t := Models.cam_kit(l); t.paint(c, 0.72, 0.18).cyl(Vector3(0, 0, 0), Vector3(0, 0.2, 0), 0.85, 0.85, 22); t.box(Vector3(0, 0.65, 0), Vector3(1.0, 0.95, 1.5), 0.08, Vector2(0.85, 0.8))
	t.paint(Models.STEEL, 0.6, 0.4).cyl(Vector3(0, 1.1, 0.5), Vector3(0, 1.75, 0.5), 0.09, 0.07, 10); t.paint(c.lightened(0.05), 0.6, 0.2).box(Vector3(0, 2.0, 0.45), Vector3(1.7, 0.75, 0.16), 0.05); t.paint(Color(0.14, 0.15, 0.15), 0.5, 0.2).box(Vector3(0, 2.0, 0.355), Vector3(1.5, 0.58, 0.03))
	t.team().box(Vector3(0, 0.85, 0.72), Vector3(0.7, 0.3, 0.04))
	var g := Models.cam_kit(l)
	for s in [-1.0, 1.0]:
		g.paint(c, 0.7, 0.2).box(Vector3(s * 0.98, 0.1, -0.15), Vector3(0.82, 0.78, 2.5), 0.05)
		for i in 4:
			var p := Vector3(s * 0.98 + (i % 2) * 0.38 - 0.19, 0.1 + (i / 2) * 0.36 - 0.18, -1.42); g.paint(DARK, 0.8).cyl(p, p + Vector3(0, 0, -0.02), 0.15, 0.15, 12); if l == 0: g.paint(Color(0.75, 0.73, 0.66), 0.5).cyl(p + Vector3(0, 0, -0.02), p + Vector3(0, 0, -0.16), 0.1, 0.02, 10)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.85, 1.3), "bp": Vector3(0, 0.75, -0.1), "muzzle": 1.6}

static func heli(l: int) -> ArrayMesh:
	var m := Models.cam_kit(l); var c := Models.body().darkened(0.12)
	m.paint(c, 0.6, 0.15).prism(PackedVector2Array([Vector2(-4.0, -0.55), Vector2(-4.55, -0.15), Vector2(-3.9, 0.3), Vector2(-2.9, 0.55), Vector2(-1.4, 1.15), Vector2(1.6, 1.25), Vector2(2.6, 0.75), Vector2(2.4, -0.2), Vector2(1.2, -0.75), Vector2(-3.0, -0.85)]), -0.58, 0.58)
	for s in [-1.0, 1.0]:
		m.box(Vector3(s * 0.68, 0.0, -0.4), Vector3(0.35, 1.0, 4.4), 0.12, Vector2(0.7, 0.86)); m.paint(c.darkened(0.12), 0.55, 0.3).cyl(Vector3(s * 0.78, 0.95, -0.9), Vector3(s * 0.70, 0.98, 1.5), 0.38, 0.32, 14); m.paint(DARK, 0.7).cyl(Vector3(s * 0.78, 0.95, -0.92), Vector3(s * 0.78, 0.95, -0.94), 0.3, 0.3, 14)
		m.paint(DARK, 0.6).cyl(Vector3(s * 0.70, 0.98, 1.5), Vector3(s * 0.98, 1.05, 1.9), 0.26, 0.24, 12); m.paint(c, 0.6, 0.15)
		m.box(Vector3(s * 1.55, -0.05, -0.1), Vector3(1.8, 0.1, 0.9), 0.03, Vector2(1, 0.8))            # stub wings with rocket pods
		for k in 2:
			var p := Vector3(s * (1.35 + k * 0.75), -0.38, -0.1); m.paint(Models.OLIVE, 0.6, 0.2).cyl(p + Vector3(0, 0, 0.8), p + Vector3(0, 0, -0.75), 0.23, 0.23, 14); m.paint(DARK, 0.8).cyl(p + Vector3(0, 0, -0.75), p + Vector3(0, 0, -0.77), 0.2, 0.2, 14); m.paint(c, 0.6, 0.15)
		m.paint(Models.RUBBER, 0.9).cyl(Vector3(s * 1.0, -1.35, -1.6), Vector3(s * 1.2, -1.35, -1.6), 0.32, 0.32, 14); m.paint(Models.STEEL, 0.5, 0.5).cyl(Vector3(s * 0.6, -0.5, -1.2), Vector3(s * 1.0, -1.35, -1.6), 0.07, 0.06, 8)
	m.paint(Models.GLASS, 0.04, 0.35).box(Vector3(0, 0.42, -3.2), Vector3(0.95, 0.62, 1.1), 0.1, Vector2(0.6, 0.5), Vector2(0, 0.2)); m.box(Vector3(0, 0.98, -2.05), Vector3(0.98, 0.68, 1.15), 0.1, Vector2(0.62, 0.55), Vector2(0, 0.2))
	m.paint(c, 0.6, 0.15).cyl(Vector3(0, 0.6, 2.2), Vector3(0, 0.85, 7.4), 0.48, 0.16, 14); m.box(Vector3(0, 1.75, 7.5), Vector3(0.12, 2.0, 0.9), 0.03, Vector2(1, 0.6), Vector2(0, 0.45)); m.box(Vector3(0, 0.95, 6.7), Vector3(2.6, 0.07, 0.55), 0.02)
	m.team().box(Vector3(0, 1.62, 7.45), Vector3(0.15, 0.5, 0.62)); for s in [-1.0, 1.0]: m.box(Vector3(s * 0.87, 0.05, 0.9), Vector3(0.03, 0.42, 0.6))
	m.paint(Models.STEEL, 0.45, 0.6).cyl(Vector3(0, -0.75, -3.3), Vector3(0, -0.98, -3.3), 0.2, 0.16, 12); m.cyl(Vector3(0, -0.98, -3.2), Vector3(0, -0.98, -4.9), 0.05, 0.04, 8); m.ball(Vector3(0, -0.35, -4.45), Vector3(0.26, 0.26, 0.26), 12)
	m.cyl(Vector3(0, 1.2, 0.0), Vector3(0, 1.85, 0.0), 0.14, 0.11, 12); lamps(m, Vector3(0.0, -0.62, -4.1), 0.12)
	m.turn(8, Vector3(0, 1.85, 0)); m.paint(Color(0.07, 0.07, 0.07), 0.7).cyl(Vector3(0, 1.75, 0), Vector3(0, 1.98, 0), 0.3, 0.26, 12)
	for i in 5: m.xf = Transform3D(Basis(Vector3.UP, TAU * i / 5), Vector3(0, 1.88, 0)); m.box(Vector3(0, 0, -3.1), Vector3(0.34, 0.03, 5.8), 0.0, Vector2(1, 1)); m.box(Vector3(0, 0.0, -0.5), Vector3(0.14, 0.09, 0.8))
	m.xf = Transform3D.IDENTITY; m.turn(1, Vector3(0.22, 2.35, 7.75))
	for i in 3: m.xf = Transform3D(Basis(Vector3.RIGHT, TAU * i / 3), Vector3(0.22, 2.35, 7.75)); m.box(Vector3(0, 0.6, 0), Vector3(0.03, 1.2, 0.18))
	m.xf = Transform3D.IDENTITY; m.still(); return m.done()

static func jet(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var c := Color(0.36, 0.385, 0.40); var c2 := c.darkened(0.13)
	m.paint(c, 0.5, 0.15).cyl(Vector3(0, 0.25, -2.6), Vector3(0, 0.0, -7.4), 0.72, 0.05, 18); m.cyl(Vector3(0, 0.25, -2.6), Vector3(0, 0.2, 3.5), 0.72, 0.62, 18)
	for s in [-1.0, 1.0]:
		m.box(Vector3(s * 0.95, 0.0, 0.6), Vector3(1.0, 0.95, 6.4), 0.12, Vector2(0.8, 0.94)); m.paint(DARK, 0.8).box(Vector3(s * 0.97, 0.0, -2.62), Vector3(0.78, 0.7, 0.05)); m.paint(Models.STEEL, 0.45, 0.6).cyl(Vector3(s * 0.62, 0.1, 3.6), Vector3(s * 0.62, 0.1, 4.9), 0.55, 0.42, 16); m.paint(Color(0.35, 0.14, 0.05), 0.6).cyl(Vector3(s * 0.62, 0.1, 4.9), Vector3(s * 0.62, 0.1, 4.91), 0.36, 0.36, 16)
		m.paint(c, 0.5, 0.15)
		for e in [[Vector3(1.2, 0.12, -1.6), Vector3(5.4, 0.05, 2.4), Vector3(5.4, 0.05, 3.3), Vector3(1.2, 0.12, 3.5)], [Vector3(1.0, 0.1, 3.4), Vector3(3.1, 0.05, 5.2), Vector3(3.1, 0.05, 6.0), Vector3(1.0, 0.1, 5.4)], [Vector3(0.6, 0.35, -5.0), Vector3(1.3, 0.22, -2.4), Vector3(1.3, 0.2, -1.4), Vector3(0.6, 0.35, -2.0)]]:
			var q: Array = e.map(func(v): return Vector3(v.x * s, v.y, v.z)); m.quad(q[0] + Vector3(0, 0.05, 0), q[1] + Vector3(0, 0.02, 0), q[2] + Vector3(0, 0.02, 0), q[3] + Vector3(0, 0.05, 0), Vector3.UP); m.quad(q[0] - Vector3(0, 0.05, 0), q[1] - Vector3(0, 0.02, 0), q[2] - Vector3(0, 0.02, 0), q[3] - Vector3(0, 0.05, 0), Vector3.DOWN); m.quad(q[0] + Vector3(0, 0.05, 0), q[1] + Vector3(0, 0.02, 0), q[1] - Vector3(0, 0.02, 0), q[0] - Vector3(0, 0.05, 0), Vector3(s * 0.5, 0, -1).normalized())
		m.paint(c2, 0.5, 0.15).box(Vector3(s * 1.15, 1.35, 4.0), Vector3(0.1, 2.1, 1.9), 0.0, Vector2(1, 0.5), Vector2(s * 0.45, 0.6)); m.team().box(Vector3(s * 1.42, 1.95, 4.35), Vector3(0.12, 0.4, 0.9)); m.box(Vector3(s * 3.9, 0.17, 2.4), Vector3(0.8, 0.02, 0.9))
		for k in 2:
			var p := Vector3(s * (2.3 + k * 1.3), -0.38, 1.2 + k * 0.7); m.paint(Color(0.72, 0.72, 0.70), 0.5, 0.1).cyl(p + Vector3(0, 0, 1.2), p + Vector3(0, 0, -1.3), 0.1, 0.1, 10); m.cyl(p + Vector3(0, 0, -1.3), p + Vector3(0, 0, -1.65), 0.1, 0.01, 10); m.paint(c2, 0.5, 0.2).box(p + Vector3(0, 0.24, 0.1), Vector3(0.08, 0.4, 0.9))
		m.paint(Models.RUBBER, 0.9).cyl(Vector3(s * 1.0, -0.95, 1.4), Vector3(s * 1.25, -0.95, 1.4), 0.34, 0.34, 12); m.paint(Models.STEEL, 0.5, 0.5).cyl(Vector3(s * 1.0, -0.4, 1.4), Vector3(s * 1.05, -0.95, 1.4), 0.07, 0.07, 8)
	m.paint(Models.RUBBER, 0.9).cyl(Vector3(-0.1, -1.0, -4.2), Vector3(0.1, -1.0, -4.2), 0.27, 0.27, 12); m.paint(Models.STEEL, 0.5, 0.5).cyl(Vector3(0, -0.2, -4.0), Vector3(0, -1.0, -4.2), 0.06, 0.06, 8)
	m.paint(Models.GLASS, 0.03, 0.4).ball(Vector3(0, 0.62, -3.9), Vector3(0.42, 0.58, 1.35), 14); m.paint(c2, 0.5, 0.15).box(Vector3(0, 0.82, -0.6), Vector3(0.6, 0.4, 4.4), 0.12, Vector2(0.5, 0.9)); lamps(m, Vector3(0.0, -0.75, -4.0), 0.1)
	return m.done()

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
			m.xf = Transform3D.IDENTITY; m.paint(conc, 0.9).cyl(Vector3(0, 0.2, 0), Vector3(0, 0.75, 0), 1.7, 1.5, 24); Models.crate(m, Vector3(2.2, 0.7, 2.0), 0.9); m.team().box(Vector3(1.9, 0.9, -3.3), Vector3(1.6, 0.4, 0.06)); var a := aa(l); out["turret"] = a.turret; out["barrel"] = a.barrel; out["tp"] = Vector3(0, 0.75, 0); out["bp"] = a.bp; out["muzzle"] = a.muzzle
		"airfield":
			m.still(5); m.paint(Color(0.30, 0.30, 0.30), 0.95).box(Vector3(-0.8, 0.27, 0), Vector3(23.4, 0.05, 15.2)); m.still(); m.paint(Color(0.78, 0.76, 0.68), 0.9)
			for i in 6:
				var p := Vector3(-8.5 + (i % 3) * 8.0, 0.31, 3.0 - (i / 3) * 8.0)
				for s in [-1.0, 1.0]: m.box(p + Vector3(s * 3.4, 0, 0), Vector3(0.18, 0.01, 6.6)); m.box(p + Vector3(0, 0, s * 3.3), Vector3(6.8, 0.01, 0.18))
				m.box(p, Vector3(0.25, 0.01, 2.4))
			m.paint(c, 0.8, 0.1).box(Vector3(12.0, 2.4, 5.4), Vector3(1.9, 4.4, 4.6), 0.08); m.box(Vector3(11.9, 5.6, 5.6), Vector3(2.4, 1.6, 2.6), 0.08, Vector2(1.12, 1.12)); m.paint(Models.GLASS, 0.05, 0.3).box(Vector3(11.9, 5.75, 5.6), Vector3(2.62, 0.85, 2.82), 0.02, Vector2(1.06, 1.06)); m.paint(steel, 0.6, 0.5); Bases.mast(m, Vector3(11.9, 6.4, 6.2), 3.5)
			for i in 3: m.paint(Color(0.66, 0.65, 0.60), 0.5, 0.2).cyl(Vector3(11.4, 1.0, -6.4 + i * 2.1), Vector3(12.8, 1.0, -6.4 + i * 2.1), 0.75, 0.75, 16)
			m.team().box(Vector3(12.0, 3.4, 3.07), Vector3(1.4, 0.7, 0.05)); m.still(6); m.paint(Color(0.4, 0.6, 0.9), 0.3); for i in 9: m.box(Vector3(-12.3 + i * 2.8, 0.42, 7.75), Vector3(0.16, 0.2, 0.16)); m.box(Vector3(-12.3 + i * 2.8, 0.42, -7.75), Vector3(0.16, 0.2, 0.16))
			m.still()
		"yard":
			Bases.hall(m, Vector3(-3.4, 0.25, 1.5), 8.4, 9.5, 6.4, c.lerp(Color(0.42, 0.45, 0.48), 0.5), 5.5); m.paint(conc.darkened(0.1), 0.95).box(Vector3(4.6, 0.5, 0), Vector3(5.6, 0.7, 12.6), 0.06)
			m.paint(Color(0.66, 0.45, 0.12), 0.5, 0.3); m.box(Vector3(4.6, 4.6, 1.0), Vector3(0.9, 8.0, 0.9), 0.05); m.box(Vector3(4.6, 8.6, -2.4), Vector3(0.7, 0.7, 11.0), 0.05); m.box(Vector3(4.6, 8.0, 3.0), Vector3(1.4, 1.2, 1.4), 0.06); m.paint(steel, 0.5, 0.5).cyl(Vector3(4.6, 8.3, -6.8), Vector3(4.6, 4.2, -6.8), 0.03, 0.03, 5); Models.crate(m, Vector3(4.6, 3.6, -6.8), 1.2)
			m.paint(Color(0.5, 0.16, 0.10), 0.6, 0.2); for i in 3: m.box(Vector3(6.2, 1.5, -4.0 + i * 3.0), Vector3(1.5, 1.4, 2.6), 0.04); m.paint([Color(0.16, 0.28, 0.40), Color(0.55, 0.42, 0.14), Color(0.3, 0.34, 0.3)][i], 0.6, 0.2)
			m.team().box(Vector3(-3.4, 5.4, -3.4), Vector3(3.0, 0.55, 0.12))

# --- plants and street furniture ----------------------------------------------------------------------------

## Broadleaf tree. Leaves are small faces with round shading, so the crown looks soft. Colour and amount follow the season.
static func leaf(k: int, l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 40 + k; var h: float = [7.5, 9.5, 6.2][k]; var r: float = [2.9, 2.6, 2.9][k]; var bark := Color(0.20, 0.155, 0.115) if k != 1 else Color(0.50, 0.48, 0.44); var ends: Array[Vector3] = []
	m.paint(bark, 0.95).cyl(Vector3.ZERO, Vector3(0.1, h * 0.45, 0.05), 0.24, 0.15, 8, false)
	var bare := Art.season == "winter"
	for i in 9:
		var a := TAU * i / 9.0 * 2.4 + rng.randf(); var y := h * rng.randf_range(0.30, 0.55); var e := Vector3(cos(a) * r * rng.randf_range(0.45, 0.75), h * rng.randf_range(0.6, 0.92), sin(a) * r * rng.randf_range(0.45, 0.75)); var b := Vector3(0.08, y, 0.04); m.cyl(b, e, 0.085, 0.03, 5, false); ends.append(e)
		if l == 0 or bare: for q in (5 if l == 0 else 2): var f := b.lerp(e, rng.randf_range(0.4, 0.95)); m.cyl(f, f + Vector3(rng.randf_range(-1, 1), rng.randf_range(0.3, 1.2), rng.randf_range(-1, 1)), 0.03, 0.008, 3, false)
	if bare: return m.done()
	var pal: Array = {"spring": [Color(0.23, 0.36, 0.08), Color(0.36, 0.48, 0.14)], "summer": [Color(0.10, 0.20, 0.045), Color(0.20, 0.30, 0.075)], "autumn": [[Color(0.52, 0.24, 0.04), Color(0.66, 0.42, 0.08)], [Color(0.62, 0.46, 0.08), Color(0.70, 0.56, 0.16)], [Color(0.40, 0.12, 0.05), Color(0.58, 0.26, 0.06)]][k]}[Art.season]
	m.turn(7, Vector3.ZERO); var mid := Vector3(0, h * 0.72, 0); ends.append(Vector3(0, h * 0.95, 0)); ends.append(Vector3(0, h * 0.7, 0)); var sz := 0.42 if l == 0 else 1.25
	for e in ends:
		for i in (78 if l == 0 else 9):
			var d := Vector3(rng.randfn(), rng.randfn() * 0.8, rng.randfn()).normalized() * pow(rng.randf(), 0.4) * r * 0.52; var p := e + d; var n := ((p - mid) * Vector3(1, 1.2, 1)).normalized().lerp(d.normalized(), 0.45).normalized(); n = (n + Vector3(0, 0.25, 0)).normalized(); var u := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized(); var v := u.cross(n + Vector3(0.01, 0, 0)).normalized()
			var c: Color = pal[0].lerp(pal[1], rng.randf()) * (0.62 + 0.55 * clampf((p.y - h * 0.45) / (h * 0.5), 0, 1)); m.paint(Color(c, 1.0), 0.85); var s := sz * rng.randf_range(0.7, 1.3); m.tri(p - u * s * 0.5, p + v * s * 0.42, p + u * s * 0.5, n); m.tri(p - u * s * 0.5, p + v * s * 0.42, p + u * s * 0.5, -n); 
			for q in 3: m.N[m.N.size() - 1 - q] = n                       # both faces share the crown's shading
	return m.done()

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
