class_name Forts
extends Bases
## Special buildings of the four countries and the field works. The entrance side is -Z. Shared buildings get a national look in `flavour`.
const LIST := ["us_ops", "us_hub", "us_shield", "us_hyper", "cn_robotics", "cn_port", "cn_dome", "cn_hive", "nu_station", "nu_geo", "nu_rock", "nu_thunder", "uz_bozor", "uz_observatory", "uz_burj", "uz_sun", "medtent"]
const FIELD := ["sap", "pit", "net", "wire", "mines", "traps", "nest"]
const TILE := Color(0.02, 0.22, 0.27)
const LAPIS := Color(0.03, 0.075, 0.26)
const BRICK := Color(0.40, 0.285, 0.17)
const DARK := Color(0.04, 0.04, 0.04)
const FLOOR := 0.26

static func T(m: MeshKit, b: Basis, p: Vector3) -> void: m.xf = Transform3D(b, p)
static func O(m: MeshKit) -> void: m.xf = Transform3D.IDENTITY
static func steel(m: MeshKit) -> MeshKit: return m.paint(Models.STEEL.lightened(0.08), 0.6, 0.45)
static func wood() -> Color: return Color(0.24, 0.175, 0.11)

## House of several floors with window rows, plinth, parapet and roof gear.
static func office(m: MeshKit, p: Vector3, s: Vector3, c: Color, fl: int, nx: int, nz: int, wall := 0) -> void:
	m.paint(c, 0.9); m.still(wall); m.box(p + Vector3(0, s.y * 0.5, 0), s, 0.04); m.still(); m.paint(c.darkened(0.35), 0.9).box(p + Vector3(0, 0.25, 0), Vector3(s.x + 0.12, 0.5, s.z + 0.12), 0.02); m.paint(c.lightened(0.08), 0.85); var h := s.y / fl
	for i in range(1, fl + 1): m.box(p + Vector3(0, i * h, 0), Vector3(s.x + 0.14, 0.16, s.z + 0.14), 0.02)
	for sd in [-1.0, 1.0]: m.box(p + Vector3(sd * s.x * 0.5, s.y + 0.2, 0), Vector3(0.18, 0.5, s.z + 0.1), 0.02); m.box(p + Vector3(0, s.y + 0.2, sd * s.z * 0.5), Vector3(s.x + 0.1, 0.5, 0.18), 0.02)
	m.paint(Color(0.12, 0.115, 0.11), 0.95).box(p + Vector3(0, s.y + 0.10, 0), Vector3(s.x - 0.2, 0.04, s.z - 0.2))
	for f in fl:
		for q in 4:
			var n := nx if q % 2 == 0 else nz; var len := s.x if q % 2 == 0 else s.z; var off := (s.z if q % 2 == 0 else s.x) * 0.5; if n == 0: continue
			T(m, Basis(Vector3.UP, q * PI * 0.5), p)
			for i in n:
				var x := (i - (n - 1) * 0.5) * len / (n + 0.25); var y := f * h + h * 0.56; var ww := minf(len / (n + 0.25) * 0.68, 1.9)
				m.paint(c.darkened(0.45), 0.7, 0.2).box(Vector3(x, y, -off - 0.02), Vector3(ww + 0.16, h * 0.50 + 0.16, 0.10), 0.015); m.still(2); m.paint(Color(0.035, 0.05, 0.06), 0.06, 0.2).box(Vector3(x, y, -off - 0.045), Vector3(ww, h * 0.50, 0.10)); m.still()
				if m.lod == 0: m.paint(c.darkened(0.45), 0.7, 0.2).box(Vector3(x, y, -off - 0.10), Vector3(0.05, h * 0.50, 0.03)); m.paint(c.lightened(0.05), 0.85).box(Vector3(x, y - h * 0.27 - 0.06, -off - 0.10), Vector3(ww + 0.25, 0.07, 0.22), 0.015)
	O(m)
	if m.lod == 0:
		for i in 3: ac(m, p + Vector3(-s.x * 0.28 + i * s.x * 0.24, s.y + 0.12, s.z * 0.22), 0.0)
static func ac(m: MeshKit, p: Vector3, yaw: float) -> void:
	T(m, Basis(Vector3.UP, yaw), p); m.paint(Color(0.42, 0.42, 0.40), 0.6, 0.25).box(Vector3(0, 0.45, 0), Vector3(1.1, 0.8, 0.8), 0.04); m.paint(DARK, 0.8).cyl(Vector3(0, 0.86, 0), Vector3(0, 0.875, 0), 0.32, 0.32, 16); steel(m); for i in 5: m.box(Vector3(0, 0.25 + i * 0.12, -0.41), Vector3(0.95, 0.03, 0.03))
	O(m)
static func portal(m: MeshKit, p: Vector3, w: float, h: float, c: Color) -> void:
	m.paint(c, 0.7, 0.2).box(p + Vector3(0, h * 0.5, 0), Vector3(w + 0.4, h + 0.2, 0.25), 0.03); m.still(2); m.paint(Color(0.04, 0.055, 0.06), 0.05, 0.2).box(p + Vector3(0, h * 0.5, -0.12), Vector3(w, h, 0.05)); m.still(); steel(m).box(p + Vector3(0, h * 0.5, -0.16), Vector3(0.06, h, 0.04)); for s in [-0.15, 0.15]: m.cyl(p + Vector3(s, h * 0.35, -0.2), p + Vector3(s, h * 0.65, -0.2), 0.02, 0.02, 6)
	m.paint(c, 0.7, 0.2).box(p + Vector3(0, h + 0.22, -0.55), Vector3(w + 0.9, 0.12, 1.3), 0.03); m.still(6); m.paint(Color(0.9, 0.82, 0.66), 0.3).box(p + Vector3(0, h + 0.14, -0.55), Vector3(w * 0.6, 0.05, 0.2)); m.still()
## White ball that protects an antenna, made of flat panels.
static func radome(m: MeshKit, p: Vector3, r: float, c := Color(0.62, 0.62, 0.59)) -> void:
	m.paint(c.darkened(0.3), 0.7).cyl(p, p + Vector3(0, r * 0.35, 0), r * 0.72, r * 0.72, 20); m.paint(c, 0.6).ball(p + Vector3(0, r * 1.05, 0), Vector3(r, r, r), 24 if m.lod == 0 else 12)
	if m.lod == 0: m.paint(c.darkened(0.22), 0.7); for i in 6: var q := []; for k in 13: var a := PI * k / 12.0; q.append(p + Vector3(0, r * 1.05, 0) + Vector3(sin(a) * cos(TAU * i / 6), cos(a), sin(a) * sin(TAU * i / 6)) * r * 1.004); m.pipe(q, r * 0.010, 4)
static func fence(m: MeshKit, a: Vector3, b: Vector3) -> void:
	var n := int(a.distance_to(b) / 2.0); steel(m); for i in n + 1: var q := a.lerp(b, float(i) / n); m.cyl(q, q + Vector3(0, 2.0, 0), 0.035, 0.035, 6)
	for y in [0.15, 1.05, 1.95]: m.cyl(a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.018, 0.018, 4, false)
	if m.lod == 0: var k := int(a.distance_to(b) / 0.45); for i in k: var q := a.lerp(b, float(i) / k); var e := a.lerp(b, float(i + 1) / k); m.cyl(q + Vector3(0, 0.15, 0), e + Vector3(0, 1.95, 0), 0.007, 0.007, 3, false); m.cyl(e + Vector3(0, 0.15, 0), q + Vector3(0, 1.95, 0), 0.007, 0.007, 3, false)
static func barrier(m: MeshKit, p: Vector3, yaw: float) -> void: m.still(4); m.paint(Models.CONC, 0.95); m.slab(PackedVector2Array([Vector2(-0.35, 0), Vector2(0.35, 0), Vector2(0.28, 0.2), Vector2(0.12, 0.45), Vector2(0.09, 0.95), Vector2(-0.09, 0.95), Vector2(-0.12, 0.45), Vector2(-0.28, 0.2)]), Transform3D(Basis(Vector3.UP, yaw + PI * 0.5), p), 2.4, 0.02); m.still()
## Ribbed dome as in Samarkand.
static func ribbed(m: MeshKit, p: Vector3, r: float, h: float, c: Color, ribs := 24) -> void:
	var seg := ribs * 3 if m.lod == 0 else 18; var rs := []; var pro := [[0.0, 0.98], [0.12, 1.04], [0.30, 1.06], [0.50, 0.97], [0.68, 0.78], [0.83, 0.52], [0.93, 0.27], [1.0, 0.05]]
	for q in pro:
		var a := []; for i in seg: var t := TAU * i / seg; var k: float = q[1] * r * (1.0 + (0.045 * absf(cos(t * ribs * 0.5)) if m.lod == 0 else 0.03)); a.append(p + Vector3(cos(t) * k, q[0] * h, -sin(t) * k))
		rs.append(a)
	m.paint(c, 0.32, 0.05).loft(rs); m.paint(Color(0.50, 0.34, 0.06), 0.3, 0.8).lathe(p + Vector3(0, h, 0), Vector3.UP, [[0, r * 0.05], [0.12, r * 0.09], [0.24, r * 0.03], [0.4, r * 0.06], [0.55, r * 0.02], [0.95, 0.0]], 10)
## Drum of brick with bands of glazed tile.
static func drum(m: MeshKit, p: Vector3, r: float, h: float, c := BRICK) -> void:
	m.paint(c, 0.92).cyl(p, p + Vector3(0, h, 0), r, r * 0.985, 32 if m.lod == 0 else 16); m.paint(LAPIS, 0.35).cyl(p + Vector3(0, h * 0.72, 0), p + Vector3(0, h * 0.90, 0), r * 1.012, r * 1.010, 32); m.paint(TILE, 0.35); for y in [0.70, 0.90, 0.985]: m.cyl(p + Vector3(0, h * y, 0), p + Vector3(0, h * y + 0.08, 0), r * 1.03, r * 1.03, 32)
	if m.lod == 0: var n := int(r * 7); m.paint(Color(0.60, 0.56, 0.44), 0.5); for i in n: var a := TAU * i / n; T(m, Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, PI * 0.25), p + Vector3(cos(a) * r * 1.012, h * 0.81, sin(a) * r * 1.012)); m.box(Vector3.ZERO, Vector3(0.04, 0.13, 0.13)); O(m)
## Pointed arch with a deep dark opening, set in a tiled frame.
static func arch(m: MeshKit, p: Vector3, w: float, h: float, b := Basis.IDENTITY, tiled := true, deep := 0.5) -> void:
	var old := m.xf; m.xf = Transform3D(b, p); var pts := PackedVector2Array(); var n := 7 if m.lod == 0 else 4; pts.append(Vector2(w * 0.5, 0))
	for i in n + 1: var t := float(i) / n; pts.append(Vector2(w * 0.5 * cos(t * PI * 0.5) if i < n else 0.0, h * 0.58 + h * 0.36 * pow(sin(t * PI * 0.5), 0.8)))
	for i in range(n - 1, -1, -1): pts.append(Vector2(-pts[i + 1].x, pts[i + 1].y))
	pts.append(Vector2(-w * 0.5, 0)); m.paint(Color(0.05, 0.042, 0.035), 0.95); for i in pts.size() - 1: m.tri(Vector3(0, 0, -0.02), Vector3(pts[i].x, pts[i].y, -0.02), Vector3(pts[i + 1].x, pts[i + 1].y, -0.02), Vector3(0, 0, -1))
	m.paint(TILE if tiled else BRICK.lightened(0.1), 0.4 if tiled else 0.9); for i in pts.size() - 1: var a := Vector3(pts[i].x, pts[i].y, 0); var c := Vector3(pts[i + 1].x, pts[i + 1].y, 0); m.cyl(a + Vector3(0, 0, -deep * 0.15), c + Vector3(0, 0, -deep * 0.15), 0.09, 0.09, 6)
	m.xf = old
## Row of small tiles, squares standing on a corner between two lines.
static func girih(m: MeshKit, a: Vector3, b: Vector3, h: float, out := Vector3(0, 0, -1)) -> void:
	var d := (b - a).normalized(); var ln := a.distance_to(b); var bs := Basis(d, Vector3.UP, d.cross(Vector3.UP)); m.paint(LAPIS, 0.35).box((a + b) * 0.5, Vector3(ln, h, 0.06) if absf(d.x) > 0.5 else Vector3(0.06, h, ln)); if m.lod > 0: return
	var n := int(ln / (h * 0.95)); for i in n: T(m, bs * Basis(Vector3.BACK, PI * 0.25), a + d * ln * (i + 0.5) / n + out * 0.035); m.paint(Color(0.62, 0.60, 0.50), 0.5).box(Vector3.ZERO, Vector3(h * 0.50, h * 0.50, 0.03)); m.paint(TILE, 0.35).box(Vector3.ZERO, Vector3(h * 0.30, h * 0.30, 0.05))
	O(m)
