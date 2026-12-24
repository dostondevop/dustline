class_name Machines
## Vehicles and aircraft of our own design, built from sloped plates, shaped skins and turned parts. They face -Z.
const STEEL := Color(0.115, 0.115, 0.115)
const RUBBER := Color(0.040, 0.038, 0.036)
const GLASS := Color(0.025, 0.035, 0.042)
const CANVAS := Color(0.27, 0.265, 0.185)
const PARTS := ["tank", "arty", "aa", "gun", "truck", "digger", "heli", "jet"]
const EX := {"tank": [Vector3(-1.9, 1.15, 1.7)], "arty": [Vector3(1.85, 1.15, -2.0)], "truck": [Vector3(-1.05, 2.9, -1.0)], "aa": [Vector3(1.4, 1.6, -1.2)], "digger": [Vector3(0.72, 2.72, 1.4)], "gun": [Vector3(-0.6, 0.45, 2.75)]}
static func build(n: String, l: int) -> Dictionary:
	var d := _build(n, l); if EX.has(n): d["ex"] = PackedVector3Array(EX[n])
	return d
static func _build(n: String, l: int) -> Dictionary:
	match n:
		"tank": return tank(l)
		"arty": return arty(l)
		"aa": return aa(l)
		"gun": return gun(l)
		"truck": return truck(l)
		"digger": return digger(l)
		"heli": return {"hull": heli(l)}
	return {"hull": jet(l)}
