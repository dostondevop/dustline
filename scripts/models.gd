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

static func build(n: String, lod: int) -> Dictionary:
	match n:
		"rifle", "rpg", "droneop": return {"hull": soldier(n, lod)}
		"tank": return tank(lod)
		"gun": return pickup(lod)
		"truck": return truck(lod)
		"digger": return digger(lod)
		"arty": return arty(lod)
		"drone": return {"hull": drone(lod)}
		"palm": return {"hull": palm(lod)}
		"pine": return {"hull": pine(lod)}
		"bush": return {"hull": bush(lod)}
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

static func tracks(m: MeshKit, x: float, w: float, z0: float, z1: float, r: float, wheels: int) -> void:
	for s in [-1.0, 1.0]:
		var prof := PackedVector2Array()
		for i in 7: prof.append(Vector2(z0 - r * 0.9 * sin(PI * i / 6.0), r + 0.28 - r * 0.86 * cos(PI * i / 6.0) + (0.10 if i > 2 else 0.0)))
		prof[0] = Vector2(z0 + r * 0.6, 0.02)
		for i in 7: prof.append(Vector2(z1 + r * 0.9 * sin(PI * i / 6.0), r + 0.28 + r * 0.86 * cos(PI * i / 6.0) + (0.10 if i < 4 else 0.0)))
		prof[13] = Vector2(z1 - r * 0.6, 0.02)
		m.paint(Color(0.10, 0.09, 0.08), 0.7, 0.4)
		m.prism(prof, s * (x - w * 0.5), s * (x + w * 0.5))
		if m.lod == 0:                                 # track links
			for i in prof.size():
				var a := prof[i]; var b := prof[(i + 1) % prof.size()]
				var cnt := int(a.distance_to(b) / 0.17)
				var nn := Vector2(b.y - a.y, -(b.x - a.x)).normalized()
				if nn.dot((a + b) * 0.5 - Vector2((z0 + z1) * 0.5, r + 0.3)) < 0: nn = -nn
				for j in cnt:
					var q := a.lerp(b, (j + 0.5) / cnt) + nn * 0.015
					var ang := atan2(b.y - a.y, b.x - a.x)
					m.xf = Transform3D(Basis(Vector3.RIGHT, -ang), Vector3(s * x, q.y, q.x))
					m.box(Vector3.ZERO, Vector3(w * 1.02, 0.07, 0.10))
			m.xf = Transform3D.IDENTITY
		for i in wheels:
			var z := lerpf(z0 + r * 0.55, z1 - r * 0.55, float(i) / (wheels - 1))
			var p := Vector3(s * (x + w * 0.42), r * 0.92, z)
			m.turn(1, p)
			m.paint(RUBBER, 0.95).cyl(p, p + Vector3(s * w * 0.14, 0, 0), r * 0.84, r * 0.84, 16)
			m.paint(body(), 0.6, 0.3).cyl(p, p + Vector3(s * w * 0.18, 0, 0), r * 0.62, r * 0.5, 12)
			if m.lod == 0:
				m.paint(STEEL, 0.4, 0.6).cyl(p, p + Vector3(s * w * 0.26, 0, 0), r * 0.2, r * 0.16, 8)
				for q in 5:
					var a := TAU * q / 5
					m.cyl(p + Vector3(s * w * 0.17, cos(a) * r * 0.4, sin(a) * r * 0.4), p + Vector3(s * w * 0.2, cos(a) * r * 0.4, sin(a) * r * 0.4), 0.035, 0.035, 6)
			m.still()

static func tank(l: int) -> Dictionary:
	var c := body(); var m := cam_kit(l)
	tracks(m, 1.42, 0.58, -2.75, 2.75, 0.42, 6)
	m.paint(c, 0.75, 0.15)
	m.box(Vector3(0, 0.78, 0), Vector3(2.3, 0.62, 5.9), 0.04)
	m.box(Vector3(0, 1.27, 0.25), Vector3(3.45, 0.36, 5.7), 0.05, Vector2(0.94, 0.93), Vector2(0, 0.12))
	m.box(Vector3(0, 1.10, -3.0), Vector3(2.9, 0.50, 0.95), 0.04, Vector2(1, 0.25), Vector2(0, 0.32))
	for s in [-1.0, 1.0]:                              # side skirts
		for i in 6:
			m.paint(c.darkened(0.06 * (i % 2)), 0.8, 0.12)
			m.box(Vector3(s * 1.75, 1.0, -2.35 + i * 0.93), Vector3(0.07, 0.62, 0.89), 0.02)
		if l == 0:
			m.paint(STEEL, 0.5, 0.6)
			for i in 12: m.cyl(Vector3(s * 1.78, 1.22, -2.65 + i * 0.46), Vector3(s * 1.81, 1.22, -2.65 + i * 0.46), 0.03, 0.03, 6)
			m.still(3); m.paint(Color(0.5, 0.5, 0.45), 0.2, 0.3).cyl(Vector3(s * 1.15, 1.42, -2.75), Vector3(s * 1.15, 1.42, -2.92), 0.11, 0.13, 12); m.still()
			m.paint(STEEL, 0.6, 0.5)
			m.box(Vector3(s * 1.15, 1.45, -2.94), Vector3(0.34, 0.02, 0.02)); m.box(Vector3(s * 1.15, 1.35, -2.94), Vector3(0.34, 0.02, 0.02))
			m.paint(WOOD, 0.9).cyl(Vector3(-0.9, 1.05, 3.2), Vector3(0.9, 1.05, 3.2), 0.14, 0.14, 10)
			m.paint(STEEL, 0.6, 0.6).cyl(Vector3(s * 1.0, 1.48, -1.9), Vector3(s * 1.25, 1.48, 1.2), 0.025, 0.025, 6)
			m.paint(c.darkened(0.15), 0.8, 0.1).cyl(Vector3(s * 0.85, 1.32, 3.05), Vector3(s * 0.85, 1.32, 3.75) + Vector3(0, 0, -0.1), 0.27, 0.27, 14)
	m.paint(c.lightened(0.04), 0.8, 0.1)               # armour bricks on the nose
	for r in (3 if l == 0 else 0):
		for i in 7:
			m.xf = Transform3D(Basis(Vector3.RIGHT, -0.62), Vector3(-1.2 + i * 0.4, 1.08 + r * 0.15, -3.18 + r * 0.24))
			m.box(Vector3.ZERO, Vector3(0.36, 0.08, 0.25), 0.02)
	m.xf = Transform3D.IDENTITY
	m.paint(c.darkened(0.12), 0.7, 0.3)                # engine deck
	for i in (9 if l == 0 else 0): m.box(Vector3(0, 1.49, 1.6 + i * 0.14), Vector3(2.2, 0.03, 0.07), 0.01)
	m.paint(STEEL, 0.8, 0.5).box(Vector3(-1.55, 1.42, 1.7), Vector3(0.35, 0.2, 0.7), 0.04)
	if l == 0:
		m.paint(c, 0.7, 0.2).cyl(Vector3(0, 1.44, -1.95), Vector3(0, 1.50, -1.95), 0.32, 0.30, 16)
		m.paint(GLASS, 0.1, 0.2).box(Vector3(0, 1.50, -2.3), Vector3(0.34, 0.09, 0.08), 0.01)
	m.team().box(Vector3(0, 1.485, 2.92), Vector3(0.9, 0.025, 0.25))
	# turret, pivot at (0, 1.46, -0.25)
	var t := cam_kit(l); t.paint(c, 0.72, 0.18)
	t.cyl(Vector3(0, -0.04, 0), Vector3(0, 0.1, 0), 1.12, 1.12, 24)
	t.box(Vector3(0, 0.40, 0.1), Vector3(2.6, 0.64, 2.7), 0.07, Vector2(0.72, 0.74), Vector2(0, 0.12))
	t.box(Vector3(0, 0.38, 1.55), Vector3(2.1, 0.44, 0.85), 0.04, Vector2(0.94, 0.9))
	for s in [-1.0, 1.0]:                              # wedge cheeks
		t.xf = Transform3D(Basis(Vector3.UP, s * 0.55), Vector3(s * 0.72, 0.38, -1.15))
		t.box(Vector3.ZERO, Vector3(1.15, 0.52, 0.55), 0.05, Vector2(0.95, 0.5), Vector2(0, 0.08))
		t.paint(c.lightened(0.05), 0.8, 0.1)
		for i in (3 if l == 0 else 0): t.box(Vector3(-0.36 + i * 0.36, 0.05, -0.27), Vector3(0.32, 0.36, 0.09), 0.02)
		t.paint(c, 0.72, 0.18); t.xf = Transform3D.IDENTITY
		if l == 0:
			for i in 4:                                # smoke launchers
				t.paint(STEEL, 0.6, 0.4).cyl(Vector3(s * 1.18, 0.42 + 0.02 * i, 0.15 + i * 0.16), Vector3(s * 1.42, 0.56 + 0.02 * i, 0.05 + i * 0.16), 0.055, 0.055, 8)
			t.paint(OLIVE.lerp(SAND, 0.4), 0.95).box(Vector3(s * 0.62, 0.70, 1.55), Vector3(0.7, 0.24, 0.6), 0.07)
			t.paint(STEEL, 0.6, 0.4).cyl(Vector3(s * 0.85, 0.6, 1.3), Vector3(s * 0.88, 2.5, 1.55), 0.018, 0.008, 6)
	t.paint(c.darkened(0.05), 0.7, 0.2)
	t.cyl(Vector3(0.48, 0.70, 0.25), Vector3(0.48, 0.92, 0.25), 0.36, 0.33, 18)
	if l == 0:
		t.cyl(Vector3(-0.5, 0.70, 0.2), Vector3(-0.5, 0.78, 0.2), 0.32, 0.30, 16)
		t.paint(GLASS, 0.08, 0.2)
		for i in 7:
			var a := TAU * i / 7
			t.box(Vector3(0.48 + cos(a) * 0.34, 0.87, 0.25 + sin(a) * 0.34), Vector3(0.12, 0.08, 0.12), 0.015)
		t.paint(STEEL, 0.5, 0.6)                       # roof machine gun and sight
		t.box(Vector3(0.48, 1.12, 0.0), Vector3(0.12, 0.14, 0.6), 0.02); t.cyl(Vector3(0.48, 1.14, -0.3), Vector3(0.48, 1.14, -1.05), 0.022, 0.02, 8)
		t.paint(OLIVE, 0.8, 0.1).box(Vector3(0.64, 1.10, 0.05), Vector3(0.16, 0.2, 0.26), 0.02)
		t.paint(c, 0.7, 0.2).box(Vector3(-0.55, 0.86, -0.42), Vector3(0.34, 0.30, 0.36), 0.04)
		t.paint(Color(0.16, 0.05, 0.04), 0.05, 0.3).box(Vector3(-0.55, 0.88, -0.61), Vector3(0.22, 0.16, 0.02))
	t.team().box(Vector3(0, 0.735, 0.95), Vector3(0.7, 0.03, 0.3))
	for s in [-1.0, 1.0]: t.box(Vector3(s * 1.08, 0.40, 1.52), Vector3(0.03, 0.26, 0.5))
	var g := cam_kit(l); g.paint(c, 0.65, 0.25)
	g.box(Vector3(0, 0, 0.05), Vector3(0.62, 0.46, 0.6), 0.06, Vector2(0.9, 0.9))
	g.cyl(Vector3(0, 0, -0.2), Vector3(0, 0, -1.9), 0.125, 0.115, 16); g.cyl(Vector3(0, 0, -1.9), Vector3(0, 0, -2.6), 0.165, 0.165, 16)
	g.cyl(Vector3(0, 0, -2.6), Vector3(0, 0, -4.45), 0.10, 0.09, 16); g.cyl(Vector3(0, 0, -4.45), Vector3(0, 0, -4.6), 0.115, 0.115, 14)
	if l == 0:
		for i in 4: g.paint(STEEL, 0.6, 0.5).cyl(Vector3(0, 0, -0.55 - i * 0.4), Vector3(0, 0, -0.59 - i * 0.4), 0.135, 0.135, 14)
		g.paint(Color(0.02, 0.02, 0.02)).cyl(Vector3(0, 0, -4.6), Vector3(0, 0, -4.605), 0.06, 0.06, 12)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.46, -0.25), "bp": Vector3(0, 0.38, -1.15), "muzzle": 4.7}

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
	t.xf = Transform3D(Basis(), Vector3(0, -0.92, 0.55)); figure(t, "gunner", l); t.xf = Transform3D.IDENTITY
	var g := cam_kit(l); g.paint(STEEL, 0.45, 0.6)
	g.box(Vector3(0, 0, 0.1), Vector3(0.16, 0.2, 0.8), 0.03); g.cyl(Vector3(0, 0.02, -0.3), Vector3(0, 0.02, -1.45), 0.045, 0.035, 10); g.cyl(Vector3(0, 0.02, -1.45), Vector3(0, 0.02, -1.6), 0.055, 0.055, 10)
	g.paint(OLIVE, 0.8, 0.1).box(Vector3(0.22, -0.02, 0.0), Vector3(0.24, 0.24, 0.32), 0.03)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.72, 1.45), "bp": Vector3(0, 0.1, -0.1), "muzzle": 1.6}