static func rocks(m: MeshKit, p: Vector3, s: Vector3, n: int, sd: int, c := Color(0.27, 0.265, 0.26)) -> void:      # heap of broken granite
	var g := RandomNumberGenerator.new(); g.seed = sd; if m.lod > 0: n = int(n * 0.55)
	for i in n:
		var a := g.randf() * TAU; var q := sqrt(g.randf()); var h := 1.0 - q * q; var k := g.randf_range(0.6, 1.25); T(m, Basis(Vector3.UP, g.randf() * TAU) * Basis(Vector3.RIGHT, g.randf_range(-0.5, 0.5)) * Basis(Vector3.BACK, g.randf_range(-0.5, 0.5)), p + Vector3(cos(a) * q * s.x * 0.5, h * s.y * 0.62 * g.randf_range(0.5, 1.0), sin(a) * q * s.z * 0.5))
		m.paint(c.darkened(g.randf() * 0.25), 0.95).box(Vector3.ZERO, Vector3(s.x * 0.30, s.y * 0.46, s.z * 0.28) * k, minf(s.x, s.y) * 0.05, Vector2(g.randf_range(0.6, 0.95), g.randf_range(0.6, 0.95)))
	O(m); if Art.winter: m.paint(Color(0.78, 0.81, 0.86), 0.8); for i in int(n * 0.6): var a := g.randf() * TAU; var q := sqrt(g.randf()) * 0.8; m.ball(p + Vector3(cos(a) * q * s.x * 0.5, (1.0 - q * q) * s.y * 0.72, sin(a) * q * s.z * 0.5), Vector3(s.x * 0.12, s.y * 0.05, s.z * 0.12), 8)