static func tone() -> Color: return Models.body()
static func canvas() -> Color: return Color(0.50, 0.51, 0.49) if Art.winter else (CANVAS.lerp(Color(0.50, 0.42, 0.29), 0.65) if Art.biome == "desert" else CANVAS)
static func kit(l: int) -> MeshKit: return Models.cam_kit(l)
static func P(a: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in range(0, a.size(), 2): o.append(Vector2(a[i], a[i + 1]))
	return o
static func bolts(m: MeshKit, a: Vector3, b: Vector3, n: int, d: Vector3, r := 0.018) -> void:
	if m.lod == 0: for i in n: var p := a.lerp(b, (i + 0.5) / n); m.cyl(p, p + d * 0.014, r, r * 0.8, 6)

## Belt round the wheels with single links, road wheels, front wheel, drive wheel and rollers.
static func track(m: MeshKit, x: float, w: float, zs: Array, r: float, front: Vector3, back: Vector3, hub: Color) -> void:
	for s in [-1.0, 1.0]:
		var pts := PackedVector2Array(); var c := []; for z in zs: c.append([z, r + 0.05, r])
		c.append([front.x, front.y, front.z]); c.append([back.x, back.y, back.z])
		for q in c: for i in 24: pts.append(Vector2(q[0] + cos(TAU * i / 24) * (q[2] + 0.03), q[1] + sin(TAU * i / 24) * (q[2] + 0.03)))
		var hull := Geometry2D.convex_hull(pts); var top: float = maxf(front.y + front.z, back.y + back.z)
		var line := PackedVector2Array()                       # the upper run hangs a little between the rollers
		for i in hull.size() - 1:
			var a := hull[i]; var b := hull[i + 1]; var n := maxi(1, int(a.distance_to(b) / 0.12))
			for j in n:
				var q := a.lerp(b, float(j) / n)
				if q.y > top - 0.18 and a.distance_to(b) > 0.8: q.y -= 0.035 * absf(sin(3.0 * PI * j / n))
				line.append(q)
		var ln := 0.0; for i in line.size(): ln += line[i].distance_to(line[(i + 1) % line.size()])
		var cnt := int(ln / 0.155); var pitch := ln / cnt; var mc := (Vector2(front.x, front.y) + Vector2(back.x, back.y)) * 0.5
		if m.lod > 0:
			m.paint(Color(0.07, 0.065, 0.06), 0.75, 0.3)
			for i in line.size():
				var a := line[i]; var b := line[(i + 1) % line.size()]; var e := (b - a).normalized(); var n := Vector2(e.y, -e.x)
				if n.dot(a - mc) < 0.0: n = -n
				m.quad(Vector3(s * x - w * 0.5, a.y, a.x), Vector3(s * x + w * 0.5, a.y, a.x), Vector3(s * x + w * 0.5, b.y, b.x), Vector3(s * x - w * 0.5, b.y, b.x), Vector3(0, n.y, n.x))
		else:
			var at := 0; var left := 0.0
			for k in cnt:
				var need := k * pitch
				while left + line[at % line.size()].distance_to(line[(at + 1) % line.size()]) < need: left += line[at % line.size()].distance_to(line[(at + 1) % line.size()]); at += 1
				var a := line[at % line.size()]; var b := line[(at + 1) % line.size()]; var e := (b - a).normalized(); var q := a + e * (need - left); var n := Vector2(e.y, -e.x)
				if n.dot(q - mc) < 0.0: n = -n
				m.turn(10, Vector3(e.y, e.x, pitch)); m.xf = Transform3D(Basis(Vector3.RIGHT, Vector3(0, n.y, n.x), Vector3(0, -e.y, -e.x) if Vector3.RIGHT.cross(Vector3(0, n.y, n.x)).dot(Vector3(0, -e.y, -e.x)) > 0.0 else Vector3(0, e.y, e.x)), Vector3(s * x, q.y, q.x))
				m.paint(Color(0.085, 0.078, 0.070), 0.62, 0.5).box(Vector3(0, 0.0, 0), Vector3(w * 0.94, 0.034, pitch * 0.80)); m.paint(Color(0.050, 0.047, 0.044), 0.85, 0.1); for h in [-0.24, 0.24]: m.box(Vector3(h * w, 0.026, 0), Vector3(w * 0.42, 0.026, pitch * 0.58), 0.0, Vector2(0.94, 0.7))
				m.paint(Color(0.15, 0.13, 0.11), 0.45, 0.7); for h in [-0.5 if s < 0 else 0.5]: m.box(Vector3(h * w * 0.97, 0.004, pitch * 0.5), Vector3(0.036, 0.045, pitch * 0.55))
				m.box(Vector3(0, -0.055, 0), Vector3(0.05, 0.085, pitch * 0.45), 0.0, Vector2(1.3, 1.2)); m.xf = Transform3D.IDENTITY
		m.still()
		for z in zs: roadwheel(m, Vector3(s * x, r + 0.05, z), r, w, s, hub)
		roadwheel(m, Vector3(s * x, front.y, front.x), front.z, w, s, hub)
		var bp := Vector3(s * x, back.y, back.x); m.turn(1, bp); m.paint(Color(0.10, 0.092, 0.082), 0.5, 0.6)       # drive wheel with teeth
		for o in [-0.30, 0.30]:
			m.lathe(bp + Vector3(o * w - 0.02, 0, 0), Vector3.RIGHT, [[0, 0.0], [0, back.z * 0.92], [0.04, back.z * 0.92], [0.04, 0.0]], 22)
			if m.lod == 0: for i in 12: m.xf = Transform3D(Basis(Vector3.RIGHT, TAU * i / 12), bp); m.box(Vector3(o * w, back.z * 0.96, 0), Vector3(0.036, 0.09, 0.075), 0.0, Vector2(1, 0.45)); m.xf = Transform3D.IDENTITY
		m.paint(hub, 0.7, 0.2).lathe(bp + Vector3(s * w * 0.30, 0, 0), Vector3(s, 0, 0), [[0, back.z * 0.62], [0.05, back.z * 0.55], [0.09, back.z * 0.26], [0.13, back.z * 0.22], [0.13, 0]], 18); m.still()
		if m.lod == 0: m.paint(STEEL, 0.7, 0.4); for k in 3: var z := lerpf(front.x, back.x, (k + 1) * 0.25); m.cyl(Vector3(s * (x - w * 0.36), top - 0.14, z), Vector3(s * (x + w * 0.36), top - 0.14, z), 0.075, 0.075, 12)

static func roadwheel(m: MeshKit, p: Vector3, r: float, w: float, s: float, hub: Color) -> void:
	m.turn(1, p)
	for o in [-0.27, 0.27]:
		var q := p + Vector3(o * w, 0, 0); m.paint(RUBBER, 0.95).lathe(q - Vector3(w * 0.13, 0, 0), Vector3.RIGHT, [[0, r * 0.76], [0.004, r * 0.97], [0.018, r], [w * 0.26 - 0.018, r], [w * 0.26 - 0.004, r * 0.97], [w * 0.26, r * 0.76]], 18)
		if m.lod == 0 or o * s > 0.0: m.paint(hub, 0.75, 0.15).lathe(q, Vector3(s, 0, 0), [[w * 0.13, r * 0.78], [w * 0.11, r * 0.70], [w * 0.03, r * 0.60], [w * 0.05, r * 0.36], [w * 0.15, r * 0.30], [w * 0.17, r * 0.24], [w * 0.17, 0.0]], 18)
	if m.lod == 0:
		var f := p + Vector3(s * w * 0.27, 0, 0); m.paint(hub.darkened(0.45), 0.7, 0.4); for i in 8: var a := TAU * i / 8; var d := Vector3(0, cos(a), sin(a)); m.cyl(f + d * r * 0.31 + Vector3(s * w * 0.13, 0, 0), f + d * r * 0.31 + Vector3(s * w * 0.175, 0, 0), 0.018, 0.018, 6); m.cyl(f + d * r * 0.52 + Vector3(s * w * 0.036, 0, 0), f + d * r * 0.52 + Vector3(s * w * 0.045, 0, 0), r * 0.07, r * 0.07, 8)
	m.still()

## Tyre with a real shoulder, tread blocks and a dished rim.
static func tyre(m: MeshKit, p: Vector3, r: float, w: float, rim: Color, off := true) -> void:
	var s := signf(p.x); var h := w * 0.5; m.turn(1, p); m.paint(RUBBER, 0.93).lathe(p - Vector3(h, 0, 0), Vector3.RIGHT, [[w * 0.10, r * 0.56], [0.0, r * 0.66], [-0.012, r * 0.80], [w * 0.05, r * 0.93], [w * 0.17, r * 0.985], [w * 0.5, r], [w * 0.83, r * 0.985], [w * 0.95, r * 0.93], [w + 0.012, r * 0.80], [w, r * 0.66], [w * 0.90, r * 0.56]], 28)
	if m.lod == 0:
		var n := 20 if off else 0
		for i in n:
			for q in [-1.0, 1.0]: m.xf = Transform3D(Basis(Vector3.RIGHT, TAU * (i + (0.5 if q > 0 else 0.0)) / n), p); m.box(Vector3(q * w * 0.27, r * 0.992, 0), Vector3(w * 0.46, 0.030, r * 0.17), 0.0, Vector2(0.94, 0.85)); m.box(Vector3(q * w * 0.49, r * 0.90, 0), Vector3(0.022, r * 0.13, r * 0.12))
		m.xf = Transform3D.IDENTITY
	m.paint(rim, 0.55, 0.3).lathe(p, Vector3(s, 0, 0), [[h * 0.86, r * 0.575], [h * 0.80, r * 0.545], [h * 0.30, r * 0.50], [h * 0.22, r * 0.40], [h * 0.45, r * 0.24], [h * 0.78, r * 0.20], [h * 0.82, r * 0.15], [h * 0.82, 0.0]], 24)
	if m.lod == 0: m.paint(STEEL, 0.5, 0.6); for i in 8: var a := TAU * i / 8; var d := Vector3(0, cos(a), sin(a)) * r * 0.32; m.cyl(p + d + Vector3(s * h * 0.33, 0, 0), p + d + Vector3(s * h * 0.44, 0, 0), r * 0.030, r * 0.030, 6)
	m.still()

static func lampset(m: MeshKit, p: Vector3, r: float, guard := true) -> void:
	for s in [-1.0, 1.0]:
		var q := Vector3(p.x * s, p.y, p.z); m.paint(STEEL, 0.6, 0.3).lathe(q + Vector3(0, 0, 0.10), Vector3.FORWARD, [[0, r * 0.55], [0.03, r * 0.95], [0.10, r * 1.08], [0.115, r * 1.08], [0.115, r * 0.9]], 16); m.still(3); m.paint(Color(0.62, 0.62, 0.56), 0.12, 0.0).lathe(q + Vector3(0, 0, -0.005), Vector3.FORWARD, [[0.0, r * 0.95], [0.012, r * 0.6], [0.018, 0.0]], 14); m.still()
		if guard and m.lod == 0: m.paint(STEEL, 0.6, 0.4); m.pipe([q + Vector3(-r * 1.5, -r * 1.2, 0.05), q + Vector3(-r * 1.5, r * 1.2, -0.09), q + Vector3(r * 1.5, r * 1.2, -0.09), q + Vector3(r * 1.5, -r * 1.2, 0.05)], 0.012, 5)
static func aerial(m: MeshKit, p: Vector3, h: float) -> void: Armory.whip(m, p, h)
static func hatch(m: MeshKit, p: Vector3, r: float, c: Color) -> void:
	m.paint(c, 0.75, 0.15).lathe(p, Vector3.UP, [[0, r * 1.12], [0.05, r * 1.10], [0.05, r * 0.98], [0.085, r * 0.95], [0.10, r * 0.80], [0.10, 0]], 22)
	if m.lod == 0: m.paint(STEEL, 0.6, 0.5).box(p + Vector3(0, 0.11, r * 1.0), Vector3(r * 0.7, 0.05, 0.08), 0.01); m.pipe([p + Vector3(-r * 0.3, 0.10, -r * 0.3), p + Vector3(-r * 0.3, 0.15, -r * 0.3), p + Vector3(r * 0.3, 0.15, -r * 0.3), p + Vector3(r * 0.3, 0.10, -r * 0.3)], 0.012, 5)
static func scopes(m: MeshKit, p: Vector3, r: float, c: Color, n := 8) -> void:
	for i in n: var a := TAU * i / n; m.xf = Transform3D(Basis(Vector3.UP, a), p); m.paint(c, 0.75, 0.15).box(Vector3(0, 0, -r), Vector3(0.17, 0.11, 0.12), 0.015, Vector2(0.9, 0.7), Vector2(0, 0.02)); m.paint(GLASS, 0.05, 0.3).box(Vector3(0, 0.005, -r - 0.055), Vector3(0.12, 0.05, 0.012)); m.xf = Transform3D.IDENTITY
static func roll(m: MeshKit, a: Vector3, b: Vector3, r: float, c: Color) -> void:       # rolled canvas with straps
	m.paint(c, 0.98).lathe(a, b - a, [[0, 0], [0, r * 0.7], [0.02, r * 0.96], [a.distance_to(b) * 0.25, r], [a.distance_to(b) * 0.5, r * 0.94], [a.distance_to(b) * 0.75, r], [a.distance_to(b) - 0.02, r * 0.96], [a.distance_to(b), r * 0.7], [a.distance_to(b), 0]], 14); if m.lod == 0: m.paint(c.darkened(0.5), 0.9); for t in [0.2, 0.8]: var q := a.lerp(b, t); m.cyl(q - (b - a).normalized() * 0.02, q + (b - a).normalized() * 0.02, r * 1.05, r * 1.05, 14)
static func bag(m: MeshKit, p: Vector3, s: Vector3, c: Color) -> void: m.paint(c, 0.98).box(p, s, minf(s.x, minf(s.y, s.z)) * 0.32, Vector2(0.9, 0.86)); if m.lod == 0: m.paint(c.darkened(0.4), 0.9); for t in [-0.25, 0.25]: m.box(p + Vector3(s.x * t, 0, 0), Vector3(0.03, s.y * 1.02, s.z * 1.02))
static func rcws(t: MeshKit, p: Vector3, c: Color) -> void:                # machine gun with sight and ammunition box
	t.paint(c, 0.7, 0.2).lathe(p, Vector3.UP, [[0, 0.17], [0.10, 0.15], [0.12, 0.09], [0.26, 0.08], [0.26, 0]], 14); t.box(p + Vector3(0.0, 0.34, 0.02), Vector3(0.14, 0.18, 0.42), 0.02); t.paint(STEEL, 0.45, 0.6).box(p + Vector3(0, 0.42, -0.10), Vector3(0.09, 0.12, 0.62), 0.015); t.cyl(p + Vector3(0, 0.43, -0.4), p + Vector3(0, 0.43, -1.25), 0.020, 0.017, 8); t.cyl(p + Vector3(0, 0.43, -0.4), p + Vector3(0, 0.43, -0.75), 0.034, 0.034, 8); t.cyl(p + Vector3(0, 0.43, -1.22), p + Vector3(0, 0.43, -1.34), 0.03, 0.03, 8)
	if t.lod == 0: t.paint(c.darkened(0.12), 0.8, 0.1).box(p + Vector3(0.18, 0.36, 0.0), Vector3(0.18, 0.22, 0.30), 0.02); t.paint(c, 0.7, 0.2).box(p + Vector3(-0.19, 0.42, -0.05), Vector3(0.17, 0.20, 0.30), 0.03); t.paint(GLASS, 0.04, 0.4).box(p + Vector3(-0.19, 0.44, -0.205), Vector3(0.11, 0.10, 0.01))

static func tank(l: int) -> Dictionary:
	var c := tone(); var d := c.darkened(0.10); var m := kit(l); var hi := l == 0
	track(m, 1.44, 0.60, [-2.05, -1.25, -0.45, 0.35, 1.15, 1.95], 0.36, Vector3(-2.88, 0.66, 0.31), Vector3(2.86, 0.68, 0.33), d)
	m.paint(c.darkened(0.25), 0.8, 0.1).prism(P([-3.05, 0.55, -3.42, 0.95, -3.0, 1.10, 3.1, 1.10, 3.1, 0.62, 2.7, 0.42, -2.6, 0.42]), -1.08, 1.08)
	m.paint(c, 0.78, 0.10)                                       # upper hull: sloped nose, flat deck
	m.loft([[Vector3(-1.72, 1.02, -3.30), Vector3(1.72, 1.02, -3.30), Vector3(1.72, 0.92, -3.44), Vector3(-1.72, 0.92, -3.44)], [Vector3(-1.76, 1.40, -2.05), Vector3(1.76, 1.40, -2.05), Vector3(1.76, 1.00, -2.05), Vector3(-1.76, 1.00, -2.05)], [Vector3(-1.76, 1.45, -1.2), Vector3(1.76, 1.45, -1.2), Vector3(1.78, 1.02, -1.2), Vector3(-1.78, 1.02, -1.2)], [Vector3(-1.74, 1.45, 3.12), Vector3(1.74, 1.45, 3.12), Vector3(1.76, 1.02, 3.22), Vector3(-1.76, 1.02, 3.22)]])
	for s in [-1.0, 1.0]:                                        # side armour: thick blocks in front, rubber behind
		for i in 7:
			var z0 := -3.02 + i * 0.86; var th := 0.13 if i < 3 else 0.055; m.paint(c if i % 2 == 0 else c.lightened(0.025), 0.80, 0.08); if i > 2: m.paint(c.darkened(0.06), 0.9)
			var lo := 0.60 if i > 0 else 0.72; m.slab(P([z0 * -s, 1.36, (z0 + 0.835) * -s, 1.36, (z0 + 0.835) * -s, lo, (z0 + 0.78) * -s, lo - 0.05, (z0 + 0.06) * -s, lo - 0.05, z0 * -s, lo]), Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * (1.80 + th * 0.5), 0, 0)), th, 0.018)
			if hi: m.paint(STEEL, 0.6, 0.4); for q in [0.18, 0.65]: m.cyl(Vector3(s * (1.80 + th), 1.27, z0 + q), Vector3(s * (1.815 + th), 1.27, z0 + q), 0.026, 0.022, 6)
		m.paint(d, 0.85, 0.05); m.slab(P([-0.33, -0.30, 0.33, -0.30, 0.33, 0.22, -0.33, 0.22]), Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(s * 1.45, 0.92, -3.49)), 0.03, 0.006); m.slab(P([-0.33, -0.30, 0.33, -0.30, 0.33, 0.22, -0.33, 0.22]), Transform3D(Basis(Vector3.UP, PI), Vector3(s * 1.45, 0.95, 3.27)), 0.03, 0.006)
		if hi:
			m.paint(c.lightened(0.03), 0.8, 0.08); m.box(Vector3(s * 1.47, 1.56, 1.35), Vector3(0.44, 0.20, 1.25), 0.03); m.box(Vector3(s * 1.47, 1.55, 0.05), Vector3(0.40, 0.17, 0.95), 0.03); m.paint(STEEL, 0.6, 0.5); for z in [-0.25, 0.35, 0.95, 1.75]: m.box(Vector3(s * 1.695, 1.56, z), Vector3(0.015, 0.09, 0.06), 0.004)
			m.paint(Color(0.10, 0.085, 0.07), 0.55, 0.6); m.pipe([Vector3(s * 1.05, 1.47, -1.75), Vector3(s * 1.22, 1.49, -1.0), Vector3(s * 1.20, 1.49, 0.6), Vector3(s * 1.12, 1.49, 1.6), Vector3(s * 1.0, 1.47, 2.2)], 0.021, 7)
			for k in 2: m.paint(STEEL, 0.6, 0.6).lathe(Vector3(s * (0.72 + k * 0.0), 0.72 if k else 0.78, -3.28 if k == 0 else 3.12), Vector3(0, 0, -1 if k == 0 else 1), [[0, 0.09], [0.10, 0.08], [0.16, 0.05], [0.16, 0]], 12)
			m.paint(Color(0.30, 0.02, 0.015), 0.3).box(Vector3(s * 1.55, 1.24, 3.24), Vector3(0.15, 0.09, 0.03), 0.01)
	lampset(m, Vector3(1.18, 1.36, -2.62), 0.095)
	# armour bricks across the nose
	for r in (3 if hi else 0): for i in 8: m.xf = Transform3D(Basis(Vector3.RIGHT, -0.295), Vector3(-1.19 + i * 0.34, 1.155 + r * 0.092, -3.06 + r * 0.30)); m.paint(c.lightened(0.02 * ((i + r) % 3)), 0.82, 0.08).box(Vector3(0, 0.055, 0), Vector3(0.315, 0.075, 0.275), 0.014); m.xf = Transform3D.IDENTITY
	if hi:
		hatch(m, Vector3(0, 1.44, -1.55), 0.29, c); for i in 3: m.xf = Transform3D(Basis(Vector3.UP, (1 - i) * 0.5), Vector3((i - 1) * 0.26, 1.47, -1.95 + absf(i - 1) * 0.06)); m.paint(c, 0.7, 0.2).box(Vector3.ZERO, Vector3(0.20, 0.10, 0.11), 0.015); m.paint(GLASS, 0.05, 0.3).box(Vector3(0, 0.01, -0.06), Vector3(0.15, 0.05, 0.01)); m.xf = Transform3D.IDENTITY
		for s in [-1.0, 1.0]:                                # engine deck: two grilles with slats
			m.paint(c.darkened(0.55), 0.9).box(Vector3(s * 0.55, 1.455, 2.42), Vector3(0.94, 0.02, 1.05)); m.paint(d, 0.7, 0.2); for i in 13: m.xf = Transform3D(Basis(Vector3.RIGHT, 0.55), Vector3(s * 0.55, 1.478, 1.95 + i * 0.079)); m.box(Vector3.ZERO, Vector3(0.92, 0.010, 0.060)); m.xf = Transform3D.IDENTITY
			m.box(Vector3(s * 0.55, 1.47, 1.88), Vector3(1.0, 0.045, 0.05), 0.01); m.box(Vector3(s * 0.55, 1.47, 2.96), Vector3(1.0, 0.045, 0.05), 0.01); m.box(Vector3(s * 1.05, 1.47, 2.42), Vector3(0.05, 0.045, 1.1), 0.01); m.box(Vector3(s * 0.05, 1.47, 2.42), Vector3(0.05, 0.045, 1.1), 0.01)
		bolts(m, Vector3(-1.0, 1.45, 1.76), Vector3(1.0, 1.45, 1.76), 12, Vector3.UP); m.paint(STEEL, 0.8, 0.4).box(Vector3(0.0, 1.10, 3.24), Vector3(1.5, 0.42, 0.10), 0.02); for i in 9: m.paint(Color(0.05, 0.045, 0.04), 0.8, 0.3).box(Vector3(-0.64 + i * 0.16, 1.10, 3.30), Vector3(0.10, 0.34, 0.02))
		m.paint(Color(0.17, 0.115, 0.07), 0.95).cyl(Vector3(-1.15, 0.80, 3.42), Vector3(1.15, 0.80, 3.42), 0.115, 0.105, 12); m.paint(STEEL, 0.6, 0.5); for x in [-0.7, 0.7]: m.cyl(Vector3(x - 0.02, 0.80, 3.42), Vector3(x + 0.02, 0.80, 3.42), 0.125, 0.125, 12)
	m.team().box(Vector3(0, 1.462, 3.05), Vector3(0.95, 0.02, 0.10))
	# turret, turns at (0, 1.46, -0.25)
	var t := kit(l); t.paint(c, 0.78, 0.10); t.lathe(Vector3(0, -0.03, 0), Vector3.UP, [[0, 1.10], [0.10, 1.10], [0.10, 0]], 28)
	var ring := func(y: float, k: float, f: float, bz: float) -> Array:
		var o := []
		for q in [[0.40, -1.62 + f], [1.22, -1.05 + f * 0.8], [1.46, -0.35], [1.46, 0.55], [1.30, 1.25], [1.18, bz], [-1.18, bz], [-1.30, 1.25], [-1.46, 0.55], [-1.46, -0.35], [-1.22, -1.05 + f * 0.8], [-0.40, -1.62 + f]]: o.append(Vector3(q[0] * k, y, q[1]))
		return o
	t.loft([ring.call(0.06, 0.92, 0.20, 1.95), ring.call(0.20, 1.0, 0.0, 2.05), ring.call(0.44, 0.97, 0.20, 2.05), ring.call(0.66, 0.80, 0.62, 1.98)])
	for s in [-1.0, 1.0]:
		var yaw: float = s * -0.608
		for i in 3:                                              # wedge armour on the cheeks
			t.xf = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.36), Vector3(s * (0.58 + i * 0.262), 0.335, -1.53 + i * 0.182)); t.paint(c.lightened(0.018 * (i % 2)), 0.82, 0.08).box(Vector3.ZERO, Vector3(0.305, 0.40, 0.15), 0.022, Vector2(1, 0.75)); t.xf = Transform3D.IDENTITY
		if hi:
			for i in 4: t.xf = Transform3D(Basis(Vector3.UP, s * (-0.35 - i * 0.16)) * Basis(Vector3.RIGHT, 0.5), Vector3(s * (1.40 - 0.01 * i), 0.44, -0.02 + i * 0.135)); t.paint(STEEL.lerp(c, 0.5), 0.6, 0.3).cyl(Vector3(0, 0, 0.02), Vector3(0, 0, -0.24), 0.048, 0.048, 10); t.paint(Color(0.02, 0.02, 0.02)).cyl(Vector3(0, 0, -0.24), Vector3(0, 0, -0.243), 0.038, 0.038, 10); t.xf = Transform3D.IDENTITY
			t.paint(c, 0.8, 0.08); t.box(Vector3(s * 1.33, 0.42, 1.25), Vector3(0.24, 0.32, 1.1), 0.03, Vector2(0.8, 0.96), Vector2(-s * 0.05, 0)); t.paint(STEEL, 0.6, 0.5); for z in [0.95, 1.55]: t.box(Vector3(s * 1.46, 0.45, z), Vector3(0.02, 0.10, 0.06), 0.005)
			for y in [0.18, 0.36, 0.54]: t.pipe([Vector3(s * 1.16, y, 2.03), Vector3(s * 1.16, y, 2.58), Vector3(0, y, 2.62)], 0.014, 5)                                     # basket behind the turret
			for x in [0.05, 0.6, 1.14]: t.cyl(Vector3(s * x, 0.16, 2.60), Vector3(s * x, 0.56, 2.60), 0.014, 0.014, 5)
			aerial(t, Vector3(s * 0.88, 0.66, 1.80), 2.3 if s > 0 else 1.9)
	if hi:
		var v := canvas(); bag(t, Vector3(-0.68, 0.36, 2.32), Vector3(0.72, 0.32, 0.42), v); bag(t, Vector3(0.12, 0.33, 2.33), Vector3(0.62, 0.27, 0.40), v.darkened(0.12)); roll(t, Vector3(0.52, 0.36, 2.32), Vector3(1.10, 0.36, 2.32), 0.15, v.lightened(0.05)); t.paint(Color(0.12, 0.13, 0.075), 0.7, 0.2).box(Vector3(0.80, 0.72, 1.62), Vector3(0.22, 0.16, 0.42), 0.02)
		t.paint(c, 0.75, 0.12).box(Vector3(-0.62, 0.78, -0.42), Vector3(0.40, 0.30, 0.44), 0.035, Vector2(0.92, 0.9)); t.paint(GLASS, 0.04, 0.4).box(Vector3(-0.62, 0.80, -0.65), Vector3(0.26, 0.17, 0.02), 0.005); t.paint(d, 0.7, 0.15).box(Vector3(-0.62, 0.945, -0.44), Vector3(0.44, 0.03, 0.52), 0.01)       # gunner's sight
		t.paint(c, 0.75, 0.12).lathe(Vector3(0.10, 0.64, -0.10), Vector3.UP, [[0, 0.15], [0.10, 0.14], [0.10, 0.125], [0.40, 0.125], [0.44, 0.10], [0.44, 0]], 16); t.paint(GLASS, 0.04, 0.4).box(Vector3(0.10, 0.94, -0.225), Vector3(0.13, 0.13, 0.02), 0.004)                                                          # commander's sight
		t.paint(STEEL, 0.6, 0.4).cyl(Vector3(0, 0.66, 1.75), Vector3(0, 1.12, 1.75), 0.018, 0.014, 6); t.box(Vector3(0, 1.14, 1.75), Vector3(0.05, 0.07, 0.10), 0.01)
		t.paint(c.lightened(0.02), 0.8, 0.08); for i in 6: t.box(Vector3(-0.48 + (i % 3) * 0.36, 0.695, 1.05 + (i / 3) * 0.32), Vector3(0.33, 0.06, 0.29), 0.012)
	hatch(t, Vector3(0.52, 0.72, 0.28), 0.30, c); t.paint(c, 0.75, 0.12).lathe(Vector3(0.52, 0.62, 0.28), Vector3.UP, [[0, 0.44], [0.10, 0.42], [0.10, 0]], 24); hatch(t, Vector3(-0.52, 0.65, 0.35), 0.28, c)
	if hi: scopes(t, Vector3(0.52, 0.77, 0.28), 0.39, c, 7)
	rcws(t, Vector3(-0.52, 0.72, 0.02) if not hi else Vector3(0.52, 0.80, -0.22), d)
	t.team().box(Vector3(-0.52, 0.672, 0.86), Vector3(0.42, 0.02, 0.24)); for s in [-1.0, 1.0]: t.box(Vector3(s * 1.445, 0.44, 0.62) if not hi else Vector3(s * 1.448, 0.36, 0.60), Vector3(0.02, 0.16, 0.22))
	var g := kit(l); g.paint(c, 0.75, 0.12)
	g.loft([[Vector3(-0.32, -0.20, 0.35), Vector3(0.32, -0.20, 0.35), Vector3(0.32, 0.20, 0.35), Vector3(-0.32, 0.20, 0.35)], [Vector3(-0.30, -0.20, -0.22), Vector3(0.30, -0.20, -0.22), Vector3(0.30, 0.20, -0.22), Vector3(-0.30, 0.20, -0.22)], [Vector3(-0.17, -0.15, -0.42), Vector3(0.17, -0.15, -0.42), Vector3(0.17, 0.15, -0.42), Vector3(-0.17, 0.15, -0.42)]])
	g.paint(c.darkened(0.04), 0.72, 0.18).lathe(Vector3(0, 0, -0.38), Vector3.FORWARD, [[0, 0.135], [0.05, 0.13], [1.45, 0.112], [1.45, 0.150], [1.50, 0.158], [2.05, 0.158], [2.10, 0.150], [2.10, 0.105], [4.05, 0.090], [4.05, 0.104], [4.22, 0.104], [4.22, 0.062], [4.02, 0.058]], 22)
	if hi:
		g.paint(STEEL, 0.6, 0.4); for i in 6: var z: float = [-0.75, -1.1, -1.45, -2.75, -3.3, -3.85][i]; g.lathe(Vector3(0, 0, z), Vector3.FORWARD, [[0, 0.10], [0, 0.128 - 0.004 * i], [0.035, 0.128 - 0.004 * i], [0.035, 0.10]], 18)
		g.box(Vector3(0, 0.115, -4.30), Vector3(0.07, 0.05, 0.10), 0.01); g.paint(Color(0.02, 0.02, 0.02)).cyl(Vector3(0.22, 0.03, -0.42), Vector3(0.22, 0.03, -0.50), 0.03, 0.03, 8)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.46, -0.25), "bp": Vector3(0, 0.36, -1.15), "muzzle": 4.7}