static func truck(l: int) -> Dictionary:
	var c := body(); var m := cam_kit(l)
	for s in [-1.0, 1.0]:
		for z in [-2.35, 1.15, 2.4]: wheel(m, Vector3(s * 1.05, 0.55, z), 0.55, 0.36)
	m.paint(STEEL, 0.8, 0.4).box(Vector3(0, 0.85, 0.2), Vector3(1.0, 0.28, 6.6), 0.03)
	m.paint(c, 0.55, 0.2)
	m.box(Vector3(0, 1.45, -2.55), Vector3(2.3, 0.95, 1.7), 0.08)
	m.box(Vector3(0, 2.25, -2.45), Vector3(2.2, 0.75, 1.5), 0.08, Vector2(0.93, 0.84), Vector2(0, 0.06))
	m.paint(GLASS, 0.06, 0.3)
	m.xf = Transform3D(Basis(Vector3.RIGHT, 0.2), Vector3(0, 2.28, -3.17)); m.box(Vector3.ZERO, Vector3(1.85, 0.52, 0.05), 0.01); m.xf = Transform3D.IDENTITY
	for s in [-1.0, 1.0]: m.box(Vector3(s * 1.08, 2.28, -2.5), Vector3(0.05, 0.46, 0.85), 0.01)
	m.paint(WOOD.lerp(c, 0.5), 0.9).box(Vector3(0, 1.12, 1.05), Vector3(2.4, 0.12, 4.5), 0.02)
	m.paint(c, 0.8, 0.1)
	for s in [-1.0, 1.0]: m.box(Vector3(s * 1.18, 1.42, 1.05), Vector3(0.07, 0.5, 4.5), 0.02)
	m.box(Vector3(0, 1.42, 3.28), Vector3(2.4, 0.5, 0.07), 0.02); m.box(Vector3(0, 1.75, -1.2), Vector3(2.4, 1.2, 0.07), 0.02)
	m.paint(OLIVE.lerp(SAND, 0.35), 0.98)              # canvas over hoops
	var arc := PackedVector2Array()
	for i in 9: arc.append(Vector2(-1.2 * cos(PI * i / 8), 1.7 + 1.25 * pow(sin(PI * i / 8), 0.55)))
	for i in 8:
		var a := arc[i]; var b := arc[i + 1]; var n := Vector3(-(b.y - a.y), b.x - a.x, 0).normalized()
		for k in 4:
			var z0 := -1.15 + k * 0.72; var z1 := z0 + 0.72
			var dz := 0.05
			m.quad(Vector3(a.x, a.y, z0), Vector3(b.x, b.y, z0), Vector3(b.x * 0.97, b.y - dz, (z0 + z1) * 0.5), Vector3(a.x * 0.97, a.y - dz, (z0 + z1) * 0.5), n)
			m.quad(Vector3(a.x * 0.97, a.y - dz, (z0 + z1) * 0.5), Vector3(b.x * 0.97, b.y - dz, (z0 + z1) * 0.5), Vector3(b.x, b.y, z1), Vector3(a.x, a.y, z1), n)
	crate(m, Vector3(-0.5, 1.5, 2.5), 0.75); crate(m, Vector3(0.5, 1.45, 2.6), 0.62)
	if l == 0:
		for s in [-1.0, 1.0]:
			m.still(3); m.paint(Color(0.85, 0.85, 0.75), 0.1, 0.3).cyl(Vector3(s * 0.88, 1.2, -3.4), Vector3(s * 0.88, 1.2, -3.45), 0.13, 0.13, 12); m.still()
			m.paint(STEEL, 0.5, 0.4).box(Vector3(s * 1.3, 2.2, -3.1), Vector3(0.12, 0.4, 0.2), 0.03)
			m.paint(STEEL, 0.6, 0.4).cyl(Vector3(s * 0.85, 0.85, -0.9), Vector3(s * 0.85, 0.85, 0.1), 0.26, 0.26, 14)
		m.paint(STEEL, 0.8, 0.3).box(Vector3(0, 0.95, -3.45), Vector3(2.3, 0.28, 0.16), 0.04)
		for i in 5: m.box(Vector3(0, 1.3 + i * 0.09, -3.41), Vector3(1.2, 0.035, 0.03))
		m.paint(STEEL, 0.6, 0.6).cyl(Vector3(-1.0, 1.0, -1.45), Vector3(-1.0, 2.9, -1.45), 0.07, 0.07, 10)
	m.team().box(Vector3(0, 2.635, -2.4), Vector3(0.9, 0.02, 0.5))
	return {"hull": m.done()}