static func special(m: MeshKit, n: String, out: Dictionary, l: int) -> void:
	var y := FLOOR; Armory.coat(n); var c := Armory.c0; var hi := l == 0; var st := Models.STEEL
	match n:
		"us_ops":
			office(m, Vector3(-1.5, y, 1.5), Vector3(10.0, 6.6, 7.5), Color(0.40, 0.375, 0.32), 2, 5, 3); office(m, Vector3(5.6, y, 2.0), Vector3(4.0, 3.4, 6.5), Color(0.34, 0.32, 0.27), 1, 1, 3); portal(m, Vector3(-1.5, y, -2.35), 2.2, 2.5, Color(0.16, 0.16, 0.155))
			radome(m, Vector3(5.6, y + 3.6, 3.2), 1.75); dish(m, Vector3(-4.6, y + 6.9, 3.0), 1.5, 0.75, 0.7); dish(m, Vector3(0.4, y + 6.9, 3.6), 1.0, 0.9, -0.6); steel(m); mast(m, Vector3(2.6, y + 6.8, 0.4), 7.5); whips(m, Vector3(-2.6, y + 6.9, 0.2), 3)
			hesco(m, Vector3(-7.6, y, -5.9), Vector3(-3.6, y, -5.9), 2); hesco(m, Vector3(0.8, y, -5.9), Vector3(7.6, y, -5.9), 2); for i in 3: barrier(m, Vector3(-6.4 + i * 2.55, y, -4.1), 0.0)
			container(m, Vector3(4.6, y, -3.4), c); m.team().box(Vector3(-1.5, y + 4.35, -2.36), Vector3(3.2, 0.42, 0.06)); banner(m, Vector3(7.4, y, -3.0), 5.2)
		"us_hub":
			hall(m, Vector3(-2.2, y, 1.4), 9.0, 9.0, 5.2, c.lerp(Color(0.45, 0.45, 0.43), 0.4), 5.0); m.paint(Models.CONC.lightened(0.04), 0.9).box(Vector3(5.0, 0.6, 1.2), Vector3(4.4, 0.75, 9.0), 0.05)
			for i in 12: pallet(m, Vector3(3.6 + (i % 3) * 1.35, 0.98 + (0.0 if i < 9 else 1.12), -2.2 + (i / 3) * 2.05 if i < 9 else 1.9), i)
			m.paint(Color(0.55, 0.33, 0.02), 0.5, 0.3).box(Vector3(2.2, y + 0.75, -4.4), Vector3(1.0, 0.8, 1.9), 0.08); m.box(Vector3(2.2, y + 1.95, -4.2), Vector3(0.95, 0.07, 1.1), 0.02); steel(m); for s in [-0.42, 0.42]: m.cyl(Vector3(2.2 + s, y + 1.1, -3.75), Vector3(2.2 + s, y + 1.95, -3.75), 0.03, 0.03, 5); m.cyl(Vector3(2.2 + s, y + 0.3, -5.4), Vector3(2.2 + s, y + 2.5, -5.4), 0.05, 0.05, 6); m.box(Vector3(2.2 + s * 0.6, y + 0.25, -6.0), Vector3(0.12, 0.05, 1.2))      # forklift
			for s in [-1.0, 1.0]: for z in [-3.85, -5.0]: Machines.tyre(m, Vector3(2.2 + s * 0.48, y + 0.28, z), 0.28, 0.2, DARK, false)
			for k in 3: m.paint(Color(0.45, 0.45, 0.42), 0.6, 0.15).box(Vector3(-5.2 + k * 1.5, y + 0.6, -5.2), Vector3(1.3, 1.2, 1.3), 0.03); steel(m); if hi: for r in 4: m.box(Vector3(-5.2 + k * 1.5, y + 0.15 + r * 0.32, -5.2), Vector3(1.36, 0.04, 1.36))
			m.team().box(Vector3(-2.2, y + 4.45, -3.2), Vector3(3.0, 0.5, 0.12)); lightpole(m, Vector3(7.0, y, -4.6), 7.5)
		"us_shield":
			for i in 4: T(m, Basis(Vector3.UP, i * PI * 0.5), Vector3.ZERO); hesco(m, Vector3(-3.1, y, -3.0), Vector3(3.1 if i > 0 else -0.9, y, -3.0), 1); O(m)
			m.still(4); m.paint(Models.CONC, 0.9).cyl(Vector3(0, 0.2, 0), Vector3(0, 0.95, 0), 1.75, 1.55, 24); m.still(); steel(m).cyl(Vector3(2.0, y, 1.9), Vector3(2.0, 3.0, 1.9), 0.12, 0.09, 10); m.turn(12, Vector3(2.0, 3.0, 1.9)); m.paint(c, 0.6, 0.15).box(Vector3(2.0, 3.5, 1.9), Vector3(1.5, 0.95, 0.2), 0.06); m.paint(Color(0.10, 0.11, 0.10), 0.5).box(Vector3(2.0, 3.5, 1.79), Vector3(1.34, 0.80, 0.02)); m.still(); Models.crate(m, Vector3(-2.1, 0.75, 2.0), 0.9)
			var t := Armory.k(l); t.paint(c, 0.72, 0.14).lathe(Vector3.ZERO, Vector3.UP, [[0, 1.05], [0.2, 1.0], [0.3, 0.7], [0.9, 0.55], [0.9, 0]], 22); for s in [-1.0, 1.0]: t.slab(PackedVector2Array([Vector2(-0.55, 0.25), Vector2(-0.28, 1.35), Vector2(0.28, 1.35), Vector2(0.55, 0.25)]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * 0.72, 0, 0)), 0.16, 0.02)
			t.team().box(Vector3(0, 0.92, 0.1), Vector3(0.6, 0.02, 0.5)); out["turret"] = t.done(); var g := Armory.k(l)
			for i in 6: var p := Vector3((i % 3 - 1) * 0.72, (i / 3) * 0.70 - 0.32, -0.3); g.paint(c.lightened(0.05), 0.7, 0.1).box(p, Vector3(0.66, 0.64, 2.9), 0.03); g.paint(c.darkened(0.35), 0.8).box(p + Vector3(0, 0, -1.46), Vector3(0.54, 0.52, 0.03), 0.02); g.paint(st, 0.6, 0.4); if hi: for z in [-1.1, 0.0, 1.1]: g.box(p + Vector3(0, 0, z), Vector3(0.70, 0.68, 0.06), 0.01)
			out["barrel"] = g.done(); out["tp"] = Vector3(0, 0.95, 0); out["bp"] = Vector3(0, 1.45, 0); out["muzzle"] = 1.8
		"us_hyper":
			for i in 3:                                    # three erector launchers standing up
				var p := Vector3(-4.8 + i * 4.8, y, 2.6); m.still(4); m.paint(Models.CONC.darkened(0.1), 0.95).box(p + Vector3(0, 0.15, 0), Vector3(3.8, 0.3, 5.6), 0.05); m.still(); m.paint(c.darkened(0.15), 0.7, 0.2).box(p + Vector3(0, 0.85, 0.8), Vector3(2.2, 1.1, 3.4), 0.06); m.box(p + Vector3(0, 0.55, -1.6), Vector3(2.4, 0.5, 1.4), 0.04)
				T(m, Basis(Vector3.RIGHT, 0.20), p + Vector3(0, 1.4, -0.5)); for s in [-0.62, 0.62]: m.paint(c.lightened(0.05), 0.65, 0.12).lathe(Vector3(s, 0, 0), Vector3.UP, [[0, 0], [0, 0.55], [0.2, 0.58], [7.2, 0.58], [7.35, 0.52], [7.4, 0]], 22); m.paint(Color(0.32, 0.05, 0.03), 0.6).cyl(Vector3(s, 6.9, 0), Vector3(s, 7.0, 0), 0.595, 0.595, 22); steel(m); if hi: for q in 6: m.cyl(Vector3(s, 0.6 + q * 1.1, 0), Vector3(s, 0.72 + q * 1.1, 0), 0.61, 0.61, 20)
				m.paint(c.darkened(0.15), 0.7, 0.2).box(Vector3(0, 3.4, 0.62), Vector3(1.0, 6.2, 0.22), 0.04); O(m); steel(m).cyl(p + Vector3(0, 1.3, 2.2), p + Vector3(0, 4.4, 0.9), 0.13, 0.10, 10); for s in [-1.0, 1.0]: m.cyl(p + Vector3(s * 1.4, 0.3, -1.6), p + Vector3(s * 1.4, 1.0, -1.6), 0.09, 0.09, 8); m.box(p + Vector3(s * 1.4, 0.34, -1.6), Vector3(0.5, 0.08, 0.5), 0.02)
			box_office(m, Vector3(-4.2, y, -5.4), c, 3); radome(m, Vector3(5.0, y, -5.0), 1.5); hesco(m, Vector3(-0.2, y, -7.0), Vector3(3.2, y, -7.0), 2); dish(m, Vector3(-2.0, y + 2.6, -5.4), 0.8, 0.8, 0.4); if hi: m.paint(DARK, 0.8); for i in 3: m.pipe([Vector3(-4.8 + i * 4.8, y + 0.1, -0.2), Vector3(-4.8 + i * 4.0, y + 0.06, -2.6), Vector3(-3.0 + i * 0.4, y + 0.06, -4.0)], 0.06, 5)
			m.team().box(Vector3(-6.6, y + 2.2, -6.67), Vector3(0.9, 0.34, 0.03)); banner(m, Vector3(7.2, y, -6.8), 5.0)
		"cn_robotics":
			var w := Color(0.50, 0.52, 0.52); office(m, Vector3(-3.4, y, 1.8), Vector3(7.2, 7.6, 7.4), w, 3, 4, 4); glasshall(m, Vector3(4.0, y, 1.6), 7.4, 7.6, 5.4, w); portal(m, Vector3(-3.4, y, -2.0), 2.0, 2.4, Color(0.30, 0.03, 0.02))
			m.paint(Color(0.50, 0.035, 0.02), 0.5).box(Vector3(-3.4, y + 7.95, -1.95), Vector3(5.6, 0.9, 0.14), 0.03); Armory.star(m, Vector3(-3.4, y + 7.95, -2.04), 0.36, Color(0.75, 0.52, 0.05), Basis(Vector3.RIGHT, -PI * 0.5))
			for k in 2: robotarm(m, Vector3(2.4 + k * 3.4, y, -4.4), 0.6 - k * 1.5)
			m.paint(Color(0.16, 0.17, 0.17), 0.6, 0.3).box(Vector3(4.1, y + 0.45, -5.6), Vector3(5.6, 0.5, 0.9), 0.04); if hi: for i in 4: m.paint(Color(0.12, 0.13, 0.13), 0.5, 0.3).box(Vector3(2.0 + i * 1.4, y + 0.95, -5.6), Vector3(0.75, 0.24, 0.34), 0.06); for q in 4: m.pipe([Vector3(2.0 + i * 1.4 + (q % 2) * 0.5 - 0.25, y + 0.92, -5.6 + (q / 2) * 0.36 - 0.18), Vector3(1.88 + i * 1.4 + (q % 2) * 0.5 - 0.25, y + 0.70, -5.6 + (q / 2) * 0.4 - 0.2)], 0.035, 5)
			dish(m, Vector3(-5.2, y + 7.9, 3.6), 1.2, 0.8, 0.5); steel(m); mast(m, Vector3(-1.4, y + 7.9, 3.8), 5.5); barrier(m, Vector3(-6.6, y, -4.8), 0.4); banner(m, Vector3(-0.6, y, -4.8), 5.0); m.team().box(Vector3(4.0, y + 4.95, -2.45), Vector3(3.0, 0.42, 0.10))
		"cn_port":
			var pal := [Color(0.33, 0.07, 0.04), Color(0.05, 0.15, 0.28), Color(0.10, 0.22, 0.12), Color(0.45, 0.30, 0.05), Color(0.30, 0.30, 0.29)]; var g := RandomNumberGenerator.new(); g.seed = 11
			for x in 2: for z in 4: for h in g.randi_range(1, 3): container(m, Vector3(-4.6 + x * 6.4, y + h * 2.62, -2.6 + z * 2.6), pal[g.randi() % 5], h > 0)
			m.paint(Color(0.50, 0.06, 0.03), 0.5, 0.3)                                  # rail crane over the stacks
			for x in [-7.6, 7.6]:
				for z in [-1.5, 3.5]: m.box(Vector3(x, y + 5.0, z), Vector3(0.42, 10.0, 0.42), 0.04); Machines.tyre(m, Vector3(x, y + 0.3, z), 0.3, 0.3, DARK, false); m.paint(Color(0.50, 0.06, 0.03), 0.5, 0.3)
				m.box(Vector3(x, y + 9.9, 1.0), Vector3(0.5, 0.5, 6.0), 0.04); if hi: m.pipe([Vector3(x, y + 0.8, -1.5), Vector3(x, y + 9.4, 3.5)], 0.08, 6)
			for z in [0.0, 2.0]: m.box(Vector3(0, y + 10.3, z), Vector3(15.8, 0.75, 0.38), 0.04)
			m.paint(Color(0.45, 0.45, 0.43), 0.6, 0.2).box(Vector3(1.8, y + 10.1, 1.0), Vector3(1.8, 1.0, 2.3), 0.08); m.still(2); m.paint(Color(0.04, 0.05, 0.06), 0.05, 0.2).box(Vector3(1.8, y + 9.3, -0.3), Vector3(1.0, 0.8, 0.8), 0.05); m.still(); steel(m); for x in [-0.9, 0.9]: for z in [-0.6, 0.6]: m.cyl(Vector3(1.8 + x, y + 9.6, 1.0 + z), Vector3(1.8 + x, y + 7.6, 1.0 + z), 0.02, 0.02, 4)
			container(m, Vector3(1.8, y + 4.95, 1.0), pal[3]); box_office(m, Vector3(-4.4, y, -5.2), Color(0.42, 0.43, 0.42), 3); lightpole(m, Vector3(6.8, y, -5.8), 8.0); banner(m, Vector3(0.0, y, -5.9), 4.6); m.team().box(Vector3(0, y + 10.35, -0.22), Vector3(4.0, 0.42, 0.05))
		"cn_dome":
			m.still(4); m.paint(Models.CONC.lightened(0.05), 0.9).cyl(Vector3(0, 0.2, 0), Vector3(0, 2.1, 0), 2.5, 2.15, 8); m.still(); m.paint(c, 0.7, 0.15); for i in 8: T(m, Basis(Vector3.UP, TAU * (i + 0.5) / 8), Vector3.ZERO); m.box(Vector3(0, 1.1, -2.22), Vector3(1.0, 1.5, 0.12), 0.03); if hi: grille2(m, Vector3(0, 1.1, -2.30), 0.7, 0.9); m.paint(c, 0.7, 0.15)
			O(m); for i in 4: T(m, Basis(Vector3.UP, TAU * (i + 0.5) / 4), Vector3.ZERO); m.paint(Color(0.10, 0.20, 0.22), 0.4, 0.5).cyl(Vector3(0, y, -2.9), Vector3(0, y + 1.6, -2.9), 0.28, 0.28, 14); steel(m); m.pipe([Vector3(0, y + 1.6, -2.9), Vector3(0, y + 1.9, -2.7), Vector3(0, y + 1.7, -2.1)], 0.06, 6)
			O(m); m.team().box(Vector3(0, 1.85, -2.32), Vector3(0.9, 0.24, 0.05)); var t := Armory.k(l); t.paint(Color(0.44, 0.46, 0.45), 0.4, 0.2).lathe(Vector3.ZERO, Vector3.UP, [[0, 1.5], [0.25, 1.55], [0.35, 1.2], [0.5, 1.1], [0.5, 0]], 26); for s in [-1.0, 1.0]: t.loft([Armory.rect2(0.16, 0.3, 1.3, -0.65), Armory.rect2(0.18, 0.3, 2.2, 0.0), Armory.rect2(0.16, 0.3, 1.3, 0.75)].map(func(r): return r.map(func(q): return q + Vector3(s * 1.28, 0, 0))))
			var g := Armory.k(l); g.camo = false; g.paint(Color(0.46, 0.48, 0.47), 0.35, 0.2).ball(Vector3.ZERO, Vector3(1.08, 1.08, 1.08), 26); g.paint(c, 0.6, 0.2).lathe(Vector3(0, 0, -0.75), Vector3.FORWARD, [[0, 0.72], [0.4, 0.68], [0.55, 0.60], [0.5, 0.54], [0.3, 0.5]], 24); g.still(6); g.paint(Color(0.10, 0.85, 0.30), 0.05).cyl(Vector3(0, 0, -1.02), Vector3(0, 0, -1.08), 0.5, 0.5, 24); g.still(); g.paint(st, 0.5, 0.5); for i in 3: var a := TAU * i / 3; g.cyl(Vector3(cos(a) * 0.6, sin(a) * 0.6, -1.15), Vector3(0, 0, -1.55), 0.025, 0.025, 5)
			g.cyl(Vector3(0, 0, -1.5), Vector3(0, 0, -1.62), 0.12, 0.10, 12)
			out["turret"] = t.done(); out["barrel"] = g.done(); out["tp"] = Vector3(0, 2.1, 0); out["bp"] = Vector3(0, 1.75, 0); out["muzzle"] = 1.7
		"cn_hive":
			var w := Color(0.33, 0.35, 0.35); m.paint(w.darkened(0.3), 0.8, 0.1).box(Vector3(0, y + 0.8, 1.6), Vector3(14.6, 1.6, 9.4), 0.1)                     # honeycomb of launch cells, leaning back
			T(m, Basis(Vector3.RIGHT, 0.62), Vector3(0, y + 1.0, -2.0)); m.paint(w, 0.7, 0.2).box(Vector3(0, 4.3, 0.75), Vector3(14.0, 8.8, 1.5), 0.10)
			for r in 6: for i in (8 if r % 2 == 0 else 7):
				var p := Vector3((i - (3.5 if r % 2 == 0 else 3.0)) * 1.62, 0.95 + r * 1.38, 0.0); m.paint(w.lightened(0.08), 0.6, 0.25).lathe(p + Vector3(0, 0, 0.1), Vector3.FORWARD, [[0, 0.86], [0.45, 0.86], [0.45, 0.72], [0.05, 0.70]], 6); m.paint(DARK, 0.9).cyl(p, p + Vector3(0, 0, -0.06), 0.72, 0.72, 6)
				if hi and (i * 3 + r * 5) % 7 != 0: m.paint(Color(0.10, 0.105, 0.10), 0.5, 0.3).box(p + Vector3(0, 0, -0.18), Vector3(0.30, 0.20, 0.16), 0.03); for q in 4: var a := PI * 0.25 + q * PI * 0.5; m.cyl(p + Vector3(0, 0, -0.2), p + Vector3(cos(a) * 0.42, sin(a) * 0.42, -0.2), 0.03, 0.03, 4); m.cyl(p + Vector3(cos(a) * 0.42, sin(a) * 0.42, -0.2), p + Vector3(cos(a) * 0.42, sin(a) * 0.42, -0.27), 0.16, 0.16, 8)
				elif hi: m.still(6); m.paint(Color(0.05, 0.35, 0.42), 0.3).cyl(p + Vector3(0, 0, -0.07), p + Vector3(0, 0, -0.08), 0.3, 0.3, 6); m.still()
			m.team().box(Vector3(0, 9.0, -0.02), Vector3(6.0, 0.4, 0.08)); O(m); m.paint(w.darkened(0.2), 0.7, 0.2); for x in [-6.2, 0.0, 6.2]: m.slab(PackedVector2Array([Vector2(0.4, 1.0), Vector2(6.2, 1.0), Vector2(6.2, 1.6), Vector2(4.6, 7.2)]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, 0, 0.0)), 0.5, 0.05)
			office(m, Vector3(-5.0, y, -5.4), Vector3(4.8, 3.0, 2.8), Color(0.50, 0.52, 0.52), 1, 3, 1); radome(m, Vector3(5.6, y, -5.2), 1.35); Armory.star(m, Vector3(-5.0, y + 2.85, -6.92), 0.3, Color(0.62, 0.05, 0.03), Basis(Vector3.RIGHT, -PI * 0.5)); steel(m); mast(m, Vector3(1.4, y, -5.6), 9.0); barrier(m, Vector3(2.8, y, -6.6), 0.0)
		"nu_station":
			var red := Color(0.40, 0.045, 0.03); for x in [-6.0, -3.0, 0.0, 3.0]: for z in [-0.6, 3.8]: steel(m).cyl(Vector3(x, y, z), Vector3(x, y + 1.9, z), 0.17, 0.14, 10); m.box(Vector3(x, y + 0.08, z), Vector3(0.9, 0.16, 0.9), 0.03)      # stands on legs above the snow
			m.paint(red, 0.55, 0.12); var rs := []; for q in [[-7.4, 0.55], [-7.0, 0.92], [-6.2, 1.0], [3.4, 1.0], [4.2, 0.92], [4.6, 0.55]]: var a := []; for p in [Vector2(-2.6, 0.7), Vector2(-3.0, 1.7), Vector2(-2.2, 3.3), Vector2(2.2, 3.3), Vector2(3.0, 1.7), Vector2(2.6, 0.7), Vector2(1.6, 0.0), Vector2(-1.6, 0.0)]: a.append(Vector3(q[0], y + 1.9 + 1.65 + (p.y - 1.65) * q[1], 1.6 + p.x * q[1])); rs.append(a)
			m.loft(rs); m.paint(Color(0.55, 0.55, 0.53), 0.6); for x in [-5.4, -2.6, 0.2, 3.0]: ring8(m, x, y + 1.9, 1.6)
			for s in [-1.0, 1.0]: for i in 5: T(m, Basis(Vector3.UP, 0.0 if s < 0 else PI) * Basis(Vector3.RIGHT, 0.46), Vector3(-5.7 + i * 1.95, y + 4.42, 1.6 + s * 2.66)); m.paint(Color(0.55, 0.55, 0.53), 0.6).box(Vector3.ZERO, Vector3(1.25, 0.95, 0.10), 0.03); m.still(2); m.paint(Color(0.04, 0.055, 0.07), 0.05, 0.2).box(Vector3(0, 0, -0.03), Vector3(1.05, 0.75, 0.09)); m.still()
			O(m); stairs(m, Vector3(-3.9, y, -3.2), Vector3(-1.8, y + 2.0, -3.2)); radome(m, Vector3(6.3, y, 3.4), 1.9); m.paint(Color(0.55, 0.55, 0.53), 0.6).box(Vector3(6.3, y + 0.2, 3.4), Vector3(3.4, 0.4, 3.4), 0.05); dish(m, Vector3(-4.8, y + 5.2, 1.6), 1.1, 0.7, 0.8); steel(m); mast(m, Vector3(1.8, y + 5.2, 1.6), 5.0); whips(m, Vector3(-1.4, y + 5.2, 1.6), 3)
			container(m, Vector3(4.6, y, -4.2), Color(0.20, 0.25, 0.28)); for i in 3: solar(m, Vector3(-6.0 + i * 2.3, y, -5.0))
			m.team().box(Vector3(-6.0, y + 3.1, -1.52), Vector3(1.0, 0.36, 0.05)); banner(m, Vector3(7.4, y, -5.6), 5.0)
		"nu_geo":
			for i in 3:                                    # wells with steam pipes to the turbine hall
				var p := Vector3(-5.4 + i * 2.7, y, -3.6); m.paint(Color(0.44, 0.45, 0.44), 0.5, 0.3).lathe(p, Vector3.UP, [[0, 0.9], [0.5, 0.9], [1.3, 0.55], [1.5, 0.3], [1.5, 0]], 18); steel(m); m.pipe([p + Vector3(0, 1.4, 0), p + Vector3(0, 2.4, 0), p + Vector3(0, 2.5, 0.8), p + Vector3(0, 2.5, 3.0)], 0.22, 10); m.paint(Color(0.45, 0.04, 0.03), 0.5, 0.2).lathe(p + Vector3(0, 1.9, 0) + Vector3(0.26, 0, 0), Vector3.RIGHT, [[0, 0.05], [0.12, 0.05], [0.12, 0.26], [0.17, 0.26], [0.17, 0]], 14)
			steel(m).cyl(Vector3(-6.4, y + 2.5, -0.5), Vector3(2.2, y + 2.5, -0.5), 0.30, 0.30, 12); if hi: for i in 6: m.cyl(Vector3(-6.0 + i * 1.5, y + 2.5, -0.5), Vector3(-5.92 + i * 1.5, y + 2.5, -0.5), 0.36, 0.36, 12); m.cyl(Vector3(-6.0 + i * 1.5, y, -0.5), Vector3(-6.0 + i * 1.5, y + 2.3, -0.5), 0.06, 0.06, 6)
			timber(m, Vector3(-2.6, y, 3.0), 8.6, 5.0, 3.6, Color(0.33, 0.05, 0.035)); for i in 2: m.paint(Color(0.42, 0.42, 0.41), 0.8).lathe(Vector3(4.6, y, -2.4 + i * 4.6), Vector3.UP, [[0, 2.05], [1.2, 1.72], [2.8, 1.38], [4.2, 1.30], [5.2, 1.42], [5.2, 1.28], [3.0, 1.2]], 26); m.paint(DARK, 0.9).cyl(Vector3(4.6, y + 4.4, -2.4 + i * 4.6), Vector3(4.6, y + 4.42, -2.4 + i * 4.6), 1.25, 1.25, 20); steel(m); if hi: for q in 12: var a := TAU * q / 12; m.cyl(Vector3(4.6 + cos(a) * 2.0, y, -2.4 + i * 4.6 + sin(a) * 2.0), Vector3(4.6 + cos(a + 0.26) * 1.74, y + 1.1, -2.4 + i * 4.6 + sin(a + 0.26) * 1.74), 0.05, 0.05, 5)
			rocks(m, Vector3(-6.6, y, 1.6), Vector3(1.6, 1.4, 2.4), 7, 3); m.team().box(Vector3(-2.6, y + 2.75, 0.42), Vector3(1.8, 0.36, 0.05)); banner(m, Vector3(1.6, y, -5.4), 4.6)
		"nu_rock":
			rocks(m, Vector3(0, 0.1, 0.2), Vector3(7.4, 3.4, 7.2), 34, 5); m.still(4); m.paint(Models.CONC.darkened(0.08), 0.95).box(Vector3(0, 1.6, 0), Vector3(4.6, 2.4, 4.6), 0.2, Vector2(0.86, 0.86)); m.cyl(Vector3(0, 2.7, 0), Vector3(0, 3.0, 0), 1.9, 1.7, 22); m.still(); for i in 4: T(m, Basis(Vector3.UP, i * PI * 0.5), Vector3.ZERO); m.paint(DARK, 0.95).box(Vector3(0, 1.95, -2.12), Vector3(1.8, 0.28, 0.2)); m.paint(Models.CONC.lightened(0.04), 0.9).box(Vector3(0, 2.2, -2.2), Vector3(2.2, 0.16, 0.36), 0.03)
			O(m); m.team().box(Vector3(0, 1.42, -2.32), Vector3(1.1, 0.26, 0.05)); var t := Armory.k(l); t.paint(c, 0.75, 0.15).lathe(Vector3(0, -0.02, 0), Vector3.UP, [[0, 1.6], [0.25, 1.6], [0.75, 1.35], [1.05, 0.95], [1.15, 0.5], [1.15, 0]], 26); t.loft([Armory.rect2(0.75, 0.15, 0.85, -1.75), Armory.rect2(0.95, 0.1, 1.05, -0.8)]); Armory.hatch(t, Vector3(0.45, 1.12, 0.4), 0.3, c); Armory.sight(t, Vector3(-0.45, 1.28, -0.1), Vector3(0.4, 0.3, 0.45)); Armory.rack(t, 1.0, 1.35, 1.75, 0.2, 0.6); Armory.whip(t, Vector3(-0.7, 0.95, 0.8), 2.0)
			var g := Armory.k(l); g.paint(c, 0.75, 0.12).loft([Armory.rect2(0.34, -0.26, 0.26, 0.3), Armory.rect2(0.30, -0.24, 0.24, -0.5)]); Armory.cannon(g, -0.45, 4.6, 0.10, 0.5, 1); out["turret"] = t.done(); out["barrel"] = g.done(); out["tp"] = Vector3(0, 3.0, 0); out["bp"] = Vector3(0, 0.55, -1.4); out["muzzle"] = 5.5
		"nu_thunder":
			rocks(m, Vector3(0, 0.1, 3.4), Vector3(15.4, 6.2, 8.2), 46, 8); m.still(4); m.paint(Models.CONC.darkened(0.1), 0.95).box(Vector3(0, y + 2.0, 0.4), Vector3(12.4, 4.0, 5.4), 0.25, Vector2(0.95, 0.9)); m.box(Vector3(0, y + 4.15, 0.6), Vector3(11.4, 0.4, 5.0), 0.05); m.still()
			for i in 12:                                   # twelve armoured lids, a few already open
				var p := Vector3(-4.6 + (i % 6) * 1.84, y + 4.38, -0.5 + (i / 6) * 2.2); m.paint(DARK, 0.9).cyl(p, p + Vector3(0, 0.05, 0), 0.68, 0.68, 20); steel(m).lathe(p, Vector3.UP, [[0, 0.72], [0.14, 0.74], [0.14, 0.64], [0.02, 0.62]], 20); var open := i in [1, 4, 8]; m.paint(c, 0.7, 0.2); T(m, Basis(Vector3.RIGHT, -1.25 if open else 0.0), p + Vector3(0, 0.16, 0.72)); m.cyl(Vector3(0, 0, -0.72), Vector3(0, 0.12, -0.72), 0.70, 0.64, 20); O(m); if open: m.paint(Color(0.42, 0.42, 0.40), 0.5, 0.1).lathe(p + Vector3(0, -0.5, 0), Vector3.UP, [[0, 0.34], [0.5, 0.34], [0.8, 0.2], [0.95, 0.0]], 16)
			m.paint(c.darkened(0.2), 0.65, 0.3).box(Vector3(0, y + 1.5, -2.36), Vector3(4.2, 2.8, 0.3), 0.05); m.paint(Color(0.50, 0.36, 0.03), 0.6); m.box(Vector3(-2.2, y + 1.5, -2.4), Vector3(0.2, 3.0, 0.34), 0.02); m.box(Vector3(2.2, y + 1.5, -2.4), Vector3(0.2, 3.0, 0.34), 0.02); steel(m); if hi: for i in 5: m.box(Vector3(0, y + 0.4 + i * 0.55, -2.53), Vector3(4.0, 0.07, 0.06))
			m.still(6); m.paint(Color(0.9, 0.7, 0.4), 0.3); for s in [-1.0, 1.0]: m.box(Vector3(s * 2.9, y + 2.9, -2.5), Vector3(0.4, 0.14, 0.2))
			m.still(); box_office(m, Vector3(-4.6, y, -5.2), Color(0.33, 0.05, 0.035), 3); radome(m, Vector3(5.4, y, -4.8), 1.4); steel(m); mast(m, Vector3(6.4, y + 4.0, 2.2), 6.0); m.team().box(Vector3(0, y + 3.35, -2.42), Vector3(3.4, 0.4, 0.08)); banner(m, Vector3(0.6, y, -6.6), 5.0)
		"uz_bozor":
			var hs := [[-4.7, 2.2, 2.9, 3.4], [0.0, 2.2, 3.5, 4.2], [4.9, 2.2, 2.9, 3.4]]
			for q in hs: m.paint(BRICK, 0.92).box(Vector3(q[0], y + q[3] * 0.5, q[1]), Vector3(q[2] * 1.62, q[3], q[2] * 1.9), 0.05); arch(m, Vector3(q[0], y, q[1] - q[2] * 0.95 - 0.03), q[2] * 0.95, q[3] * 0.92); girih(m, Vector3(q[0] - q[2] * 0.75, y + q[3] - 0.18, q[1] - q[2] * 0.95 - 0.04), Vector3(q[0] + q[2] * 0.75, y + q[3] - 0.18, q[1] - q[2] * 0.95 - 0.04), 0.34); drum(m, Vector3(q[0], y + q[3], q[1]), q[2] * 0.68, 1.15); ribbed(m, Vector3(q[0], y + q[3] + 1.15, q[1]), q[2] * 0.68, q[2] * 0.85, TILE)
			for q in hs: for s in [-1.0, 1.0]: arch(m, Vector3(q[0] + s * (q[2] * 0.81 + 0.03), y, q[1]), 1.4, 2.4, Basis(Vector3.UP, -s * PI * 0.5), false)
			var cl := [Color(0.42, 0.06, 0.04), Color(0.05, 0.22, 0.26), Color(0.50, 0.34, 0.05), Color(0.42, 0.40, 0.34), Color(0.15, 0.27, 0.10)]
			for i in 5: stall(m, Vector3(-6.0 + i * 3.0, y, -4.6 + (i % 2) * 0.7), cl[i], cl[(i + 2) % 5], i)
			m.team().box(Vector3(0, y + 3.5, -1.16), Vector3(1.5, 0.30, 0.05)); lightpole(m, Vector3(7.2, y, -1.6), 5.5)
		"uz_observatory":
			drum(m, Vector3(0.8, y, 1.4), 5.0, 4.6); m.paint(BRICK.lightened(0.05), 0.9).cyl(Vector3(0.8, y + 4.6, 1.4), Vector3(0.8, y + 4.9, 1.4), 5.25, 5.25, 36); if hi: for i in 14: var a := TAU * i / 14 + 0.2; arch(m, Vector3(0.8 + cos(a) * 5.02, y + 0.3, 1.4 + sin(a) * 5.02), 1.2, 2.7, Basis(Vector3.UP, -a - PI * 0.5), true, 0.3)
			ribbed(m, Vector3(0.8, y + 4.9, 1.4), 4.2, 4.6, TILE, 32); T(m, Basis(Vector3.UP, 0.5), Vector3(0.8, y + 4.9, 1.4)); m.paint(DARK, 0.9); for i in 7: var a := 0.35 + i * 0.16; m.box(Vector3(0, sin(a) * 4.45, -cos(a) * 4.45), Vector3(1.3, 0.75, 0.30))                    # open slit with the telescope
			T(m, Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.75), Vector3(0.8, y + 6.6, 1.4)); m.paint(Color(0.42, 0.43, 0.42), 0.4, 0.4).lathe(Vector3(0, 0, -2.0), Vector3.FORWARD, [[0, 0.48], [2.6, 0.48], [2.6, 0.58], [2.95, 0.58], [2.95, 0.48], [2.7, 0.45]], 22); m.paint(GLASS2, 0.03, 0.3).cyl(Vector3(0, 0, -4.7), Vector3(0, 0, -4.72), 0.45, 0.45, 20); O(m)
			m.paint(BRICK, 0.92).box(Vector3(0.8, y + 3.2, -4.4), Vector3(4.8, 6.4, 1.3), 0.05); arch(m, Vector3(0.8, y, -5.08), 2.7, 5.0); girih(m, Vector3(-1.4, y + 5.75, -5.08), Vector3(3.0, y + 5.75, -5.08), 0.62); for s in [-1.0, 1.0]: girih2(m, Vector3(0.8 + s * 2.0, y + 0.4, -5.08), 5.0)
			for s in [-1.0, 1.0]: minaret(m, Vector3(0.8 + s * 5.4, y, -4.9), 0.62, 7.6)
			dish(m, Vector3(-5.8, y, 4.6), 1.6, 0.8, 0.8); steel(m); mast(m, Vector3(6.4, y, 5.6), 7.0); m.team().box(Vector3(0.8, y + 5.22, -5.10), Vector3(2.0, 0.28, 0.05))
		"uz_burj":
			m.paint(BRICK, 0.94).lathe(Vector3(0, 0.1, 0), Vector3.UP, [[0, 2.55], [0.5, 2.45], [5.2, 1.75], [5.4, 1.95], [5.7, 2.35], [6.1, 2.45], [6.1, 0]], 28); for q in [[0.9, 0.42], [2.5, 0.5], [4.1, 0.42]]: var r0: float = 2.42 - (q[0] - 0.4) * 0.147; m.paint(LAPIS, 0.35).cyl(Vector3(0, 0.1 + q[0], 0), Vector3(0, 0.1 + q[0] + q[1], 0), r0 + 0.03, r0 - 0.045, 28); tilering(m, 0.1 + q[0] + q[1] * 0.5, r0 + 0.02, q[1] * 0.42)
			if hi: m.paint(BRICK.darkened(0.12), 0.94)
			for r in (9 if hi else 0):
				var h := 0.5 + r * 0.52; if (h > 0.75 and h < 1.5) or (h > 2.35 and h < 3.2) or (h > 3.95 and h < 4.7): continue
				for i in 24: var a := TAU * (i + (r % 2) * 0.5) / 24; var rr := 2.45 - (h - 0.4) * 0.147; T(m, Basis(Vector3.UP, -a), Vector3(cos(a) * rr, h, sin(a) * rr)); m.box(Vector3.ZERO, Vector3(0.08, 0.16, 0.36), 0.01)
			O(m); arch(m, Vector3(0, 0.3, -2.44), 1.1, 2.0, Basis(Vector3.RIGHT, -0.145)); m.paint(BRICK.lightened(0.06), 0.94); for i in 12: var a := TAU * i / 12; T(m, Basis(Vector3.UP, -a), Vector3(cos(a) * 2.25, 6.55, sin(a) * 2.25)); m.box(Vector3.ZERO, Vector3(0.36, 0.72, 0.72), 0.04, Vector2(1, 0.7))
			O(m); for i in 6: var a := TAU * (i + 0.5) / 6; T(m, Basis(Vector3.UP, -a), Vector3(cos(a) * 1.98, 3.75, sin(a) * 1.98)); m.paint(DARK, 0.95).box(Vector3.ZERO, Vector3(0.2, 0.75, 0.22))
			O(m); m.team().box(Vector3(0, 5.95, -2.45), Vector3(1.1, 0.24, 0.05)); banner(m, Vector3(1.6, 6.2, 1.4), 2.6); var t := Armory.k(l); t.paint(c, 0.75, 0.15).lathe(Vector3.ZERO, Vector3.UP, [[0, 0.8], [0.2, 0.8], [0.25, 0.5], [0.5, 0.45], [0.5, 0]], 20); for s in [-1.0, 1.0]: t.slab(PackedVector2Array([Vector2(-0.8, 0.3), Vector2(-0.95, 1.1), Vector2(-0.2, 1.45), Vector2(0.55, 1.2), Vector2(0.6, 0.3)]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * 0.55, 0, 0)), 0.10, 0.02)
			Armory.sight(t, Vector3(-0.72, 1.25, 0.0), Vector3(0.22, 0.28, 0.34))
			var g := Armory.k(l); g.paint(c.darkened(0.1), 0.72, 0.15).box(Vector3(0, 0, 0.15), Vector3(0.7, 0.42, 1.0), 0.04); for s in [-0.2, 0.2]: Armory.autogun(g, -0.3, 2.6, 0.045, s, 0.0)
			g.paint(Color(0.13, 0.14, 0.08), 0.7, 0.15).box(Vector3(0, -0.02, 0.75), Vector3(0.9, 0.3, 0.3), 0.03); out["turret"] = t.done(); out["barrel"] = g.done(); out["tp"] = Vector3(0, 6.2, 0); out["bp"] = Vector3(0, 0.9, -0.1); out["muzzle"] = 3.0
		"uz_sun":
			drum(m, Vector3(0, y, 3.6), 1.9, 2.2); m.paint(BRICK.lightened(0.08), 0.9).lathe(Vector3(0, y + 2.2, 3.6), Vector3.UP, [[0, 1.5], [6.6, 0.95], [6.8, 1.25], [7.0, 1.3], [7.0, 0]], 24); for q in [1.4, 3.4, 5.4]: tilering(m, y + 2.2 + q, 1.52 - q * 0.083, 0.24)
			steel(m).cyl(Vector3(0, y + 9.2, 3.6), Vector3(0, y + 9.6, 3.6), 1.05, 1.05, 20); m.still(6); m.paint(Color(1.0, 0.62, 0.22), 0.2).cyl(Vector3(0, y + 9.6, 3.6), Vector3(0, y + 10.9, 3.6), 0.78, 0.78, 20); m.still(); steel(m); for i in 8: var a := TAU * i / 8; m.cyl(Vector3(cos(a) * 0.95, y + 9.6, 3.6 + sin(a) * 0.95), Vector3(cos(a) * 0.95, y + 10.9, 3.6 + sin(a) * 0.95), 0.05, 0.05, 5)
			ribbed(m, Vector3(0, y + 10.9, 3.6), 1.05, 1.0, TILE, 16)
			for r in 3: for i in 5 + r * 2:                               # mirrors on curved rows, all looking at the tower
				var a := PI * (i + 0.5) / (5 + r * 2) + PI; var d := 5.0 + r * 2.1; var p := Vector3(cos(a) * d * 0.98, y, 3.6 + sin(a) * d * 0.98 + 0.4); if absf(p.x) > 8.3 or p.z < -7.0: continue
				steel(m).cyl(p, p + Vector3(0, 1.25, 0), 0.08, 0.07, 8); var to := (Vector3(0, y + 10.2, 3.6) - p).normalized(); var nn := (to + Vector3(0.35, 1.1, -0.35).normalized()).normalized(); T(m, Basis.looking_at(nn, Vector3.UP), p + Vector3(0, 1.45, 0)); m.paint(Color(0.22, 0.23, 0.23), 0.5, 0.4).box(Vector3(0, 0, 0.06), Vector3(1.72, 1.34, 0.08), 0.02); m.paint(Color(0.55, 0.66, 0.75), 0.02, 0.95); for q in 4: m.box(Vector3((q % 2) * 0.84 - 0.42, (q / 2) * 0.64 - 0.32, 0.0), Vector3(0.80, 0.60, 0.04), 0.01)
				O(m)
			for s in [-1.0, 1.0]: box_office(m, Vector3(s * 5.4, y, 6.0), BRICK, 2)
			m.team().box(Vector3(0, y + 1.0, 1.66), Vector3(1.2, 0.3, 0.08)); banner(m, Vector3(8.2, y, 3.4), 4.6)
		"medtent":
			var cl := Color(0.215, 0.225, 0.135) if not Art.winter and Art.biome != "desert" else (Color(0.40, 0.345, 0.235) if not Art.winter else Color(0.42, 0.43, 0.40)); var P := Vector3(-0.7, y, 0.75); var rnd := RandomNumberGenerator.new(); rnd.seed = 11
			round_tent(m, P, 5.4, 5.0, 2.85, cl); Bases.bags(m, Vector3(-3.95, y, -1.6), Vector3(-3.95, y, 3.1), 2); Bases.bags(m, Vector3(-3.7, y, 3.35), Vector3(2.2, y, 3.35), 2)
			var w0 := cl.darkened(0.08); var at := func(u: float, v: float) -> Vector3: return P + Vector3((u - 0.5) * 3.3, 2.30 - 0.42 * v - 0.13 * sin(PI * u) * sin(PI * minf(v * 1.1, 1.0)) - 0.05 * absf(sin(PI * u * 2.0)) * v, -2.45 - v * 1.95)      # awning over the door, sagging between its ropes
			var nn0 := 10 if l == 0 else 3; var fr := m.V.size(); m.paint(w0, 0.96)
			for i in nn0: for k in nn0: var q := [at.call(float(i) / nn0, float(k) / nn0), at.call(float(i + 1) / nn0, float(k) / nn0), at.call(float(i + 1) / nn0, float(k + 1) / nn0), at.call(float(i) / nn0, float(k + 1) / nn0)]; var nn: Vector3 = (q[3] - q[0]).cross(q[1] - q[0]).normalized(); nn = nn if nn.y > 0.0 else -nn; m.quad(q[0], q[1], q[2], q[3], nn); m.quad(q[0] - nn * 0.012, q[1] - nn * 0.012, q[2] - nn * 0.012, q[3] - nn * 0.012, -nn, w0.darkened(0.3))
			m.smooth(fr, 0.6); Armory.redcross(m, P + Vector3(0, 2.07, -3.45), 0.95, Basis(Vector3.RIGHT, -0.23))
			for s in [-1.0, 1.0]:
				var top: Vector3 = at.call(0.5 + s * 0.5, 1.0); m.paint(wood(), 0.85).cyl(Vector3(top.x, y, top.z), top + Vector3(0, 0.16, 0), 0.035, 0.030, 7); m.paint(Color(0.45, 0.41, 0.30), 0.9); m.cyl(top + Vector3(0, 0.12, 0), Vector3(top.x + s * 1.0, y, top.z - 0.75), 0.011, 0.011, 4, false); m.paint(wood().darkened(0.3), 0.9).box(Vector3(top.x + s * 1.0, y + 0.07, top.z - 0.75), Vector3(0.05, 0.22, 0.05))
			for i in 5:                                        # stretchers laid out ready
				var p := Vector3(1.35 + i * 0.66, y + 0.17, -2.25 + 0.05 * sin(i * 2.0)); var tw := Basis(Vector3.UP, 0.05 * sin(i * 4.0 + 1.0)); T(m, tw, p); m.paint(wood().lightened(0.1), 0.8); for s in [-1.0, 1.0]: m.cyl(Vector3(s * 0.27, 0, -1.08), Vector3(s * 0.27, 0, 1.08), 0.02, 0.02, 6)
				m.paint(Color(0.44, 0.085, 0.035).darkened(0.12 * (i % 2)), 0.95).box(Vector3(0, -0.012, 0), Vector3(0.52, 0.022, 1.74), 0.004); m.paint(Models.STEEL, 0.5, 0.6); for q in 4: m.box(Vector3((q % 2) * 0.54 - 0.27, -0.09, (q / 2) * 1.3 - 0.65), Vector3(0.03, 0.15, 0.05)); O(m)
				if i == 1 or i == 4: T(m, tw, p); m.paint(Color(0.50, 0.49, 0.44), 0.95).box(Vector3(0, 0.05, 0.55), Vector3(0.44, 0.09, 0.42), 0.03); m.paint(Color(0.24, 0.25, 0.17), 0.95).box(Vector3(0, 0.045, -0.18), Vector3(0.50, 0.07, 0.98), 0.03); O(m)
			for q in [[2.95, 0.30, 0.6, 0.10], [3.65, 0.30, 0.45, -0.15], [3.05, 0.80, 0.62, 0.35], [3.75, 0.30, 1.35, 0.05], [3.0, 0.30, 1.5, 0.6]]:      # green boxes with the sign of first aid
				T(m, Basis(Vector3.UP, q[3]), Vector3(q[0], y + q[1] - 0.05, q[2])); m.paint(Color(0.10, 0.145, 0.07), 0.75).box(Vector3.ZERO, Vector3(0.62, 0.46, 0.44), 0.02); m.paint(Color(0.60, 0.59, 0.56), 0.8).box(Vector3(0, 0.0, -0.225), Vector3(0.24, 0.24, 0.01)); m.box(Vector3(0, 0.234, 0), Vector3(0.24, 0.01, 0.24)); m.paint(Color(0.02, 0.27, 0.085), 0.7)
				m.box(Vector3(0, 0, -0.232), Vector3(0.17, 0.055, 0.01)); m.box(Vector3(0, 0, -0.232), Vector3(0.055, 0.17, 0.01)); m.box(Vector3(0, 0.241, 0), Vector3(0.17, 0.01, 0.055)); m.box(Vector3(0, 0.241, 0), Vector3(0.055, 0.01, 0.17)); m.paint(Models.STEEL, 0.5, 0.6); for s in [-1.0, 1.0]: m.box(Vector3(s * 0.17, 0.12, -0.235), Vector3(0.05, 0.07, 0.02)); O(m)
			for i in 3: m.paint([Color(0.05, 0.22, 0.10), Color(0.50, 0.50, 0.47), Color(0.05, 0.22, 0.10)][i], 0.4, 0.5).lathe(Vector3(2.55 + i * 0.32, y, 2.85), Vector3.UP, [[0, 0.13], [1.1, 0.13], [1.25, 0.06], [1.35, 0.045], [1.42, 0.07], [1.45, 0.0]], 12)
			m.paint(Color(0.15, 0.17, 0.10), 0.7, 0.2).box(Vector3(3.7, y + 0.42, 2.7), Vector3(0.95, 0.72, 0.75), 0.04); m.paint(DARK, 0.8); m.pipe([Vector3(3.25, y + 0.5, 2.5), Vector3(2.75, y + 0.35, 2.3), Vector3(2.0, y + 0.45, 2.2)], 0.12, 8); if l == 0: for i in 6: m.box(Vector3(3.45 + i * 0.1, y + 0.45, 2.32), Vector3(0.05, 0.4, 0.02))      # heater with its hose into the tent
			for s in [-1.0, 1.0]: Bases.bags(m, Vector3(s * 4.0 if s < 0.0 else 4.15, y, -3.1), Vector3(s * 4.0 if s < 0.0 else 4.15, y, -1.9 if s < 0.0 else -0.9), 2)
			if l == 0: for i in 3: m.paint(Color(0.52, 0.52, 0.49), 0.95).box(Vector3(-3.15 + i * 0.34, y + 0.10 + 0.05 * (i % 2), -2.35), Vector3(0.30, 0.18, 0.42), 0.04)       # folded sheets
			m.team().box(P + Vector3(0, 2.52, -2.56), Vector3(0.9, 0.18, 0.04)); Bases.banner(m, Vector3(-4.0, y, -3.15), 3.9)