## Side plate given as [z, y] pairs, mirrored for both sides; x is the outer face.
static func side(m: MeshKit, pts: Array, x: float, th: float, bev := 0.015) -> void:
	for s in [-1.0, 1.0]:
		var o := PackedVector2Array()
		for i in range(0, pts.size(), 2): o.append(Vector2(-s * pts[i], pts[i + 1]))
		m.slab(o, Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * (x - th * 0.5), 0, 0)), th, bev)
static func arch(z: float, y: float, r: float, low: float) -> Array:      # opening over a wheel, front to back
	var o := []; var a0 := asin(clampf((low - y) / r, -1.0, 1.0))
	for i in 11: var a := lerpf(PI - a0, a0, i / 10.0); o.append_array([z + cos(a) * r, y + sin(a) * r])
	return o
static func rung(z: float, w: float, y0: float, y1: float, e := 0.7, n := 16, x := 0.0) -> Array:      # rounded cross-section
	var o := []; var c := (y0 + y1) * 0.5; var h := (y1 - y0) * 0.5
	for i in n: var a := TAU * (i + 0.5) / n; o.append(Vector3(x + w * signf(cos(a)) * pow(absf(cos(a)), e), c + h * signf(sin(a)) * pow(absf(sin(a)), e), z))
	return o
static func sect(z: float, pts: Array) -> Array:                         # mirrored cross-section from [x, y] pairs, bottom to top
	var o := []
	for i in range(0, pts.size(), 2): o.append(Vector3(pts[i], pts[i + 1], z))
	for i in range(pts.size() - 2, -1, -2): o.append(Vector3(-pts[i], pts[i + 1], z))
	return o
static func cabin(m: MeshKit, c: Color, z0: float, z1: float, w0: float, y0: float, zt0: float, zt1: float, w1: float, y1: float, post := 0.0) -> void:      # glass house with posts and a roof
	var lo := [Vector3(-w0, y0, z0), Vector3(w0, y0, z0), Vector3(w0, y0, z1), Vector3(-w0, y0, z1)]; var hi := [Vector3(-w1, y1, zt0), Vector3(w1, y1, zt0), Vector3(w1, y1, zt1), Vector3(-w1, y1, zt1)]
	m.paint(GLASS, 0.05, 0.25).loft([lo, hi], true, false); m.paint(c, 0.55, 0.2)
	for i in 4: m.cyl(lo[i], hi[i], 0.055, 0.048, 8)
	m.loft([rect(w1 + 0.05, y1 - 0.03, zt0 - 0.05, zt1 + 0.05), rect(w1 + 0.05, y1 + 0.02, zt0 - 0.05, zt1 + 0.05), rect(w1 - 0.06, y1 + 0.075, zt0 + 0.08, zt1 - 0.08)])
	if post != 0.0:
		var t := (post - z0) / (z1 - z0); for s in [-1.0, 1.0]: m.cyl(Vector3(s * w0, y0, post), Vector3(s * w1, y1, lerpf(zt0, zt1, t)), 0.05, 0.045, 8)
	m.paint(RUBBER, 0.9); m.cyl(lo[0] + Vector3(0, 0.02, -0.015), lo[1] + Vector3(0, 0.02, -0.015), 0.02, 0.02, 6)
	if m.lod == 0: for x in [-0.45, 0.35]: m.cyl(Vector3(x * w0, y0 + 0.03, z0 - 0.02), Vector3(x * w0 + 0.28, lerpf(y0, y1, 0.62), lerpf(z0, zt0, 0.62) - 0.03), 0.011, 0.009, 5)