static func digger(l: int) -> Dictionary:
	var y := Color(0.66, 0.44, 0.10) if not Art.winter else Color(0.60, 0.42, 0.12); var m := MeshKit.new(l)
	tracks(m, 1.15, 0.55, -1.55, 1.55, 0.40, 5)
	m.paint(STEEL, 0.8, 0.4).box(Vector3(0, 0.72, 0), Vector3(1.9, 0.4, 2.6), 0.04); m.cyl(Vector3(0, 0.9, 0), Vector3(0, 1.1, 0), 0.8, 0.8, 20)
	var t := MeshKit.new(l); t.paint(y, 0.5, 0.2)
	t.box(Vector3(0, 0.45, 0.75), Vector3(2.5, 0.9, 2.3), 0.10); t.box(Vector3(0.0, 0.5, 1.95), Vector3(2.4, 0.95, 0.5), 0.18)
	t.box(Vector3(-0.72, 1.0, -0.75), Vector3(1.0, 1.75, 1.5), 0.07, Vector2(0.92, 0.88), Vector2(0, 0.06))
	t.paint(GLASS, 0.05, 0.3)
	t.box(Vector3(-0.72, 1.25, -1.49), Vector3(0.82, 1.0, 0.05), 0.01); t.box(Vector3(-1.21, 1.25, -0.75), Vector3(0.05, 0.9, 1.1), 0.01); t.box(Vector3(-0.23, 1.25, -0.75), Vector3(0.05, 0.9, 1.1), 0.01)
	if l == 0:
		t.paint(STEEL, 0.8, 0.4)
		for i in 7: t.box(Vector3(1.26, 0.3 + i * 0.09, 0.9), Vector3(0.02, 0.04, 1.2))
		t.cyl(Vector3(0.8, 0.9, 1.2), Vector3(0.8, 1.45, 1.2), 0.07, 0.07, 10)
		t.paint(Color(1.0, 0.5, 0.1), 0.3).cyl(Vector3(-0.72, 1.9, -0.5), Vector3(-0.72, 2.05, -0.5), 0.09, 0.07, 10)
		t.paint(STEEL, 0.6, 0.5)
		for i in 5: t.cyl(Vector3(1.2, 0.95, -0.2 + i * 0.5), Vector3(1.2, 1.3, -0.2 + i * 0.5), 0.02, 0.02, 5)
		t.cyl(Vector3(1.2, 1.3, -0.2), Vector3(1.2, 1.3, 1.8), 0.02, 0.02, 5)
	t.team().box(Vector3(0, 0.915, 1.1), Vector3(0.9, 0.02, 0.6))
	var g := MeshKit.new(l); g.paint(y, 0.5, 0.2)      # boom, stick, bucket
	g.prism(PackedVector2Array([Vector2(0.2, -0.15), Vector2(0.15, 0.25), Vector2(-1.5, 1.75), Vector2(-3.2, 1.75), Vector2(-3.25, 1.45), Vector2(-1.6, 1.25)]), -0.17, 0.17)
	g.prism(PackedVector2Array([Vector2(-2.95, 2.0), Vector2(-3.35, 1.95), Vector2(-3.75, -0.35), Vector2(-3.5, -0.4)]), -0.13, 0.13)
	g.paint(STEEL, 0.4, 0.7).cyl(Vector3(0.0, 0.3, -0.4), Vector3(0, 1.35, -1.5), 0.07, 0.05, 10); g.cyl(Vector3(0, 2.0, -1.6), Vector3(0, 2.05, -2.9), 0.07, 0.05, 10)
	g.paint(Color(0.22, 0.2, 0.18), 0.6, 0.5)
	g.prism(PackedVector2Array([Vector2(-3.85, -0.3), Vector2(-3.35, -0.4), Vector2(-2.95, -0.85), Vector2(-3.05, -1.2), Vector2(-3.5, -1.15), Vector2(-3.2, -0.85), Vector2(-3.8, -0.5)]), -0.48, 0.48)
	for i in (5 if l == 0 else 0): g.box(Vector3(-0.4 + i * 0.2, -1.2, -3.58), Vector3(0.09, 0.1, 0.3), 0.02)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.1, 0), "bp": Vector3(0.25, 0.35, -0.4), "muzzle": 3.0}

static func arty(l: int) -> Dictionary:
	var c := body(); var m := cam_kit(l)
	tracks(m, 1.35, 0.5, -2.7, 2.7, 0.38, 6)
	m.paint(c, 0.75, 0.15); m.box(Vector3(0, 0.95, 0), Vector3(2.9, 0.75, 6.0), 0.05); m.box(Vector3(0, 1.38, -2.2), Vector3(2.7, 0.24, 1.5), 0.04, Vector2(0.94, 0.6), Vector2(0, 0.3))
	m.team().box(Vector3(0.7, 1.505, -1.7), Vector3(0.6, 0.02, 0.4))
	if l == 0:
		m.paint(STEEL, 0.8, 0.4)
		for i in 8: m.box(Vector3(-0.75, 1.52, -2.2 + i * 0.1), Vector3(0.9, 0.02, 0.05))
		for s in [-1.0, 1.0]:
			m.still(3); m.paint(Color(0.8, 0.8, 0.7), 0.1, 0.3).cyl(Vector3(s * 1.1, 1.25, -2.98), Vector3(s * 1.1, 1.25, -3.05), 0.11, 0.11, 12); m.still()
			m.paint(STEEL, 0.7, 0.4).box(Vector3(s * 0.8, 0.6, 3.2), Vector3(0.5, 0.7, 0.2), 0.04)
	var t := cam_kit(l); t.paint(c, 0.72, 0.18)
	t.box(Vector3(0, 0.62, 0.35), Vector3(2.75, 1.25, 3.0), 0.07, Vector2(0.86, 0.90), Vector2(0, 0.10))
	if l == 0:
		t.paint(c.darkened(0.1), 0.8, 0.1); t.box(Vector3(0, 0.6, 1.95), Vector3(1.0, 0.95, 0.06), 0.02)
		for s in [-1.0, 1.0]:
			t.box(Vector3(s * 1.40, 0.45, 0.8), Vector3(0.18, 0.5, 1.4), 0.04); t.paint(OLIVE, 0.95).box(Vector3(s * 0.8, 1.35, 1.1), Vector3(0.7, 0.26, 0.9), 0.08); t.paint(c.darkened(0.1), 0.8, 0.1)
		t.paint(STEEL, 0.6, 0.4).cyl(Vector3(1.0, 1.2, 1.5), Vector3(1.05, 3.1, 1.7), 0.018, 0.008, 6); t.paint(c, 0.7, 0.2).cyl(Vector3(0.55, 1.24, -0.2), Vector3(0.55, 1.36, -0.2), 0.34, 0.3, 16)
	t.team().box(Vector3(-0.55, 1.255, 0.2), Vector3(0.6, 0.02, 0.7))
	var g := cam_kit(l); g.paint(c, 0.65, 0.25)
	g.box(Vector3(0, 0, 0), Vector3(0.7, 0.62, 0.7), 0.08); g.cyl(Vector3(0, 0, -0.3), Vector3(0, 0, -2.4), 0.19, 0.15, 16); g.cyl(Vector3(0, 0, -2.4), Vector3(0, 0, -5.3), 0.13, 0.12, 16); g.cyl(Vector3(0, 0, -3.4), Vector3(0, 0, -3.9), 0.18, 0.18, 14)
	g.paint(STEEL, 0.6, 0.5); g.cyl(Vector3(0, 0, -5.3), Vector3(0, 0, -5.45), 0.2, 0.2, 14); g.cyl(Vector3(0, 0, -5.6), Vector3(0, 0, -5.8), 0.2, 0.17, 14); g.cyl(Vector3(0, 0, -5.3), Vector3(0, 0, -5.7), 0.12, 0.12, 10)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.33, 0.7), "bp": Vector3(0, 0.62, -1.1), "muzzle": 5.8}