## Half-round tent of cloth over hoops, with seams, laced ends, windows and guy ropes. Its door looks to -Z.
static func round_tent(m: MeshKit, p: Vector3, w: float, d: float, h: float, c: Color) -> void:
	var hi: bool = m.lod == 0; var na := 14 if hi else 7; var bays := 5; var sub := 6 if hi else 1; var nz := bays * sub; var fr := m.V.size()
	var pt := func(a: float, k: float) -> Vector3: var t := PI * a; var hoop := absf(sin(PI * k * bays)); var q := 1.0 - 0.030 * hoop; return p + Vector3(-cos(t) * w * 0.5 * q * (1.0 + 0.05 * sin(t)), pow(sin(t), 0.78) * h * q, lerpf(-d * 0.5, d * 0.5, k))
	for k in nz:
		for i in na:
			var a: Vector3 = pt.call(float(i) / na, float(k) / nz); var b: Vector3 = pt.call(float(i + 1) / na, float(k) / nz); var e: Vector3 = pt.call(float(i + 1) / na, float(k + 1) / nz); var g: Vector3 = pt.call(float(i) / na, float(k + 1) / nz); var nn := (e - a).cross(b - a).normalized(); nn = nn if nn.dot((a + e) * 0.5 - p) > 0.0 else -nn
			m.paint(c.darkened(0.04 * ((k / sub * 2 + i / 3) % 3)), 0.97); m.quad(a, b, e, g, nn)
	m.smooth(fr, 0.6); fr = m.V.size()
	for s in [0.30, 0.70]:                                     # white patch with a green cross, sewn onto the round roof
		var g := 10 if hi else 5; var at := func(i: int, k: int) -> Vector3: var v: Vector3 = pt.call(s + (float(i) / g - 0.5) * 0.20, 0.5 + (float(k) / g - 0.5) * 0.30); return v + (v - p).normalized() * 0.03
		for i in g: for k in g:
			var u := absf((i + 0.5) / g - 0.5); var v := absf((k + 0.5) / g - 0.5); var a: Vector3 = at.call(i, k); var b: Vector3 = at.call(i + 1, k); var e: Vector3 = at.call(i + 1, k + 1); var o: Vector3 = at.call(i, k + 1); var nn := (e - a).cross(b - a).normalized(); nn = nn if nn.dot(a - p) > 0.0 else -nn
			m.paint(Color(0.02, 0.27, 0.085) if (u < 0.11 and v < 0.38) or (v < 0.11 and u < 0.38) else Color(0.66, 0.65, 0.62), 0.9); m.quad(a, b, e, o, nn)
	m.smooth(fr, 0.6)
	if hi:
		m.paint(c.darkened(0.22), 0.95)
		for k in bays + 1:
			var q := []; for i in na + 1: var v: Vector3 = pt.call(float(i) / na, clampf(float(k) / bays, 0.004, 0.996)); q.append(v + (v - p).normalized() * 0.004)
			m.pipe(q, 0.032, 5)
		m.paint(c.darkened(0.16), 0.95)
		for a in [0.24, 0.76]:
			var q := []; for k in nz + 1: q.append(pt.call(a, float(k) / nz) + Vector3(0, 0.006, 0))
			m.pipe(q, 0.014, 4)
		for s in [-1.0, 1.0]:
			m.paint(c.darkened(0.10), 0.96).box(p + Vector3(s * (w * 0.5 + 0.02), 0.07, 0), Vector3(0.20, 0.14, d), 0.05)          # skirt weighed down with earth
			for k in bays:
				var z := -d * 0.5 + (k + 0.5) * d / bays; T(m, Basis(Vector3.BACK, s * 0.20), p + Vector3(s * (w * 0.5 - 0.035), 1.05, z)); m.paint(c.darkened(0.30), 0.95).box(Vector3.ZERO, Vector3(0.05, 0.50, 0.62), 0.01); m.still(2); m.paint(Color(0.05, 0.05, 0.05), 0.5).box(Vector3(s * 0.012, 0, 0), Vector3(0.05, 0.38, 0.50)); m.still(); m.paint(c.lightened(0.05), 0.96).cyl(Vector3(s * 0.03, 0.30, -0.33), Vector3(s * 0.03, 0.30, 0.33), 0.055, 0.055, 7); O(m)
			m.paint(Color(0.45, 0.41, 0.30), 0.9); for k in bays + 1: var z := -d * 0.5 + k * d / bays; m.cyl(p + Vector3(s * w * 0.46, h * 0.66, z), p + Vector3(s * (w * 0.5 + 0.55), 0.0, z), 0.010, 0.010, 4, false); m.box(p + Vector3(s * (w * 0.5 + 0.55), 0.06, z), Vector3(0.04, 0.18, 0.04))
	for sz in [-1.0, 1.0]:                                     # laced ends; the front one is rolled open
		var row := []; for i in na + 1: row.append(pt.call(float(i) / na, 0.0 if sz < 0.0 else 1.0))
		var door := 0.95 if sz < 0.0 else 0.0; m.paint(c.darkened(0.12), 0.97)
		for i in na:
			var a: Vector3 = row[i]; var b: Vector3 = row[i + 1]; var ax := a.x - p.x; var bx := b.x - p.x
			if door > 0.0 and absf(ax) < door + 0.02 and absf(bx) < door + 0.02: m.quad(Vector3(a.x, p.y + 1.98, a.z), Vector3(b.x, p.y + 1.98, b.z), b, a, Vector3(0, 0, sz)); continue
			if door > 0.0: ax = signf(ax if absf(ax) > absf(bx) else bx) * maxf(absf(ax), door); bx = signf(ax) * maxf(absf(bx), door)
			var lo := p.y; m.quad(Vector3(p.x + ax, lo, a.z), Vector3(p.x + bx, lo, b.z), Vector3(p.x + bx, maxf(b.y, lo), b.z), Vector3(p.x + ax, maxf(a.y, lo), a.z), Vector3(0, 0, sz))
		if door > 0.0:
			var z := p.z - d * 0.5; m.still(2); m.paint(Color(0.045, 0.043, 0.038), 1.0).quad(Vector3(p.x - door, p.y, z + 0.35), Vector3(p.x + door, p.y, z + 0.35), Vector3(p.x + door, p.y + 1.98, z + 0.35), Vector3(p.x - door, p.y + 1.98, z + 0.35), Vector3(0, 0, -1)); m.still()
			for s in [-1.0, 1.0]: m.paint(c.lightened(0.04), 0.96).cyl(Vector3(p.x + s * door, p.y + 0.04, z - 0.05), Vector3(p.x + s * (door - 0.04), p.y + 2.0, z - 0.05), 0.115, 0.085, 9); m.paint(c.darkened(0.35), 0.9); for q in [0.5, 1.2, 1.8]: m.cyl(Vector3(p.x + s * (door - 0.02), p.y + q, z - 0.05), Vector3(p.x + s * (door - 0.02), p.y + q + 0.05, z - 0.05), 0.125, 0.125, 9)
		elif hi: m.paint(c.darkened(0.32), 0.95); m.box(Vector3(p.x, p.y + 1.1, p.z + d * 0.5 + 0.01), Vector3(0.05, 2.1, 0.02)); for i in 9: m.box(Vector3(p.x, p.y + 0.2 + i * 0.22, p.z + d * 0.5 + 0.02), Vector3(0.18, 0.025, 0.02))