static func rect(w: float, y: float, z0: float, z1: float) -> Array: return [Vector3(-w, y, z0), Vector3(w, y, z0), Vector3(w, y, z1), Vector3(-w, y, z1)]
static func can(m: MeshKit, p: Vector3) -> void:                          # fuel can
	m.box(p, Vector3(0.17, 0.44, 0.34), 0.03); if m.lod == 0: m.box(p + Vector3(0, 0.25, 0), Vector3(0.05, 0.05, 0.22), 0.01)

static func gun(l: int) -> Dictionary:
	var o := Models.pickup(l); var c := tone().lerp(Color(0.52, 0.48, 0.40), 0.45); var m := kit(l); m.camo = false; var hi := l == 0
	for s in [-1.0, 1.0]: for z in [-1.65, 1.55]: tyre(m, Vector3(s * 0.84, 0.46, z), 0.46, 0.29, c.darkened(0.25))
	m.paint(Color(0.05, 0.048, 0.045), 0.9).box(Vector3(0, 0.72, 0), Vector3(1.1, 0.24, 4.7), 0.02); m.box(Vector3(0, 0.98, -1.65), Vector3(1.6, 0.30, 1.4)); m.box(Vector3(0, 0.95, 0.0), Vector3(1.72, 0.55, 1.6)); m.cyl(Vector3(-0.8, 0.46, 1.55), Vector3(0.8, 0.46, 1.55), 0.07, 0.07, 8); m.cyl(Vector3(-0.8, 0.46, -1.65), Vector3(0.8, 0.46, -1.65), 0.06, 0.06, 8)
	m.paint(c, 0.5, 0.25); side(m, [-2.50, 0.66] + arch(-1.65, 0.46, 0.585, 0.60) + arch(1.55, 0.46, 0.585, 0.60) + [2.50, 0.68, 2.50, 1.40, 0.62, 1.40, 0.60, 1.34, -0.95, 1.33, -2.28, 1.20, -2.50, 1.06], 0.935, 0.07, 0.022)
	m.loft([sect(-0.93, [0.88, 1.18, 0.88, 1.335, 0.45, 1.375]), sect(-1.6, [0.88, 1.10, 0.88, 1.27, 0.45, 1.33]), sect(-2.28, [0.87, 1.0, 0.87, 1.195, 0.45, 1.24]), sect(-2.50, [0.86, 0.95, 0.86, 1.05, 0.45, 1.09])]); m.box(Vector3(0, 1.20, 2.47), Vector3(1.78, 0.46, 0.07), 0.02)
	cabin(m, c, -0.93, 0.56, 0.86, 1.34, -0.36, 0.42, 0.72, 1.90, 0.02)
	m.paint(Color(0.06, 0.058, 0.055), 0.85, 0.2).box(Vector3(0, 0.93, 1.55), Vector3(1.74, 0.05, 1.85)); m.box(Vector3(0, 1.17, 0.64), Vector3(1.74, 0.42, 0.05)); m.box(Vector3(0, 0.90, -2.50), Vector3(1.24, 0.28, 0.06), 0.01); m.paint(STEEL, 0.6, 0.5).box(Vector3(0, 0.68, -2.58), Vector3(1.80, 0.20, 0.16), 0.04); m.box(Vector3(0, 0.68, 2.58), Vector3(1.70, 0.16, 0.12), 0.03)
	lampset(m, Vector3(0.72, 0.92, -2.545), 0.105, false)
	if hi:
		m.paint(STEEL, 0.55, 0.5); for y in [0.74, 1.12]: m.cyl(Vector3(-0.62, y, -2.74), Vector3(0.62, y, -2.74), 0.032, 0.032, 8)
		for i in 6: m.box(Vector3(-0.5 + i * 0.2, 0.90, -2.535), Vector3(0.022, 0.24, 0.02))
		for s in [-1.0, 1.0]:
			m.paint(STEEL, 0.55, 0.5); m.pipe([Vector3(s * 0.62, 0.60, -2.62), Vector3(s * 0.62, 1.12, -2.74)], 0.035, 8); m.pipe([Vector3(s * 0.80, 1.40, 0.70), Vector3(s * 0.74, 2.02, 0.70), Vector3(0, 2.04, 0.70)], 0.032, 8)
			m.paint(Color(0.025, 0.024, 0.022), 0.9); for z in [-0.90, 0.06, 0.60]: m.box(Vector3(s * 0.937, 0.98, z), Vector3(0.006, 0.66, 0.014))      # door gaps
			m.paint(STEEL, 0.5, 0.4); for z in [-0.08, 0.50]: m.box(Vector3(s * 0.945, 1.20, z), Vector3(0.025, 0.03, 0.12), 0.008)
			m.box(Vector3(s * 1.05, 1.44, -0.72), Vector3(0.17, 0.20, 0.07), 0.025); m.cyl(Vector3(s * 0.90, 1.38, -0.70), Vector3(s * 1.0, 1.42, -0.72), 0.015, 0.015, 5); m.paint(Color(0.35, 0.02, 0.015), 0.25).box(Vector3(s * 0.84, 1.18, 2.515), Vector3(0.11, 0.26, 0.02), 0.006)
			m.paint(c.darkened(0.35), 0.9); m.box(Vector3(s * 0.93, 0.56, 0.0), Vector3(0.10, 0.06, 1.7), 0.015)
		var v := canvas(); bag(m, Vector3(-0.35, 2.06, 0.02), Vector3(0.62, 0.20, 0.46), v); roll(m, Vector3(0.05, 2.08, 0.05), Vector3(0.62, 2.08, 0.05), 0.12, v.darkened(0.15)); m.paint(Color(0.13, 0.14, 0.08), 0.75, 0.1); for x in [-0.72, -0.52]: can(m, Vector3(x, 1.18, 0.92))
		m.paint(Color(0.15, 0.155, 0.09), 0.8, 0.1); m.box(Vector3(0.58, 1.08, 0.95), Vector3(0.42, 0.24, 0.40), 0.015); m.box(Vector3(0.56, 1.06, 2.15), Vector3(0.46, 0.22, 0.36), 0.015); aerial(m, Vector3(0.80, 1.36, -1.05), 1.5)
	m.paint(STEEL, 0.6, 0.5).lathe(Vector3(0, 0.95, 1.45), Vector3.UP, [[0, 0.30], [0.03, 0.30], [0.05, 0.10], [0.76, 0.065], [0.76, 0]], 14); m.team().box(Vector3(0, 1.345, -1.6), Vector3(0.62, 0.012, 0.50)); o["hull"] = m.done(); return o

static func truck(l: int) -> Dictionary:
	var c := tone(); var m := kit(l); var hi := l == 0
	for s in [-1.0, 1.0]: for z in [-2.35, 1.15, 2.4]: tyre(m, Vector3(s * 1.02, 0.55, z), 0.55, 0.36, c.darkened(0.2))
	m.paint(Color(0.055, 0.052, 0.048), 0.85, 0.3); for s in [-1.0, 1.0]: m.box(Vector3(s * 0.40, 0.90, 0.1), Vector3(0.10, 0.24, 6.7), 0.01)
	for z in [-2.35, 1.15, 2.4]: m.cyl(Vector3(-0.95, 0.55, z), Vector3(0.95, 0.55, z), 0.085, 0.085, 10); m.ball(Vector3(0, 0.55, z), Vector3(0.24, 0.22, 0.24), 10)
	m.box(Vector3(0, 1.20, -2.35), Vector3(1.5, 0.6, 1.8)); m.cyl(Vector3(0, 0.72, -1.4), Vector3(0, 0.55, 2.4), 0.05, 0.05, 8)
	m.paint(c, 0.62, 0.15); side(m, [-3.40, 0.98] + arch(-2.35, 0.58, 0.72, 0.86) + [-1.52, 0.86, -1.28, 0.86, -1.28, 1.80, -2.28, 1.78, -2.36, 1.44, -3.26, 1.38, -3.40, 1.28], 1.17, 0.09, 0.025)
	m.loft([sect(-2.26, [0.80, 1.35, 0.80, 1.72, 0.50, 1.82]), sect(-2.8, [0.76, 1.30, 0.76, 1.66, 0.48, 1.76]), sect(-3.36, [0.70, 0.98, 0.70, 1.56, 0.45, 1.65]), sect(-3.44, [0.66, 0.98, 0.66, 1.50, 0.42, 1.58])]); m.box(Vector3(0, 1.35, -1.31), Vector3(2.2, 0.9, 0.07), 0.02)
	cabin(m, c, -2.24, -1.28, 1.08, 1.80, -2.08, -1.30, 1.0, 2.50); m.paint(c, 0.62, 0.15); m.box(Vector3(0, 2.15, -1.27), Vector3(2.0, 0.72, 0.05), 0.015)
	m.paint(Color(0.045, 0.043, 0.04), 0.85, 0.2).box(Vector3(0, 1.25, -3.445), Vector3(1.0, 0.44, 0.03)); m.paint(STEEL, 0.65, 0.45).box(Vector3(0, 0.86, -3.52), Vector3(2.3, 0.24, 0.17), 0.04); lampset(m, Vector3(0.92, 1.20, -3.44), 0.115)
	if hi:
		m.paint(c.darkened(0.15), 0.6, 0.2); for i in 9: m.box(Vector3(-0.44 + i * 0.11, 1.25, -3.465), Vector3(0.035, 0.46, 0.03), 0.006)
		for s in [-1.0, 1.0]:
			m.paint(Color(0.025, 0.024, 0.022), 0.9); for z in [-2.16, -1.36]: m.box(Vector3(s * 1.172, 1.35, z), Vector3(0.006, 0.86, 0.014))
			m.paint(STEEL, 0.55, 0.4).box(Vector3(s * 1.185, 1.55, -1.46), Vector3(0.025, 0.035, 0.13), 0.008); m.pipe([Vector3(s * 1.10, 1.95, -2.12), Vector3(s * 1.38, 2.0, -2.25), Vector3(s * 1.38, 2.35, -2.25)], 0.014, 5); m.box(Vector3(s * 1.40, 2.17, -2.27), Vector3(0.19, 0.34, 0.05), 0.02)
			m.paint(c.darkened(0.2), 0.8, 0.2).box(Vector3(s * 0.95, 0.72, -1.42), Vector3(0.36, 0.05, 0.42), 0.01); m.paint(STEEL.lerp(c, 0.5), 0.6, 0.3).cyl(Vector3(s * 0.88, 0.88, -0.85), Vector3(s * 0.88, 0.88, 0.30), 0.27, 0.27, 18); m.paint(Color(0.35, 0.02, 0.015), 0.25).box(Vector3(s * 1.0, 0.98, 3.42), Vector3(0.20, 0.10, 0.03), 0.01)
			m.paint(Color(0.04, 0.038, 0.035), 0.95).box(Vector3(s * 1.02, 0.70, 3.15), Vector3(0.40, 0.45, 0.02))
		m.paint(Color(0.09, 0.075, 0.06), 0.6, 0.6); m.pipe([Vector3(-1.05, 0.95, -1.15), Vector3(-1.05, 2.75, -1.15), Vector3(-1.05, 2.86, -1.05)], 0.065, 10); m.paint(STEEL, 0.7, 0.4).lathe(Vector3(-1.05, 1.35, -1.15), Vector3.UP, [[0, 0.07], [0, 0.12], [0.75, 0.12], [0.75, 0.07]], 14); aerial(m, Vector3(0.95, 2.55, -1.5), 1.8)
	m.paint(Color(0.16, 0.115, 0.075), 0.95).box(Vector3(0, 1.10, 1.15), Vector3(2.36, 0.08, 4.40)); m.paint(c.darkened(0.06), 0.8, 0.1)
	for s in [-1.0, 1.0]:                                        # drop sides with ribs
		m.box(Vector3(s * 1.19, 1.38, 1.15), Vector3(0.05, 0.52, 4.42), 0.012); if hi: for i in 8: m.box(Vector3(s * 1.225, 1.38, -0.95 + i * 0.6), Vector3(0.035, 0.54, 0.06), 0.01)
	m.box(Vector3(0, 1.38, 3.36), Vector3(2.38, 0.52, 0.05), 0.012); m.box(Vector3(0, 1.38, -1.06), Vector3(2.38, 0.52, 0.05), 0.012)
	var v := canvas(); var rings := []; var n := 17 if hi else 7                                # canvas sagging between five hoops
	for k in n:
		var z := lerpf(-1.05, 1.95, float(k) / (n - 1)); var sag := 0.045 * absf(sin(PI * 4.0 * k / (n - 1))) if hi else 0.0; var r := []
		for i in 15: var a := PI * i / 14.0; r.append(Vector3(-1.21 * signf(cos(a)) * pow(absf(cos(a)), 0.42) * (1.0 - sag * 0.8), 1.50 + (1.32 - sag) * pow(sin(a), 0.42), z))
		rings.append(r)
	m.paint(v, 0.98).loft(rings, false, false); for i in 14: m.tri(rings[0][i], rings[0][i + 1], Vector3(0, 1.5, -1.05), Vector3.FORWARD)
	if hi: m.paint(v.darkened(0.45), 0.95); for k in [0, 4, 8, 12, 16]: for i in 14: m.cyl(rings[k][i], rings[k][i + 1], 0.014, 0.014, 4, false)
	Models.crate(m, Vector3(-0.55, 1.52, 2.75), 0.72); Models.crate(m, Vector3(0.45, 1.46, 2.85), 0.62); Models.crate(m, Vector3(0.0, 1.46, 2.1), 0.62); m.team().box(Vector3(0, 2.60, -1.68), Vector3(0.95, 0.02, 0.40)); return {"hull": m.done()}