static func crate(m: MeshKit, p: Vector3, s: float) -> void:
	m.paint(WOOD, 0.9).box(p, Vector3(s, s * 0.8, s), 0.01)
	if m.lod > 0: return
	m.paint(WOOD.lightened(0.12), 0.9)
	for k in [-1.0, 1.0]:
		m.box(p + Vector3(0, k * s * 0.36, 0), Vector3(s * 1.04, s * 0.1, s * 1.04), 0.01)
		for q in [-1.0, 1.0]: m.box(p + Vector3(k * s * 0.47, 0, q * s * 0.47), Vector3(s * 0.12, s * 0.8, s * 0.12), 0.01)

static func soldier(n: String, l: int) -> ArrayMesh:
	var m := MeshKit.new(l); figure(m, n, l); return m.done()

static func figure(m: MeshKit, n: String, l: int) -> void:
	var cloth := Color(0.62, 0.62, 0.60) if Art.winter else (Color(0.42, 0.36, 0.25) if Art.biome == "desert" else Color(0.25, 0.27, 0.16))
	var vest := Color(0.40, 0.41, 0.38) if Art.winter else (Color(0.33, 0.29, 0.19) if Art.biome == "desert" else Color(0.17, 0.19, 0.12)); var skin := Color(0.50, 0.33, 0.23); var black := Color(0.055, 0.055, 0.052); var boot := Color(0.15, 0.11, 0.075)
	var g := n != "gunner"; var hi := l == 0
	for s in [-1.0, 1.0]:
		var r := 1.0 if s > 0 else 0.0
		if g: m.turn(2 + r, Vector3(s * 0.10, 0.92, 0))
		m.paint(cloth, 0.95).tube([[Vector3(s * 0.112, 0.49, 0.0), 0.070, 0.078], [Vector3(s * 0.110, 0.60, -0.004), 0.080, 0.090], [Vector3(s * 0.100, 0.78, 0.0), 0.096, 0.108], [Vector3(s * 0.090, 0.94, 0.0), 0.100, 0.116], [Vector3(s * 0.080, 1.0, 0.0), 0.080, 0.10]], 14)
		if hi:
			m.box(Vector3(s * 0.195, 0.70, 0.012), Vector3(0.055, 0.17, 0.14), 0.02); m.box(Vector3(s * 0.208, 0.775, 0.012), Vector3(0.05, 0.04, 0.15), 0.012)
			if s > 0: m.paint(black.lightened(0.05), 0.7).box(Vector3(0.205, 0.80, -0.055), Vector3(0.05, 0.20, 0.09), 0.015); m.box(Vector3(0.21, 0.92, -0.06), Vector3(0.035, 0.09, 0.05), 0.012)      # pistol in a holster
		if g: m.turn(4 + r, Vector3(s * 0.11, 0.49, 0))
		m.paint(cloth, 0.95).tube([[Vector3(s * 0.112, 0.17, 0.012), 0.066, 0.072], [Vector3(s * 0.112, 0.22, 0.012), 0.072, 0.080], [Vector3(s * 0.112, 0.36, 0.014), 0.072, 0.082], [Vector3(s * 0.112, 0.50, 0.0), 0.071, 0.079]], 14)
		if hi: m.paint(vest.darkened(0.25), 0.8).ball(Vector3(s * 0.112, 0.505, -0.052), Vector3(0.058, 0.080, 0.045), 12); m.tube([[Vector3(s * 0.112, 0.455, 0), 0.076, 0.084], [Vector3(s * 0.112, 0.475, 0), 0.077, 0.085]], 12)
		m.paint(boot, 0.8).tube([[Vector3(s * 0.112, 0.05, 0.012), 0.056, 0.075], [Vector3(s * 0.112, 0.12, 0.010), 0.055, 0.068], [Vector3(s * 0.112, 0.20, 0.012), 0.060, 0.066]], 12)
		m.ball(Vector3(s * 0.114, 0.058, -0.085), Vector3(0.054, 0.056, 0.115), 12); m.paint(boot.darkened(0.5), 0.95).box(Vector3(s * 0.113, 0.013, -0.045), Vector3(0.105, 0.028, 0.29), 0.01)
		if hi: m.paint(boot.lightened(0.12), 0.9); for i in 4: m.box(Vector3(s * 0.112, 0.105 + i * 0.026, -0.072 + i * 0.006), Vector3(0.06, 0.008, 0.02))
	if g: m.turn(6, Vector3.ZERO)
	m.paint(cloth, 0.95).tube([[Vector3(0, 0.89, 0.005), 0.150, 0.110], [Vector3(0, 0.96, 0.005), 0.178, 0.122], [Vector3(0, 1.04, 0), 0.164, 0.112], [Vector3(0, 1.16, 0), 0.170, 0.112], [Vector3(0, 1.30, 0), 0.196, 0.122], [Vector3(0, 1.41, 0.005), 0.186, 0.106], [Vector3(0, 1.465, 0.008), 0.110, 0.078], [Vector3(0, 1.50, 0.008), 0.066, 0.062]], 18)
	m.paint(vest.darkened(0.2), 0.85).tube([[Vector3(0, 0.99, 0), 0.183, 0.130], [Vector3(0, 1.045, 0), 0.178, 0.126]], 18)                                                     # belt
	m.paint(vest, 0.92).tube([[Vector3(0, 1.09, 0), 0.186, 0.130], [Vector3(0, 1.23, 0), 0.198, 0.138]], 18)                                                                 # plate carrier
	m.box(Vector3(0, 1.265, -0.128), Vector3(0.285, 0.33, 0.055), 0.03, Vector2(0.80, 1.0)); m.box(Vector3(0, 1.275, 0.128), Vector3(0.285, 0.35, 0.05), 0.03, Vector2(0.80, 1.0))
	for s in [-1.0, 1.0]: m.box(Vector3(s * 0.108, 1.452, 0.0), Vector3(0.052, 0.034, 0.25), 0.012)
	if hi:
		for i in 3: m.paint(vest.darkened(0.06), 0.95).box(Vector3(-0.092 + i * 0.092, 1.165, -0.178), Vector3(0.082, 0.165, 0.052), 0.014); m.paint(vest.lightened(0.05), 0.95).box(Vector3(-0.092 + i * 0.092, 1.235, -0.184), Vector3(0.086, 0.045, 0.052), 0.01)
		m.paint(vest.darkened(0.12), 0.95); for i in 3: m.box(Vector3(0, 1.30 + i * 0.038, -0.158), Vector3(0.22, 0.012, 0.008))                                                 # webbing
		m.paint(black, 0.6).box(Vector3(-0.095, 1.345, -0.168), Vector3(0.05, 0.11, 0.032), 0.01); m.cyl(Vector3(-0.112, 1.40, -0.166), Vector3(-0.118, 1.56, -0.150), 0.006, 0.004, 5); m.cyl(Vector3(-0.09, 1.40, -0.16), Vector3(-0.115, 1.56, -0.02), 0.005, 0.005, 5, false)      # radio with a cord to the headset
		m.paint(vest.darkened(0.3), 0.7); for i in 2: m.ball(Vector3(0.075 + i * 0.055, 1.31, -0.172), Vector3(0.024, 0.034, 0.024), 8)                                          # grenades
		m.paint(vest.darkened(0.08), 0.95).box(Vector3(-0.205, 1.02, 0.02), Vector3(0.075, 0.15, 0.13), 0.025); m.box(Vector3(0.19, 1.02, 0.075), Vector3(0.075, 0.13, 0.10), 0.02); m.box(Vector3(0.0, 1.02, 0.145), Vector3(0.18, 0.12, 0.07), 0.025)
		m.paint(cloth.darkened(0.25), 0.8).cyl(Vector3(-0.14, 0.955, 0.13), Vector3(-0.14, 1.09, 0.13), 0.04, 0.036, 10)                                                          # canteen
	if n != "droneop":                                      # assault pack
		m.paint(vest.lerp(cloth, 0.35), 0.95).box(Vector3(0, 1.27, 0.225), Vector3(0.29, 0.38, 0.15), 0.05, Vector2(0.86, 0.80))
		if hi:
			m.box(Vector3(0, 1.21, 0.315), Vector3(0.22, 0.19, 0.055), 0.022); m.box(Vector3(0, 1.45, 0.215), Vector3(0.27, 0.05, 0.16), 0.022); m.paint(vest.darkened(0.25), 0.9)
			for s in [-1.0, 1.0]: m.box(Vector3(s * 0.075, 1.27, 0.305), Vector3(0.018, 0.36, 0.012)); m.paint(vest.darkened(0.05), 0.95).box(Vector3(s * 0.165, 1.19, 0.215), Vector3(0.05, 0.17, 0.11), 0.018); m.paint(vest.darkened(0.25), 0.9)
			m.paint(cloth.darkened(0.12), 0.95).cyl(Vector3(-0.17, 1.045, 0.235), Vector3(0.17, 1.045, 0.235), 0.058, 0.058, 12)                                                 # rolled mat
	m.paint(skin, 0.7).tube([[Vector3(0, 1.46, 0.008), 0.060, 0.060], [Vector3(0, 1.56, 0.0), 0.052, 0.056]], 12)
	m.ball(Vector3(0, 1.645, -0.004), Vector3(0.083, 0.112, 0.100), 14); m.ball(Vector3(0, 1.585, -0.030), Vector3(0.062, 0.052, 0.066), 12)
	if hi:
		m.box(Vector3(0, 1.632, -0.106), Vector3(0.020, 0.040, 0.026), 0.008, Vector2(0.55, 0.5)); m.paint(skin.darkened(0.25), 0.7).box(Vector3(0, 1.592, -0.092), Vector3(0.042, 0.008, 0.012))
		m.paint(cloth.lerp(vest, 0.5), 0.98).tube([[Vector3(0, 1.475, 0.0), 0.088, 0.084], [Vector3(0, 1.51, -0.004), 0.078, 0.080], [Vector3(0, 1.535, 0.0), 0.062, 0.066]], 14)       # scarf
		m.paint(Color(0.03, 0.03, 0.035), 0.08, 0.2).box(Vector3(0, 1.655, -0.094), Vector3(0.138, 0.034, 0.028), 0.01)                                                           # shooting glasses
		m.paint(black, 0.6); for s in [-1.0, 1.0]: m.cyl(Vector3(s * 0.078, 1.640, 0.008), Vector3(s * 0.108, 1.640, 0.008), 0.040, 0.034, 12); m.cyl(Vector3(s * 0.082, 1.60, 0.0), Vector3(s * 0.03, 1.545, -0.075), 0.005, 0.005, 4, false)      # headset and chin strap
		m.cyl(Vector3(-0.10, 1.625, -0.01), Vector3(-0.045, 1.590, -0.108), 0.005, 0.005, 5); m.ball(Vector3(-0.036, 1.590, -0.110), Vector3(0.011, 0.009, 0.009), 6)
	var hel := Color(0.72, 0.72, 0.70) if Art.winter else (Color(0.36, 0.32, 0.21) if Art.biome == "desert" else Color(0.18, 0.20, 0.12))
	m.paint(hel, 0.88).ball(Vector3(0, 1.672, 0.010), Vector3(0.124, 0.142, 0.146), 18, true); m.tube([[Vector3(0, 1.660, 0.012), 0.128, 0.150], [Vector3(0, 1.682, 0.010), 0.125, 0.147]], 18)
	if hi:
		m.box(Vector3(0, 1.648, 0.105), Vector3(0.17, 0.055, 0.06), 0.022); m.paint(hel.darkened(0.3), 0.9).tube([[Vector3(0, 1.705, 0.010), 0.1235, 0.1445], [Vector3(0, 1.725, 0.010), 0.119, 0.139]], 18)
		m.paint(black, 0.55, 0.2).box(Vector3(0, 1.735, -0.128), Vector3(0.045, 0.05, 0.03), 0.008); for s in [-1.0, 1.0]: m.box(Vector3(s * 0.122, 1.70, 0.0), Vector3(0.012, 0.022, 0.10), 0.004)
		m.paint(vest.darkened(0.1), 0.9).box(Vector3(0, 1.735, 0.135), Vector3(0.075, 0.045, 0.03), 0.01)
	# arms hold the weapon forward
	for s in [-1.0, 1.0]:
		var sh := Vector3(s * 0.222, 1.385, 0.0); var el := Vector3(0.285, 1.15, -0.075) if s > 0 else Vector3(-0.255, 1.155, -0.20)
		var hd := Vector3(0.095, 1.195, -0.255) if s > 0 else Vector3(0.050, 1.235, -0.520)
		m.paint(cloth, 0.95).ball(sh, Vector3(0.076, 0.074, 0.078), 12); m.cyl(sh, el, 0.070, 0.054, 12); m.cyl(el, el.lerp(hd, 0.80), 0.055, 0.040, 12); m.ball(el, Vector3(0.056, 0.056, 0.056), 10)
		if hi:
			m.paint(vest.darkened(0.2), 0.85).ball(el + Vector3(s * 0.014, -0.012, 0.022), Vector3(0.050, 0.056, 0.045), 10); m.paint(cloth.darkened(0.12), 0.95).box(sh.lerp(el, 0.22) + Vector3(s * 0.058, 0, 0), Vector3(0.030, 0.085, 0.085), 0.012)
			m.paint(black, 0.6).cyl(el.lerp(hd, 0.70), el.lerp(hd, 0.76), 0.046, 0.045, 10)                                                                                       # watch, glove cuff
		var gl := Color(0.10, 0.095, 0.08) if hi else cloth.darkened(0.5); var fw := (hd - el).normalized(); m.paint(gl, 0.9).ball(hd - fw * 0.02, Vector3(0.040, 0.036, 0.048), 10)
		if hi: for k in 4: var q := hd + Vector3(-0.014 if s > 0 else 0.016, 0.022 - k * 0.018, -0.022); m.cyl(q, q + Vector3(-0.034 if s > 0 else 0.030, 0.004, -0.012), 0.010, 0.008, 6)
		m.team().cyl(sh.lerp(el, 0.40), sh.lerp(el, 0.72), 0.069, 0.063, 12)
	if n == "rpg":
		var tube := Color(0.24, 0.26, 0.16); m.paint(tube, 0.65, 0.25).cyl(Vector3(0.17, 1.50, 0.55), Vector3(0.17, 1.50, -0.62), 0.046, 0.046, 14); m.cyl(Vector3(0.17, 1.50, 0.74), Vector3(0.17, 1.50, 0.55), 0.088, 0.047, 14)
		m.paint(Color(0.30, 0.33, 0.19), 0.6, 0.2).cyl(Vector3(0.17, 1.50, -0.62), Vector3(0.17, 1.50, -0.78), 0.036, 0.088, 14); m.cyl(Vector3(0.17, 1.50, -0.78), Vector3(0.17, 1.50, -1.02), 0.088, 0.022, 14); m.cyl(Vector3(0.17, 1.50, -1.02), Vector3(0.17, 1.50, -1.08), 0.022, 0.012, 8)
		if hi:
			m.paint(Color(0.28, 0.17, 0.09), 0.75).cyl(Vector3(0.17, 1.50, 0.06), Vector3(0.17, 1.50, 0.32), 0.056, 0.056, 14); m.paint(black, 0.5, 0.35); m.cyl(Vector3(0.17, 1.50, -0.60), Vector3(0.17, 1.50, -0.56), 0.055, 0.055, 14)
			m.box(Vector3(0.17, 1.405, -0.10), Vector3(0.032, 0.13, 0.05), 0.01); m.box(Vector3(0.17, 1.415, -0.34), Vector3(0.030, 0.11, 0.045), 0.01); m.box(Vector3(0.115, 1.565, -0.20), Vector3(0.045, 0.075, 0.15), 0.012); m.cyl(Vector3(0.115, 1.575, -0.12), Vector3(0.115, 1.575, -0.06), 0.020, 0.024, 10)
			for i in 3: m.paint(Color(0.30, 0.33, 0.19), 0.6, 0.2).cyl(Vector3(-0.10 + i * 0.10, 1.36, 0.33), Vector3(-0.10 + i * 0.10, 1.70, 0.35), 0.026, 0.045, 10); m.cyl(Vector3(-0.10 + i * 0.10, 1.70, 0.35), Vector3(-0.10 + i * 0.10, 1.88, 0.36), 0.045, 0.012, 10)
	elif n == "droneop":
		m.paint(black, 0.5, 0.1).box(Vector3(0.06, 1.19, -0.40), Vector3(0.26, 0.055, 0.16), 0.022); m.box(Vector3(0, 1.655, -0.135), Vector3(0.19, 0.095, 0.10), 0.03); m.paint(vest.darkened(0.15), 0.85).box(Vector3(0, 1.29, 0.27), Vector3(0.34, 0.50, 0.22), 0.045)
		if hi:
			m.paint(black, 0.5, 0.1); for s in [-1.0, 1.0]: m.cyl(Vector3(0.06 + s * 0.07, 1.21, -0.39), Vector3(0.06 + s * 0.07, 1.245, -0.40), 0.007, 0.007, 6); m.ball(Vector3(0.06 + s * 0.07, 1.248, -0.40), Vector3(0.012, 0.008, 0.012), 8); m.cyl(Vector3(0.06 + s * 0.10, 1.2, -0.47), Vector3(0.06 + s * 0.13, 1.40, -0.50), 0.007, 0.006, 6)
			m.paint(Color(0.10, 0.16, 0.20), 0.1, 0.2).box(Vector3(0.06, 1.222, -0.43), Vector3(0.09, 0.006, 0.05)); m.paint(black, 0.8).tube([[Vector3(0, 1.655, 0.012), 0.131, 0.153], [Vector3(0, 1.675, 0.012), 0.131, 0.153]], 16)
			for s in [-1.0, 1.0]: m.cyl(Vector3(s * 0.07, 1.70, -0.17), Vector3(s * 0.10, 1.80, -0.17), 0.008, 0.008, 6); m.ball(Vector3(s * 0.10, 1.81, -0.17), Vector3(0.018, 0.018, 0.018), 8)
			for q in 4: var c := Vector3(-0.10 + (q % 2) * 0.20, 1.20 + (q / 2) * 0.20, 0.40); m.cyl(c, c + Vector3(0, 0, 0.012), 0.085, 0.085, 14)                                # a spare drone on the pack
			m.box(Vector3(0, 1.30, 0.405), Vector3(0.09, 0.15, 0.05), 0.012); m.paint(STEEL, 0.5, 0.4).cyl(Vector3(0.14, 1.50, 0.32), Vector3(0.16, 2.12, 0.36), 0.008, 0.005, 5)
	elif g:
		var gun := Color(0.065, 0.065, 0.062) if Art.biome != "desert" or Art.winter else Color(0.16, 0.135, 0.095); m.paint(gun, 0.5, 0.35)
		m.box(Vector3(0.08, 1.272, -0.29), Vector3(0.042, 0.075, 0.24), 0.012); m.box(Vector3(0.08, 1.285, -0.53), Vector3(0.046, 0.056, 0.26), 0.014); m.cyl(Vector3(0.08, 1.288, -0.64), Vector3(0.08, 1.288, -0.88), 0.012, 0.011, 8); m.box(Vector3(0.08, 1.262, -0.085), Vector3(0.036, 0.10, 0.17), 0.014, Vector2(1.0, 0.9))
		if hi:
			m.paint(black, 0.45, 0.45).cyl(Vector3(0.08, 1.288, -0.86), Vector3(0.08, 1.288, -0.94), 0.019, 0.019, 10); m.box(Vector3(0.08, 1.319, -0.42), Vector3(0.022, 0.012, 0.46)); for k in 14: m.box(Vector3(0.08, 1.328, -0.22 - k * 0.032), Vector3(0.022, 0.008, 0.014))
			m.box(Vector3(0.08, 1.185, -0.335), Vector3(0.028, 0.10, 0.058), 0.008); m.xf = Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3(0.08, 1.105, -0.348)); m.box(Vector3.ZERO, Vector3(0.027, 0.085, 0.056), 0.008); m.xf = Transform3D.IDENTITY
			m.xf = Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(0.085, 1.195, -0.222)); m.box(Vector3.ZERO, Vector3(0.030, 0.095, 0.042), 0.012); m.xf = Transform3D.IDENTITY; m.cyl(Vector3(0.08, 1.20, -0.52), Vector3(0.08, 1.262, -0.52), 0.014, 0.016, 8)
			m.cyl(Vector3(0.08, 1.36, -0.235), Vector3(0.08, 1.36, -0.345), 0.024, 0.027, 12); m.box(Vector3(0.08, 1.337, -0.29), Vector3(0.024, 0.02, 0.05)); m.paint(Color(0.12, 0.05, 0.10), 0.05, 0.4).cyl(Vector3(0.08, 1.36, -0.344), Vector3(0.08, 1.36, -0.347), 0.022, 0.022, 12)
			m.paint(vest.darkened(0.3), 0.9).cyl(Vector3(0.10, 1.25, -0.06), Vector3(0.17, 1.44, 0.02), 0.011, 0.011, 5, false); m.cyl(Vector3(0.10, 1.262, -0.62), Vector3(-0.02, 1.13, -0.30), 0.009, 0.009, 5, false)     # sling
	m.still()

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