const GLASS2 := Color(0.03, 0.04, 0.05)

static func whips(m: MeshKit, p: Vector3, n: int) -> void:
	for i in n: Armory.whip(m, p + Vector3(i * 0.7, 0, (i % 2) * 0.5), 3.4 - i * 0.5)
static func lightpole(m: MeshKit, p: Vector3, h: float) -> void:
	steel(m).cyl(p, p + Vector3(0, h, 0), 0.10, 0.07, 8); m.box(p + Vector3(0, h, 0), Vector3(1.5, 0.14, 0.3), 0.03); m.still(6); m.paint(Color(0.9, 0.84, 0.7), 0.3); for x in [-0.5, 0.0, 0.5]: m.box(p + Vector3(x, h - 0.10, -0.12), Vector3(0.36, 0.08, 0.24))
	m.still()
static func pallet(m: MeshKit, p: Vector3, i: int) -> void:
	m.paint(wood(), 0.95); for x in [-0.4, 0.0, 0.4]: m.box(p + Vector3(x, 0.06, 0), Vector3(0.12, 0.12, 1.1))
	m.box(p + Vector3(0, 0.14, 0), Vector3(1.05, 0.04, 1.1)); var c: Color = [Color(0.20, 0.22, 0.12), Color(0.33, 0.28, 0.18), Color(0.36, 0.35, 0.32)][i % 3]; m.paint(c, 0.9).box(p + Vector3(0, 0.62, 0), Vector3(1.0, 0.9, 1.05), 0.05); if m.lod == 0: m.paint(DARK, 0.8); for x in [-0.25, 0.25]: m.box(p + Vector3(x, 0.62, 0), Vector3(0.05, 0.92, 1.07)); m.paint(Color(0.55, 0.55, 0.52), 0.8).box(p + Vector3(0.2, 0.7, -0.535), Vector3(0.26, 0.2, 0.01))