static func aa(l: int) -> Dictionary:
	var c := tone(); var m := kit(l); var hi := l == 0
	for s in [-1.0, 1.0]: for z in [-2.6, -1.2, 1.2, 2.6]: tyre(m, Vector3(s * 1.10, 0.58, z), 0.58, 0.40, c.darkened(0.2))
	m.paint(Color(0.05, 0.048, 0.045), 0.9); for z in [-2.6, -1.2, 1.2, 2.6]: m.cyl(Vector3(-1.0, 0.58, z), Vector3(1.0, 0.58, z), 0.09, 0.09, 8)
	var sc := func(z: float, k: float, lo: float, top: float) -> Array: return sect(z, [0.70 * k, lo, 0.76 * k, 1.16, 1.30 * k, 1.24, 1.31 * k, minf(1.46, top - 0.05), 1.08 * k, top])
	m.paint(c, 0.74, 0.12).loft([sc.call(-3.78, 0.84, 0.95, 1.36), sc.call(-3.52, 0.95, 0.62, 1.52), sc.call(-2.92, 1.0, 0.50, 1.62), sc.call(-2.32, 1.0, 0.50, 2.06), sc.call(-0.95, 1.0, 0.50, 2.08), sc.call(-0.60, 1.0, 0.50, 1.86), sc.call(3.45, 1.0, 0.52, 1.84), sc.call(3.66, 0.95, 0.85, 1.62)])
	m.paint(GLASS, 0.05, 0.25); for x in [-0.52, 0.52]: m.xf = Transform3D(Basis(Vector3.RIGHT, -0.635), Vector3(x, 1.855, -2.655)); m.box(Vector3.ZERO, Vector3(0.88, 0.03, 0.52), 0.01); m.xf = Transform3D.IDENTITY
	for s in [-1.0, 1.0]: m.xf = Transform3D(Basis(Vector3.BACK, s * 0.37), Vector3(s * 1.195, 1.78, -1.90)); m.box(Vector3.ZERO, Vector3(0.025, 0.30, 0.52), 0.01); m.xf = Transform3D.IDENTITY
	lampset(m, Vector3(0.98, 1.36, -3.70), 0.10)
	if hi:
		for s in [-1.0, 1.0]:
			m.paint(Color(0.025, 0.024, 0.022), 0.9); for z in [-2.30, -1.42]: m.box(Vector3(s * 1.313, 1.35, z), Vector3(0.006, 0.20, 0.014))
			m.paint(c.lightened(0.03), 0.8, 0.1); for z in [-0.45, 0.45, 1.35, 2.25]: m.box(Vector3(s * 1.34, 1.40, z + 0.1), Vector3(0.14, 0.32, 0.80), 0.02)
			m.paint(STEEL, 0.6, 0.5); for z in [-0.45, 0.45, 1.35, 2.25]: m.box(Vector3(s * 1.415, 1.44, z + 0.1), Vector3(0.015, 0.08, 0.06), 0.004)
			m.pipe([Vector3(s * 1.12, 1.95, -2.35), Vector3(s * 1.42, 2.0, -2.5)], 0.016, 5); m.box(Vector3(s * 1.45, 2.05, -2.52), Vector3(0.17, 0.30, 0.05), 0.02); m.paint(Color(0.35, 0.02, 0.015), 0.25).box(Vector3(s * 1.05, 1.35, 3.60), Vector3(0.18, 0.10, 0.08), 0.01)
			m.paint(c.darkened(0.3), 0.85); for z in [-1.9, 1.9]: m.box(Vector3(s * 1.18, 0.80, z), Vector3(0.14, 0.05, 0.38), 0.01)
		hatch(m, Vector3(-0.5, 2.06, -1.5), 0.30, c); hatch(m, Vector3(0.5, 2.06, -1.5), 0.30, c); m.paint(STEEL, 0.65, 0.45).box(Vector3(0, 0.86, -3.80), Vector3(1.9, 0.24, 0.14), 0.04); m.pipe([Vector3(-1.0, 1.28, -3.86), Vector3(-1.0, 0.98, -3.90), Vector3(1.0, 0.98, -3.90), Vector3(1.0, 1.28, -3.86)], 0.028, 6)
		m.paint(Color(0.05, 0.047, 0.043), 0.85).box(Vector3(0, 1.85, 2.72), Vector3(1.5, 0.02, 0.85)); m.paint(c.darkened(0.1), 0.7, 0.2); for i in 10: m.xf = Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(0, 1.872, 2.36 + i * 0.08)); m.box(Vector3.ZERO, Vector3(1.46, 0.01, 0.062)); m.xf = Transform3D.IDENTITY
		aerial(m, Vector3(-1.0, 1.86, -0.4), 2.4); roll(m, Vector3(-0.8, 1.97, -0.42), Vector3(0.7, 1.97, -0.42), 0.13, canvas())
	m.team().box(Vector3(0, 1.86, 3.28), Vector3(1.3, 0.03, 0.16))
	var t := kit(l); t.paint(c, 0.74, 0.12).lathe(Vector3.ZERO, Vector3.UP, [[0, 0.92], [0.14, 0.90], [0.20, 0.78], [0.20, 0]], 26); t.loft([sect(0.62, [0.42, 0.18, 0.44, 0.9, 0.34, 1.12]), sect(-0.42, [0.44, 0.18, 0.46, 0.85, 0.34, 1.05]), sect(-0.72, [0.38, 0.18, 0.38, 0.62, 0.28, 0.80])])
	t.paint(STEEL, 0.6, 0.4).lathe(Vector3(0, 1.08, 0.40), Vector3.UP, [[0, 0.15], [0.10, 0.13], [0.12, 0.075], [0.62, 0.065], [0.62, 0]], 14); t.paint(c.lightened(0.03), 0.65, 0.15)        # radar plate, tilted back
	t.xf = Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3(0, 2.05, 0.40)); t.box(Vector3.ZERO, Vector3(1.72, 0.86, 0.15), 0.045); t.paint(Color(0.115, 0.125, 0.115), 0.6, 0.1).box(Vector3(0, 0, -0.085), Vector3(1.56, 0.70, 0.02), 0.005)
	if hi: t.paint(Color(0.075, 0.08, 0.075), 0.7); for i in 7: t.box(Vector3(-0.68 + i * 0.226, 0, -0.098), Vector3(0.012, 0.69, 0.012)); if i < 3: t.box(Vector3(0, -0.17 + i * 0.17, -0.098), Vector3(1.54, 0.012, 0.012))
	if hi: t.paint(c.darkened(0.15), 0.7, 0.2).box(Vector3(0, 0, 0.14), Vector3(0.9, 0.5, 0.16), 0.03); for s in [-1.0, 1.0]: t.box(Vector3(s * 0.55, 0, 0.09), Vector3(0.05, 0.8, 0.05))
	t.xf = Transform3D.IDENTITY; if hi: t.paint(c, 0.7, 0.15).box(Vector3(0, 0.92, -0.62), Vector3(0.34, 0.32, 0.30), 0.04); t.paint(GLASS, 0.04, 0.4).box(Vector3(0, 0.95, -0.78), Vector3(0.20, 0.17, 0.01))
	t.team().box(Vector3(0, 0.72, 0.635), Vector3(0.55, 0.26, 0.03))
	var g := kit(l); g.paint(STEEL, 0.6, 0.4).cyl(Vector3(-0.62, 0.05, 0.05), Vector3(0.62, 0.05, 0.05), 0.13, 0.13, 14)
	for s in [-1.0, 1.0]:
		var q := Vector3(s * 0.98, 0.1, -0.15); g.paint(c.darkened(0.08), 0.72, 0.12).box(q, Vector3(0.80, 0.80, 2.42), 0.03)
		g.paint(c, 0.72, 0.15); for z in [-1.20, -0.45, 0.35, 1.10]: g.box(q + Vector3(0, 0, z), Vector3(0.88, 0.88, 0.09), 0.02)
		if hi: for x in [-1.0, 1.0]: g.box(q + Vector3(x * 0.415, 0, 0), Vector3(0.03, 0.07, 2.4), 0.008)
		for i in 4:
			var p := q + Vector3((i % 2) * 0.39 - 0.195, (i / 2) * 0.39 - 0.195, -1.26); g.paint(c.darkened(0.35), 0.8).lathe(p + Vector3(0, 0, 0.03), Vector3.FORWARD, [[0, 0.17], [0.05, 0.17], [0.05, 0.145], [0.02, 0.14], [0.03, 0.05], [0.035, 0]], 16)
			if hi: g.paint(Color(0.32, 0.10, 0.05), 0.7).box(p + Vector3(0, 0, -0.01), Vector3(0.05, 0.05, 0.01)); g.paint(STEEL, 0.7, 0.3).lathe(p + Vector3(0, 0, 2.38), Vector3.BACK, [[0, 0.16], [0.05, 0.15], [0.05, 0]], 14)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.85, 1.3), "bp": Vector3(0, 0.75, -0.1), "muzzle": 1.6}