static func palm(l: int, sd := 5, tall := 7.0) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = sd
	m.paint(Color(0.34, 0.25, 0.16), 0.95)
	var p := Vector3.ZERO; var n := 9 if l == 0 else 3
	for i in n:
		var f := float(i + 1) / n; var q := Vector3((0.7 if sd == 5 else -1.1) * f * f, tall * f, 0.15 * sin(f * 3.0))
		m.cyl(p, q, 0.27 - 0.10 * f + 0.03, 0.22 - 0.10 * f, 9, false); p = q
	m.turn(7, Vector3.ZERO)
	var top := p
	for i in (22 if l == 0 else 9):
		var a := TAU * i / (22.0 if l == 0 else 9.0) * 1.0 + rng.randf() * 0.35; var up := rng.randf_range(-0.35, 1.0)
		var dir := Vector3(cos(a), 0, sin(a)); var side := Vector3(-dir.z, 0, dir.x); var ln := rng.randf_range(2.6, 3.5)
		var g := Color(0.20, 0.27, 0.09).lerp(Color(0.42, 0.38, 0.15), clampf(0.35 - up * 0.6, 0, 1) + rng.randf() * 0.2)
		m.paint(g, 0.75)
		var pts: Array[Vector3] = []; var sg := 6 if l == 0 else 3
		for k in sg + 1:
			var t := float(k) / sg; pts.append(top + dir * ln * t * (1.0 - 0.15 * t) + Vector3(0, up * 1.5 * t - 2.6 * t * t, 0))
		for k in sg:
			var u := pts[k]; var w := pts[k + 1]
			if l > 0:
				var w0 := 0.6 * sin(PI * (0.15 + 0.8 * k / sg)); var w1 := 0.6 * sin(PI * (0.15 + 0.8 * (k + 1) / sg))
				for s in [-1.0, 1.0]:
					var o0: Vector3 = side * s * w0 - Vector3(0, w0 * 0.5, 0); var o1: Vector3 = side * s * w1 - Vector3(0, w1 * 0.5, 0)
					m.quad(u, w, w + o1, u + o0, Vector3(side.x * s * 0.4, 1, side.z * s * 0.4).normalized()); m.quad(u, w, w + o1, u + o0, -Vector3(side.x * s * 0.4, 1, side.z * s * 0.4).normalized())
			else:
				for j in 4:                            # separate leaflets
					var b := u.lerp(w, j / 4.0); var tt := (k + j / 4.0) / sg; var lw := 0.85 * sin(PI * (0.12 + 0.82 * tt)); var fw := (w - u).normalized()
					for s in [-1.0, 1.0]:
						var tip: Vector3 = b + side * s * lw + fw * lw * 0.55 - Vector3(0, lw * 0.45, 0); var nn := Vector3(side.x * s * 0.4, 1, side.z * s * 0.4).normalized()
						m.tri(b, b + fw * 0.13, tip, nn); m.tri(b, b + fw * 0.13, tip, -nn)
	return m.done()