static func solar(m: MeshKit, p: Vector3) -> void:
	steel(m); for s in [-0.7, 0.7]: m.cyl(p + Vector3(s, 0, 0.25), p + Vector3(s, 1.05, 0.25), 0.035, 0.035, 5)
	T(m, Basis(Vector3.RIGHT, -0.62), p + Vector3(0, 0.95, 0)); m.box(Vector3.ZERO, Vector3(2.0, 0.06, 1.35), 0.01); m.paint(Color(0.015, 0.025, 0.07), 0.08, 0.4).box(Vector3(0, 0.035, 0), Vector3(1.9, 0.02, 1.25)); if m.lod == 0: steel(m); for i in 5: m.box(Vector3(-0.8 + i * 0.4, 0.047, 0), Vector3(0.015, 0.006, 1.25)); O(m)
static func ring8(m: MeshKit, x: float, y0: float, z0: float) -> void:
	var q := []; for p in [Vector2(-2.6, 0.7), Vector2(-3.0, 1.7), Vector2(-2.2, 3.3), Vector2(2.2, 3.3), Vector2(3.0, 1.7), Vector2(2.6, 0.7), Vector2(1.6, 0.0), Vector2(-1.6, 0.0), Vector2(-2.6, 0.7)]: q.append(Vector3(x, y0 + 1.65 + (p.y - 1.65) * 1.015, z0 + p.x * 1.012))
	m.pipe(q, 0.05, 5)
static func tilering(m: MeshKit, y: float, r: float, s: float) -> void:
	var n := 26 if m.lod == 0 else 0; m.paint(Color(0.62, 0.60, 0.50), 0.5); for i in n: var a := TAU * i / n; T(m, Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, PI * 0.25), Vector3(cos(a) * r, y, sin(a) * r) if absf(r) < 2.6 and y < 5.4 and r > 1.7 else Vector3(cos(a) * r, y, 3.6 + sin(a) * r)); m.box(Vector3.ZERO, Vector3(0.05, s, s))
	O(m)
static func girih2(m: MeshKit, p: Vector3, h: float) -> void:
	m.paint(LAPIS, 0.35).box(p + Vector3(0, h * 0.5, 0), Vector3(0.44, h, 0.06)); if m.lod > 0: return
	for i in int(h / 0.44): T(m, Basis(Vector3.BACK, PI * 0.25), p + Vector3(0, 0.22 + i * 0.44, -0.035)); m.paint(Color(0.62, 0.60, 0.50), 0.5).box(Vector3.ZERO, Vector3(0.22, 0.22, 0.03)); m.paint(TILE, 0.35).box(Vector3.ZERO, Vector3(0.13, 0.13, 0.05))
	O(m)
static func minaret(m: MeshKit, p: Vector3, r: float, h: float) -> void:
	m.paint(BRICK, 0.92).lathe(p, Vector3.UP, [[0, r * 1.3], [0.5, r * 1.25], [0.6, r], [h * 0.82, r * 0.72], [h * 0.84, r * 1.15], [h * 0.88, r * 1.15], [h * 0.88, r * 0.6], [h, r * 0.6]], 18); m.paint(TILE, 0.35); for q in [0.22, 0.44, 0.66]: m.cyl(p + Vector3(0, h * q, 0), p + Vector3(0, h * q + 0.26, 0), r * lerpf(1.0, 0.72, q / 0.82) + 0.03, r * lerpf(1.0, 0.72, q / 0.82) + 0.02, 18)
	ribbed(m, p + Vector3(0, h, 0), r * 0.68, r * 1.3, TILE, 12)
static func stall(m: MeshKit, p: Vector3, a: Color, b: Color, k: int) -> void:
	m.paint(wood(), 0.95); for x in [-1.1, 1.1]: for z in [-0.75, 0.75]: m.cyl(p + Vector3(x, 0, z), p + Vector3(x, 2.15 - z * 0.25, z), 0.05, 0.05, 6)
	T(m, Basis(Vector3.RIGHT, 0.24), p + Vector3(0, 2.22, 0)); for i in 6: m.paint(a if i % 2 else b.lerp(Color(0.6, 0.58, 0.5), 0.6), 0.95).box(Vector3(-1.05 + i * 0.42, -0.03 * absf(sin(i * 1.7)), 0), Vector3(0.42, 0.04, 2.1))
	O(m); m.paint(wood().lightened(0.08), 0.95).box(p + Vector3(0, 0.85, -0.1), Vector3(2.3, 0.10, 1.1), 0.02); m.box(p + Vector3(0, 0.45, -0.1), Vector3(2.2, 0.75, 0.9), 0.02)
	if m.lod > 0: return
	var g := RandomNumberGenerator.new(); g.seed = k + 2; var cl := [Color(0.55, 0.20, 0.03), Color(0.40, 0.03, 0.02), Color(0.25, 0.36, 0.05), Color(0.55, 0.42, 0.08), Color(0.20, 0.05, 0.12)]
	for i in 5: m.paint(wood().lightened(0.1), 0.95).box(p + Vector3(-0.88 + i * 0.44, 0.96, -0.1), Vector3(0.40, 0.14, 0.8), 0.02); m.paint(cl[(i + k) % 5], 0.6); for q in 9: m.ball(p + Vector3(-0.88 + i * 0.44 + (q % 3 - 1) * 0.12, 1.05 + g.randf() * 0.05, -0.1 + (q / 3 - 1) * 0.24), Vector3(0.075, 0.075, 0.075), 7)
	m.paint(Color(0.42, 0.36, 0.24), 0.95); for i in 2: m.lathe(p + Vector3(-1.5 + i * 0.1, 0, -0.9 + i * 0.6), Vector3.UP, [[0, 0.24], [0.2, 0.28], [0.5, 0.25], [0.55, 0.20], [0.5, 0]], 12)
static func robotarm(m: MeshKit, p: Vector3, yaw: float) -> void:
	T(m, Basis(Vector3.UP, yaw), p); m.paint(Color(0.55, 0.22, 0.02), 0.45, 0.2).lathe(Vector3.ZERO, Vector3.UP, [[0, 0.6], [0.25, 0.6], [0.35, 0.42], [0.9, 0.40], [0.9, 0]], 18); m.pipe([Vector3(0, 0.8, 0), Vector3(0, 2.3, 0.5)], 0.22, 10); m.pipe([Vector3(0, 2.3, 0.5), Vector3(0, 2.7, -1.3)], 0.17, 10); steel(m); m.cyl(Vector3(-0.28, 2.3, 0.5), Vector3(0.28, 2.3, 0.5), 0.24, 0.24, 14); m.pipe([Vector3(0, 2.7, -1.3), Vector3(0, 2.0, -1.5)], 0.09, 8); for s in [-0.1, 0.1]: m.box(Vector3(s, 1.85, -1.5), Vector3(0.05, 0.35, 0.10), 0.01)
	O(m)