static func arty(l: int) -> Dictionary:
	var c := tone(); var d := c.darkened(0.10); var m := kit(l); var hi := l == 0
	track(m, 1.38, 0.50, [-2.05, -1.23, -0.41, 0.41, 1.23, 2.05], 0.34, Vector3(2.88, 0.60, 0.29), Vector3(-2.84, 0.74, 0.31), d)
	m.paint(c.darkened(0.25), 0.8, 0.1).prism(P([-3.05, 0.60, -3.20, 0.95, -3.0, 1.1, 3.05, 1.1, 3.05, 0.50, -2.7, 0.45]), -1.10, 1.10)
	m.paint(c, 0.76, 0.12).loft([sect(-3.28, [1.60, 0.86, 1.60, 0.98]), sect(-2.10, [1.66, 0.98, 1.66, 1.32]), sect(3.02, [1.66, 0.98, 1.66, 1.33]), sect(3.12, [1.64, 0.80, 1.64, 1.28])])
	m.paint(c.darkened(0.05), 0.85, 0.05); side(m, [-2.60, 0.98, -2.60, 0.86, -2.2, 0.80, 2.7, 0.80, 2.95, 0.98, 2.95, 1.10, -2.60, 1.10], 1.70, 0.04, 0.01); lampset(m, Vector3(1.28, 1.24, -2.78), 0.095)
	m.team().box(Vector3(0.70, 1.335, -1.72), Vector3(0.55, 0.02, 0.36))
	if hi:
		m.paint(Color(0.05, 0.047, 0.043), 0.9); m.xf = Transform3D(Basis(Vector3.RIGHT, -0.282), Vector3(0.72, 1.165, -2.68)); m.box(Vector3.ZERO, Vector3(1.05, 0.03, 0.80)); m.paint(d, 0.7, 0.2); for i in 10: m.box(Vector3(0, 0.025, -0.36 + i * 0.08), Vector3(1.03, 0.012, 0.05)); m.xf = Transform3D.IDENTITY
		hatch(m, Vector3(-0.80, 1.31, -1.78), 0.30, c); m.xf = Transform3D(Basis(Vector3.UP, 0.0), Vector3(-0.80, 1.36, -2.14)); m.paint(c, 0.7, 0.2).box(Vector3.ZERO, Vector3(0.42, 0.10, 0.10), 0.015); m.paint(GLASS, 0.05, 0.3).box(Vector3(0, 0.01, -0.055), Vector3(0.34, 0.05, 0.01)); m.xf = Transform3D.IDENTITY
		for s in [-1.0, 1.0]:
			m.paint(STEEL, 0.6, 0.6).lathe(Vector3(s * 0.8, 0.72, -3.14), Vector3.FORWARD, [[0, 0.09], [0.10, 0.08], [0.16, 0.05], [0.16, 0]], 12); m.paint(STEEL, 0.7, 0.4).box(Vector3(s * 0.85, 0.72, 3.25), Vector3(0.62, 0.62, 0.12), 0.02); m.pipe([Vector3(s * 0.85, 1.05, 3.12), Vector3(s * 0.85, 0.80, 3.30)], 0.05, 8)
			m.paint(Color(0.35, 0.02, 0.015), 0.25).box(Vector3(s * 1.50, 1.08, 3.135), Vector3(0.15, 0.09, 0.03), 0.01); m.paint(Color(0.10, 0.085, 0.07), 0.55, 0.6); m.pipe([Vector3(s * 1.55, 1.36, -1.9), Vector3(s * 1.58, 1.36, 0.2), Vector3(s * 1.52, 1.36, 2.6)], 0.02, 6)
		m.paint(STEEL, 0.6, 0.5); m.pipe([Vector3(-0.35, 1.18, -2.95), Vector3(-0.12, 1.62, -2.75)], 0.035, 8); m.pipe([Vector3(0.35, 1.18, -2.95), Vector3(0.12, 1.62, -2.75)], 0.035, 8); m.pipe([Vector3(-0.17, 1.64, -2.75), Vector3(0.17, 1.64, -2.75)], 0.04, 8)       # travel lock
		m.paint(c.darkened(0.08), 0.8, 0.1).box(Vector3(0, 0.98, 3.13), Vector3(0.95, 0.62, 0.05), 0.02)
	var t := kit(l); t.paint(c, 0.75, 0.12).lathe(Vector3(0, -0.04, 0), Vector3.UP, [[0, 1.25], [0.10, 1.25], [0.10, 0]], 28)
	t.loft([sect(-1.42, [0.86, 0.20, 0.86, 0.62, 0.70, 0.86]), sect(-1.02, [1.32, 0.05, 1.42, 0.55, 1.12, 1.22]), sect(-0.2, [1.40, 0.05, 1.52, 0.58, 1.20, 1.36]), sect(1.60, [1.40, 0.05, 1.52, 0.58, 1.20, 1.36]), sect(2.32, [1.34, 0.28, 1.44, 0.62, 1.14, 1.30]), sect(2.40, [1.28, 0.34, 1.36, 0.62, 1.10, 1.24])])
	if hi:
		for s in [-1.0, 1.0]:
			t.paint(c.lightened(0.02), 0.8, 0.1); t.xf = Transform3D(Basis(Vector3.BACK, s * 0.385), Vector3(s * 1.385, 1.0, 0)); t.box(Vector3(0, 0, 0.62), Vector3(0.10, 0.46, 0.86), 0.02); t.box(Vector3(0, 0, 1.62), Vector3(0.12, 0.44, 0.72), 0.02); t.paint(STEEL, 0.6, 0.5); t.box(Vector3(s * 0.06, 0.02, 0.98), Vector3(0.02, 0.14, 0.04), 0.004); t.xf = Transform3D.IDENTITY
			for i in 3: t.xf = Transform3D(Basis(Vector3.UP, s * (-0.4 - i * 0.18)) * Basis(Vector3.RIGHT, 0.5), Vector3(s * (1.22 + 0.05 * i), 1.02, -0.78 + i * 0.14)); t.paint(STEEL.lerp(c, 0.5), 0.6, 0.3).cyl(Vector3(0, 0, 0.04), Vector3(0, 0, -0.24), 0.05, 0.05, 10); t.xf = Transform3D.IDENTITY
			for y in [0.45, 0.70]: t.pipe([Vector3(s * 1.25, y, 2.38), Vector3(s * 1.25, y, 2.78), Vector3(0, y, 2.80)], 0.016, 5)
		var v := canvas(); bag(t, Vector3(-0.72, 0.62, 2.58), Vector3(0.78, 0.36, 0.34), v); bag(t, Vector3(0.10, 0.60, 2.58), Vector3(0.62, 0.30, 0.34), v.darkened(0.12)); roll(t, Vector3(0.50, 0.60, 2.58), Vector3(1.15, 0.60, 2.58), 0.15, v.lightened(0.05)); roll(t, Vector3(-0.95, 1.50, 1.95), Vector3(0.15, 1.50, 1.95), 0.14, v)
		t.paint(c.lightened(0.02), 0.8, 0.1); t.box(Vector3(-0.45, 1.38, 1.25), Vector3(1.1, 0.05, 0.85), 0.015); t.paint(c, 0.7, 0.15).box(Vector3(-0.80, 1.44, -0.45), Vector3(0.34, 0.26, 0.40), 0.03); t.paint(GLASS, 0.04, 0.4).box(Vector3(-0.80, 1.45, -0.655), Vector3(0.22, 0.13, 0.01)); aerial(t, Vector3(1.0, 1.34, 1.95), 2.2); aerial(t, Vector3(-1.05, 1.34, 2.1), 1.7)
	t.paint(c, 0.75, 0.12).lathe(Vector3(0.55, 1.30, 0.10), Vector3.UP, [[0, 0.44], [0.14, 0.42], [0.14, 0]], 22); hatch(t, Vector3(0.55, 1.43, 0.10), 0.29, c); if hi: scopes(t, Vector3(0.55, 1.47, 0.10), 0.38, c, 7); rcws(t, Vector3(0.55, 1.50, -0.42), d)
	t.team().box(Vector3(-0.45, 1.41, 0.45), Vector3(0.62, 0.02, 0.36))
	var g := kit(l); g.paint(c, 0.74, 0.14).loft([sect(0.4, [0.42, -0.32, 0.42, 0.24]), sect(-0.42, [0.40, -0.32, 0.40, 0.24]), sect(-0.72, [0.24, -0.20, 0.24, 0.18])]); g.lathe(Vector3(0, 0, -0.6), Vector3.FORWARD, [[0, 0.22], [0.10, 0.215], [1.15, 0.19], [1.18, 0.155], [2.55, 0.142], [2.57, 0.20], [2.64, 0.215], [3.22, 0.215], [3.30, 0.20], [3.30, 0.130], [4.72, 0.112], [4.72, 0.13]], 22)
	g.paint(c.darkened(0.2), 0.65, 0.3); for z in [-5.36, -5.62]: g.lathe(Vector3(0, 0, z), Vector3.FORWARD, [[0, 0.10], [0, 0.205], [0.06, 0.225], [0.17, 0.225], [0.20, 0.19], [0.20, 0.10]], 20)
	g.box(Vector3(0, 0.12, -5.56), Vector3(0.18, 0.05, 0.3), 0.01); g.box(Vector3(0, -0.12, -5.56), Vector3(0.18, 0.05, 0.3), 0.01); g.paint(Color(0.015, 0.015, 0.015)).cyl(Vector3(0, 0, -5.80), Vector3(0, 0, -5.823), 0.095, 0.095, 16)
	if hi: g.paint(STEEL, 0.5, 0.6); for s in [-1.0, 1.0]: g.cyl(Vector3(s * 0.17, 0.22, -0.5), Vector3(s * 0.15, 0.21, -1.6), 0.055, 0.055, 10)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.33, 0.7), "bp": Vector3(0, 0.62, -1.1), "muzzle": 5.8}