static func pine(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 9
	m.paint(Color(0.22, 0.16, 0.12), 0.95).cyl(Vector3.ZERO, Vector3(0, 8.0, 0), 0.22, 0.04, 8, false)
	m.turn(7, Vector3.ZERO)
	var tiers := 11 if l == 0 else 5
	for i in tiers:
		var f := float(i) / tiers; var y := 1.3 + 6.9 * f; var r := 2.3 * (1.0 - f) + 0.25; var cnt := 15 if l == 0 else 7
		for j in cnt:
			var a := TAU * j / cnt + i * 1.3 + rng.randf() * 0.3; var d := Vector3(cos(a), 0, sin(a)); var s := Vector3(-d.z, 0, d.x); var q := r * rng.randf_range(0.8, 1.1)
			m.paint(Color(0.10, 0.17, 0.10).lightened(rng.randf() * 0.08), 0.9)
			var tip := Vector3(0, y - q * 0.42, 0) + d * q; var b := Vector3(0, y + 0.35, 0); var mid := b.lerp(tip, 0.55); var w := q * (0.26 if l == 0 else 0.5); var nn := (d * 0.5 + Vector3.UP).normalized()
			m.tri(b, mid + s * w, tip, nn); m.tri(b, mid - s * w, tip, nn); m.tri(b, mid + s * w, tip, -nn); m.tri(b, mid - s * w, tip, -nn)
	return m.done()

static func bush(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 3
	for i in (46 if l == 0 else 16):
		var a := rng.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var s := Vector3(-d.z, 0, d.x) * (0.05 if l == 0 else 0.12); var h := rng.randf_range(0.3, 0.8); var o := d * rng.randf() * 0.18
		m.paint((Color(0.34, 0.33, 0.30) if Art.winter else (Color(0.34, 0.33, 0.14) if Art.biome == "desert" else (Color(0.36, 0.25, 0.09) if Art.season == "autumn" else Color(0.16, 0.24, 0.07)))).lightened(rng.randf() * 0.12), 0.95)
		var tip := o + d * h * 0.75 + Vector3(0, h, 0)
		m.tri(o - s, o + s, tip, (d * 0.3 + Vector3.UP).normalized()); m.tri(o - s, o + s, tip, -(d * 0.3 + Vector3.UP).normalized())
	return m.done()

static func rock(l: int, sd := 0.0) -> ArrayMesh:
	var m := MeshKit.new(l); var f := FastNoiseLite.new(); f.frequency = 0.9
	m.paint(Color(0.38, 0.37, 0.36) if Art.winter or Art.biome == "green" else Color(0.52, 0.41, 0.29), 0.95); m.ball(Vector3.ZERO, Vector3.ONE, 14 if l == 0 else 10)
	for i in range(0, m.V.size()):
		var v := m.V[i]; var q := v.snapped(Vector3(0.01, 0.01, 0.01)) + Vector3(sd, 0, 0)
		m.V[i] = Vector3(v.x * 1.2, v.y * 0.75, v.z) * (0.85 + 0.5 * f.get_noise_3dv(q)) * (1.0 + 0.14 * signf(sin(q.x * 5.0 + q.z * 7.0)))
	for i in range(0, m.V.size(), 3):
		var n := (m.V[i + 2] - m.V[i]).cross(m.V[i + 1] - m.V[i]).normalized()
		m.N[i] = n; m.N[i + 1] = n; m.N[i + 2] = n
	return m.done()

static func pole(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); m.paint(WOOD.darkened(0.2), 0.95).cyl(Vector3.ZERO, Vector3(0, 8, 0), 0.13, 0.09, 8); m.box(Vector3(0, 7.3, 0), Vector3(2.0, 0.12, 0.12)); m.box(Vector3(0, 6.6, 0), Vector3(1.4, 0.12, 0.12))
	m.paint(Color(0.35, 0.45, 0.42), 0.2)
	for x in [-0.9, -0.4, 0.4, 0.9]: m.cyl(Vector3(x, 7.36, 0), Vector3(x, 7.55, 0), 0.05, 0.03, 6)
	return m.done()

static func car(l: int, k := 0) -> ArrayMesh:
	var m := MeshKit.new(l); var c: Color = [Color(0.55, 0.53, 0.48), Color(0.20, 0.10, 0.09), Color(0.13, 0.19, 0.25)][k]
	for s in [-1.0, 1.0]: wheel(m, Vector3(s * 0.75, 0.33, -1.3), 0.33, 0.2); wheel(m, Vector3(s * 0.75, 0.33, 1.3), 0.33, 0.2)
	m.paint(c, 0.4, 0.3).box(Vector3(0, 0.68, 0), Vector3(1.7, 0.5, 4.2), 0.1); m.box(Vector3(0, 1.17, 0.1), Vector3(1.5, 0.5, 2.3), 0.07, Vector2(0.84, 0.62))
	m.paint(GLASS, 0.06, 0.3).box(Vector3(0, 1.16, 0.1), Vector3(1.53, 0.34, 1.7), 0.02, Vector2(0.88, 0.7)); m.box(Vector3(0, 1.16, 0.1), Vector3(1.2, 0.34, 2.34), 0.02, Vector2(0.9, 0.7))
	return m.done()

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
static func wall(m: MeshKit, a: Vector3, b: Vector3, h: float, th: float, plaster: Color, wins: int, floors: int, door: bool, rng: RandomNumberGenerator) -> void:
	var d := (b - a); var ln := d.length(); d /= ln; var out := Vector3(d.z, 0, -d.x)
	m.xf = Transform3D(Basis(d, Vector3.UP, -out), (a + b) * 0.5)
	m.still(1); m.paint(plaster, 0.95); m.box(Vector3(0, h * 0.5, 0), Vector3(ln + th, h, th))
	m.still(0)
	var fh := h / floors
	for f in floors:
		for i in wins:
			var x := (i + 0.5) / wins * ln - ln * 0.5
			if door and f == 0 and i == wins / 2:
				m.paint(Color(0.13, 0.17, 0.20), 0.6, 0.1).box(Vector3(x, 1.1, -th * 0.5), Vector3(1.2, 2.2, 0.08), 0.02); m.paint(plaster.lightened(0.1), 0.9).box(Vector3(x, 2.28, -th * 0.5 - 0.08), Vector3(1.6, 0.14, 0.3), 0.02); continue
			var y := f * fh + fh * 0.55
			m.paint(plaster.lightened(0.14), 0.9).box(Vector3(x, y, -th * 0.5), Vector3(1.32, 1.42, 0.10), 0.02)
			m.still(2); m.piv.y = win_id(d, f, i); m.paint(Color(0.025, 0.03, 0.035), 0.15 if rng.randf() < 0.7 else 0.9, 0.0).box(Vector3(x, y, -th * 0.5 - 0.03), Vector3(1.05, 1.15, 0.07)); m.still(0)
			if m.lod == 0:
				m.paint(Color(0.20, 0.30, 0.36) if rng.randf() < 0.6 else Color(0.35, 0.27, 0.18), 0.7)
				m.box(Vector3(x, y, -th * 0.5 - 0.07), Vector3(0.05, 1.15, 0.03)); m.box(Vector3(x, y + 0.1, -th * 0.5 - 0.07), Vector3(1.05, 0.05, 0.03))
				m.paint(plaster.lightened(0.08), 0.9).box(Vector3(x, y - 0.68, -th * 0.5 - 0.1), Vector3(1.35, 0.09, 0.24), 0.02)
				if rng.randf() < 0.22: m.paint(Color(0.6, 0.6, 0.57), 0.6, 0.1).box(Vector3(x + 0.95, y - 0.3, -th * 0.5 - 0.2), Vector3(0.6, 0.45, 0.35), 0.03)
	_dress(m, ln, h, th, plaster, wins, floors, door, int(a.x * 7.0 + a.z * 13.0))
	m.xf = Transform3D.IDENTITY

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

static func house(sd: int, l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 100 + sd
	var w := 9.0 + sd % 3 * 1.5; var d := 8.0 + sd % 2 * 1.5; var h := 3.6 if sd % 3 else 6.6; var fl := 1 if h < 5 else 2
	var tones: Array[Color] = [Color(0.66, 0.58, 0.46), Color(0.60, 0.52, 0.42), Color(0.70, 0.65, 0.56), Color(0.58, 0.49, 0.39)]
	if Art.winter or Art.biome == "green": tones = [Color(0.62, 0.60, 0.54), Color(0.55, 0.44, 0.36), Color(0.48, 0.53, 0.52), Color(0.63, 0.56, 0.42)]
	var c: Color = tones[sd % 4]; var x := w * 0.5; var z := d * 0.5
	var pr := 0.8                                          # parapet
	wall(m, Vector3(-x, 0, -z), Vector3(x, 0, -z), h + pr, 0.35, c, 3, fl, true, rng); wall(m, Vector3(x, 0, z), Vector3(-x, 0, z), h + pr, 0.35, c, 3, fl, false, rng)
	wall(m, Vector3(x, 0, -z), Vector3(x, 0, z), h + pr, 0.35, c, 2, fl, false, rng); wall(m, Vector3(-x, 0, z), Vector3(-x, 0, -z), h + pr, 0.35, c, 2, fl, false, rng)
	m.paint(CONC.darkened(0.08), 0.95).box(Vector3(0, h - 0.1, 0), Vector3(w, 0.2, d))
	if Art.winter or Art.biome == "green":                  # pitched roof
		m.paint(Color(0.30, 0.13, 0.10) if sd % 2 else Color(0.17, 0.17, 0.19), 0.8)
		var y := h + 0.75; m.prism(PackedVector2Array([Vector2(-z - 0.6, y), Vector2(0, y + z * 0.75), Vector2(z + 0.6, y), Vector2(z + 0.6, y + 0.15), Vector2(0, y + z * 0.75 + 0.2), Vector2(-z - 0.6, y + 0.15)]), -x - 0.4, x + 0.4)
		m.still(1); m.paint(c, 0.95).prism(PackedVector2Array([Vector2(-z, y - 0.1), Vector2(0, y + z * 0.72), Vector2(z, y - 0.1)]), -x, x); m.still(0)
		m.paint(Color(0.36, 0.2, 0.15), 0.95).box(Vector3(x * 0.5, y + z * 0.7, z * 0.3), Vector3(0.8, 2.0, 0.8), 0.03); m.paint(CONC, 0.9).box(Vector3(x * 0.5, y + z * 0.7 + 1.03, z * 0.3), Vector3(1.0, 0.12, 1.0), 0.02); m.paint(Color(0.45, 0.22, 0.14), 0.9); for k in 2: m.cyl(Vector3(x * 0.5 - 0.2 + k * 0.4, y + z * 0.7 + 1.05, z * 0.3), Vector3(x * 0.5 - 0.2 + k * 0.4, y + z * 0.7 + 1.45, z * 0.3), 0.13, 0.11, 8)
		var sl := Vector2(z + 0.6, z * 0.75 + 0.05).length(); var an := atan2(z * 0.75 + 0.05, z + 0.6); var tl := Color(0.26, 0.11, 0.085) if sd % 2 else Color(0.14, 0.14, 0.16)
		for s in [-1.0, 1.0]:                               # rows of tiles, gutters and a ridge
			for k in (9 if l == 0 else 5): var u: float = (k + 0.5) / (9.0 if l == 0 else 5.0); m.xf = Transform3D(Basis(Vector3.RIGHT, s * an), Vector3(0, y + 0.2 + (1.0 - u) * z * 0.75, s * u * (z + 0.6))); m.paint(tl, 0.85).box(Vector3.ZERO, Vector3(x * 2 + 0.84, 0.05, 0.09))
			m.xf = Transform3D.IDENTITY; m.paint(Color(0.38, 0.38, 0.37), 0.6, 0.4).box(Vector3(0, y + 0.06, s * (z + 0.68)), Vector3(x * 2 + 0.8, 0.12, 0.14), 0.02)
		m.paint(tl.lightened(0.05), 0.8).box(Vector3(0, y + z * 0.75 + 0.2, 0), Vector3(x * 2 + 0.86, 0.14, 0.26), 0.03)
		m.paint(c.lightened(0.15), 0.9).box(Vector3(x * -0.35, y + z * 0.42, -z * 0.55), Vector3(1.7, 1.5, 1.6), 0.02); m.paint(Color(0.025, 0.03, 0.035), 0.15).box(Vector3(x * -0.35, y + z * 0.44, -z * 0.55 - 0.82), Vector3(0.95, 0.85, 0.05)); m.paint(tl, 0.85).box(Vector3(x * -0.35, y + z * 0.42 + 0.82, -z * 0.55 - 0.06), Vector3(2.0, 0.12, 1.9), 0.02)
	else:
		m.still(1); m.paint(c.lightened(0.05), 0.95); m.box(Vector3(x - 1.6, h + 1.1, z - 1.6), Vector3(2.8, 2.2, 2.8)); m.still(0)
		m.paint(Color(0.12, 0.16, 0.18), 0.7).box(Vector3(x - 3.02, h + 0.95, z - 1.6), Vector3(0.06, 1.8, 0.9)); m.paint(CONC, 0.9).box(Vector3(x - 1.6, h + 2.25, z - 1.6), Vector3(3.1, 0.15, 3.1), 0.02)
		roof_clutter(m, w * 0.7, d * 0.7, h, rng); _roof_life(m, w, d, h, sd)
	return m.done()

static func block(sd: int, l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var rng := RandomNumberGenerator.new(); rng.seed = 300 + sd
	var w := 26.0; var d := 11.0; var h := 13.5; var x := w * 0.5; var z := d * 0.5
	var c := Color(0.62, 0.54, 0.43) if sd % 2 == 0 else Color(0.58, 0.55, 0.50)
	wall(m, Vector3(-x, 0, -z), Vector3(x, 0, -z), h + 0.7, 0.4, c, 9, 4, true, rng); wall(m, Vector3(x, 0, z), Vector3(-x, 0, z), h + 0.7, 0.4, c, 9, 4, false, rng)
	wall(m, Vector3(x, 0, -z), Vector3(x, 0, z), h + 0.7, 0.4, c, 2, 4, false, rng); wall(m, Vector3(-x, 0, z), Vector3(-x, 0, -z), h + 0.7, 0.4, c, 2, 4, false, rng)
	m.paint(CONC.darkened(0.12), 0.95).box(Vector3(0, h - 0.1, 0), Vector3(w, 0.2, d))
	if l == 0:
		m.paint(c.darkened(0.25), 0.95)
		for i in range(1, 4):
			for s in [-1.0, 1.0]: m.box(Vector3(0, h * i / 4.0, s * (z + 0.22)), Vector3(w + 0.4, 0.10, 0.06))
		for i in range(1, 9):
			for s in [-1.0, 1.0]: m.box(Vector3(-x + w * i / 9.0, h * 0.5, s * (z + 0.21)), Vector3(0.07, h, 0.04))
	for f in range(1, 4):                                  # balconies
		for i in [1, 4, 7]:
			if rng.randf() < 0.2: continue
			var p := Vector3((i + 0.5) / 9.0 * w - x, f * h / 4.0 + 0.55, -z - 0.75)
			m.paint(CONC, 0.9).box(p, Vector3(2.5, 0.14, 1.2), 0.02); m.paint(Color(0.22, 0.32, 0.38) if rng.randf() < 0.5 else c.lightened(0.1), 0.8, 0.06)
			m.box(p + Vector3(0, 0.5, -0.57), Vector3(2.5, 0.9, 0.05)); m.box(p + Vector3(-1.22, 0.5, 0), Vector3(0.05, 0.9, 1.15)); m.box(p + Vector3(1.22, 0.5, 0), Vector3(0.05, 0.9, 1.15))
	for s in [-0.3, 0.3]:
		m.still(1); m.paint(c, 0.95).box(Vector3(w * s, h + 1.2, 0), Vector3(3.6, 2.4, 3.4)); m.still(0); m.paint(CONC, 0.9).box(Vector3(w * s, h + 2.45, 0), Vector3(4.0, 0.15, 3.8), 0.02)
	roof_clutter(m, w * 0.9, d * 0.6, h, rng); roof_clutter(m, w * 0.9, d * 0.6, h, rng)
	return m.done()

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
static func ruin(of: String, l: int) -> ArrayMesh:
	var w := 10.0; var d := 9.0; var h := 3.0; var c := Color(0.62, 0.49, 0.33)
	if of.begins_with("block"): w = 26.0; d = 11.0; h = 6.5
	elif of.begins_with("works"): w = 20.0; d = 12.0; h = 4.0; c = Color(0.36, 0.33, 0.30)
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

static func grass_clump(blades: int) -> ArrayMesh:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var rng := RandomNumberGenerator.new(); rng.seed = 2
	for i in blades:
		var a := rng.randf() * TAU; var o := Vector3(cos(a), 0, sin(a)) * rng.randf() * 0.28; var s := Vector3(-sin(a * 1.7), 0, cos(a * 1.7)) * 0.035; var h := rng.randf_range(0.28, 0.62); var t := o + Vector3(cos(a) * 0.16, h, sin(a) * 0.16); var k := o.lerp(t, 0.55) + Vector3(0, h * 0.1, 0)
		for q in [[o - s, 0.0], [o + s, 0.0], [k + s * 0.8, 0.6], [o - s, 0.0], [k + s * 0.8, 0.6], [k - s * 0.8, 0.6], [k - s * 0.8, 0.6], [k + s * 0.8, 0.6], [t, 1.0]]: v.append(q[0]); n.append(Vector3.UP); u.append(Vector2(0, q[1]))
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_TEX_UV] = u; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

static func pebble() -> ArrayMesh:
	var m := MeshKit.new(1); m.ball(Vector3(0, 0.05, 0), Vector3(0.17, 0.11, 0.13), 10); var rng := RandomNumberGenerator.new(); rng.seed = 6; var sh := {}
	for i in m.V.size():
		var k := m.V[i].snapped(Vector3(0.01, 0.01, 0.01))
		if not sh.has(k): sh[k] = Vector3(rng.randf_range(0.75, 1.25), rng.randf_range(0.8, 1.2), rng.randf_range(0.75, 1.25))
		m.V[i] *= sh[k]
	for i in range(0, m.V.size(), 3):
		var q := (m.V[i + 2] - m.V[i]).cross(m.V[i + 1] - m.V[i]).normalized(); m.N[i] = q; m.N[i + 1] = q; m.N[i + 2] = q
	return m.done()