static func glasshall(m: MeshKit, p: Vector3, w: float, d: float, h: float, c: Color) -> void:
	m.paint(c, 0.6, 0.15).box(p + Vector3(0, h * 0.5, 0.15), Vector3(w - 0.3, h, d - 0.3), 0.05); m.box(p + Vector3(0, h + 0.15, -0.3), Vector3(w + 0.4, 0.35, d + 0.9), 0.12)
	for q in 4: var ln := w if q % 2 == 0 else d; var off := (d if q % 2 == 0 else w) * 0.5; var n := int(ln / 1.2); T(m, Basis(Vector3.UP, q * PI * 0.5), p); if q != 2: for i in n: for r in 3: m.still(2); m.paint(Color(0.03, 0.055, 0.065), 0.04, 0.25).box(Vector3((i - (n - 1) * 0.5) * ln / n, h * (r + 0.5) / 3.0, -off + 0.12), Vector3(ln / n - 0.10, h / 3.0 - 0.12, 0.08)); m.still()
	O(m)
## Timber house with a grass roof, as in the north.
static func timber(m: MeshKit, p: Vector3, w: float, d: float, h: float, c: Color) -> void:
	m.paint(c, 0.9).box(p + Vector3(0, h * 0.5, 0), Vector3(w, h, d), 0.03); m.still(4); m.paint(Models.CONC, 0.95).box(p + Vector3(0, 0.2, 0), Vector3(w + 0.2, 0.4, d + 0.2), 0.04); m.still(); var e := PackedVector2Array([Vector2(-d * 0.5, h), Vector2(d * 0.5, h), Vector2(0, h + d * 0.32)]); m.paint(c, 0.9).slab(e, Transform3D(Basis(Vector3.UP, -PI * 0.5), p), w - 0.02, 0.0)
	if m.lod == 0: m.paint(c.darkened(0.22), 0.9); for i in int(w / 0.3): for s in [-1.0, 1.0]: m.box(p + Vector3(-w * 0.5 + 0.15 + i * 0.3, h * 0.55, s * (d * 0.5 + 0.012)), Vector3(0.05, h * 0.88, 0.03))
	var g := Color(0.66, 0.69, 0.74) if Art.winter else (Color(0.20, 0.18, 0.08) if Art.biome == "desert" else Color(0.10, 0.145, 0.045)); for s in [-1.0, 1.0]: T(m, Basis(Vector3.RIGHT, s * 0.57), p + Vector3(0, h + d * 0.17, s * d * 0.27)); m.paint(wood(), 0.95).box(Vector3(0, -0.08, 0), Vector3(w + 0.7, 0.10, d * 0.68), 0.02); m.paint(g, 1.0).box(Vector3(0, 0.05, 0), Vector3(w + 0.6, 0.20, d * 0.66), 0.08); if m.lod == 0: var rg := RandomNumberGenerator.new(); rg.seed = 4; for i in 40: m.paint(g.lightened(rg.randf() * 0.12), 1.0).ball(Vector3(rg.randf_range(-w * 0.5, w * 0.5), 0.14, rg.randf_range(-d * 0.3, d * 0.3)), Vector3(0.22, 0.07, 0.2), 6)
	O(m); m.paint(Color(0.55, 0.55, 0.53), 0.7); for s in [-1.0, 1.0]: for x in [-w * 0.5, w * 0.5]: m.box(p + Vector3(x, h * 0.5, s * d * 0.5), Vector3(0.16, h, 0.16), 0.01)
	for i in int(w / 2.0): for s in [-1.0, 1.0]: var x := (i - (int(w / 2.0) - 1) * 0.5) * 2.0; m.paint(Color(0.55, 0.55, 0.53), 0.7).box(p + Vector3(x, h * 0.58, s * (d * 0.5 + 0.03)), Vector3(1.05, 1.15, 0.10), 0.01); m.still(2); m.paint(Color(0.04, 0.05, 0.06), 0.06, 0.2).box(p + Vector3(x, h * 0.58, s * (d * 0.5 + 0.06)), Vector3(0.85, 0.95, 0.08)); m.still(); m.paint(Color(0.55, 0.55, 0.53), 0.7).box(p + Vector3(x, h * 0.58, s * (d * 0.5 + 0.105)), Vector3(0.05, 0.95, 0.02)); m.box(p + Vector3(x, h * 0.58, s * (d * 0.5 + 0.105)), Vector3(0.85, 0.05, 0.02))
static func grille2(m: MeshKit, p: Vector3, w: float, h: float) -> void: m.paint(DARK, 0.9).box(p, Vector3(w, h, 0.03)); steel(m); for i in 7: m.box(p + Vector3(0, -h * 0.5 + h * (i + 0.5) / 7, -0.03), Vector3(w, 0.05, 0.05))

# --- field works ------------------------------------------------------------------------------------------------------

static func earth() -> Color: return Color(0.30, 0.25, 0.20) if Art.winter else (Color(0.34, 0.285, 0.21) if Art.biome == "desert" else Color(0.23, 0.18, 0.12))
## Round hole: rough wall and floor seen from above.
static func hole(m: MeshKit, r: float, y: float) -> void:
	m.still(11); var n := 14 if m.lod == 0 else 7; var c := m.col; var ring := func(i: int, k: int) -> Vector3: var a := TAU * (i % n) / n; var q := r * (1.12 - 0.09 * k + 0.05 * sin(i % n * 5.3 + k * 2.1)); return Vector3(cos(a) * q, lerpf(0.10, y, k / 3.0), sin(a) * q)
	for i in n:
		for k in 3: var a: Vector3 = ring.call(i, k); var b: Vector3 = ring.call(i + 1, k); m.quad(a, b, ring.call(i + 1, k + 1), ring.call(i, k + 1), Vector3(-a.x - b.x, 0.3, -a.z - b.z).normalized(), c.darkened(0.12 * k + 0.05 * (i * 7 % 3)))
		m.tri(ring.call(i, 3), ring.call(i + 1, 3), Vector3(0, y, 0), Vector3.UP, c.darkened(0.45))
	m.still()
## Ring of thrown-up earth, open at the back when `gap` is wide.
static func berm(m: MeshKit, r: Vector2, h: float, w: float, gap := 0.0, sd := 1) -> void:
	var g := RandomNumberGenerator.new(); g.seed = sd; var n := 34 if m.lod == 0 else 14; var rs := []
	for i in n + 1:
		var a := PI * 0.5 + gap + (TAU - gap * 2.0) * i / n; var u := Vector3(cos(a), 0, sin(a)); var c := Vector3(u.x * r.x, 0, u.z * r.y); var hh := h * g.randf_range(0.8, 1.15) * (smoothstep(0.0, 0.12, minf(i, n - i) / float(n)) if gap > 0.0 else 1.0); if gap == 0.0 and i == n: rs.append(rs[0]); continue
		rs.append([c - u * w * 0.55 + Vector3(0, -0.15, 0), c - u * w * 0.35 + Vector3(0, hh * 0.75, 0), c + Vector3(0, hh, 0), c + u * w * 0.45 + Vector3(0, hh * 0.55, 0), c + u * w * 1.1 + Vector3(0, -0.2, 0)])
	m.still(11); m.paint(earth(), 0.98).loft(rs, false, false); if m.lod == 0: for i in 30: var a := PI * 0.5 + gap + (TAU - gap * 2.0) * g.randf(); m.paint(earth().darkened(g.randf() * 0.25), 0.98).ball(Vector3(cos(a) * r.x, h * 0.55, sin(a) * r.y) + Vector3(g.randf_range(-0.6, 0.6), 0, g.randf_range(-0.6, 0.6)), Vector3(0.12, 0.07, 0.10) * pow(g.randf_range(0.6, 1.4), 2.0), 6)
	m.still()

static func field(n: String, l: int) -> Dictionary:
	var m := MeshKit.new(l); var s: Vector2 = Data.BUILDINGS[n].size; var hi := l == 0; var out := {}; var hx := s.x * 0.5; var hz := s.y * 0.5
	match n:
		"sap":                                             # three holes for one man each, a low bank and a spade
			for i in 3: T(m, Basis(), Vector3((i - 1) * 2.25, 0, 0)); m.paint(earth().darkened(0.30), 1.0); hole(m, 1.02, -Dig.DEEP); berm(m, Vector2(1.35, 1.25), 0.36, 0.75, 0.55, i + 2); bags(m, Vector3(-0.75, 0.30, -1.25), Vector3(0.75, 0.30, -1.25), 1)
			O(m); m.paint(wood(), 0.9).cyl(Vector3(1.1, 0.1, 0.95), Vector3(1.35, 1.0, 1.05), 0.02, 0.02, 6); m.paint(Models.STEEL, 0.6, 0.5).box(Vector3(1.08, 0.08, 0.94), Vector3(0.22, 0.28, 0.03), 0.01); m.team().box(Vector3(-hx + 0.2, 0.75, 0.9), Vector3(0.04, 0.28, 0.45)); m.paint(wood(), 0.9).cyl(Vector3(-hx + 0.2, 0, 1.12), Vector3(-hx + 0.2, 1.0, 1.12), 0.025, 0.025, 6)
		"pit":
			m.paint(earth().darkened(0.35), 1.0).box(Vector3(0, 0.02, 0.4), Vector3(s.x * 0.62, 0.05, s.y * 0.72), 0.02); berm(m, Vector2(hx * 0.86, hz * 0.84), 1.25, 1.35, 0.62, 9); bags(m, Vector3(-2.0, 1.0, -hz * 0.80), Vector3(2.0, 1.0, -hz * 0.80), 2)
			m.paint(wood(), 0.95); for sd in [-1.0, 1.0]: for i in 5: m.cyl(Vector3(sd * hx * 0.66, 0, -2.6 + i * 1.3), Vector3(sd * hx * 0.66, 1.15, -2.6 + i * 1.3), 0.07, 0.06, 7); m.box(Vector3(sd * hx * 0.68, 0.72, -2.6 + i * 1.3 + 0.5), Vector3(0.06, 0.30, 1.4))
			if hi: for i in 3: Models.crate(m, Vector3(hx * 0.5, 0.35, 3.0 + i * 0.7), 0.62)
			m.team().box(Vector3(-hx * 0.86, 1.8, 2.6), Vector3(0.05, 0.34, 0.6)); m.paint(wood(), 0.9).cyl(Vector3(-hx * 0.86, 0.5, 2.9), Vector3(-hx * 0.86, 2.1, 2.9), 0.03, 0.03, 6)
		"net":
			Bases.net(m, Vector3.ZERO, s.x, s.y, 4.4); m.paint(wood(), 0.95); for x in [-0.45, -0.15, 0.15, 0.45]: for z in [-0.42, 0.42]: m.cyl(Vector3(x * s.x, 0, z * s.y), Vector3(x * s.x * 0.98, 3.9, z * s.y * 0.95), 0.07, 0.05, 7)
			if hi: m.paint(Color(0.42, 0.38, 0.28), 0.9); for x in [-0.5, 0.5]: for z in [-0.5, 0.5]: m.cyl(Vector3(x * s.x * 0.92, 3.8, z * s.y * 0.92), Vector3(x * s.x * 1.12, 0.0, z * s.y * 1.2), 0.012, 0.012, 4)
			m.team().box(Vector3(-s.x * 0.45, 2.3, -s.y * 0.42 - 0.08), Vector3(0.6, 0.34, 0.03))
		"wire":
			for r in 2:                                    # two coils on iron stakes
				var z := (r - 0.5) * 0.85; var q := []; var turns := 26 if hi else 9; var seg := 9 if hi else 6; for i in turns * seg + 1: var a := TAU * i / seg; q.append(Vector3(-hx + s.x * i / float(turns * seg), 0.46 + sin(a) * 0.46, z + cos(a) * 0.46))
				m.paint(Color(0.22, 0.21, 0.20), 0.5, 0.6).pipe(q, 0.011 if hi else 0.02, 3)
				for i in 6: var x := -hx + 0.2 + i * (s.x - 0.4) / 5.0; steel(m).cyl(Vector3(x, 0, z), Vector3(x + 0.03, 1.15, z), 0.022, 0.018, 5)
			steel(m); for y in [0.35, 0.8]: m.cyl(Vector3(-hx, y, 0), Vector3(hx, y, 0), 0.008, 0.008, 3, false)
			m.team().box(Vector3(-hx + 0.2, 1.05, 0.0), Vector3(0.3, 0.2, 0.02))
		"mines":
			var g := RandomNumberGenerator.new(); g.seed = 21
			for i in 6: var p := Vector3((i % 3 - 1) * 4.0 + g.randf_range(-0.6, 0.6), 0.0, (i / 3 - 0.5) * 2.8 + g.randf_range(-0.4, 0.4)); m.paint(earth().darkened(0.12), 1.0).lathe(p + Vector3(0, -0.02, 0), Vector3.UP, [[0, 0.62], [0.05, 0.42], [0.09, 0.22], [0.09, 0]], 14); m.paint(Color(0.14, 0.15, 0.09), 0.7, 0.2).lathe(p + Vector3(0, 0.03, 0), Vector3.UP, [[0, 0.18], [0.07, 0.17], [0.09, 0.12], [0.09, 0.05], [0.12, 0.045], [0.12, 0]], 14)
			for i in 4: var p := Vector3((-1 if i % 2 == 0 else 1) * hx * 0.98, 0, (-1 if i < 2 else 1) * hz * 0.9); m.paint(wood(), 0.95).cyl(p, p + Vector3(0, 0.75, 0), 0.025, 0.02, 5); m.paint(Color(0.55, 0.05, 0.03), 0.7).box(p + Vector3(0, 0.66, -0.03), Vector3(0.26, 0.2, 0.015))
		"traps":
			for i in 7:
				var x := -hx + 0.75 + i * (s.x - 1.5) / 6.0; var z := 0.45 if i % 2 else -0.45
				if i % 3 == 2: m.paint(Color(0.24, 0.14, 0.09), 0.75, 0.4); for q in 3: T(m, Basis(Vector3.UP, i * 0.7) * Basis(Vector3(1, 0, 0).rotated(Vector3.UP, TAU * q / 3.0), 0.95), Vector3(x, 0.62, z)); m.box(Vector3(0, 0, -0.07), Vector3(0.16, 1.9, 0.025)); m.box(Vector3(0, 0, 0.0), Vector3(0.025, 1.9, 0.14))
				else: O(m); m.still(4); m.paint(Models.CONC.darkened(0.05 * (i % 3)), 0.95).box(Vector3(x, 0.55, z), Vector3(1.05, 1.2, 1.05), 0.06, Vector2(0.38, 0.38)); m.still()
				O(m)
			m.team().box(Vector3(-hx + 0.75, 0.62, -0.95), Vector3(0.34, 0.24, 0.04))
		"nest":
			for i in 7: var a := PI * (0.02 + 0.96 * i / 7.0) + PI; var b := PI * (0.02 + 0.96 * (i + 1) / 7.0) + PI; bags(m, Vector3(cos(a) * 1.75, 0.05, sin(a) * 1.5 + 0.3), Vector3(cos(b) * 1.75, 0.05, sin(b) * 1.5 + 0.3), 4)
			berm(m, Vector2(2.05, 1.75), 0.45, 0.5, 0.7, 4); m.paint(wood(), 0.95).box(Vector3(0, 0.06, 0.35), Vector3(2.6, 0.06, 2.0), 0.01); Models.crate(m, Vector3(1.1, 0.35, 0.9), 0.5); m.paint(Models.OLIVE, 0.8, 0.1); for i in 3: m.box(Vector3(-1.1, 0.2 + i * 0.22, 0.95), Vector3(0.6, 0.2, 0.28), 0.02)
			m.team().box(Vector3(1.55, 1.25, 0.9), Vector3(0.04, 0.3, 0.5)); m.paint(wood(), 0.9).cyl(Vector3(1.55, 0, 1.15), Vector3(1.55, 1.45, 1.15), 0.025, 0.025, 6); var t := MeshKit.new(l); steel(t); for i in 3: var a := PI * 0.5 + TAU * i / 3; t.cyl(Vector3(0, 0.55, 0), Vector3(cos(a) * 0.65, -0.85, sin(a) * 0.65), 0.03, 0.03, 6)
			t.cyl(Vector3(0, 0.4, 0), Vector3(0, 0.62, 0), 0.07, 0.07, 10); t.paint(Models.OLIVE, 0.75, 0.15); for sd in [-1.0, 1.0]: T(t, Basis(Vector3.UP, sd * -0.25), Vector3(sd * 0.32, 0.75, -0.42)); t.box(Vector3.ZERO, Vector3(0.5, 0.62, 0.03), 0.01)
			var gn := MeshKit.new(l); gn.paint(Color(0.05, 0.05, 0.05), 0.5, 0.5).box(Vector3(0, 0, 0.1), Vector3(0.12, 0.16, 0.75), 0.015); gn.lathe(Vector3(0, 0.01, -0.25), Vector3.FORWARD, [[0, 0.045], [0.75, 0.042], [0.75, 0.024], [1.25, 0.022], [1.25, 0.036], [1.38, 0.036], [1.38, 0]], 12); gn.paint(Color(0.13, 0.14, 0.08), 0.7, 0.15).box(Vector3(-0.2, -0.03, 0.05), Vector3(0.2, 0.24, 0.34), 0.02); steel(gn); for sd in [-1.0, 1.0]: gn.cyl(Vector3(sd * 0.05, 0, 0.45), Vector3(sd * 0.12, 0.0, 0.58), 0.02, 0.02, 6)
			O(t); out = {"turret": t.done(), "barrel": gn.done(), "tp": Vector3(0, 0.9, 0.1), "bp": Vector3(0, 0.68, -0.1), "muzzle": 1.6}
	O(m); out["hull"] = m.done(); return out