static func digger(l: int) -> Dictionary:
	var y := Color(0.58, 0.36, 0.055); var k := Color(0.07, 0.067, 0.063); var m := MeshKit.new(l); var hi := l == 0
	track(m, 1.12, 0.52, [-1.05, -0.52, 0.0, 0.52, 1.05], 0.20, Vector3(-1.58, 0.46, 0.36), Vector3(1.58, 0.46, 0.36), k.lightened(0.06))
	m.paint(k, 0.75, 0.35); for s in [-1.0, 1.0]: m.loft([sect(-1.3, [0.12, 0.42, 0.12, 0.60]), sect(0, [0.16, 0.36, 0.16, 0.68]), sect(1.3, [0.12, 0.42, 0.12, 0.60])].map(func(r): return r.map(func(q): return q + Vector3(s * 1.12, 0, 0))))
	m.loft([sect(-0.95, [0.9, 0.55, 0.9, 0.72]), sect(0, [1.0, 0.45, 1.0, 0.92]), sect(0.95, [0.9, 0.55, 0.9, 0.72])]); m.lathe(Vector3(0, 0.88, 0), Vector3.UP, [[0, 0.82], [0.08, 0.86], [0.18, 0.86], [0.22, 0.78], [0.22, 0]], 26)
	var t := MeshKit.new(l); t.paint(k, 0.75, 0.3).box(Vector3(0, 0.06, 0.45), Vector3(2.45, 0.14, 3.3), 0.02)
	var cw := []                                                  # round counterweight
	for a in [[0.10, 1.0], [0.20, 1.03], [0.92, 1.03], [1.06, 0.97]]:
		var r := []
		for i in 13: var q := PI * i / 12.0; r.append(Vector3(1.26 * cos(q) * a[1], a[0], 1.55 + 0.72 * pow(sin(q), 0.6) * a[1]))
		cw.append(r)
	t.paint(k.lightened(0.05), 0.6, 0.2).loft(cw); t.paint(y, 0.45, 0.15)
	t.loft([rect(1.24, 0.12, 0.15, 1.6), rect(1.24, 0.92, 0.15, 1.6), rect(1.14, 1.05, 0.25, 1.6)]); t.loft([rect(0.34, 0.12, -1.02, 0.3), rect(0.34, 0.80, -1.02, 0.3), rect(0.30, 0.86, -0.95, 0.3)].map(func(r): return r.map(func(q): return q + Vector3(0.90, 0, 0))))
	var cb := Vector3(-0.72, 0, 0); t.paint(y.darkened(0.05), 0.45, 0.15).box(cb + Vector3(0, 0.38, -0.55), Vector3(1.0, 0.50, 1.50), 0.05)
	t.xf = Transform3D(Basis(), cb); cabin(t, k, -1.32, 0.18, 0.49, 0.62, -1.02, 0.14, 0.45, 1.88, -0.45); t.xf = Transform3D.IDENTITY
	if hi:
		t.paint(k, 0.8, 0.3); for i in 8: t.box(Vector3(1.245, 0.26 + i * 0.075, 0.95), Vector3(0.012, 0.035, 1.0)); t.box(Vector3(-1.245, 0.26 + i * 0.075, 1.15), Vector3(0.012, 0.035, 0.6))
		t.paint(Color(0.10, 0.08, 0.065), 0.55, 0.6); t.pipe([Vector3(0.72, 1.0, 1.25), Vector3(0.72, 1.48, 1.25), Vector3(0.72, 1.56, 1.35)], 0.065, 10); t.paint(k, 0.6, 0.3).lathe(Vector3(0.2, 1.02, 1.2), Vector3.UP, [[0, 0.16], [0.14, 0.16], [0.18, 0.12], [0.18, 0]], 14)
		t.paint(k.lightened(0.04), 0.6, 0.4); t.pipe([Vector3(1.18, 0.84, -0.95), Vector3(1.18, 1.38, -0.95), Vector3(1.18, 1.38, 1.4), Vector3(1.18, 1.0, 1.4)], 0.02, 6); t.cyl(Vector3(1.18, 0.9, 0.25), Vector3(1.18, 1.38, 0.25), 0.018, 0.018, 6); t.paint(Color(0.9, 0.35, 0.03), 0.25).lathe(cb + Vector3(0.2, 1.95, -0.1), Vector3.UP, [[0, 0.07], [0.10, 0.065], [0.13, 0.03], [0.13, 0]], 12)
		t.paint(k, 0.7, 0.2).box(Vector3(-1.30, 1.45, -1.25), Vector3(0.05, 0.28, 0.16), 0.02); t.paint(Color(0.10, 0.09, 0.075), 0.9).box(cb + Vector3(0, 0.95, -0.35), Vector3(0.44, 0.60, 0.40), 0.06)
	lampset(t, Vector3(0.86, 0.74, -1.04), 0.07, false); t.team().box(Vector3(0.0, 1.065, 0.75), Vector3(0.85, 0.02, 0.55))
	var g := MeshKit.new(l); g.paint(y, 0.45, 0.15); g.slab(P([-0.25, -0.12, -0.25, 0.22, -0.95, 1.18, -1.75, 1.86, -3.22, 1.80, -3.30, 1.52, -1.80, 1.42, -1.20, 0.86]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO), 0.34, 0.03); g.slab(P([-2.72, 2.12, -3.02, 2.22, -3.38, 1.98, -3.86, -0.30, -3.62, -0.38, -3.02, 1.42]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO), 0.27, 0.025)
	for r in [[Vector3(0.0, 0.16, -0.62), Vector3(0, 1.45, -1.72), 0.24], [Vector3(0, 2.02, -1.45), Vector3(0, 2.14, -2.86), 0.0], [Vector3(0, 1.95, -3.32), Vector3(0, 0.30, -3.98), 0.0]]:                                                  # hydraulic rams
		for s in ([-1.0, 1.0] if r[2] > 0.0 else [0.0]): var a: Vector3 = r[0] + Vector3(s * r[2], 0, 0); var b: Vector3 = r[1] + Vector3(s * r[2], 0, 0); g.paint(k.lightened(0.04), 0.5, 0.4).cyl(a, a.lerp(b, 0.6), 0.075, 0.075, 12); g.paint(Color(0.45, 0.45, 0.45), 0.18, 0.9).cyl(a.lerp(b, 0.6), b, 0.042, 0.042, 10)
	g.paint(Color(0.42, 0.42, 0.42), 0.35, 0.8); for q in [Vector2(-3.27, 1.66), Vector2(-3.76, -0.28), Vector2(-0.12, 0.05), Vector2(-3.98, 0.28)]: g.cyl(Vector3(-0.22, q.y, q.x), Vector3(0.22, q.y, q.x), 0.075, 0.075, 12)
	if hi: g.paint(Color(0.02, 0.02, 0.02), 0.7); for s in [-0.08, 0.08]: g.pipe([Vector3(s, 0.35, -0.42), Vector3(s, 1.30, -1.02), Vector3(s, 1.94, -1.78), Vector3(s, 1.96, -2.6), Vector3(s, 2.30, -3.05)], 0.022, 6)
	g.paint(Color(0.13, 0.115, 0.10), 0.55, 0.5); var bk := P([-3.62, -0.30, -3.95, -0.20, -4.02, -0.62, -3.78, -1.02, -3.30, -1.22, -2.92, -1.12, -2.86, -1.02, -3.25, -1.10, -3.66, -0.92, -3.86, -0.60]); g.slab(bk, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO), 0.94, 0.0)
	for s in [-0.47, 0.47]: g.slab(P([-3.62, -0.30, -3.95, -0.20, -4.02, -0.62, -3.78, -1.02, -3.30, -1.22, -2.92, -1.12]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s, 0, 0)), 0.03, 0.0)
	for i in (5 if hi else 0): g.loft([[Vector3(-0.45 + i * 0.20, -1.16, -3.0), Vector3(-0.35 + i * 0.20, -1.16, -3.0), Vector3(-0.35 + i * 0.20, -1.06, -3.0), Vector3(-0.45 + i * 0.20, -1.06, -3.0)], [Vector3(-0.42 + i * 0.20, -1.06, -2.66), Vector3(-0.38 + i * 0.20, -1.06, -2.66), Vector3(-0.38 + i * 0.20, -1.04, -2.66), Vector3(-0.42 + i * 0.20, -1.04, -2.66)]])
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.1, 0), "bp": Vector3(0.25, 0.35, -0.4), "muzzle": 3.0}

static func foil(m: MeshKit, root: Array, tip: Array, th: float) -> void:                     # wing: [front, back] at root and tip, lens-shaped section
	var a: Vector3 = root[0]; var b: Vector3 = root[1]; var c: Vector3 = tip[0]; var d: Vector3 = tip[1]; var up := (b - a).cross(c - a).normalized(); var rs := []
	for e in [[a, b, th], [c, d, th * 0.45]]:
		var r := []
		for q in [[0.0, 0.0], [0.12, 0.8], [0.38, 1.0], [0.75, 0.6], [1.0, 0.04], [0.75, -0.6], [0.38, -1.0], [0.12, -0.8]]: r.append(e[0].lerp(e[1], q[0]) + up * q[1] * e[2] * 0.5)
		rs.append(r)
	m.loft(rs)

static func heli(l: int) -> ArrayMesh:
	var m := kit(l); var c := tone().darkened(0.10); var hi := l == 0; m.camo = true
	m.paint(c, 0.62, 0.12).loft([rung(-4.72, 0.10, -0.42, -0.18), rung(-4.55, 0.26, -0.58, 0.02), rung(-4.0, 0.42, -0.74, 0.20, 0.6), rung(-3.2, 0.52, -0.84, 0.30, 0.55), rung(-2.2, 0.60, -0.90, 0.52, 0.55), rung(-1.3, 0.66, -0.90, 0.95, 0.5), rung(0.6, 0.68, -0.86, 1.02, 0.5), rung(1.8, 0.58, -0.62, 0.98, 0.6), rung(2.9, 0.40, -0.18, 0.92, 0.75), rung(5.2, 0.27, 0.30, 0.90, 0.85), rung(7.2, 0.17, 0.62, 0.98, 0.9), rung(7.75, 0.07, 0.78, 0.98)])
	for q in [[-4.05, -2.75, 0.40, 0.18, 0.72], [-2.85, -1.45, 0.45, 0.44, 1.22]]:                             # two stepped cockpits
		m.paint(GLASS, 0.03, 0.3).loft([rung(q[0], q[2] * 0.62, q[3] - 0.10, q[3] + 0.04, 0.8), rung(q[0] + 0.45, q[2] * 0.95, q[3] - 0.14, q[4] - 0.10, 0.55), rung(q[0] + 0.85, q[2], q[3] - 0.14, q[4], 0.5), rung(q[1], q[2] * 0.95, q[3] - 0.12, q[4] - 0.02, 0.5)])
		m.paint(c.darkened(0.1), 0.6, 0.15); for s in [-1.0, 1.0]: m.pipe([Vector3(s * q[2] * 0.93, q[3] + 0.02, q[0] + 0.45), Vector3(s * q[2] * 0.72, q[4] - 0.10, q[0] + 0.47)], 0.025, 6); m.pipe([Vector3(s * q[2] * 0.98, q[3], q[1] - 0.12), Vector3(s * q[2] * 0.78, q[4] - 0.02, q[1] - 0.14)], 0.032, 6)
	for s in [-1.0, 1.0]:
		m.paint(c.darkened(0.05), 0.6, 0.15).loft([rung(-1.05, 0.24, 0.72, 1.22, 0.8, 14, s * 0.70), rung(-0.70, 0.35, 0.60, 1.34, 0.75, 14, s * 0.72), rung(0.8, 0.36, 0.58, 1.36, 0.75, 14, s * 0.72), rung(1.7, 0.27, 0.70, 1.26, 0.85, 14, s * 0.68)]); m.paint(Color(0.02, 0.02, 0.02), 0.9).lathe(Vector3(s * 0.70, 0.97, -1.03), Vector3.FORWARD, [[0, 0.21], [0.035, 0.19], [0.02, 0.10], [0.10, 0.0]], 16)
		m.paint(Color(0.075, 0.062, 0.05), 0.55, 0.6).lathe(Vector3(s * 0.70, 0.98, 1.55), Vector3(s * 0.42, 0.10, 0.9), [[0, 0.24], [0.45, 0.22], [0.45, 0.18], [0.20, 0.17], [0.20, 0]], 16)
		m.paint(c, 0.62, 0.12); foil(m, [Vector3(s * 0.55, 0.06, -0.72), Vector3(s * 0.55, 0.06, 0.45)], [Vector3(s * 2.45, -0.06, -0.38), Vector3(s * 2.45, -0.06, 0.32)], 0.17)
		for k in 2:                                                 # rocket pod inside, four guided missiles outside
			var p := Vector3(s * (1.32 + k * 0.82), -0.42, -0.1); m.paint(c.darkened(0.2), 0.7, 0.2).box(p + Vector3(0, 0.27, 0.05), Vector3(0.09, 0.26, 0.75), 0.02)
			if k == 0:
				m.paint(tone().darkened(0.05), 0.6, 0.2).lathe(p + Vector3(0, 0, 0.85), Vector3.FORWARD, [[0, 0.17], [0.12, 0.235], [1.62, 0.235], [1.68, 0.22], [1.66, 0]], 20); m.paint(Color(0.015, 0.015, 0.015), 0.9); if hi: for i in 7: var a := TAU * i / 6; var o := Vector3(cos(a), sin(a), 0) * (0.145 if i < 6 else 0.0); m.cyl(p + o + Vector3(0, 0, -0.80), p + o + Vector3(0, 0, -0.835), 0.052, 0.052, 10)
			else: for i in 4: var o := p + Vector3((i % 2) * 0.24 - 0.12, (i / 2) * 0.24 - 0.12, 0); m.paint(Color(0.12, 0.13, 0.09), 0.6, 0.15).lathe(o + Vector3(0, 0, 0.75), Vector3.FORWARD, [[0, 0], [0, 0.085], [1.35, 0.085], [1.40, 0.075], [1.52, 0.02], [1.53, 0]], 12)
		m.paint(STEEL, 0.55, 0.5); m.pipe([Vector3(s * 0.55, -0.55, -1.0), Vector3(s * 1.02, -1.30, -1.55)], 0.065, 10); m.pipe([Vector3(s * 0.55, -0.72, -1.75), Vector3(s * 1.0, -1.28, -1.58)], 0.04, 8); tyre(m, Vector3(s * 1.12, -1.35, -1.6), 0.32, 0.20, c.darkened(0.2), false)
		foil(m.paint(c, 0.62, 0.12), [Vector3(s * 0.15, 0.80, 6.15), Vector3(s * 0.15, 0.80, 6.95)], [Vector3(s * 1.65, 0.80, 6.45), Vector3(s * 1.65, 0.80, 6.95)], 0.09)
	m.paint(c, 0.62, 0.12); foil(m, [Vector3(0, 0.75, 6.55), Vector3(0, 0.78, 7.72)], [Vector3(0, 2.75, 7.55), Vector3(0, 2.75, 8.15)], 0.19)
	m.team().box(Vector3(0, 1.72, 7.52), Vector3(0.19, 0.42, 0.46)); for s in [-1.0, 1.0]: m.box(Vector3(s * 0.665, 0.12, 0.85), Vector3(0.03, 0.36, 0.52))
	m.paint(STEEL, 0.5, 0.5).lathe(Vector3(0, -0.72, -3.4), Vector3.DOWN, [[0, 0.24], [0.12, 0.22], [0.28, 0.12], [0.28, 0]], 16); m.box(Vector3(0, -0.98, -3.45), Vector3(0.18, 0.18, 0.7), 0.03); m.cyl(Vector3(0, -0.99, -3.7), Vector3(0, -0.99, -5.05), 0.045, 0.036, 10); m.cyl(Vector3(0, -0.99, -5.0), Vector3(0, -0.99, -5.15), 0.06, 0.06, 10)
	m.paint(c.darkened(0.25), 0.55, 0.2).ball(Vector3(0, -0.42, -4.66), Vector3(0.23, 0.23, 0.23), 14); m.paint(GLASS, 0.03, 0.4).cyl(Vector3(0.07, -0.40, -4.84), Vector3(0.07, -0.40, -4.89), 0.09, 0.08, 12)
	if hi:
		m.paint(c.lightened(0.02), 0.65, 0.12).loft([rung(-0.9, 0.24, 0.9, 1.35, 0.7), rung(0.0, 0.34, 0.9, 1.52, 0.7), rung(1.6, 0.22, 0.9, 1.30, 0.8), rung(2.6, 0.10, 0.85, 1.05)]); m.paint(Color(0.02, 0.02, 0.02), 0.9); for s in [-1.0, 1.0]: for z in [-0.2, 0.15, 0.5]: m.box(Vector3(s * 0.70, 0.35, z), Vector3(0.012, 0.03, 0.24))
		m.paint(STEEL, 0.55, 0.5); m.pipe([Vector3(0, 0.40, 6.2), Vector3(0, -0.45, 6.9)], 0.045, 8); m.cyl(Vector3(-0.07, -0.5, 6.95), Vector3(0.07, -0.5, 6.95), 0.17, 0.17, 14); m.pipe([Vector3(0, 0.12, -4.68), Vector3(0.0, 0.14, -5.35)], 0.014, 5)
	m.paint(STEEL, 0.5, 0.5).cyl(Vector3(0, 1.2, 0.0), Vector3(0, 1.85, 0.0), 0.13, 0.10, 12); Models2.lamps(m, Vector3(0.0, -0.80, -4.0), 0.10)
	m.turn(8, Vector3(0, 1.85, 0)); m.paint(Color(0.06, 0.06, 0.06), 0.65, 0.2).lathe(Vector3(0, 1.74, 0), Vector3.UP, [[0, 0.16], [0.05, 0.30], [0.16, 0.30], [0.26, 0.12], [0.26, 0]], 18)
	for i in 5: m.xf = Transform3D(Basis(Vector3.UP, TAU * i / 5), Vector3(0, 1.88, 0)); m.box(Vector3(0, 0, -0.62), Vector3(0.13, 0.08, 0.75), 0.02); foil(m, [Vector3(-0.17, 0.0, -0.95), Vector3(0.17, 0.0, -0.95)], [Vector3(-0.17, -0.10, -6.0), Vector3(0.17, -0.10, -6.0)], 0.05)
	m.xf = Transform3D.IDENTITY; m.turn(1, Vector3(0.22, 2.35, 7.75))
	for i in 4: m.xf = Transform3D(Basis(Vector3.RIGHT, TAU * i / 4), Vector3(0.22, 2.35, 7.75)); m.box(Vector3(0, 0.64, 0), Vector3(0.025, 1.20, 0.17), 0.008)
	m.xf = Transform3D.IDENTITY; m.cyl(Vector3(0.0, 2.35, 7.75), Vector3(0.30, 2.35, 7.75), 0.09, 0.08, 12); m.still(); return m.done()

static func jet(l: int) -> ArrayMesh:
	var m := MeshKit.new(l); var c := Color(0.255, 0.275, 0.29); var c2 := c.darkened(0.16); var hi := l == 0
	m.paint(c2, 0.55, 0.1).loft([rung(-7.75, 0.03, 0.02, 0.08, 1.0), rung(-7.3, 0.17, -0.12, 0.22, 1.0), rung(-6.5, 0.36, -0.30, 0.38, 0.95)]); m.paint(c, 0.5, 0.12)
	m.loft([rung(-6.5, 0.36, -0.30, 0.38, 0.95), rung(-5.4, 0.52, -0.45, 0.58, 0.9), rung(-4.2, 0.62, -0.52, 0.74, 0.85), rung(-2.8, 0.70, -0.52, 0.86, 0.8), rung(-0.5, 0.78, -0.42, 0.88, 0.75), rung(2.0, 0.80, -0.36, 0.74, 0.75), rung(4.4, 0.60, -0.20, 0.52, 0.8), rung(5.6, 0.16, 0.02, 0.26, 0.9)])
	m.paint(GLASS, 0.02, 0.3).loft([rung(-5.45, 0.14, 0.44, 0.58), rung(-5.0, 0.34, 0.44, 0.94, 0.85), rung(-4.3, 0.42, 0.50, 1.18, 0.85), rung(-3.5, 0.40, 0.55, 1.16, 0.85), rung(-2.8, 0.30, 0.60, 1.0, 0.85)]); m.paint(c2, 0.5, 0.12); for q in [[-4.72, 0.385, 0.50, 1.06]]: m.pipe(rung(q[0], q[1] + 0.01, q[2], q[3] + 0.01, 0.85).slice(0, 8), 0.022, 5)
	m.paint(c, 0.5, 0.12).loft([rung(-2.85, 0.28, 0.6, 1.0, 0.85), rung(-1.8, 0.30, 0.6, 1.02, 0.85), rung(1.5, 0.20, 0.5, 0.86, 0.9), rung(3.5, 0.08, 0.4, 0.62)])
	for s in [-1.0, 1.0]:
		m.paint(c, 0.5, 0.12)                                      # air intake with a slanted lip, running back to the engine
		var bx := func(z: float, x0: float, x1: float, y0: float, y1: float, sl := 0.0) -> Array: return [Vector3(s * x0, y0, z + sl), Vector3(s * x1, y0, z + sl), Vector3(s * x1, y1 - 0.12, z), Vector3(s * (x1 - 0.12), y1, z), Vector3(s * x0, y1, z)]
		m.loft([bx.call(-3.0, 0.74, 1.42, -0.60, 0.42, 0.42), bx.call(-1.2, 0.60, 1.46, -0.60, 0.46), bx.call(1.8, 0.10, 1.34, -0.52, 0.46), bx.call(3.6, 0.10, 1.18, -0.42, 0.48)], true, false)
		m.paint(Color(0.012, 0.012, 0.012), 0.9); m.quad(Vector3(s * 0.76, -0.56, -2.50), Vector3(s * 1.40, -0.56, -2.50), Vector3(s * 1.40, 0.38, -2.90), Vector3(s * 0.76, 0.38, -2.90), Vector3.FORWARD); m.paint(c2, 0.5, 0.12)
		m.paint(Color(0.085, 0.078, 0.07), 0.45, 0.6).lathe(Vector3(s * 0.64, 0.04, 3.3), Vector3.BACK, [[0, 0.55], [0.6, 0.56], [1.1, 0.50], [1.75, 0.38], [1.75, 0.34], [1.0, 0.36], [0.9, 0.0]], 22); if hi: m.paint(Color(0.05, 0.045, 0.04), 0.5, 0.6); for i in 14: var a := TAU * i / 14; var u := Vector3(cos(a), sin(a), 0); m.pipe([Vector3(s * 0.64, 0.04, 4.35) + u * 0.51, Vector3(s * 0.64, 0.04, 5.05) + u * 0.385], 0.012, 4)
		m.paint(Color(1.0, 0.42, 0.13), 0.6); m.still(10); m.cyl(Vector3(s * 0.64, 0.04, 4.35), Vector3(s * 0.64, 0.04, 4.36), 0.33, 0.33, 16); m.still(); m.paint(c, 0.5, 0.12)
		foil(m, [Vector3(s * 0.62, 0.40, -4.4), Vector3(s * 1.30, 0.38, 3.2)], [Vector3(s * 1.42, 0.30, -1.9), Vector3(s * 1.42, 0.30, 3.1)], 0.10); foil(m, [Vector3(s * 1.35, 0.30, -1.75), Vector3(s * 1.35, 0.30, 3.2)], [Vector3(s * 5.3, 0.16, 1.75), Vector3(s * 5.3, 0.16, 2.75)], 0.24); Armory.flap(m, Vector3(s * 1.5, 0.29, 3.18), Vector3(s * 3.3, 0.23, 2.98), 0.62, 0.52); Armory.flap(m, Vector3(s * 3.36, 0.23, 2.97), Vector3(s * 5.2, 0.16, 2.76), 0.52, 0.32)
		m.turn(3, Vector3(s * 1.0, 0.08, 4.7)); foil(m, [Vector3(s * 1.0, 0.10, 3.5), Vector3(s * 1.0, 0.10, 5.6)], [Vector3(s * 3.0, 0.02, 5.0), Vector3(s * 3.0, 0.02, 5.95)], 0.12); m.still(); m.paint(c2, 0.5, 0.12); foil(m, [Vector3(s * 1.02, 0.42, 2.3), Vector3(s * 1.02, 0.42, 4.9)], [Vector3(s * 1.72, 2.75, 4.3), Vector3(s * 1.72, 2.75, 5.35)], 0.13)
		m.team(); m.xf = Transform3D(Basis(Vector3.BACK, -s * 0.292), Vector3(s * 1.50, 2.02, 4.25)); m.box(Vector3.ZERO, Vector3(0.15, 0.36, 0.62)); m.xf = Transform3D.IDENTITY; m.box(Vector3(s * 3.7, 0.275, 2.05), Vector3(0.62, 0.02, 0.62))
		if hi:
			m.paint(Color(0.05, 0.05, 0.05), 0.8); m.box(Vector3(s * 3.35, 0.235, 2.35 + 0.35), Vector3(3.2, 0.012, 0.018)); m.box(Vector3(s * 0.55, 0.80, 0.6), Vector3(0.012, 0.02, 2.4))
			for z in [-3.6, -1.6, 0.6]: m.box(Vector3(s * 0.70, 0.45, z), Vector3(0.10, 0.012, 0.014))
		for k in 2:
			var p := Vector3(s * (2.3 + k * 1.3), -0.30, 1.0 + k * 0.6); m.paint(c2, 0.5, 0.15); foil(m, [p + Vector3(0, 0.55, -0.5), p + Vector3(0, 0.55, 0.9)], [p + Vector3(0, 0.08, -0.2), p + Vector3(0, 0.08, 0.7)], 0.10); m.paint(Color(0.42, 0.42, 0.40), 0.5, 0.05).lathe(p + Vector3(0, 0, 1.25), Vector3.FORWARD, [[0, 0], [0, 0.085], [2.5, 0.085], [2.75, 0.05], [2.85, 0]], 12)
			for i in 4: var a := PI * 0.25 + PI * 0.5 * i; var u := Vector3(cos(a), sin(a), 0); foil(m, [p + u * 0.07 + Vector3(0, 0, 0.85), p + u * 0.07 + Vector3(0, 0, 1.22)], [p + u * 0.26 + Vector3(0, 0, 1.08), p + u * 0.26 + Vector3(0, 0, 1.22)], 0.02)
		Armory.gear(m, Vector3(s * 0.95, -0.4, 1.4), Vector3(s * 1.10, -1.0, 1.4), 0.34)
	Armory.gear(m, Vector3(0, -0.4, -4.0), Vector3(0, -1.05, -4.18), 0.27); Models2.lamps(m, Vector3(0.0, -0.62, -4.25), 0.08); m.paint(c2, 0.5, 0.3).cyl(Vector3(0, 0.05, -7.7), Vector3(0, 0.05, -8.4), 0.018, 0.008, 6)
	return m.done()