# --- national look of the shared buildings --------------------------------------------------------------------------

const SHARED := ["hq", "barracks", "factory", "depot", "airfield", "generator", "dronepost", "yard"]
static func flavour(m: MeshKit, n: String, ct: String, s: Vector2) -> void:
	var hx := s.x * 0.5; var hz := s.y * 0.5; var y := FLOOR; var hi := m.lod == 0
	match ct:
		"usa":
			match n:
				"hq": radome(m, Vector3(-7.0, y, 5.0), 1.5); whips(m, Vector3(3.2, y + 5.3, 0.3), 3)
				"barracks": for i in 3: barrier(m, Vector3(-4.6 + i * 4.6, y, -hz + 0.3), 0.0)
				"factory": whips(m, Vector3(5.6, y + 5.3, 4.6), 2); pallet(m, Vector3(5.5, y, -1.2), 1)
				"depot": for i in 3: pallet(m, Vector3(-6.6, y, -3.4 + i * 1.3), i)
				"airfield": for i in 3: barrier(m, Vector3(hx - 0.4, y, -8.5 + i * 3.0), PI * 0.5)
				"generator": solar(m, Vector3(-4.4, y + 2.6, 1.4)); solar(m, Vector3(-4.4, y + 2.6, -1.5))
				"dronepost": radome(m, Vector3(-2.6, y + 2.6, 0.2), 0.7)
		"china":
			var red := Color(0.50, 0.035, 0.02); var gold := Color(0.75, 0.52, 0.05); var at: Vector3 = {"hq": Vector3(-2.5, y + 5.4, -4.2), "barracks": Vector3(0, y + 3.0, -hz + 0.35), "factory": Vector3(-1.8, y + 6.9, -5.0), "depot": Vector3(-2.6, y + 5.1, -3.5), "airfield": Vector3(17.9, y + 6.0, 4.0), "yard": Vector3(-3.4, y + 7.3, -3.6)}.get(n, Vector3(-hx + 1.6, y + 2.4, -hz + 0.4)); var w: float = 1.4 if n in ["airfield", "generator", "dronepost"] else 4.4
			m.paint(red, 0.6).box(at, Vector3(w, 0.8, 0.12), 0.02); Armory.star(m, at + Vector3(0, 0, -0.08), 0.32, gold, Basis(Vector3.RIGHT, -PI * 0.5)); steel(m); for q in [-0.42, 0.42]: m.cyl(Vector3(at.x + q * w, y, at.z + 0.1), at + Vector3(q * w, 0.35, 0.1), 0.05, 0.05, 6)
			var p := Vector3(-hx + 0.5, y, -hz + 0.6); steel(m).cyl(p, p + Vector3(0, 5.6, 0), 0.07, 0.05, 8); for i in 3: var a := TAU * i / 3; m.paint(Color(0.40, 0.41, 0.40), 0.6, 0.2).lathe(p + Vector3(0, 5.2, 0), Vector3(cos(a), 0.0, sin(a)), [[0.05, 0.05], [0.22, 0.09], [0.45, 0.24], [0.45, 0.20], [0.2, 0.04]], 12)      # loudspeakers
			for i in 2: m.paint(red, 0.95).box(Vector3(hx - 0.4, y + 2.2, -hz + 1.0 + i * 1.4), Vector3(0.05, 2.6, 0.7)); steel(m).cyl(Vector3(hx - 0.4, y, -hz + 0.6 + i * 1.4), Vector3(hx - 0.4, y + 3.7, -hz + 0.6 + i * 1.4), 0.035, 0.035, 6)
		"nordic":
			rocks(m, Vector3(-hx + 1.0, y, hz - 1.0), Vector3(2.2, 1.6, 2.0), 7, hash(n) % 97)
			match n:
				"hq": solar(m, Vector3(-7.0, y, 4.0)); radome(m, Vector3(5.2, y + 5.3, 2.0), 1.1, Color(0.45, 0.05, 0.035))
				"barracks": for s2 in [-1.0, 1.0]: logs(m, Vector3(s2 * 6.4, y, 3.2))
				"factory": logs(m, Vector3(6.9, y, -5.4)); solar(m, Vector3(6.2, y + 5.4, 0.2))
				"depot": logs(m, Vector3(-6.6, y, -3.6)); logs(m, Vector3(-6.6, y, -2.0))
				"generator": turbine(m, Vector3(-hx + 0.9, y, -hz + 0.9), 15.0)
				"dronepost": solar(m, Vector3(-1.4, y + 2.6, 2.8))
		"uz":
			match n:
				"generator": for i in 4: solar(m, Vector3(-4.6 + (i % 2) * 2.6, y + 2.6, 1.6 - (i / 2) * 2.9))
				"hq":
					m.paint(BRICK, 0.92).box(Vector3(0.6, y + 2.1, -6.0), Vector3(3.6, 4.2, 0.8), 0.04); arch(m, Vector3(0.6, y, -6.42), 2.0, 3.4); girih(m, Vector3(-1.0, y + 3.85, -6.42), Vector3(2.2, y + 3.85, -6.42), 0.42); for s2 in [-1.0, 1.0]: minaret(m, Vector3(0.6 + s2 * 2.3, y, -6.0), 0.34, 5.2)
				"depot": for i in 2: stall(m, Vector3(-6.0 + i * 2.6, y, -hz + 1.0), Color(0.05, 0.22, 0.26), Color(0.42, 0.40, 0.34), i)
				"barracks": m.paint(BRICK, 0.92).box(Vector3(0, y + 1.7, -hz + 0.7), Vector3(2.4, 3.4, 0.6), 0.04); arch(m, Vector3(0, y, -hz + 0.38), 1.3, 2.7); girih(m, Vector3(-1.1, y + 3.1, -hz + 0.38), Vector3(1.1, y + 3.1, -hz + 0.38), 0.32)
				"factory": girih(m, Vector3(-5.8, y + 4.3, -4.85), Vector3(2.2, y + 4.3, -4.85), 0.5); ribbed(m, Vector3(6.2, y + 5.35, 5.3), 0.9, 1.1, TILE, 12)
				"airfield": girih(m, Vector3(16.6, y + 7.45, 4.0), Vector3(19.2, y + 7.45, 4.0), 0.3)
				"dronepost": girih(m, Vector3(-4.6, y + 2.45, -1.16), Vector3(1.0, y + 2.45, -1.16), 0.26)
## Wind turbine, the blades turn with time.
static func turbine(m: MeshKit, p: Vector3, h: float) -> void:
	m.paint(Color(0.62, 0.62, 0.60), 0.5).lathe(p, Vector3.UP, [[0, 0.55], [0.3, 0.5], [h, 0.26]], 20); m.box(p + Vector3(0, h + 0.25, 0.3), Vector3(0.65, 0.65, 1.9), 0.18); var hub := p + Vector3(0, h + 0.25, -0.85); m.turn(14, hub); m.lathe(hub + Vector3(0, 0, 0.1), Vector3.FORWARD, [[0, 0.3], [0.3, 0.3], [0.6, 0.0]], 16)
	for i in 3:
		var u := Vector3(cos(TAU * i / 3 + 0.4), sin(TAU * i / 3 + 0.4), 0); var v := u.cross(Vector3(0, 0, 1)); var q := []
		for k in 5: var f := k / 4.0; var c := hub + u * (0.25 + f * 6.6) + Vector3(0, 0, -0.18); var w: float = [0.16, 0.42, 0.34, 0.22, 0.06][k]; var tw := Vector3(0, 0, 1) * w * (0.55 - f * 0.45); q.append([c - v * w - tw, c + Vector3(0, 0, -0.08) * (1.0 - f * 0.7), c + v * w * 0.6 + tw, c + Vector3(0, 0, 0.08) * (1.0 - f * 0.7)])
		m.loft(q)
	m.still()
static func logs(m: MeshKit, p: Vector3) -> void:
	for r in [4, 3, 2]: for i in r: m.paint(Color(0.16, 0.11, 0.07).lightened(0.03 * (i % 3)), 0.95).cyl(p + Vector3((i - (r - 1) * 0.5) * 0.34, 0.17 + (4 - r) * 0.30, -1.0), p + Vector3((i - (r - 1) * 0.5) * 0.34, 0.17 + (4 - r) * 0.30, 1.0), 0.17, 0.16, 9); m.paint(Color(0.50, 0.35, 0.20), 0.9).cyl(p + Vector3((i - (r - 1) * 0.5) * 0.34, 0.17 + (4 - r) * 0.30, -1.01), p + Vector3((i - (r - 1) * 0.5) * 0.34, 0.17 + (4 - r) * 0.30, -1.02), 0.155, 0.155, 9)
