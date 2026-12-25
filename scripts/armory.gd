class_name Armory
extends Machines
## Vehicles of the four countries. Every one has its own outline; paint, tools and markings follow the country. They face -Z.
## Moving parts (see surface.gdshader): 1 wheels and tail rotors, 2 aerials, 3 flaps and rudders, 4 landing gear, 8 rotors, 10 track links, 12 turning radars, 13 walking legs.
const LIST := ["us_dozer", "us_truck", "us_ltv", "us_stryker", "us_abrams", "us_himars", "us_shorad", "us_medevac", "us_apache", "us_f35", "us_reaper", "cn_dozer", "cn_truck", "cn_light", "cn_type99", "cn_ifv", "cn_spg", "cn_mlrs", "cn_flak", "cn_hpm", "cn_mother", "cn_z10", "cn_j20", "cn_dog",
	"nu_dozer", "nu_truck", "nu_patrol", "nu_cv90", "nu_leopard", "nu_archer", "nu_lynx", "nu_layer", "nu_rescue", "nu_tiger", "nu_gripen", "uz_qoplon", "uz_otov", "uz_alp", "uz_semurgh", "ambulance", "ambulance_usa", "ambulance_china", "ambulance_nordic"]
static var c0 := Color.WHITE
static var dk := Color.BLACK        # a little darker
static var lt := Color.WHITE        # a little lighter
const BLACK := Color(0.045, 0.043, 0.04)
const RED := Color(0.35, 0.02, 0.015)

static func has(n: String) -> bool: return LIST.has(n)
static func build(n: String, l: int) -> Dictionary:
	coat(n); return Callable(Armory, n).call(l) if not n.begins_with("ambulance") else ambulance(l)
## Paint of the army a model belongs to.
static func coat(n: String) -> void:
	var w := Art.winter; var d := Art.biome == "desert"
	match {"ambulance_usa": "us_", "ambulance_china": "cn_", "ambulance_nordic": "nu_"}.get(n, n.substr(0, 3)):
		"us_": c0 = Color(0.45, 0.45, 0.42) if w else (Color(0.50, 0.43, 0.30) if d else Color(0.345, 0.315, 0.215))
		"cn_": c0 = Color(0.42, 0.45, 0.45) if w else (Color(0.45, 0.42, 0.27) if d else Color(0.195, 0.265, 0.175))
		"nu_": c0 = Color(0.50, 0.52, 0.52) if w else (Color(0.38, 0.38, 0.27) if d else Color(0.155, 0.20, 0.135))
		_: c0 = Models.body()
	dk = c0.darkened(0.12); lt = c0.lightened(0.03)
static func k(l: int) -> MeshKit: var m := MeshKit.new(l); m.camo = true; m.base = c0; return m
static func T(m: MeshKit, b: Basis, p: Vector3) -> void: m.xf = Transform3D(b, p)
static func O(m: MeshKit) -> void: m.xf = Transform3D.IDENTITY

# --- small parts --------------------------------------------------------------------------------------------------

## Whip aerial that sways: the shader bends everything above its foot.
static func whip(m: MeshKit, p: Vector3, h: float) -> void:
	m.paint(STEEL, 0.6, 0.3).lathe(p, Vector3.UP, [[0, 0.055], [0.04, 0.05], [0.05, 0.034], [0.18, 0.026], [0.18, 0]], 8); m.turn(2, p + Vector3(0, 0.16, 0)); m.paint(Color(0.08, 0.08, 0.075), 0.6, 0.2)
	var n := 6 if m.lod == 0 else 3
	for i in n: m.cyl(p + Vector3(0, 0.16 + h * i / n, 0), p + Vector3(0, 0.16 + h * (i + 1) / n, 0), lerpf(0.015, 0.006, float(i) / n), lerpf(0.015, 0.006, float(i + 1) / n), 5, false)
	m.still()
## Slatted opening in a deck.
static func grille(m: MeshKit, p: Vector3, w: float, ln: float, n := 10, b := Basis.IDENTITY) -> void:
	T(m, b, p); m.paint(BLACK, 0.9).box(Vector3(0, 0.005, 0), Vector3(w, 0.02, ln)); m.paint(dk, 0.7, 0.2)
	if m.lod == 0:
		for i in n: T(m, b * Basis(Vector3.RIGHT, 0.55), p + b * Vector3(0, 0.028, -ln * 0.5 + ln * (i + 0.5) / n)); m.box(Vector3.ZERO, Vector3(w * 0.97, 0.010, ln / n * 0.72))
		T(m, b, p); for s in [-1.0, 1.0]: m.box(Vector3(s * w * 0.5, 0.02, 0), Vector3(0.045, 0.045, ln + 0.05), 0.01); m.box(Vector3(0, 0.02, s * ln * 0.5), Vector3(w + 0.05, 0.045, 0.045), 0.01)
	O(m)
static func smokes(t: MeshKit, p: Vector3, s: float, n := 4, yaw := 0.45) -> void:
	for i in n: T(t, Basis(Vector3.UP, s * (-yaw - (i % 4) * 0.16)) * Basis(Vector3.RIGHT, 0.45), p + Vector3(0.0, (i / 4) * 0.13, (i % 4) * 0.13)); t.paint(STEEL.lerp(c0, 0.5), 0.6, 0.3).cyl(Vector3(0, 0, 0.02), Vector3(0, 0, -0.22), 0.05, 0.05, 10); t.paint(Color(0.02, 0.02, 0.02)).cyl(Vector3(0, 0, -0.22), Vector3(0, 0, -0.224), 0.04, 0.04, 8)
	O(t)
static func sight(t: MeshKit, p: Vector3, s: Vector3, c := c0) -> void:
	t.paint(c, 0.75, 0.12).box(p, s, 0.035, Vector2(0.93, 0.9)); t.paint(GLASS, 0.04, 0.4).box(p + Vector3(0, s.y * 0.06, -s.z * 0.5 - 0.005), Vector3(s.x * 0.66, s.y * 0.58, 0.02), 0.005); t.paint(dk, 0.7, 0.15).box(p + Vector3(0, s.y * 0.53, -0.02), Vector3(s.x * 1.1, 0.03, s.z * 1.15), 0.01)
## Bustle rack with bags, rolls and cans.
static func rack(t: MeshKit, w: float, z0: float, z1: float, y0: float, y1: float, load := true) -> void:
	if t.lod > 0: t.paint(canvas(), 0.98).box(Vector3(0, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(w * 1.7, (y1 - y0) * 0.8, (z1 - z0) * 0.8)); return
	t.paint(STEEL.lerp(c0, 0.5), 0.6, 0.3)
	for y in [y0, (y0 + y1) * 0.5, y1]: t.pipe([Vector3(-w, y, z0), Vector3(-w, y, z1), Vector3(w, y, z1), Vector3(w, y, z0)], 0.016, 5)
	for i in 7: t.cyl(Vector3(lerpf(-w, w, i / 6.0), y0, z1), Vector3(lerpf(-w, w, i / 6.0), y1, z1), 0.013, 0.013, 5)
	t.box(Vector3(0, y0, (z0 + z1) * 0.5), Vector3(w * 2.0, 0.015, z1 - z0))
	if load:
		var v := canvas(); var zm := (z0 + z1) * 0.5; var h := y1 - y0; bag(t, Vector3(-w * 0.62, y0 + h * 0.5, zm), Vector3(w * 0.62, h * 0.95, (z1 - z0) * 0.8), v); bag(t, Vector3(w * 0.02, y0 + h * 0.42, zm), Vector3(w * 0.52, h * 0.8, (z1 - z0) * 0.8), v.darkened(0.12))
		roll(t, Vector3(w * 0.36, y0 + h * 0.45, zm), Vector3(w * 0.95, y0 + h * 0.45, zm), minf(h, z1 - z0) * 0.38, v.lightened(0.06)); t.paint(Color(0.13, 0.14, 0.08), 0.75, 0.1); can(t, Vector3(-w * 0.12, y0 + h * 0.5, z1 + 0.12))
static func tow(m: MeshKit, w: float, y: float, z: float, d: float) -> void:
	for s in [-1.0, 1.0]: m.paint(STEEL, 0.6, 0.6).lathe(Vector3(s * w, y, z), Vector3(0, 0, d), [[0, 0.09], [0.10, 0.08], [0.17, 0.05], [0.17, 0]], 12)
static func tails(m: MeshKit, w: float, y: float, z: float) -> void:
	for s in [-1.0, 1.0]: m.paint(RED, 0.25).box(Vector3(s * w, y, z), Vector3(0.17, 0.09, 0.03), 0.01)
## Steel rope along the hull, spade, hammer.
static func tools(m: MeshKit, x: float, y: float, z0: float, z1: float) -> void:
	if m.lod > 0: return
	m.paint(Color(0.10, 0.085, 0.07), 0.55, 0.6); m.pipe([Vector3(x, y, z0), Vector3(x + 0.05, y + 0.01, lerpf(z0, z1, 0.3)), Vector3(x - 0.02, y + 0.01, lerpf(z0, z1, 0.7)), Vector3(x + 0.02, y, z1)], 0.022, 6)
	m.paint(Color(0.20, 0.135, 0.08), 0.8).cyl(Vector3(x - 0.16, y + 0.02, z0), Vector3(x - 0.16, y + 0.02, z0 + 0.95), 0.018, 0.018, 6); m.paint(STEEL, 0.6, 0.5).box(Vector3(x - 0.16, y + 0.02, z0 + 1.05), Vector3(0.17, 0.02, 0.24), 0.005)
## Cannon with thermal sleeve, fume extractor at `ev` and a muzzle of the wanted kind.
static func cannon(g: MeshKit, z: float, ln: float, r: float, ev := 0.45, brake := 0) -> void:
	var a := z - ln * ev; g.paint(c0.darkened(0.04), 0.72, 0.18).lathe(Vector3(0, 0, z), Vector3.FORWARD, [[0, r * 1.45], [0.06, r * 1.38], [ln * ev - 0.02, r * 1.2], [ln * ev, r * 1.62], [ln * ev + 0.05, r * 1.7], [ln * ev + 0.62, r * 1.7], [ln * ev + 0.68, r * 1.55], [ln * ev + 0.68, r * 1.15], [ln - 0.16, r], [ln - 0.16, r * 1.16], [ln, r * 1.16], [ln, r * 0.68], [ln - 0.15, r * 0.62]], 20)
	if g.lod == 0:
		g.paint(STEEL, 0.6, 0.4); for i in 6: var q: float = z - ln * ([0.1, 0.2, 0.32, 0.68, 0.78, 0.88][i]); if absf(q - (a - 0.3)) > 0.4: g.lathe(Vector3(0, 0, q), Vector3.FORWARD, [[0, r], [0, r * (1.42 - 0.05 * i)], [0.035, r * (1.42 - 0.05 * i)], [0.035, r]], 16)
		if brake == 0: g.box(Vector3(0, r * 1.22, z - ln - 0.02), Vector3(0.07, 0.05, 0.10), 0.01)
	if brake == 1:
		g.paint(dk, 0.65, 0.3); for q in [0.0, 0.26]: g.lathe(Vector3(0, 0, z - ln + 0.02 - q), Vector3.FORWARD, [[0, r], [0, r * 1.75], [0.05, r * 2.0], [0.16, r * 2.0], [0.19, r * 1.6], [0.19, r]], 18)
		for s in [-1.0, 1.0]: g.box(Vector3(0, s * r * 1.1, z - ln - 0.2), Vector3(r * 1.7, r * 0.5, 0.36), 0.01)
	g.paint(Color(0.012, 0.012, 0.012)).cyl(Vector3(0, 0, z - ln - (0.44 if brake else -0.01)), Vector3(0, 0, z - ln - (0.445 if brake else 0.003)), r * 0.72, r * 0.72, 14)
## Thin automatic cannon.
static func autogun(g: MeshKit, z: float, ln: float, r := 0.045, x := 0.0, y := 0.0) -> void:
	g.paint(c0.darkened(0.25), 0.6, 0.35).lathe(Vector3(x, y, z), Vector3.FORWARD, [[0, r * 2.3], [0.35, r * 2.1], [0.42, r * 1.45], [ln * 0.55, r * 1.3], [ln * 0.55, r], [ln - 0.25, r * 0.9], [ln - 0.25, r * 1.6], [ln - 0.03, r * 1.7], [ln, r * 1.3], [ln, 0]], 14)
	if g.lod == 0: g.paint(BLACK, 0.8); for i in 3: g.box(Vector3(x, y, z - ln + 0.2 - i * 0.06), Vector3(r * 3.6, r * 0.7, 0.025))
## Side skirts from panels. heavy = how many thick ones in front.
static func skirt(m: MeshKit, x: float, z0: float, z1: float, n: int, top: float, lo: float, heavy := 0, th0 := 0.13) -> void:
	var w := (z1 - z0) / n
	for s in [-1.0, 1.0]:
		for i in n:
			var a := z0 + i * w; var b := a + w - 0.025; var th := th0 if i < heavy else 0.05; m.paint(c0 if i % 2 == 0 else lt, 0.80, 0.08); if i >= heavy: m.paint(dk, 0.88)
			var l2 := lo + (0.12 if i == 0 else 0.0); m.slab(P([a * -s, top, b * -s, top, b * -s, l2, (b - 0.06) * -s, l2 - 0.05, (a + 0.06) * -s, l2 - 0.05, a * -s, l2]), Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * (x + th * 0.5), 0, 0)), th, 0.018)
			if m.lod == 0: m.paint(STEEL, 0.6, 0.4); for q in [0.2, 0.8]: m.cyl(Vector3(s * (x + th), top - 0.09, a + w * q), Vector3(s * (x + th + 0.016), top - 0.09, a + w * q), 0.026, 0.022, 6)
## Front and rear mudguards.
static func guards(m: MeshKit, x: float, w: float, y: float, z0: float, z1: float) -> void:
	for s in [-1.0, 1.0]:
		m.paint(dk, 0.85, 0.05); m.xf = Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(s * x, y, z0)); m.box(Vector3.ZERO, Vector3(w, 0.42, 0.03), 0.006); m.xf = Transform3D(Basis(Vector3.RIGHT, -0.1), Vector3(s * x, y - 0.04, z1)); m.box(Vector3.ZERO, Vector3(w, 0.5, 0.03), 0.006); O(m)
static func driver(m: MeshKit, p: Vector3) -> void:
	hatch(m, p, 0.29, c0); if m.lod == 0: for i in 3: T(m, Basis(Vector3.UP, (1 - i) * 0.5), p + Vector3((i - 1) * 0.26, 0.03, -0.40 + absf(i - 1) * 0.06)); m.paint(c0, 0.7, 0.2).box(Vector3.ZERO, Vector3(0.20, 0.10, 0.11), 0.015); m.paint(GLASS, 0.05, 0.3).box(Vector3(0, 0.01, -0.06), Vector3(0.15, 0.05, 0.01))
	O(m)
## Exhaust pipe standing up behind the cab. Returns its mouth.
static func stack(m: MeshKit, p: Vector3, h: float, r := 0.075) -> Vector3:
	m.paint(Color(0.09, 0.075, 0.06), 0.6, 0.6); m.pipe([p, p + Vector3(0, h, 0), p + Vector3(0, h + 0.12, 0.10)], r, 10); m.paint(STEEL, 0.7, 0.4).lathe(p + Vector3(0, h * 0.18, 0), Vector3.UP, [[0, r], [0, r * 1.8], [h * 0.5, r * 1.8], [h * 0.5, r]], 14)
	if m.lod == 0: m.paint(BLACK, 0.9); for i in 6: for q in 4: var a := q * PI * 0.5 + i * 0.4; m.box(p + Vector3(cos(a) * r * 1.8, h * (0.24 + i * 0.07), sin(a) * r * 1.8), Vector3(0.03, 0.02, 0.03))
	return p + Vector3(0, h + 0.2, 0.16)
static func star(m: MeshKit, p: Vector3, r: float, c: Color, b := Basis.IDENTITY) -> void:
	T(m, b, p); m.paint(c, 0.6); for i in 5: var a := TAU * i / 5; var u := Vector3(sin(a), 0, -cos(a)) * r; var v := Vector3(sin(a + 0.628), 0, -cos(a + 0.628)) * r * 0.40; var q := Vector3(sin(a - 0.628), 0, -cos(a - 0.628)) * r * 0.40; m.tri(Vector3.ZERO, u, v, Vector3.UP); m.tri(Vector3.ZERO, u, q, Vector3.UP)
	O(m)
## Green cross on white, the sign for first aid.
static func redcross(m: MeshKit, p: Vector3, s: float, b: Basis) -> void:
	T(m, b, p); m.paint(Color(0.80, 0.80, 0.78), 0.6).box(Vector3.ZERO, Vector3(s, 0.012, s)); m.paint(Color(0.02, 0.27, 0.085), 0.6); m.box(Vector3(0, 0.008, 0), Vector3(s * 0.76, 0.012, s * 0.24)); m.box(Vector3(0, 0.0085, 0), Vector3(s * 0.24, 0.012, s * 0.76)); O(m)

# --- battle tanks and tracked vehicles ---------------------------------------------------------------------------------

## Tracks, belly, deck and fittings. nose: rows of [z, half width, low, high]
static func thull(m: MeshKit, zs: Array, r: float, tx: float, tw: float, front: Vector3, back: Vector3, w: float, nose: Array) -> void:
	track(m, tx, tw, zs, r, front, back, dk); var z0: float = nose[0][0]; var z1: float = nose[-1][0]; var top: float = nose[2][3]
	m.paint(c0.darkened(0.28), 0.8, 0.1).prism(P([z0 + 0.35, 0.55, z0 + 0.05, 0.95, z0 + 0.4, top - 0.35, z1 - 0.1, top - 0.35, z1 - 0.05, 0.62, z1 - 0.45, 0.42, z0 + 0.8, 0.42]), -(tx - tw * 0.55), tx - tw * 0.55)
	m.paint(c0, 0.78, 0.10); var rs := []; for q in nose: rs.append(rect2(q[1], q[2], q[3], q[0]))
	m.loft(rs)
static func rect2(w: float, y0: float, y1: float, z: float) -> Array: return [Vector3(-w, y1, z), Vector3(w, y1, z), Vector3(w, y0, z), Vector3(-w, y0, z)]
static func plan(y: float, sc: float, pts: Array) -> Array:          # turret outline seen from above: [x, z] pairs down the right side
	var o := []
	for i in range(0, pts.size(), 2): o.append(Vector3(pts[i] * sc, y, pts[i + 1]))
	for i in range(pts.size() - 2, -1, -2): o.append(Vector3(-pts[i] * sc, y, pts[i + 1]))
	return o

static func us_abrams(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	thull(m, [-2.55, -1.75, -0.95, -0.15, 0.65, 1.45, 2.25], 0.33, 1.46, 0.62, Vector3(-3.25, 0.72, 0.30), Vector3(3.10, 0.70, 0.32), 1.82, [[-3.72, 1.72, 0.80, 0.98], [-3.52, 1.80, 0.92, 1.12], [-1.75, 1.82, 1.02, 1.36], [-1.70, 1.82, 1.02, 1.40], [3.40, 1.82, 1.02, 1.40], [3.52, 1.78, 0.85, 1.30]])
	skirt(m, 1.82, -3.45, 3.30, 7, 1.34, 0.58, 4, 0.10); guards(m, 1.46, 0.66, 0.90, -3.70, 3.55); lampset(m, Vector3(1.38, 1.16, -3.42), 0.10); tow(m, 0.85, 0.70, -3.55, -1)
	if hi:
		driver(m, Vector3(0, 1.36, -2.05)); for s in [-1.0, 1.0]: bolts(m, Vector3(s * 1.70, 1.405, -1.5), Vector3(s * 1.70, 1.405, 3.2), 16, Vector3.UP); tools(m, s * 1.55, 1.42, -0.9, 1.6)
		for i in 3: grille(m, Vector3(-1.02 + i * 1.02, 1.405, 2.62), 0.92, 1.15, 12)
		grille(m, Vector3(0, 1.02, 3.50), 2.5, 0.42, 7, Basis(Vector3.RIGHT, PI * 0.5)); for s in [-1.0, 1.0]: m.paint(c0, 0.8, 0.1).box(Vector3(s * 1.52, 1.08, 3.52), Vector3(0.34, 0.36, 0.10), 0.02)
	tails(m, 1.55, 1.16, 3.60); tow(m, 0.95, 0.66, 3.48, 1); m.team().box(Vector3(0, 1.41, 1.86), Vector3(1.5, 0.02, 0.14))
	var t := k(l); t.paint(c0, 0.78, 0.10).lathe(Vector3(0, -0.05, 0), Vector3.UP, [[0, 1.15], [0.12, 1.15], [0.12, 0]], 28)          # wide flat turret with angled cheeks and a long bustle
	var o := [0.34, -1.75, 1.60, -1.12, 1.74, 0.55, 1.55, 1.75, 1.45, 2.35]; t.loft([plan(0.08, 0.97, o), plan(0.20, 1.0, o), plan(0.70, 0.90, [0.34, -1.66, 1.60, -0.98, 1.74, 0.55, 1.55, 1.75, 1.45, 2.35]), plan(0.78, 0.84, [0.34, -1.50, 1.60, -0.80, 1.74, 0.55, 1.55, 1.70, 1.45, 2.25])])
	for s in [-1.0, 1.0]:
		if hi:
			for i in 3: t.xf = Transform3D(Basis(Vector3.UP, s * -0.46), Vector3(s * (0.62 + i * 0.36), 0.42, -1.72 + i * 0.178)); t.paint(lt if i % 2 else c0, 0.82, 0.08).box(Vector3.ZERO, Vector3(0.355, 0.50, 0.09), 0.02); O(t)
			for i in 4: t.paint(lt if i % 2 else c0, 0.82, 0.08); t.xf = Transform3D(Basis(Vector3.UP, s * 0.07) * Basis(Vector3.BACK, s * 0.24), Vector3(s * (1.68 - i * 0.01), 0.44, -0.55 + i * 0.44)); t.box(Vector3.ZERO, Vector3(0.10, 0.44, 0.42), 0.02); O(t)
			t.paint(c0, 0.8, 0.08).box(Vector3(s * 1.58, 0.46, 1.70), Vector3(0.24, 0.40, 1.0), 0.03); smokes(t, Vector3(s * 1.60, 0.62, -0.72), s, 8, 0.5)
		whip(t, Vector3(s * 1.15, 0.76, 2.05), 2.6 if s > 0 else 2.2)
	rack(t, 1.42, 2.36, 2.98, 0.22, 0.70)
	sight(t, Vector3(0.72, 0.94, -0.55), Vector3(0.52, 0.34, 0.56)); t.paint(c0, 0.75, 0.12).lathe(Vector3(-0.62, 0.76, -0.62), Vector3.UP, [[0, 0.20], [0.12, 0.18], [0.12, 0.15], [0.42, 0.15], [0.50, 0.11], [0.50, 0]], 16); t.paint(GLASS, 0.04, 0.4).box(Vector3(-0.62, 1.10, -0.77), Vector3(0.17, 0.17, 0.02), 0.004)
	hatch(t, Vector3(0.62, 0.84, 0.35), 0.33, c0); hatch(t, Vector3(-0.62, 0.78, 0.35), 0.30, c0); if hi: scopes(t, Vector3(0.62, 0.90, 0.35), 0.44, c0, 8); for x in [-0.7, 0.0, 0.7]: t.paint(lt, 0.8, 0.08).box(Vector3(x, 0.80, 1.40), Vector3(0.62, 0.03, 0.85), 0.012); t.paint(STEEL, 0.6, 0.4).cyl(Vector3(0, 0.78, 2.0), Vector3(0, 1.35, 2.0), 0.02, 0.016, 6); t.box(Vector3(0, 1.38, 2.0), Vector3(0.05, 0.09, 0.16), 0.01)
	rcws(t, Vector3(0.62, 0.92, -0.14), dk); t.paint(STEEL, 0.5, 0.5).cyl(Vector3(-0.62, 1.02, 0.0), Vector3(-0.62, 1.02, -0.95), 0.02, 0.018, 8); t.box(Vector3(-0.62, 1.02, 0.08), Vector3(0.09, 0.13, 0.46), 0.01); t.cyl(Vector3(-0.62, 0.80, 0.02), Vector3(-0.62, 1.0, 0.02), 0.02, 0.02, 6)
	t.team().box(Vector3(0, 0.79, 0.62), Vector3(0.55, 0.02, 0.30)); for s in [-1.0, 1.0]: t.box(Vector3(s * 1.706, 0.46, 1.62), Vector3(0.02, 0.18, 0.34))
	var g := k(l); g.paint(c0, 0.75, 0.12).loft([rect2(0.36, -0.24, 0.24, 0.45), rect2(0.36, -0.24, 0.24, -0.20), rect2(0.24, -0.19, 0.19, -0.46)]); cannon(g, -0.42, 4.7, 0.088, 0.40)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.42, -0.15), "bp": Vector3(0, 0.40, -1.35), "muzzle": 5.2, "ex": PackedVector3Array([Vector3(-0.6, 1.05, 3.65), Vector3(0.6, 1.05, 3.65)])}

static func nu_leopard(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	thull(m, [-2.5, -1.72, -0.94, -0.16, 0.62, 1.40, 2.18], 0.35, 1.48, 0.62, Vector3(-3.15, 0.70, 0.31), Vector3(3.02, 0.72, 0.33), 1.84, [[-3.60, 1.70, 0.86, 1.00], [-3.42, 1.80, 0.98, 1.10], [-2.05, 1.84, 1.02, 1.48], [-1.9, 1.84, 1.02, 1.50], [3.30, 1.84, 1.02, 1.50], [3.45, 1.78, 0.80, 1.42]])
	skirt(m, 1.84, -3.30, 3.15, 6, 1.42, 0.60, 3, 0.17); guards(m, 1.48, 0.64, 0.92, -3.60, 3.48); lampset(m, Vector3(1.15, 1.24, -3.05), 0.10); tow(m, 0.8, 0.72, -3.45, -1); tails(m, 1.52, 1.26, 3.48)
	if hi:
		driver(m, Vector3(0.62, 1.47, -1.72)); for s in [-1.0, 1.0]: tools(m, s * 1.52, 1.52, -1.5, 2.2); grille(m, Vector3(s * 0.80, 1.505, 2.70), 1.0, 0.95, 11)
		for s in [-1.0, 1.0]: m.paint(BLACK, 0.8, 0.3).cyl(Vector3(s * 0.8, 1.51, 1.72), Vector3(s * 0.8, 1.55, 1.72), 0.44, 0.42, 24); m.paint(dk, 0.7, 0.3); for i in 8: T(m, Basis(Vector3.UP, TAU * i / 8), Vector3(s * 0.8, 1.56, 1.72)); m.box(Vector3(0, 0, 0.2), Vector3(0.02, 0.012, 0.40)); O(m)     # two round cooling fans
		grille(m, Vector3(0, 1.10, 3.43), 2.9, 0.40, 6, Basis(Vector3.RIGHT, PI * 0.5)); m.paint(Color(0.17, 0.115, 0.07), 0.95).cyl(Vector3(-0.9, 0.78, 3.60), Vector3(0.9, 0.78, 3.60), 0.10, 0.095, 12)
	m.team().box(Vector3(0, 1.51, 1.05), Vector3(1.3, 0.02, 0.12))
	var t := k(l); t.paint(c0, 0.78, 0.10).lathe(Vector3(0, -0.05, 0), Vector3.UP, [[0, 1.12], [0.10, 1.12], [0.10, 0]], 28)
	var o := [0.42, -0.95, 1.55, -0.62, 1.62, 1.05, 1.48, 2.45]; t.loft([plan(0.05, 0.96, o), plan(0.16, 1.0, o), plan(0.66, 0.97, o), plan(0.76, 0.90, [0.42, -0.85, 1.55, -0.5, 1.62, 1.05, 1.48, 2.38])])
	for s in [-1.0, 1.0]:                                          # arrow-shaped hollow wedges on both sides of the gun
		var w0 := [Vector3(s * 0.42, 0.42, -2.12), Vector3(s * 0.42, 0.72, -0.86), Vector3(s * 0.42, 0.08, -0.90)]; var w1 := [Vector3(s * 1.66, 0.42, -1.45), Vector3(s * 1.60, 0.70, -0.50), Vector3(s * 1.60, 0.10, -0.52)]; t.paint(lt, 0.8, 0.08).loft([w0, w1]); t.loft([w1, [Vector3(s * 1.76, 0.42, 0.55), Vector3(s * 1.60, 0.68, 0.62), Vector3(s * 1.60, 0.14, 0.62)]])
		if hi:
			t.paint(STEEL, 0.6, 0.5); for i in 4: t.cyl(Vector3(s * (0.62 + i * 0.27), 0.52 + 0.02, -1.62 + i * 0.13), Vector3(s * (0.62 + i * 0.27), 0.575, -1.60 + i * 0.13), 0.03, 0.026, 6)
			t.paint(c0, 0.8, 0.08); t.box(Vector3(s * 1.66, 0.42, 1.55), Vector3(0.20, 0.42, 1.35), 0.025); t.paint(STEEL, 0.6, 0.5); for z in [1.1, 1.6, 2.05]: t.box(Vector3(s * 1.765, 0.50, z), Vector3(0.015, 0.09, 0.06), 0.004)
			smokes(t, Vector3(s * 1.62, 0.52, 0.66), s, 8, 0.9)
		whip(t, Vector3(s * 1.2, 0.74, 2.25), 2.4)
	rack(t, 1.40, 2.46, 2.95, 0.12, 0.62); sight(t, Vector3(0.80, 0.90, -0.30), Vector3(0.46, 0.32, 0.55)); t.paint(c0, 0.75, 0.12).lathe(Vector3(0.12, 0.74, -0.15), Vector3.UP, [[0, 0.19], [0.14, 0.18], [0.14, 0.145], [0.48, 0.145], [0.55, 0.10], [0.55, 0]], 16); t.paint(GLASS, 0.04, 0.4).box(Vector3(0.12, 1.10, -0.295), Vector3(0.16, 0.18, 0.02), 0.004)
	hatch(t, Vector3(0.62, 0.80, 0.55), 0.32, c0); hatch(t, Vector3(-0.60, 0.76, 0.55), 0.30, c0); if hi: scopes(t, Vector3(0.62, 0.84, 0.55), 0.43, c0, 7); for i in 6: t.paint(lt if i % 2 else c0, 0.8, 0.08).box(Vector3(-0.72 + (i % 3) * 0.72, 0.785, 1.35 + (i / 3) * 0.52), Vector3(0.68, 0.04, 0.49), 0.014)
	rcws(t, Vector3(-0.60, 0.86, 0.12), dk); t.team().box(Vector3(0, 0.80, 0.92), Vector3(0.5, 0.02, 0.24)); for s in [-1.0, 1.0]: t.box(Vector3(s * 1.77, 0.38, 1.45), Vector3(0.02, 0.16, 0.36))
	var g := k(l); g.paint(c0, 0.75, 0.12).loft([rect2(0.40, -0.28, 0.28, 0.35), rect2(0.40, -0.28, 0.28, -0.55), rect2(0.27, -0.20, 0.20, -0.85)]); cannon(g, -0.80, 5.2, 0.084, 0.42)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.52, -0.30), "bp": Vector3(0, 0.40, -0.85), "muzzle": 6.05, "ex": PackedVector3Array([Vector3(-1.2, 1.15, 3.6), Vector3(1.2, 1.15, 3.6)])}

static func cn_type99(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	thull(m, [-2.25, -1.40, -0.55, 0.30, 1.15, 2.0], 0.37, 1.45, 0.58, Vector3(-3.05, 0.70, 0.31), Vector3(2.88, 0.72, 0.33), 1.78, [[-3.55, 1.68, 0.84, 0.98], [-3.35, 1.76, 0.96, 1.08], [-2.0, 1.78, 1.0, 1.44], [-1.85, 1.78, 1.0, 1.46], [3.15, 1.78, 1.0, 1.46], [3.28, 1.74, 0.75, 1.40]])
	skirt(m, 1.78, -3.15, 3.0, 7, 1.40, 0.62, 3, 0.10); guards(m, 1.45, 0.6, 0.92, -3.52, 3.32); lampset(m, Vector3(1.22, 1.30, -2.72), 0.095); tow(m, 0.78, 0.72, -3.38, -1); tails(m, 1.50, 1.22, 3.32)
	for r in (4 if hi else 0): for i in 8: m.xf = Transform3D(Basis(Vector3.RIGHT, -0.265), Vector3(-1.23 + i * 0.35, 1.12 + r * 0.082, -3.10 + r * 0.30)); m.paint(c0.lightened(0.02 * ((i + r) % 3)), 0.82, 0.08).box(Vector3(0, 0.05, 0), Vector3(0.33, 0.08, 0.28), 0.014); O(m)
	if hi:
		driver(m, Vector3(0, 1.45, -1.62)); for s in [-1.0, 1.0]: grille(m, Vector3(s * 0.62, 1.465, 2.45), 1.05, 1.0, 12); m.paint(lt, 0.8, 0.08); for q in 3: m.box(Vector3(s * 1.52, 1.56, -0.8 + q * 0.95), Vector3(0.42, 0.18, 0.85), 0.03)
		for s in [-1.0, 1.0]: m.paint(dk, 0.75, 0.15).cyl(Vector3(s * 0.15, 1.02, 3.50), Vector3(s * 1.25, 1.02, 3.50), 0.24, 0.24, 18); m.paint(STEEL, 0.6, 0.5); for x in [0.4, 1.0]: m.cyl(Vector3(s * x - 0.03, 1.02, 3.50), Vector3(s * x + 0.03, 1.02, 3.50), 0.25, 0.25, 18)          # spare fuel drums
	m.team().box(Vector3(0, 1.47, 1.72), Vector3(1.2, 0.02, 0.12))
	var t := k(l); t.paint(c0, 0.78, 0.10).lathe(Vector3(0, -0.05, 0), Vector3.UP, [[0, 1.12], [0.10, 1.12], [0.10, 0]], 28)
	var o := [0.38, -1.15, 1.32, -0.68, 1.50, 0.35, 1.36, 1.35, 1.12, 1.95]; t.loft([plan(0.05, 0.92, o), plan(0.18, 1.0, o), plan(0.52, 0.99, o), plan(0.72, 0.80, [0.38, -0.85, 1.32, -0.45, 1.50, 0.35, 1.36, 1.30, 1.12, 1.88])])
	for s in [-1.0, 1.0]:                                          # sharp arrow armour, brick rows along the sides
		t.paint(lt, 0.80, 0.08).loft([[Vector3(s * 0.34, 0.40, -2.05), Vector3(s * 0.34, 0.66, -0.95), Vector3(s * 0.34, 0.10, -1.05)], [Vector3(s * 1.46, 0.40, -1.10), Vector3(s * 1.34, 0.64, -0.42), Vector3(s * 1.34, 0.12, -0.50)]])
		if hi:
			for i in 6: for y in 2: t.xf = Transform3D(Basis(Vector3.UP, s * lerpf(0.12, -0.22, i / 5.0)), Vector3(s * (1.50 - absf(i - 1.5) * 0.028), 0.28 + y * 0.24, -0.35 + i * 0.285)); t.paint(c0.lightened(0.025 * ((i + y) % 2)), 0.82, 0.08).box(Vector3.ZERO, Vector3(0.12, 0.22, 0.27), 0.016); O(t)
			smokes(t, Vector3(s * 1.36, 0.42, 1.40), s, 4, 1.0)
		whip(t, Vector3(s * 0.95, 0.70, 1.72), 2.3)
	rack(t, 1.28, 1.92, 2.45, 0.14, 0.56)
	sight(t, Vector3(0.62, 0.86, -0.42), Vector3(0.44, 0.34, 0.50)); t.paint(c0, 0.75, 0.12).lathe(Vector3(-0.10, 0.70, -0.05), Vector3.UP, [[0, 0.18], [0.10, 0.17], [0.10, 0.14], [0.42, 0.14], [0.48, 0.10], [0.48, 0]], 16); t.paint(GLASS, 0.04, 0.4).box(Vector3(-0.10, 1.03, -0.19), Vector3(0.15, 0.16, 0.02), 0.004)
	t.paint(STEEL.lerp(c0, 0.4), 0.55, 0.3).box(Vector3(-0.72, 0.98, 0.95), Vector3(0.40, 0.36, 0.34), 0.05); t.paint(Color(0.12, 0.01, 0.02), 0.05, 0.4).cyl(Vector3(-0.72, 1.0, 0.77), Vector3(-0.72, 1.0, 0.76), 0.12, 0.12, 14)          # laser warning head
	hatch(t, Vector3(0.55, 0.76, 0.45), 0.31, c0); hatch(t, Vector3(-0.55, 0.72, 0.38), 0.29, c0); if hi: scopes(t, Vector3(0.55, 0.80, 0.45), 0.42, c0, 7)
	rcws(t, Vector3(0.55, 0.86, 0.05), dk); t.team().box(Vector3(0, 0.735, 1.15), Vector3(0.5, 0.02, 0.26)); star(t, Vector3(-0.55, 0.75, 0.88), 0.17, Color(0.62, 0.05, 0.03)); for s in [-1.0, 1.0]: t.box(Vector3(s * 1.45, 0.60, 0.75), Vector3(0.02, 0.10, 0.30))
	var g := k(l); g.paint(c0, 0.75, 0.12).loft([rect2(0.33, -0.24, 0.24, 0.35), rect2(0.32, -0.24, 0.24, -0.30), rect2(0.2, -0.17, 0.17, -0.62)]); cannon(g, -0.56, 5.0, 0.086, 0.5)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.47, -0.25), "bp": Vector3(0, 0.38, -1.0), "muzzle": 5.6, "ex": PackedVector3Array([Vector3(-1.95, 1.25, 2.0)])}

static func cn_light(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	thull(m, [-2.0, -1.22, -0.44, 0.34, 1.12, 1.90], 0.33, 1.30, 0.50, Vector3(-2.70, 0.66, 0.28), Vector3(2.62, 0.66, 0.30), 1.60, [[-3.10, 1.50, 0.82, 0.96], [-2.92, 1.58, 0.92, 1.05], [-1.75, 1.60, 0.96, 1.38], [-1.6, 1.60, 0.96, 1.40], [2.85, 1.60, 0.96, 1.42], [2.98, 1.56, 0.72, 1.34]])
	skirt(m, 1.60, -2.70, 2.70, 6, 1.32, 0.66, 0); guards(m, 1.30, 0.52, 0.86, -3.08, 3.02); lampset(m, Vector3(1.05, 1.24, -2.45), 0.09); tow(m, 0.7, 0.68, -2.95, -1); tails(m, 1.35, 1.18, 3.0)
	if hi:
		driver(m, Vector3(0, 1.39, -1.38)); grille(m, Vector3(-0.55, 1.42, 2.15), 0.95, 1.05, 11); m.paint(dk, 0.75, 0.15); m.box(Vector3(0.65, 1.43, 2.15), Vector3(1.0, 0.03, 1.1), 0.012); for s in [-1.0, 1.0]: tools(m, s * 1.42, 1.43, -1.1, 1.5)
		for i in 5: for r in 2: m.xf = Transform3D(Basis(Vector3.RIGHT, -0.34), Vector3(-0.88 + i * 0.44, 1.14 + r * 0.13, -2.55 + r * 0.36)); m.paint(lt if (i + r) % 2 else c0, 0.82, 0.08).box(Vector3(0, 0.03, 0), Vector3(0.42, 0.07, 0.34), 0.014); O(m)
	m.team().box(Vector3(0, 1.425, 1.45), Vector3(1.1, 0.02, 0.12))
	var t := k(l); t.paint(c0, 0.78, 0.10).lathe(Vector3(0, -0.05, 0), Vector3.UP, [[0, 1.0], [0.10, 1.0], [0.10, 0]], 26)          # tall narrow turret, ends in a box
	var o := [0.34, -1.28, 1.10, -0.62, 1.22, 0.35, 1.08, 1.75]; t.loft([plan(0.05, 0.94, o), plan(0.14, 1.0, o), plan(0.60, 0.96, o), plan(0.74, 0.82, [0.34, -1.0, 1.10, -0.42, 1.22, 0.35, 1.08, 1.68])])
	for s in [-1.0, 1.0]:
		if hi: for i in 4: t.xf = Transform3D(Basis(Vector3.UP, s * (0.10 if i < 2 else -0.10)), Vector3(s * 1.20, 0.38, -0.30 + i * 0.42)); t.paint(lt if i % 2 else c0, 0.82, 0.08).box(Vector3.ZERO, Vector3(0.14, 0.44, 0.39), 0.02); O(t)
		smokes(t, Vector3(s * 1.05, 0.60, -0.62), s, 4); whip(t, Vector3(s * 0.85, 0.72, 1.5), 2.1)
	rack(t, 1.05, 1.76, 2.22, 0.14, 0.60); sight(t, Vector3(0.52, 0.88, -0.35), Vector3(0.40, 0.32, 0.46)); sight(t, Vector3(-0.35, 0.92, -0.10), Vector3(0.30, 0.38, 0.32)); hatch(t, Vector3(0.48, 0.76, 0.42), 0.28, c0); hatch(t, Vector3(-0.48, 0.74, 0.55), 0.27, c0); rcws(t, Vector3(-0.48, 0.84, 0.20), dk)
	t.team().box(Vector3(0, 0.75, 1.05), Vector3(0.5, 0.02, 0.26)); star(t, Vector3(0.45, 0.755, 1.15), 0.15, Color(0.62, 0.05, 0.03))
	var g := k(l); g.paint(c0, 0.75, 0.12).loft([rect2(0.28, -0.22, 0.22, 0.30), rect2(0.27, -0.22, 0.22, -0.26), rect2(0.17, -0.15, 0.15, -0.5)]); cannon(g, -0.46, 4.3, 0.070, 0.52, 1)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.42, -0.15), "bp": Vector3(0, 0.38, -0.95), "muzzle": 5.1, "ex": PackedVector3Array([Vector3(1.7, 1.2, 1.9)])}

static func uz_alp(l: int) -> Dictionary:                                   # siege tank: short thick gun, winged shields, bronze trim
	var m := k(l); var hi := l == 0; var br := Color(0.32, 0.20, 0.075)
	thull(m, [-2.75, -1.95, -1.15, -0.35, 0.45, 1.25, 2.05, 2.85], 0.36, 1.62, 0.70, Vector3(-3.55, 0.76, 0.33), Vector3(3.62, 0.76, 0.35), 2.02, [[-4.05, 1.90, 0.72, 1.00], [-3.75, 1.98, 0.92, 1.22], [-2.55, 2.02, 1.06, 1.60], [-2.4, 2.02, 1.06, 1.62], [3.80, 2.02, 1.06, 1.62], [3.98, 1.96, 0.80, 1.50]])
	skirt(m, 2.02, -3.75, 3.70, 8, 1.52, 0.55, 8, 0.15); guards(m, 1.62, 0.74, 0.95, -4.05, 4.02); lampset(m, Vector3(1.45, 1.42, -3.32), 0.11); tow(m, 0.9, 0.72, -3.9, -1); tails(m, 1.72, 1.30, 4.02)
	for s in [-1.0, 1.0]:                                          # the round eight-pointed girih star on every side plate
		for i in (4 if hi else 0): m.xf = Transform3D(Basis(Vector3.BACK, -s * PI * 0.5), Vector3(s * 2.178, 1.10, -2.85 + i * 1.86)); m.paint(br, 0.45, 0.6); for q in 2: m.xf = m.xf * Transform3D(Basis(Vector3.UP, q * PI * 0.25), Vector3.ZERO); m.box(Vector3.ZERO, Vector3(0.34, 0.02, 0.34), 0.006); O(m)
	m.paint(c0, 0.8, 0.1); T(m, Basis(Vector3.RIGHT, -0.32), Vector3(0, 0.82, -4.32)); m.box(Vector3.ZERO, Vector3(3.9, 0.85, 0.12), 0.03); m.paint(STEEL, 0.7, 0.5).box(Vector3(0, -0.44, 0.02), Vector3(3.95, 0.12, 0.16), 0.02); m.paint(dk, 0.8, 0.1); for x in [-1.4, -0.5, 0.5, 1.4]: m.box(Vector3(x, 0, 0.10), Vector3(0.12, 0.8, 0.12), 0.01)
	O(m); m.paint(STEEL, 0.6, 0.5); for s in [-1.0, 1.0]: m.pipe([Vector3(s * 0.9, 0.85, -3.9), Vector3(s * 0.9, 0.80, -4.25)], 0.09, 8)
	if hi:
		driver(m, Vector3(0, 1.61, -2.15)); for s in [-1.0, 1.0]: grille(m, Vector3(s * 0.75, 1.625, 3.05), 1.25, 1.2, 13); m.paint(lt, 0.8, 0.08); for q in 4: m.box(Vector3(s * 1.74, 1.73, -1.4 + q * 1.05), Vector3(0.48, 0.20, 0.95), 0.03)
	var ex := PackedVector3Array([stack(m, Vector3(-1.72, 1.6, 2.95), 0.75, 0.085), stack(m, Vector3(1.72, 1.6, 2.95), 0.75, 0.085)]); m.team().box(Vector3(0, 1.63, 2.30), Vector3(1.6, 0.02, 0.16))
	var t := k(l); t.paint(c0, 0.78, 0.10).lathe(Vector3(0, -0.05, 0), Vector3.UP, [[0, 1.35], [0.12, 1.35], [0.12, 0]], 30)
	var o := [0.62, -1.45, 1.55, -0.95, 1.72, 0.40, 1.50, 1.85, 0.95, 2.20]; t.loft([plan(0.07, 0.95, o), plan(0.25, 1.0, o), plan(0.80, 0.95, o), plan(1.05, 0.76, [0.62, -1.05, 1.55, -0.6, 1.72, 0.40, 1.50, 1.75, 0.95, 2.05])])
	for s in [-1.0, 1.0]:                                          # big hinged shields in front of the turret
		t.xf = Transform3D(Basis(Vector3.UP, s * -0.42), Vector3(s * 1.42, 0.62, -1.62)); t.paint(lt, 0.80, 0.10).box(Vector3.ZERO, Vector3(1.55, 1.10, 0.17), 0.04, Vector2(0.9, 1)); t.paint(br, 0.45, 0.6).box(Vector3(0, 0.0, -0.10), Vector3(1.30, 0.05, 0.03), 0.01); if hi: for q in 2: t.xf = t.xf * Transform3D(Basis(Vector3.BACK, q * PI * 0.25), Vector3.ZERO); t.box(Vector3(0, 0, -0.10), Vector3(0.42, 0.42, 0.03), 0.01)
		t.xf = Transform3D(Basis(Vector3.UP, s * -0.42), Vector3(s * 1.42, 0.62, -1.62)); t.paint(GLASS, 0.05, 0.3).box(Vector3(0, 0.36, -0.09), Vector3(0.52, 0.10, 0.02)); O(t); t.paint(STEEL, 0.6, 0.5); t.pipe([Vector3(s * 1.2, 0.5, -0.8), Vector3(s * 1.4, 0.55, -1.5)], 0.07, 8)
		smokes(t, Vector3(s * 1.55, 0.85, 0.2), s, 8, 0.7); whip(t, Vector3(s * 1.15, 1.0, 1.85), 2.6)
	rack(t, 1.45, 2.12, 2.72, 0.20, 0.78); sight(t, Vector3(0.80, 1.20, -0.35), Vector3(0.50, 0.36, 0.55)); hatch(t, Vector3(0.62, 1.06, 0.60), 0.34, c0); hatch(t, Vector3(-0.62, 1.06, 0.60), 0.32, c0); rcws(t, Vector3(-0.62, 1.16, 0.14), dk); if hi: scopes(t, Vector3(0.62, 1.11, 0.60), 0.45, c0, 8)
	t.team().box(Vector3(0, 1.065, 1.35), Vector3(0.75, 0.02, 0.35))
	var g := k(l); g.paint(c0, 0.75, 0.12).loft([rect2(0.46, -0.36, 0.36, 0.45), rect2(0.44, -0.36, 0.36, -0.45), rect2(0.30, -0.28, 0.28, -0.8)]); g.paint(dk, 0.68, 0.25).lathe(Vector3(0, 0, -0.7), Vector3.FORWARD, [[0, 0.31], [0.12, 0.30], [1.3, 0.255], [1.3, 0.30], [1.42, 0.31], [1.5, 0.255], [2.1, 0.24], [2.1, 0.32], [2.55, 0.33], [2.60, 0.29], [2.60, 0.19], [2.3, 0.18]], 24); g.paint(br, 0.4, 0.7).lathe(Vector3(0, 0, -2.0), Vector3.FORWARD, [[0, 0.25], [0, 0.325], [0.07, 0.325], [0.07, 0.25]], 24); g.paint(Color(0.012, 0.012, 0.012)).cyl(Vector3(0, 0, -3.05), Vector3(0, 0, -3.06), 0.185, 0.185, 18)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.64, -0.2), "bp": Vector3(0, 0.55, -1.2), "muzzle": 3.4, "ex": ex}

static func nu_cv90(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	thull(m, [-2.35, -1.60, -0.85, -0.10, 0.65, 1.40, 2.15], 0.32, 1.32, 0.50, Vector3(2.92, 0.62, 0.27), Vector3(-2.98, 0.78, 0.30), 1.62, [[-3.55, 1.50, 0.80, 0.98], [-3.35, 1.58, 0.92, 1.08], [-1.35, 1.62, 1.0, 1.72], [-1.2, 1.62, 1.0, 1.74], [3.15, 1.62, 1.0, 1.76], [3.28, 1.58, 0.62, 1.70]])
	skirt(m, 1.62, -3.05, 3.05, 7, 1.60, 0.62, 7, 0.09); guards(m, 1.32, 0.52, 0.86, -3.50, 3.32); lampset(m, Vector3(1.20, 1.16, -3.18), 0.095); tow(m, 0.75, 0.70, -3.38, -1); tails(m, 1.40, 1.55, 3.30)
	if hi:
		grille(m, Vector3(0.62, 1.42, -2.25), 1.1, 0.95, 11, Basis(Vector3.RIGHT, -0.31)); hatch(m, Vector3(-0.85, 1.62, -1.62), 0.28, c0); m.paint(dk, 0.78, 0.1).box(Vector3(0, 1.12, 3.30), Vector3(1.5, 0.95, 0.06), 0.03); m.paint(STEEL, 0.6, 0.5).box(Vector3(0.6, 1.2, 3.35), Vector3(0.06, 0.18, 0.05), 0.01)
		for s in [-1.0, 1.0]: hatch(m, Vector3(s * 0.62, 1.76, 2.35), 0.30, c0); m.paint(canvas(), 0.98); roll(m, Vector3(s * 1.45, 1.88, 0.8), Vector3(s * 1.45, 1.88, 2.6), 0.13, canvas())
	m.team().box(Vector3(0, 1.77, 2.92), Vector3(1.3, 0.02, 0.12))
	var t := k(l); t.paint(c0, 0.78, 0.10).lathe(Vector3(0, -0.04, 0), Vector3.UP, [[0, 0.98], [0.08, 0.98], [0.08, 0]], 26)
	var o := [0.30, -1.10, 0.95, -0.80, 1.18, 0.10, 1.05, 1.28]; t.loft([plan(0.05, 0.92, o), plan(0.16, 1.0, o), plan(0.52, 0.94, o), plan(0.66, 0.76, [0.30, -0.8, 0.95, -0.55, 1.18, 0.10, 1.05, 1.20])])
	for s in [-1.0, 1.0]:
		if hi: for i in 3: t.xf = Transform3D(Basis(Vector3.UP, s * (0.18 if i < 1 else -0.1)), Vector3(s * 1.14, 0.35, -0.32 + i * 0.52)); t.paint(lt if i % 2 else c0, 0.82, 0.08).box(Vector3.ZERO, Vector3(0.13, 0.40, 0.49), 0.02); O(t)
		smokes(t, Vector3(s * 0.98, 0.55, -0.70), s, 4); whip(t, Vector3(s * 0.8, 0.62, 1.1), 2.2)
	rack(t, 0.98, 1.29, 1.72, 0.10, 0.52); sight(t, Vector3(0.50, 0.84, -0.32), Vector3(0.40, 0.34, 0.44)); hatch(t, Vector3(0.45, 0.68, 0.45), 0.27, c0); hatch(t, Vector3(-0.45, 0.68, 0.45), 0.27, c0); t.paint(c0, 0.75, 0.12).lathe(Vector3(-0.30, 0.64, -0.15), Vector3.UP, [[0, 0.16], [0.10, 0.15], [0.10, 0.12], [0.36, 0.12], [0.40, 0.08], [0.40, 0]], 14); t.paint(GLASS, 0.04, 0.4).box(Vector3(-0.30, 0.92, -0.265), Vector3(0.13, 0.13, 0.02))
	t.team().box(Vector3(0, 0.67, 0.95), Vector3(0.5, 0.02, 0.22))
	var g := k(l); g.paint(c0, 0.75, 0.12).loft([rect2(0.22, -0.18, 0.20, 0.30), rect2(0.21, -0.18, 0.20, -0.30), rect2(0.12, -0.11, 0.11, -0.52)]); autogun(g, -0.48, 2.7, 0.055)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.77, 0.35), "bp": Vector3(0, 0.36, -0.95), "muzzle": 3.2, "ex": PackedVector3Array([Vector3(1.75, 1.45, -1.6)])}

static func cn_ifv(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	thull(m, [-2.1, -1.28, -0.46, 0.36, 1.18, 2.0], 0.32, 1.30, 0.46, Vector3(2.82, 0.66, 0.28), Vector3(-2.80, 0.78, 0.30), 1.58, [[-3.45, 1.40, 0.95, 1.10], [-3.30, 1.52, 1.0, 1.18], [-1.7, 1.58, 0.98, 1.58], [-1.5, 1.58, 0.98, 1.62], [3.05, 1.58, 0.98, 1.64], [3.18, 1.52, 0.55, 1.58]])
	skirt(m, 1.58, -2.95, 2.95, 5, 1.42, 0.78, 0); guards(m, 1.30, 0.48, 0.95, -3.36, 3.22); lampset(m, Vector3(1.15, 1.30, -3.02), 0.09); tails(m, 1.35, 1.42, 3.20)
	m.paint(lt, 0.82, 0.08); if hi: for r in 2: for i in 9: for s in [-1.0, 1.0]: T(m, Basis(Vector3.BACK, s * 0.12), Vector3(s * 1.66, 1.34 - r * 0.26, -2.45 + i * 0.56)); m.box(Vector3.ZERO, Vector3(0.08, 0.30, 0.60), 0.03, Vector2(1, 0.7)); O(m)          # overlapping scales that gave it its name
	T(m, Basis(Vector3.RIGHT, -0.22), Vector3(0, 1.27, -3.02)); m.paint(c0, 0.8, 0.1).box(Vector3.ZERO, Vector3(2.5, 0.05, 0.62), 0.015); O(m)
	if hi: driver(m, Vector3(-0.75, 1.60, -1.75)); grille(m, Vector3(0.72, 1.62, -1.35), 0.95, 0.95, 10); for s in [-1.0, 1.0]: hatch(m, Vector3(s * 0.6, 1.64, 2.30), 0.28, c0); m.paint(dk, 0.78, 0.1).box(Vector3(0, 1.05, 3.20), Vector3(1.3, 0.85, 0.06), 0.03)
	m.team().box(Vector3(0, 1.65, 2.85), Vector3(1.2, 0.02, 0.12))
	var t := k(l); t.paint(c0, 0.78, 0.10).lathe(Vector3(0, -0.04, 0), Vector3.UP, [[0, 1.05], [0.10, 1.05], [0.30, 1.0], [0.55, 0.74], [0.62, 0.60], [0.62, 0]], 26)          # round turret
	for s in [-1.0, 1.0]: smokes(t, Vector3(s * 0.88, 0.45, -0.45), s, 3); whip(t, Vector3(s * 0.62, 0.52, 0.70), 2.0); t.paint(dk, 0.7, 0.2).box(Vector3(s * 0.98, 0.52, 0.12), Vector3(0.22, 0.24, 1.15), 0.02); t.paint(BLACK, 0.8).cyl(Vector3(s * 0.98, 0.52, -0.455), Vector3(s * 0.98, 0.52, -0.47), 0.085, 0.085, 10)
	sight(t, Vector3(0.40, 0.76, -0.30), Vector3(0.36, 0.30, 0.40)); hatch(t, Vector3(0.36, 0.62, 0.30), 0.26, c0); hatch(t, Vector3(-0.36, 0.62, 0.30), 0.26, c0)
	rack(t, 0.72, 0.85, 1.28, 0.10, 0.46); t.team().box(Vector3(0, 0.63, 0.62), Vector3(0.42, 0.02, 0.18)); star(t, Vector3(0, 0.63, -0.45), 0.15, Color(0.62, 0.05, 0.03))
	var g := k(l); g.paint(c0, 0.75, 0.12).loft([rect2(0.30, -0.18, 0.20, 0.30), rect2(0.28, -0.18, 0.20, -0.25), rect2(0.18, -0.12, 0.13, -0.42)]); g.paint(c0.darkened(0.1), 0.7, 0.2).lathe(Vector3(-0.07, 0.0, -0.38), Vector3.FORWARD, [[0, 0.105], [0.8, 0.09], [0.8, 0.072], [2.35, 0.066], [2.35, 0.085], [2.45, 0.085], [2.45, 0]], 16); autogun(g, -0.38, 2.0, 0.036, 0.13, 0.03)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.64, 0.35), "bp": Vector3(0, 0.30, -0.80), "muzzle": 2.8, "ex": PackedVector3Array([Vector3(1.7, 1.45, -1.3)])}

## Ambulance of a medical tent, in the paint of its army: a high armoured box on tracks with a ramp at the back. The ramp is the "turret", so it can swing down.
static func ambulance(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0; var white := Color(0.80, 0.80, 0.78)
	thull(m, [-1.75, -0.95, -0.15, 0.65, 1.45], 0.31, 1.22, 0.42, Vector3(2.35, 0.66, 0.26), Vector3(-2.42, 0.76, 0.28), 1.42, [[-2.72, 1.18, 0.82, 1.06], [-2.55, 1.28, 0.86, 1.34], [-1.62, 1.36, 0.96, 1.72], [-1.18, 1.38, 0.96, 2.30], [-0.95, 1.38, 0.96, 2.36], [1.10, 1.38, 0.96, 2.36]])
	# the room for the wounded, open at the back
	m.paint(c0, 0.78, 0.10); for s in [-1.0, 1.0]: m.box(Vector3(s * 1.335, 1.66, 1.92), Vector3(0.09, 1.40, 1.66), 0.02)
	m.box(Vector3(0, 2.32, 1.92), Vector3(2.76, 0.08, 1.66), 0.02); m.box(Vector3(0, 0.90, 1.90), Vector3(2.66, 0.12, 1.66)); m.paint(Color(0.62, 0.64, 0.60), 0.7).box(Vector3(0, 1.64, 1.125), Vector3(2.58, 1.34, 0.03))
	for s in [-1.0, 1.0]: m.paint(Color(0.62, 0.64, 0.60), 0.7).box(Vector3(s * 1.283, 1.66, 1.93), Vector3(0.012, 1.26, 1.6)); m.paint(c0.darkened(0.06), 0.78, 0.1).box(Vector3(s * 1.12, 1.62, 2.74), Vector3(0.34, 1.42, 0.07), 0.015)
	m.paint(c0.darkened(0.06), 0.78, 0.1).box(Vector3(0, 2.26, 2.74), Vector3(2.0, 0.16, 0.07), 0.015)
	if hi:
		for s in [-1.0, 1.0]:                                   # two bunks on each side, blankets, a box of bandages
			for q in 2: m.paint(STEEL, 0.6, 0.4).box(Vector3(s * 0.96, 1.18 + q * 0.52, 1.95), Vector3(0.60, 0.03, 1.5), 0.01); m.paint(Color(0.16, 0.19, 0.12), 0.95).box(Vector3(s * 0.96, 1.22 + q * 0.52, 1.95), Vector3(0.54, 0.06, 1.42), 0.02); m.paint(Color(0.66, 0.66, 0.62), 0.95).box(Vector3(s * 0.96, 1.28 + q * 0.52, 1.36), Vector3(0.44, 0.09, 0.26), 0.03)
		redcross(m, Vector3(0, 1.78, 1.15), 0.52, Basis(Vector3.RIGHT, PI * 0.5)); m.paint(Color(0.9, 0.88, 0.75), 0.3).box(Vector3(0, 2.26, 1.7), Vector3(0.16, 0.03, 0.7), 0.01)
	# signs: on the roof, on both sides, on the nose
	redcross(m, Vector3(0.0, 2.372, 0.55), 1.55, Basis.IDENTITY); for s in [-1.0, 1.0]: redcross(m, Vector3(s * 1.388, 1.74, 0.10), 0.86, Basis(Vector3.BACK, -s * PI * 0.5))
	redcross(m, Vector3(0.48, 1.975, -1.42), 0.46, Basis(Vector3.RIGHT, -0.93)); m.team().box(Vector3(0, 2.372, 2.38), Vector3(1.7, 0.02, 0.30)); m.team(); for s in [-1.0, 1.0]: m.box(Vector3(s * 1.384, 2.12, 2.30), Vector3(0.02, 0.22, 0.46))
	skirt(m, 1.42, -2.35, 2.35, 5, 1.10, 0.66, 0); guards(m, 1.22, 0.46, 0.90, -2.72, 2.72); lampset(m, Vector3(1.0, 1.20, -2.62), 0.09); tails(m, 1.16, 1.16, 2.79); tow(m, 0.62, 0.72, -2.66, -1)
	for s in [-1.0, 1.0]: whip(m, Vector3(s * 1.12, 2.36, -0.78), 1.9)
	if hi:
		driver(m, Vector3(-0.62, 2.36, -0.62)); hatch(m, Vector3(0.62, 2.36, -0.55), 0.27, c0); grille(m, Vector3(0.45, 1.555, -2.08), 0.85, 0.62, 8, Basis(Vector3.RIGHT, -0.39)); smokes(m, Vector3(0.95, 1.86, -1.62), 1.0, 4, 0.3); smokes(m, Vector3(-0.95, 1.86, -1.62), -1.0, 4, 0.3)
		pane(m, Vector3(-0.62, 2.02, -1.44), Vector3(0.44, 0.16, 0.05), Basis(Vector3.RIGHT, 0.64)); m.paint(Color(0.50, 0.30, 0.02), 0.4).lathe(Vector3(0.98, 2.36, -0.15), Vector3.UP, [[0, 0.07], [0.12, 0.065], [0.15, 0.04], [0.15, 0]], 12)
		for s in [-1.0, 1.0]:                                   # rolled stretchers strapped to the sides, bags behind them
			var v := canvas(); roll(m, Vector3(s * 1.50, 2.12, -0.78), Vector3(s * 1.50, 2.12, 1.22), 0.085, v); roll(m, Vector3(s * 1.50, 1.32, 0.72), Vector3(s * 1.50, 1.32, 2.42), 0.10, v.darkened(0.12)); m.paint(Color(0.24, 0.16, 0.09), 0.85); for q in [0.0, 0.10]: m.cyl(Vector3(s * (1.47 + q), 2.21, -0.95), Vector3(s * (1.47 + q), 2.21, 1.38), 0.018, 0.018, 6)
			bag(m, Vector3(s * 1.50, 1.62, 1.30), Vector3(0.20, 0.36, 0.52), v.darkened(0.06)); bag(m, Vector3(s * 1.50, 1.62, 1.92), Vector3(0.20, 0.36, 0.52), v)
		tools(m, 0.95, 2.37, -0.1, 1.2); m.paint(Color(0.10, 0.092, 0.082), 0.6, 0.5); for i in 7: T(m, Basis(Vector3.RIGHT, -0.40), Vector3(-0.92 + i * 0.165, 1.40, -2.42)); m.box(Vector3.ZERO, Vector3(0.145, 0.04, 0.34), 0.01); O(m)          # spare track links on the nose
		O(m); ladder(m, Vector3(-1.12, 1.0, 2.80), 1.3)
	var g := k(l); g.paint(c0, 0.78, 0.10).box(Vector3(0, 0.66, 0.03), Vector3(1.86, 1.30, 0.07), 0.02); g.paint(Color(0.10, 0.095, 0.085), 0.9).box(Vector3(0, 0.66, -0.012), Vector3(1.62, 1.16, 0.02)); redcross(g, Vector3(0, 0.76, 0.072), 0.62, Basis(Vector3.RIGHT, PI * 0.5))
	if hi: for i in 5: g.paint(STEEL, 0.6, 0.4).box(Vector3(0, 0.20 + i * 0.23, -0.028), Vector3(1.5, 0.03, 0.02)); for s in [-0.80, 0.80]: g.cyl(Vector3(s, 0.0, -0.10), Vector3(s, 0.0, 0.10), 0.06, 0.06, 10)
	var h := k(l); h.paint(STEEL, 0.55, 0.5).box(Vector3.ZERO, Vector3(0.26, 0.05, 0.05), 0.01)
	return {"hull": m.done(), "turret": g.done(), "barrel": h.done(), "tp": Vector3(0, 0.96, 2.76), "bp": Vector3(0.55, 1.10, 0.09), "muzzle": 1.0, "ex": PackedVector3Array([Vector3(1.42, 1.95, -1.05)])}

static func cn_spg(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	thull(m, [-2.25, -1.40, -0.55, 0.30, 1.15, 2.0], 0.36, 1.45, 0.52, Vector3(2.95, 0.66, 0.30), Vector3(-2.98, 0.78, 0.32), 1.74, [[-3.60, 1.62, 0.90, 1.05], [-3.40, 1.70, 1.0, 1.14], [-2.1, 1.74, 1.02, 1.50], [-2.0, 1.74, 1.02, 1.52], [3.20, 1.74, 1.02, 1.52], [3.32, 1.70, 0.60, 1.46]])
	skirt(m, 1.74, -2.6, 2.95, 5, 1.40, 0.88, 0); guards(m, 1.45, 0.54, 0.98, -3.52, 3.36); lampset(m, Vector3(1.25, 1.28, -3.10), 0.095); tails(m, 1.5, 1.30, 3.36)
	if hi: driver(m, Vector3(-0.92, 1.51, -1.85)); grille(m, Vector3(0.72, 1.34, -2.62), 1.1, 0.75, 9, Basis(Vector3.RIGHT, -0.27)); m.paint(STEEL, 0.6, 0.5); m.pipe([Vector3(-0.30, 1.22, -3.05), Vector3(-0.12, 1.98, -2.85)], 0.04, 8); m.pipe([Vector3(0.30, 1.22, -3.05), Vector3(0.12, 1.98, -2.85)], 0.04, 8); m.pipe([Vector3(-0.2, 2.0, -2.85), Vector3(0.2, 2.0, -2.85)], 0.045, 8); m.paint(dk, 0.78, 0.1).box(Vector3(0, 1.02, 3.34), Vector3(1.2, 0.8, 0.05), 0.02)
	m.team().box(Vector3(0, 1.53, -1.62), Vector3(0.7, 0.02, 0.12))
	var t := k(l); t.paint(c0, 0.75, 0.12).lathe(Vector3(0, -0.04, 0), Vector3.UP, [[0, 1.3], [0.10, 1.3], [0.10, 0]], 28)          # tall box with a cut-off front
	t.loft([sect(-1.70, [1.05, 0.12, 1.12, 0.62, 0.92, 0.95]), sect(-1.05, [1.50, 0.06, 1.62, 0.60, 1.42, 1.42]), sect(0.0, [1.52, 0.06, 1.66, 0.62, 1.46, 1.52]), sect(2.35, [1.52, 0.06, 1.66, 0.62, 1.46, 1.52]), sect(2.48, [1.44, 0.14, 1.56, 0.62, 1.38, 1.42])])
	for s in [-1.0, 1.0]:
		if hi:
			t.paint(dk, 0.78, 0.1); t.box(Vector3(s * 1.60, 0.86, 0.35), Vector3(0.08, 0.92, 0.92), 0.03); t.paint(STEEL, 0.6, 0.5).box(Vector3(s * 1.66, 0.86, 0.68), Vector3(0.05, 0.18, 0.05), 0.01); t.paint(lt, 0.8, 0.1); for z in [1.25, 1.90]: t.box(Vector3(s * 1.62, 0.92, z), Vector3(0.16, 0.62, 0.55), 0.025)
		smokes(t, Vector3(s * 1.38, 1.18, -1.02), s, 4); whip(t, Vector3(s * 1.2, 1.50, 2.2), 2.2)
	rack(t, 1.40, 2.48, 2.92, 0.30, 0.78); hatch(t, Vector3(0.72, 1.56, 0.20), 0.32, c0); hatch(t, Vector3(-0.72, 1.54, 0.20), 0.30, c0); if hi: scopes(t, Vector3(0.72, 1.60, 0.20), 0.42, c0, 7); t.paint(lt, 0.8, 0.1).box(Vector3(0, 1.55, 1.55), Vector3(2.0, 0.05, 1.2), 0.02); roll(t, Vector3(-0.9, 1.68, 2.1), Vector3(0.6, 1.68, 2.1), 0.14, canvas())
	rcws(t, Vector3(0.72, 1.64, -0.32), dk); sight(t, Vector3(-0.85, 1.62, -0.55), Vector3(0.36, 0.28, 0.40)); t.team().box(Vector3(0, 1.585, 1.35), Vector3(0.8, 0.02, 0.32)); star(t, Vector3(-0.72, 1.59, 1.6), 0.2, Color(0.62, 0.05, 0.03))
	var g := k(l); g.paint(c0, 0.74, 0.14).loft([rect2(0.44, -0.34, 0.34, 0.45), rect2(0.42, -0.34, 0.34, -0.5), rect2(0.26, -0.24, 0.24, -0.85)]); cannon(g, -0.78, 5.9, 0.118, 0.42, 1); if hi: g.paint(STEEL, 0.5, 0.6); for s in [-1.0, 1.0]: g.cyl(Vector3(s * 0.17, 0.24, -0.6), Vector3(s * 0.15, 0.22, -1.9), 0.055, 0.055, 10)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.53, 0.55), "bp": Vector3(0, 0.66, -1.30), "muzzle": 7.0, "ex": PackedVector3Array([Vector3(1.9, 1.35, -2.1)])}

static func cn_flak(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	thull(m, [-2.0, -1.20, -0.40, 0.40, 1.20, 2.0], 0.32, 1.30, 0.46, Vector3(2.75, 0.62, 0.28), Vector3(-2.72, 0.74, 0.30), 1.56, [[-3.20, 1.42, 0.86, 1.02], [-3.02, 1.52, 0.96, 1.12], [-1.75, 1.56, 0.96, 1.42], [-1.6, 1.56, 0.96, 1.44], [2.95, 1.56, 0.96, 1.44], [3.06, 1.50, 0.60, 1.38]])
	skirt(m, 1.56, -2.4, 2.8, 5, 1.32, 0.82, 0); guards(m, 1.30, 0.48, 0.92, -3.15, 3.10); lampset(m, Vector3(1.1, 1.24, -2.80), 0.09); tails(m, 1.35, 1.22, 3.08); if hi: driver(m, Vector3(-0.8, 1.43, -1.62)); grille(m, Vector3(0.65, 1.30, -2.25), 1.0, 0.7, 8, Basis(Vector3.RIGHT, -0.25)); grille(m, Vector3(0, 1.45, 2.45), 1.7, 0.7, 8)
	m.team().box(Vector3(0, 1.45, -1.35), Vector3(0.7, 0.02, 0.12))
	var t := k(l); t.paint(c0, 0.75, 0.12).lathe(Vector3(0, -0.04, 0), Vector3.UP, [[0, 1.12], [0.12, 1.12], [0.12, 0]], 26)
	t.loft([sect(-1.0, [0.62, 0.08, 0.66, 0.55, 0.50, 0.92]), sect(-0.3, [0.74, 0.08, 0.80, 0.6, 0.62, 1.25]), sect(1.35, [0.74, 0.08, 0.80, 0.6, 0.62, 1.25]), sect(1.5, [0.66, 0.15, 0.72, 0.6, 0.56, 1.10])]); sight(t, Vector3(0, 1.02, -0.78), Vector3(0.42, 0.34, 0.36)); hatch(t, Vector3(0.0, 1.26, 0.25), 0.28, c0)
	t.paint(STEEL, 0.6, 0.4).cyl(Vector3(0, 1.22, 1.0), Vector3(0, 1.62, 1.0), 0.09, 0.08, 10); t.turn(12, Vector3(0, 1.6, 1.0)); t.paint(lt, 0.65, 0.15).box(Vector3(0, 1.86, 1.0), Vector3(1.85, 0.42, 0.16), 0.05); t.paint(Color(0.11, 0.12, 0.11), 0.6).box(Vector3(0, 1.86, 0.91), Vector3(1.72, 0.32, 0.02)); t.still()          # turning search radar
	t.paint(lt, 0.6, 0.15).lathe(Vector3(0, 0.55, -1.08), Vector3.FORWARD, [[0, 0.30], [0.05, 0.34], [0.12, 0.33], [0.06, 0.12], [0.10, 0]], 22); for s in [-1.0, 1.0]: smokes(t, Vector3(s * 0.66, 0.92, 1.0), s, 3, 1.2); whip(t, Vector3(s * 0.5, 1.2, 1.35), 1.7)
	t.team().box(Vector3(0, 1.265, 0.72), Vector3(0.5, 0.02, 0.18))
	var g := k(l); g.paint(STEEL, 0.6, 0.4).cyl(Vector3(-0.85, 0, 0), Vector3(0.85, 0, 0), 0.12, 0.12, 14)
	for s in [-1.0, 1.0]: g.paint(c0, 0.74, 0.14).loft([rect2(0.24, -0.34, 0.30, 0.75), rect2(0.24, -0.34, 0.30, -0.45), rect2(0.16, -0.16, 0.16, -0.8)].map(func(r): return r.map(func(q): return q + Vector3(s * 1.08, 0, 0)))); autogun(g, -0.75, 2.6, 0.05, s * 1.08, 0.0); g.paint(lt, 0.72, 0.12).box(Vector3(s * 1.36, -0.05, 0.12), Vector3(0.14, 0.44, 0.9), 0.03)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.45, 0.35), "bp": Vector3(0, 0.62, 0.0), "muzzle": 3.4, "ex": PackedVector3Array([Vector3(1.7, 1.25, -1.9)])}


# --- wheels -----------------------------------------------------------------------------------------------------------

## Armoured body on wheels: narrow belly, wide shell above the wheels. rows: [z, half width low, y low, half width mid, y mid, half width top, y top]
static func shell(m: MeshKit, zs: Array, r: float, x: float, w: float, rows: Array, belly := 0.5) -> void:
	for s in [-1.0, 1.0]: for z in zs: tyre(m, Vector3(s * (x - w * 0.5), r, z), r, w, dk)
	m.paint(BLACK, 0.85, 0.3); for z in zs: m.cyl(Vector3(-x + w, r, z), Vector3(x - w, r, z), 0.09, 0.09, 8); m.ball(Vector3(0, r, z), Vector3(0.26, 0.24, 0.26), 10)
	var z0: float = rows[0][0]; var z1: float = rows[-1][0]; var y: float = rows[1][2]; m.paint(c0.darkened(0.25), 0.8, 0.1).prism(P([z0 + 0.55, y + 0.05, z1 - 0.05, y + 0.05, z1 - 0.25, belly, z0 + 0.95, belly]), -(x - w - 0.08), x - w - 0.08)
	m.paint(c0, 0.77, 0.10); var rs := []; for q in rows: rs.append(sect(q[0], [q[1], q[2], q[3], q[4], q[5], q[6]]))
	m.loft(rs)
	if m.lod == 0:                                              # springs and arms
		for s in [-1.0, 1.0]: for z in zs: m.paint(STEEL, 0.6, 0.4).cyl(Vector3(s * (x - w - 0.02), r + 0.05, z - 0.12), Vector3(s * (x - w - 0.10), y + 0.1, z - 0.12), 0.055, 0.05, 8); m.paint(dk, 0.7, 0.2); m.pipe([Vector3(s * (x - w), r - 0.05, z), Vector3(s * (x - w - 0.35), belly + 0.08, z + 0.1)], 0.05, 6)
## Bullet-proof window with a frame.
static func pane(m: MeshKit, p: Vector3, s: Vector3, b := Basis.IDENTITY) -> void: T(m, b, p); m.paint(dk, 0.7, 0.2).box(Vector3.ZERO, s + Vector3(0.09, 0.09, -0.012), 0.012); m.paint(GLASS, 0.03, 0.35).box(Vector3(0, 0, -0.012), s, 0.008); O(m)
static func door(m: MeshKit, x: float, y: float, z: float, h: float, w: float) -> void:
	var s := signf(x); m.paint(Color(0.025, 0.024, 0.022), 0.9); for q in [-0.5, 0.5]: m.box(Vector3(x, y, z + q * w), Vector3(0.012, h, 0.014)); m.box(Vector3(x, y + q * h, z), Vector3(0.012, 0.014, w))
	m.paint(STEEL, 0.55, 0.4).box(Vector3(x + s * 0.02, y - 0.02, z + w * 0.34), Vector3(0.03, 0.035, 0.14), 0.008)
	for q in [-0.32, 0.32]: m.cyl(Vector3(x + s * 0.015, y + h * q - 0.05, z - w * 0.5), Vector3(x + s * 0.015, y + h * q + 0.05, z - w * 0.5), 0.025, 0.025, 6)
static func mirror(m: MeshKit, p: Vector3) -> void: var s := signf(p.x); m.paint(STEEL, 0.55, 0.4); m.pipe([p, p + Vector3(s * 0.26, 0.05, -0.10), p + Vector3(s * 0.26, 0.42, -0.10)], 0.014, 5); m.box(p + Vector3(s * 0.28, 0.24, -0.12), Vector3(0.18, 0.34, 0.05), 0.02)
static func step(m: MeshKit, p: Vector3) -> void: m.paint(STEEL, 0.65, 0.4); for q in 2: m.box(p + Vector3(0, -q * 0.24, 0), Vector3(0.22, 0.03, 0.42), 0.008)
static func ladder(m: MeshKit, p: Vector3, h: float) -> void: m.paint(STEEL, 0.65, 0.4); for q in [-0.17, 0.17]: m.cyl(p + Vector3(q, 0, 0), p + Vector3(q, h, 0), 0.016, 0.016, 5); if q > 0: for i in int(h / 0.24): m.cyl(p + Vector3(-0.17, 0.1 + i * 0.24, 0), p + Vector3(0.17, 0.1 + i * 0.24, 0), 0.013, 0.013, 5)
static func winch(m: MeshKit, p: Vector3) -> void: m.paint(STEEL, 0.6, 0.5).cyl(p - Vector3(0.24, 0, 0), p + Vector3(0.24, 0, 0), 0.085, 0.085, 12); m.box(p + Vector3(0, 0, -0.09), Vector3(0.66, 0.2, 0.03), 0.01); m.lathe(p + Vector3(0, -0.02, -0.12), Vector3.FORWARD, [[0, 0.05], [0.08, 0.05], [0.12, 0.02], [0.12, 0]], 8)

static func stry(l: int) -> MeshKit:
	var m := k(l); var hi := l == 0
	shell(m, [-2.35, -1.05, 0.75, 2.05], 0.56, 1.38, 0.38, [[-3.62, 0.95, 0.98, 1.05, 1.08, 0.95, 1.16], [-3.30, 1.15, 0.92, 1.30, 1.12, 1.12, 1.30], [-2.35, 1.30, 1.02, 1.42, 1.26, 1.10, 1.78], [-2.1, 1.30, 1.02, 1.42, 1.28, 1.10, 1.92], [3.20, 1.30, 1.02, 1.42, 1.28, 1.10, 1.92], [3.34, 1.22, 0.95, 1.34, 1.28, 1.04, 1.84]])
	lampset(m, Vector3(0.95, 1.28, -3.38), 0.095); tow(m, 0.6, 0.92, -3.55, -1); tails(m, 1.18, 1.36, 3.38); m.team().box(Vector3(0, 1.93, 2.82), Vector3(1.2, 0.02, 0.14))
	if hi:
		winch(m, Vector3(0, 0.98, -3.68)); hatch(m, Vector3(-0.62, 1.90, -1.72), 0.29, c0); grille(m, Vector3(0.60, 1.58, -2.72), 0.85, 0.95, 10, Basis(Vector3.RIGHT, -0.50)); for s in [-1.0, 1.0]: hatch(m, Vector3(s * 0.55, 1.93, 2.25), 0.30, c0)
		for s in [-1.0, 1.0]:
			for i in 9: m.xf = Transform3D(Basis(Vector3.BACK, s * 0.46), Vector3(s * 1.31, 1.60, -1.75 + i * 0.58)); m.paint(lt if i % 2 else c0, 0.82, 0.08).box(Vector3.ZERO, Vector3(0.06, 0.55, 0.55), 0.014); O(m)         # bolted armour tiles
			for i in 3: bag(m, Vector3(s * 1.45, 1.52, 0.05 + i * 0.68), Vector3(0.28, 0.42, 0.60), canvas().darkened(0.08 * i)); m.paint(Color(0.13, 0.14, 0.08), 0.75, 0.1); can(m, Vector3(s * 1.46, 1.44, 2.55)); can(m, Vector3(s * 1.46, 1.44, 2.76)); mirror(m, Vector3(s * 1.15, 1.42, -2.75))
		m.paint(dk, 0.78, 0.1).box(Vector3(0, 1.18, 3.38), Vector3(1.45, 1.05, 0.07), 0.03); ladder(m, Vector3(0.85, 0.75, 3.46), 1.0); m.paint(Color(0.012, 0.012, 0.012), 0.95).cyl(Vector3(-1.18, 1.0, 3.44), Vector3(-1.18, 1.0, 3.62), 0.12, 0.12, 12)
		tools(m, 0.98, 1.95, -0.6, 1.4); m.paint(STEEL, 0.6, 0.4).box(Vector3(0, 0.55, -3.0), Vector3(1.6, 0.05, 0.6), 0.01)
	return m
static func us_stryker(l: int) -> Dictionary:
	var m := stry(l); var hi := l == 0; var t := k(l); t.paint(c0, 0.76, 0.12).lathe(Vector3(0, -0.04, 0), Vector3.UP, [[0, 0.80], [0.12, 0.80], [0.16, 0.72], [0.16, 0]], 24)
	for s in [-1.0, 1.0]: t.paint(c0, 0.76, 0.12); t.slab(P([-0.75, 0.10, -0.95, 0.42, -0.45, 0.78, 0.62, 0.78, 0.80, 0.52, 0.72, 0.10]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * 0.48, 0, 0)), 0.30, 0.03); smokes(t, Vector3(s * 0.64, 0.58, 0.18), s, 4, 0.8); whip(t, Vector3(s * 0.55, 0.78, 0.55), 2.1)
	t.paint(dk, 0.76, 0.12).box(Vector3(0, 0.42, 0.35), Vector3(0.7, 0.55, 0.75), 0.03); sight(t, Vector3(-0.48, 0.98, -0.18), Vector3(0.34, 0.36, 0.42)); if hi: t.paint(c0, 0.7, 0.15).lathe(Vector3(0.42, 0.78, 0.1), Vector3.UP, [[0, 0.13], [0.2, 0.12], [0.36, 0.10], [0.36, 0]], 12); t.paint(GLASS, 0.04, 0.4).box(Vector3(0.42, 1.04, -0.005), Vector3(0.13, 0.13, 0.02))
	t.team().box(Vector3(0, 0.71, 0.38), Vector3(0.42, 0.02, 0.26))
	var g := k(l); g.paint(dk, 0.72, 0.15).box(Vector3(0, 0, 0.12), Vector3(0.40, 0.34, 0.8), 0.03); autogun(g, -0.2, 2.5, 0.046); g.paint(c0.darkened(0.25), 0.6, 0.3).cyl(Vector3(0.15, 0.06, -0.2), Vector3(0.15, 0.06, -0.95), 0.025, 0.022, 8)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.94, -0.15), "bp": Vector3(0, 0.45, -0.4), "muzzle": 2.7, "ex": PackedVector3Array([Vector3(1.35, 1.75, -2.2)])}
static func us_shorad(l: int) -> Dictionary:
	var m := stry(l); var hi := l == 0; var t := k(l); t.paint(c0, 0.76, 0.12).lathe(Vector3(0, -0.04, 0), Vector3.UP, [[0, 0.85], [0.14, 0.85], [0.14, 0]], 24); t.loft([sect(-0.62, [0.34, 0.1, 0.38, 0.5, 0.26, 0.78]), sect(0.55, [0.42, 0.1, 0.46, 0.5, 0.34, 0.95]), sect(0.72, [0.36, 0.14, 0.40, 0.5, 0.28, 0.88])])
	for a in 4: var b := Basis(Vector3.UP, PI * 0.25 + a * PI * 0.5); t.xf = Transform3D(b, b * Vector3(0, 1.18, -0.42) + Vector3(0, 0, 0.35)); t.paint(lt, 0.62, 0.12).box(Vector3.ZERO, Vector3(0.44, 0.36, 0.09), 0.02); t.paint(Color(0.10, 0.11, 0.10), 0.5).box(Vector3(0, 0, -0.05), Vector3(0.36, 0.28, 0.01)); O(t)          # four small radar faces
	t.paint(STEEL, 0.6, 0.4).cyl(Vector3(0, 0.9, 0.35), Vector3(0, 1.38, 0.35), 0.16, 0.14, 12); whip(t, Vector3(0.3, 0.9, 0.62), 1.9); smokes(t, Vector3(0.42, 0.3, 0.45), 1, 4, 1.2); smokes(t, Vector3(-0.42, 0.3, 0.45), -1, 4, 1.2); t.team().box(Vector3(0, 0.95, 0.0), Vector3(0.4, 0.02, 0.2))
	var g := k(l); g.paint(STEEL, 0.6, 0.4).cyl(Vector3(-0.9, 0, 0), Vector3(0.9, 0, 0), 0.10, 0.10, 12); g.paint(c0, 0.72, 0.12).box(Vector3(0.85, 0.12, -0.05), Vector3(0.62, 0.66, 1.5), 0.03)
	for i in 4: var p := Vector3(0.85 + (i % 2) * 0.28 - 0.14, 0.12 + (i / 2) * 0.28 - 0.14, -0.80); g.paint(c0.darkened(0.35), 0.8).lathe(p + Vector3(0, 0, 0.02), Vector3.FORWARD, [[0, 0.115], [0.05, 0.115], [0.05, 0.095], [0.02, 0.09], [0.03, 0]], 14)
	g.paint(STEEL, 0.6, 0.4).box(Vector3(-0.85, 0.30, 0.0), Vector3(0.62, 0.06, 1.3), 0.01); for s in [-1.0, 1.0]: g.paint(Color(0.12, 0.13, 0.09), 0.6, 0.15).lathe(Vector3(-0.85 + s * 0.17, 0.12, 0.65), Vector3.FORWARD, [[0, 0], [0, 0.10], [1.35, 0.10], [1.42, 0.085], [1.5, 0.03], [1.52, 0]], 12)
	autogun(g, -0.2, 2.0, 0.040, 0.0, -0.05); return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.94, 0.15), "bp": Vector3(0, 0.52, -0.05), "muzzle": 1.6, "ex": PackedVector3Array([Vector3(1.35, 1.75, -2.2)])}

static func us_ltv(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	shell(m, [-1.72, 1.55], 0.58, 1.18, 0.38, [[-2.72, 0.72, 0.98, 0.80, 1.12, 0.70, 1.26], [-2.52, 0.80, 0.92, 0.90, 1.18, 0.78, 1.42], [-1.0, 0.92, 0.98, 1.05, 1.20, 0.92, 1.55], [2.45, 0.95, 0.98, 1.10, 1.20, 1.02, 1.42], [2.55, 0.88, 1.0, 1.0, 1.20, 0.95, 1.36]], 0.62)
	m.paint(c0, 0.77, 0.10); m.loft([sect(-1.25, [1.06, 1.10, 1.06, 1.45, 0.90, 1.50]), sect(-0.62, [1.08, 1.10, 1.10, 1.50, 0.82, 2.22]), sect(1.22, [1.08, 1.10, 1.10, 1.50, 0.84, 2.24]), sect(1.42, [1.05, 1.10, 1.06, 1.50, 0.80, 1.90])])
	for s in [-1.0, 1.0]:
		m.paint(dk, 0.80, 0.08); for z in [-1.72, 1.55]: m.box(Vector3(s * 0.98, 1.22, z), Vector3(0.44, 0.07, 1.30), 0.03); m.box(Vector3(s * 0.98, 1.08, z - 0.68), Vector3(0.44, 0.28, 0.05), 0.015)
		pane(m, Vector3(s * 0.42, 1.88, -0.97), Vector3(0.62, 0.52, 0.03), Basis(Vector3.RIGHT, 0.72))
		if hi:
			for z in [-0.28, 0.72]: door(m, s * 1.095, 1.42, z, 0.92, 0.94); pane(m, Vector3(s * 0.975, 1.86, z), Vector3(0.62, 0.42, 0.03), Basis(Vector3.BACK, s * 0.37) * Basis(Vector3.UP, -s * PI * 0.5))
			mirror(m, Vector3(s * 1.05, 1.55, -1.02)); step(m, Vector3(s * 1.05, 0.86, 0.2)); bag(m, Vector3(s * 0.62, 1.62, 1.98), Vector3(0.62, 0.40, 0.72), canvas().darkened(0.05 + s * 0.05)); m.paint(Color(0.13, 0.14, 0.08), 0.75, 0.1); can(m, Vector3(s * 0.95, 1.52, 2.62))
	lampset(m, Vector3(0.66, 1.22, -2.66), 0.095); tails(m, 0.85, 1.20, 2.58)
	if hi:
		m.paint(BLACK, 0.85); m.box(Vector3(0, 1.22, -2.735), Vector3(0.86, 0.24, 0.03)); m.paint(dk, 0.6, 0.2); for i in 7: m.box(Vector3(-0.36 + i * 0.12, 1.22, -2.755), Vector3(0.04, 0.26, 0.02), 0.006)
		m.paint(STEEL, 0.65, 0.45).box(Vector3(0, 0.86, -2.82), Vector3(1.9, 0.22, 0.14), 0.03); winch(m, Vector3(0, 0.88, -2.95)); grille(m, Vector3(0, 1.52, -1.75), 0.9, 0.55, 7, Basis(Vector3.RIGHT, -0.08)); tyre(m, Vector3(0.02, 1.62, 2.55), 0.46, 0.30, dk, false)
		m.paint(STEEL, 0.6, 0.4); for s in [-1.0, 1.0]: m.pipe([Vector3(s * 0.78, 2.26, -0.5), Vector3(s * 0.78, 2.36, -0.4), Vector3(s * 0.78, 2.36, 1.1), Vector3(s * 0.78, 2.26, 1.2)], 0.018, 5)
	var ex := PackedVector3Array([stack(m, Vector3(1.02, 1.35, -1.12), 0.75, 0.05)]); whip(m, Vector3(-0.85, 1.85, 1.32), 2.2); whip(m, Vector3(0.85, 1.85, 1.32), 1.8); m.team().box(Vector3(0, 1.50, -2.05), Vector3(0.62, 0.02, 0.22))
	var t := k(l); t.paint(c0, 0.74, 0.12).lathe(Vector3.ZERO, Vector3.UP, [[0, 0.48], [0.08, 0.48], [0.08, 0.40], [0.02, 0.38], [0.02, 0]], 22); t.paint(c0, 0.78, 0.1)
	for a in 4: var b := Basis(Vector3.UP, [-0.62, 0.62, -1.75, 1.75][a]); t.xf = Transform3D(b, b * Vector3(0, 0.36, -0.50)); t.box(Vector3.ZERO, Vector3(0.56, 0.52, 0.04), 0.015); if hi and a < 2: pane(t, b * Vector3(0, 0.44, -0.53), Vector3(0.24, 0.16, 0.02), b)
	O(t); t.team().box(Vector3(0, 0.06, 0.62), Vector3(0.45, 0.02, 0.2))
	var g := k(l); g.paint(Color(0.05, 0.05, 0.05), 0.5, 0.5).box(Vector3(0, 0, 0.05), Vector3(0.12, 0.15, 0.62), 0.015); g.lathe(Vector3(0, 0.01, -0.25), Vector3.FORWARD, [[0, 0.035], [0.55, 0.033], [0.55, 0.022], [1.05, 0.02], [1.05, 0.032], [1.18, 0.032], [1.18, 0]], 10); g.paint(Color(0.13, 0.14, 0.08), 0.7, 0.15).box(Vector3(-0.17, -0.02, 0.0), Vector3(0.18, 0.2, 0.32), 0.02); g.paint(STEEL, 0.5, 0.5); for s in [-1.0, 1.0]: g.cyl(Vector3(s * 0.05, 0, 0.35), Vector3(s * 0.10, 0.02, 0.48), 0.018, 0.018, 6)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 2.24, 0.25), "bp": Vector3(0, 0.42, -0.35), "muzzle": 1.5, "ex": ex}

## Lorry chassis: frame, wheels, tanks, bumper. The cab comes on top.
static func frame(m: MeshKit, zs: Array, r: float, x: float, z0: float, z1: float, w := 0.40) -> void:
	for s in [-1.0, 1.0]:
		for z in zs: tyre(m, Vector3(s * (x - w * 0.5), r, z), r, w, dk)
		m.paint(BLACK, 0.85, 0.3).box(Vector3(s * 0.42, r + 0.36, (z0 + z1) * 0.5), Vector3(0.10, 0.26, z1 - z0), 0.01)
		if m.lod == 0: m.paint(Color(0.04, 0.038, 0.035), 0.95).box(Vector3(s * (x - w * 0.5), r + 0.02, z1 - 0.02), Vector3(w, 0.5, 0.02))
	m.paint(BLACK, 0.85, 0.3); for z in zs: m.cyl(Vector3(-x + w, r, z), Vector3(x - w, r, z), 0.085, 0.085, 8); m.ball(Vector3(0, r, z), Vector3(0.25, 0.23, 0.25), 10)
	m.cyl(Vector3(0, r + 0.12, zs[0]), Vector3(0, r + 0.05, zs[-1]), 0.05, 0.05, 6); tails(m, x - 0.22, r + 0.42, z1 + 0.02); m.paint(STEEL, 0.65, 0.4).box(Vector3(0, r + 0.32, z1), Vector3(x * 1.7, 0.16, 0.08), 0.015)
static func tanks(m: MeshKit, x: float, y: float, z0: float, z1: float) -> void:
	for s in [-1.0, 1.0]: m.paint(STEEL.lerp(c0, 0.6), 0.6, 0.3).cyl(Vector3(s * x, y, z0), Vector3(s * x, y, z1), 0.27, 0.27, 18); m.paint(STEEL, 0.6, 0.5); if m.lod == 0: for q in [0.25, 0.75]: m.cyl(Vector3(s * x, y, lerpf(z0, z1, q) - 0.02), Vector3(s * x, y, lerpf(z0, z1, q) + 0.02), 0.28, 0.28, 18)
## Flat-fronted cab over the engine, with two (or four) doors.
static func cab(m: MeshKit, z0: float, z1: float, w: float, y0: float, y1: float, rake := 0.10, armour := false) -> void:
	var ym := lerpf(y0, y1, 0.45); m.paint(c0, 0.72, 0.12).loft([sect(z0, [w - 0.06, y0, w, ym - 0.05, w - 0.04, ym]), sect(z0 + rake, [w, y0, w, ym, w - 0.06, y1 - 0.12]), sect(z0 + rake + 0.18, [w, y0, w, ym, w - 0.10, y1]), sect(z1, [w, y0, w, ym, w - 0.10, y1])])
	var h := y1 - ym - 0.22; var tl := atan2(rake, y1 - 0.12 - ym); for s in [-1.0, 1.0]: pane(m, Vector3(s * w * 0.47, ym + h * 0.5 + 0.06, z0 + rake * 0.5 - 0.01), Vector3(w * 0.80, h * (0.72 if armour else 0.92), 0.03), Basis(Vector3.RIGHT, tl))
	for s in [-1.0, 1.0]:
		var zc := (z0 + rake + z1) * 0.5 + 0.02; pane(m, Vector3(s * (w - 0.045), ym + h * 0.5 + 0.04, zc), Vector3((z1 - z0 - rake) * 0.58, h * (0.68 if armour else 0.85), 0.03), Basis(Vector3.BACK, s * 0.07) * Basis(Vector3.UP, -s * PI * 0.5))
		if m.lod == 0: door(m, s * (w + 0.005), (y0 + ym) * 0.5 + 0.02, zc, (ym - y0) * 0.92, (z1 - z0 - rake) * 0.78); mirror(m, Vector3(s * (w - 0.02), ym + 0.05, z0 + 0.12)); step(m, Vector3(s * (w - 0.08), y0 - 0.06, zc))
	m.paint(STEEL, 0.65, 0.45).box(Vector3(0, y0 - 0.02, z0 - 0.08), Vector3(w * 2.02, 0.26, 0.16), 0.03); lampset(m, Vector3(w * 0.74, y0 + 0.24, z0 - 0.02), 0.105)
	if m.lod == 0:
		m.paint(BLACK, 0.85).box(Vector3(0, y0 + 0.36, z0 - 0.012), Vector3(w * 0.95, 0.26, 0.03)); m.paint(dk, 0.6, 0.2); for i in 4: m.box(Vector3(0, y0 + 0.27 + i * 0.06, z0 - 0.03), Vector3(w * 0.95, 0.022, 0.03), 0.006)
		m.paint(BLACK, 0.7, 0.2); for i in 3: m.pipe([Vector3(-w * 0.6 + i * w * 0.6, ym + 0.05, z0 - 0.02), Vector3(-w * 0.35 + i * w * 0.6, ym + 0.05 + h * 0.55, z0 + rake * 0.55 - 0.03)], 0.010, 4)
		hatch(m, Vector3(w * 0.42, y1 + 0.005, (z0 + rake + z1) * 0.5 + 0.1), 0.27, c0); tow(m, w * 0.55, y0 - 0.10, z0 - 0.15, -1); roll(m, Vector3(-w * 0.75, y1 + 0.10, z1 - 0.16), Vector3(w * 0.05, y1 + 0.10, z1 - 0.16), 0.10, canvas())
	m.team().box(Vector3(-w * 0.36, y1 + 0.012, (z0 + rake + z1) * 0.5 - 0.02), Vector3(w * 0.62, 0.02, 0.36))

static func us_truck(l: int) -> Dictionary:                                 # long eight-wheeler with a crane
	var m := k(l); var hi := l == 0; frame(m, [-2.75, -1.55, 1.45, 2.65], 0.56, 1.22, -3.5, 3.75); cab(m, -3.95, -2.35, 1.20, 1.0, 2.55, 0.14); tanks(m, 1.0, 0.88, -0.75, 0.6)
	m.paint(c0, 0.76, 0.12).box(Vector3(0, 1.45, -1.75), Vector3(2.3, 0.85, 1.05), 0.04); if hi: for s in [-1.0, 1.0]: grille(m, Vector3(s * 1.155, 1.45, -1.75), 0.55, 0.8, 8, Basis(Vector3.UP, PI * 0.5 * s) * Basis(Vector3.RIGHT, PI * 0.5)); grille(m, Vector3(0, 1.885, -1.75), 1.6, 0.7, 8)
	var ex := PackedVector3Array([stack(m, Vector3(-1.02, 1.85, -1.42), 0.85)]); m.paint(Color(0.075, 0.07, 0.065), 0.85, 0.2).box(Vector3(0, 1.18, 1.25), Vector3(2.44, 0.10, 4.95), 0.01)
	m.paint(dk, 0.78, 0.1); for s in [-1.0, 1.0]: m.box(Vector3(s * 1.21, 1.40, 1.25), Vector3(0.05, 0.36, 4.95), 0.01); if hi: for i in 9: m.box(Vector3(s * 1.245, 1.40, -1.1 + i * 0.6), Vector3(0.03, 0.40, 0.06), 0.008)
	m.box(Vector3(0, 1.40, 3.72), Vector3(2.44, 0.36, 0.05), 0.01)
	var v := canvas(); bag(m, Vector3(0, 1.82, 0.1), Vector3(2.05, 1.18, 1.65), v); bag(m, Vector3(0, 1.72, 1.85), Vector3(2.05, 1.0, 1.55), v.darkened(0.12)); if hi: m.paint(Color(0.10, 0.08, 0.05), 0.95); for z in [-0.4, 0.55, 1.4, 2.25]: m.pipe([Vector3(-1.2, 1.35, z), Vector3(-1.02, 2.38, z), Vector3(1.02, 2.38, z), Vector3(1.2, 1.35, z)], 0.02, 5)
	Models.crate(m, Vector3(-0.55, 1.58, 3.15), 0.72); Models.crate(m, Vector3(0.50, 1.55, 3.18), 0.64)
	m.paint(dk, 0.7, 0.2).cyl(Vector3(0.55, 1.2, -1.02), Vector3(0.55, 2.25, -1.02), 0.13, 0.11, 12); m.slab(P([-0.1, -0.1, 0.1, -0.1, 0.14, 0.12, -0.06, 0.12]), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.35, 2.36, -1.02)), 1.9, 0.02); m.paint(STEEL, 0.5, 0.6).cyl(Vector3(0.45, 2.0, -1.02), Vector3(-0.35, 2.34, -1.02), 0.05, 0.05, 8); m.cyl(Vector3(-1.2, 2.28, -1.02), Vector3(-1.2, 1.98, -1.02), 0.015, 0.015, 5)
	whip(m, Vector3(0.95, 2.55, -2.5), 1.9); return {"hull": m.done(), "ex": ex}
static func cn_truck(l: int) -> Dictionary:                                 # six wheels, stake sides, drums and netting
	var m := k(l); var hi := l == 0; frame(m, [-2.35, 1.35, 2.50], 0.54, 1.18, -3.1, 3.45); cab(m, -3.35, -1.70, 1.15, 0.95, 2.40, 0.06); tanks(m, 0.95, 0.85, -1.15, 0.05); star(m, Vector3(0, 1.30, -3.40), 0.13, Color(0.62, 0.05, 0.03), Basis(Vector3.RIGHT, -PI * 0.5))
	var ex := PackedVector3Array([stack(m, Vector3(1.0, 1.1, -1.48), 1.30, 0.065)]); m.paint(Color(0.16, 0.115, 0.075), 0.95).box(Vector3(0, 1.10, 1.05), Vector3(2.34, 0.08, 4.70)); m.paint(dk, 0.78, 0.1)
	for s in [-1.0, 1.0]:
		for y in 3: m.box(Vector3(s * 1.17, 1.32 + y * 0.30, 1.05), Vector3(0.035, 0.17, 4.70), 0.008)
		for i in 6: m.box(Vector3(s * 1.20, 1.58, -1.22 + i * 0.91), Vector3(0.045, 1.0, 0.07), 0.008)
	for y in 3: for z in [-1.28, 3.38]: m.box(Vector3(0, 1.32 + y * 0.30, z), Vector3(2.34, 0.17, 0.035), 0.008)
	for i in 6: var p := Vector3(-0.72 + (i % 3) * 0.72, 1.14, -0.72 + (i / 3) * 0.78); m.paint(Color(0.10, 0.17, 0.12) if i % 2 else Color(0.22, 0.10, 0.05), 0.55, 0.4).lathe(p, Vector3.UP, [[0, 0.31], [0.05, 0.33], [0.32, 0.31], [0.34, 0.33], [0.62, 0.31], [0.64, 0.33], [0.94, 0.33], [0.94, 0.28], [0.92, 0]], 16)
	Models.crate(m, Vector3(-0.58, 1.55, 1.25), 0.82); Models.crate(m, Vector3(0.38, 1.50, 1.30), 0.72); Models.crate(m, Vector3(0.62, 1.48, 2.25), 0.7); bag(m, Vector3(-0.35, 1.50, 2.45), Vector3(1.2, 0.75, 1.1), canvas()); Models.crate(m, Vector3(-0.2, 2.18, 1.3), 0.58); whip(m, Vector3(-0.95, 2.40, -1.9), 1.7)
	return {"hull": m.done(), "ex": ex}
static func nu_truck(l: int) -> Dictionary:                                 # bonnet, stakes, logs and a loading claw
	var m := k(l); var hi := l == 0; frame(m, [-2.55, 1.40, 2.60], 0.58, 1.20, -3.3, 3.55); m.paint(c0, 0.72, 0.12)
	m.loft([sect(-3.72, [0.78, 1.02, 0.78, 1.52, 0.62, 1.62]), sect(-3.62, [0.86, 1.0, 0.86, 1.62, 0.68, 1.72]), sect(-2.35, [0.98, 1.0, 1.0, 1.68, 0.80, 1.82])]); for s in [-1.0, 1.0]: m.box(Vector3(s * 1.02, 1.28, -2.62), Vector3(0.38, 0.08, 1.45), 0.03); m.box(Vector3(s * 1.02, 1.08, -3.36), Vector3(0.38, 0.42, 0.06), 0.02)
	cab(m, -2.42, -1.05, 1.12, 1.02, 2.62, 0.30); m.paint(STEEL, 0.65, 0.45).box(Vector3(0, 0.96, -3.86), Vector3(2.3, 0.28, 0.18), 0.04); lampset(m, Vector3(0.98, 1.34, -3.45), 0.11); if hi: grille(m, Vector3(0, 1.32, -3.73), 1.2, 0.48, 7, Basis(Vector3.RIGHT, -PI * 0.5))
	if hi: m.paint(STEEL, 0.5, 0.5); m.pipe([Vector3(-0.75, 1.1, -3.98), Vector3(-0.75, 1.75, -3.92), Vector3(0.75, 1.75, -3.92), Vector3(0.75, 1.1, -3.98)], 0.035, 8); m.cyl(Vector3(-0.75, 1.42, -3.95), Vector3(0.75, 1.42, -3.95), 0.03, 0.03, 8)
	var ex := PackedVector3Array([stack(m, Vector3(-1.02, 1.15, -0.85), 1.55, 0.07)]); tanks(m, 0.95, 0.9, -0.75, 0.4); m.paint(dk, 0.7, 0.2)
	for z in [-0.15, 1.35, 3.0]:
		m.box(Vector3(0, 1.22, z), Vector3(2.4, 0.16, 0.18), 0.02); for s in [-1.0, 1.0]: m.box(Vector3(s * 1.14, 1.95, z), Vector3(0.11, 1.5, 0.15), 0.02)
	var y := 1.52
	for r: int in [5, 4, 5, 3]:
		for i in r: var x := (i - (r - 1) * 0.5) * 0.43; var q := 0.205 + 0.012 * ((i * 7 + r) % 3); var o := 0.05 * ((i * 5 + r * 3) % 4); m.paint(Color(0.15, 0.10, 0.065).lightened(0.03 * ((i + r) % 3)), 0.95).cyl(Vector3(x, y, -0.62 - o), Vector3(x, y, 3.62 + o), q, q * 0.94, 11, false); m.paint(Color(0.52, 0.36, 0.20), 0.85); m.cyl(Vector3(x, y, -0.60 - o), Vector3(x, y, -0.63 - o), q * 0.97, q * 0.97, 11); m.cyl(Vector3(x, y, 3.60 + o), Vector3(x, y, 3.63 + o), q * 0.91, q * 0.91, 11)
		y += 0.37
	m.paint(Color(0.55, 0.20, 0.03), 0.5, 0.2).cyl(Vector3(0, 1.3, -0.55), Vector3(0, 2.95, -0.55), 0.13, 0.11, 12); m.pipe([Vector3(0, 2.9, -0.55), Vector3(0, 3.35, 0.45), Vector3(0, 3.12, 1.75)], 0.09, 8); m.paint(BLACK, 0.6, 0.4).box(Vector3(0, 2.98, 1.85), Vector3(0.16, 0.24, 0.16), 0.03); for s in [-1.0, 1.0]: m.pipe([Vector3(s * 0.08, 2.9, 1.85), Vector3(s * 0.34, 2.72, 1.85), Vector3(s * 0.12, 2.60, 1.85)] if hi else [Vector3(0, 2.9, 1.85), Vector3(s * 0.3, 2.7, 1.85)], 0.04, 6)
	whip(m, Vector3(0.95, 2.6, -1.2), 1.8); return {"hull": m.done(), "ex": ex}

static func us_himars(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0; frame(m, [-2.45, 0.95, 2.15], 0.56, 1.20, -3.2, 3.25); cab(m, -3.62, -1.55, 1.17, 0.98, 2.40, 0.42, true); tanks(m, 0.98, 0.86, -1.15, 0.0); var ex := PackedVector3Array([stack(m, Vector3(1.02, 1.15, -1.32), 1.15, 0.07)])
	m.paint(c0, 0.76, 0.12).box(Vector3(0, 1.18, 1.05), Vector3(2.3, 0.18, 4.2), 0.02); for s in [-1.0, 1.0]: m.box(Vector3(s * 1.0, 0.98, 3.05), Vector3(0.30, 0.42, 0.42), 0.03); m.paint(STEEL, 0.5, 0.5).cyl(Vector3(s * 1.0, 0.8, 3.05), Vector3(s * 1.0, 0.45, 3.05), 0.07, 0.07, 10); m.box(Vector3(s * 1.0, 0.44, 3.05), Vector3(0.36, 0.04, 0.36), 0.01); m.paint(c0, 0.76, 0.12)
	whip(m, Vector3(-0.98, 2.40, -1.75), 2.0); if hi: tools(m, 1.05, 1.29, -0.8, 0.6)
	var t := k(l); t.paint(dk, 0.72, 0.15).lathe(Vector3(0, -0.03, 0), Vector3.UP, [[0, 0.85], [0.16, 0.82], [0.22, 0.62], [0.22, 0]], 22); for s in [-1.0, 1.0]: t.paint(c0, 0.74, 0.14); t.slab(P([-0.55, 0.15, -0.35, 0.72, 0.15, 0.80, 0.75, 0.15]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * 0.72, 0, 0.55)), 0.14, 0.02)
	t.team().box(Vector3(0, 0.21, -0.45), Vector3(0.4, 0.02, 0.2))
	var g := k(l); g.paint(c0, 0.74, 0.14).box(Vector3(0, 0.40, -0.35), Vector3(1.98, 0.12, 3.6), 0.02); g.paint(dk, 0.7, 0.2); for s in [-1.0, 1.0]: g.box(Vector3(s * 0.98, 0.0, -0.35), Vector3(0.12, 0.92, 3.6), 0.03); g.paint(STEEL, 0.5, 0.5).cyl(Vector3(s * 0.55, -0.35, 0.9), Vector3(s * 0.55, -0.60, 0.15), 0.07, 0.07, 10)
	for i in 6:
		var p := Vector3((i % 3 - 1) * 0.60, (i / 3) * 0.42 - 0.20, 0); g.paint(c0.lightened(0.05), 0.72, 0.08).lathe(p + Vector3(0, 0, 1.55), Vector3.FORWARD, [[0, 0.0], [0, 0.20], [3.85, 0.20], [3.85, 0.17], [3.78, 0.16], [3.78, 0]], 16)
		g.paint(Color(0.30, 0.10, 0.05), 0.7).cyl(p + Vector3(0, 0, -2.235), p + Vector3(0, 0, -2.24), 0.15, 0.15, 14); if hi: g.paint(STEEL, 0.6, 0.4); for z in [-1.6, -0.35, 0.9]: g.cyl(p + Vector3(0, 0, z), p + Vector3(0, 0, z + 0.07), 0.212, 0.212, 16)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.28, 1.2), "bp": Vector3(0, 0.82, 0.3), "muzzle": 2.3, "ex": ex}

## Heavy eight-wheeled Chinese chassis with a low cab in front.
static func cn8(l: int, deck := true) -> MeshKit:
	var m := k(l); var hi := l == 0; frame(m, [-2.85, -1.60, 1.35, 2.60], 0.58, 1.32, -3.4, 3.85, 0.42); m.paint(c0, 0.72, 0.12)
	m.loft([sect(-4.05, [1.05, 0.95, 1.08, 1.35, 1.0, 1.42]), sect(-3.62, [1.25, 0.85, 1.28, 1.38, 0.98, 2.02]), sect(-3.42, [1.28, 0.85, 1.30, 1.40, 1.05, 2.12]), sect(-2.15, [1.28, 1.05, 1.30, 1.40, 1.08, 2.12])]); for s in [-1.0, 1.0]:
		pane(m, Vector3(s * 0.52, 1.72, -3.86), Vector3(0.90, 0.60, 0.03), Basis(Vector3.RIGHT, 0.62)); pane(m, Vector3(s * 1.185, 1.75, -2.95), Vector3(0.72, 0.46, 0.03), Basis(Vector3.BACK, s * 0.32) * Basis(Vector3.UP, -s * PI * 0.5)); m.paint(dk, 0.8, 0.08).box(Vector3(s * 1.12, 1.26, -2.2), Vector3(0.42, 0.07, 2.6), 0.03)
		if hi: door(m, s * 1.305, 1.22, -3.0, 0.52, 0.85); mirror(m, Vector3(s * 1.15, 1.62, -3.55)); step(m, Vector3(s * 1.25, 0.80, -3.45)); smokes(m, Vector3(s * 0.95, 1.55, -3.72), s, 3, 0.2)
	lampset(m, Vector3(0.88, 1.12, -4.02), 0.11); m.paint(STEEL, 0.65, 0.45).box(Vector3(0, 0.84, -4.08), Vector3(2.45, 0.26, 0.16), 0.03); tow(m, 0.6, 0.78, -4.12, -1); star(m, Vector3(0, 1.18, -4.075), 0.12, Color(0.62, 0.05, 0.03), Basis(Vector3.RIGHT, -PI * 0.5)); tanks(m, 1.02, 0.88, -0.75, 0.55)
	m.team().box(Vector3(-0.45, 2.13, -2.75), Vector3(0.75, 0.02, 0.4)); if hi: hatch(m, Vector3(0.55, 2.12, -2.7), 0.28, c0)
	if deck: m.paint(c0, 0.76, 0.12).box(Vector3(0, 1.22, 0.95), Vector3(2.45, 0.14, 5.8), 0.02); if hi: for s in [-1.0, 1.0]: tools(m, s * 1.10, 1.30, -1.2, 0.8); m.paint(lt, 0.78, 0.1).box(Vector3(s * 1.12, 0.92, 0.95), Vector3(0.40, 0.42, 0.62), 0.03)
	return m
static func cn_mlrs(l: int) -> Dictionary:
	var m := cn8(l); var hi := l == 0; var ex := PackedVector3Array([stack(m, Vector3(1.12, 1.35, -1.92), 0.95, 0.075)]); whip(m, Vector3(-1.0, 2.12, -2.3), 2.1); m.paint(c0, 0.75, 0.12).box(Vector3(0, 1.62, -1.65), Vector3(2.1, 0.68, 0.72), 0.04)
	for s in [-1.0, 1.0]: for z in [-0.4, 3.5]: m.paint(STEEL, 0.5, 0.5).cyl(Vector3(s * 1.12, 1.0, z), Vector3(s * 1.12, 0.42, z), 0.08, 0.08, 10); m.box(Vector3(s * 1.12, 0.40, z), Vector3(0.40, 0.05, 0.40), 0.01)
	var t := k(l); t.paint(dk, 0.72, 0.15).lathe(Vector3(0, -0.03, 0), Vector3.UP, [[0, 0.92], [0.16, 0.90], [0.24, 0.7], [0.24, 0]], 22); for s in [-1.0, 1.0]: t.paint(c0, 0.74, 0.14); t.slab(P([-0.6, 0.15, -0.3, 0.66, 0.2, 0.72, 0.9, 0.15]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * 0.78, 0, 0.75)), 0.16, 0.02)
	t.team().box(Vector3(0, 0.23, -0.5), Vector3(0.45, 0.02, 0.22)); var g := k(l)
	for i in 4:
		var p := Vector3((i % 2) * 1.02 - 0.51, (i / 2) * 0.98 - 0.40, 0); g.paint(c0.lightened(0.02), 0.72, 0.1).lathe(p + Vector3(0, 0, 1.75), Vector3.FORWARD, [[0, 0], [0, 0.44], [0.10, 0.46], [5.0, 0.46], [5.0, 0.40], [4.9, 0.38], [4.9, 0]], 22); g.paint(Color(0.38, 0.05, 0.03), 0.6).lathe(p + Vector3(0, 0, -3.1), Vector3.FORWARD, [[0, 0.30], [0.12, 0.16], [0.2, 0.0]], 16)
		g.paint(STEEL.lerp(c0, 0.4), 0.6, 0.35); if hi: for z in [-2.9, -1.6, -0.2, 1.2]: g.cyl(p + Vector3(0, 0, z), p + Vector3(0, 0, z + 0.10), 0.485, 0.485, 22)
	g.paint(dk, 0.7, 0.2); for z in [-2.0, 0.4]: g.box(Vector3(0, 0.09, z), Vector3(2.05, 0.10, 0.22), 0.02); g.box(Vector3(0, 0.09, z), Vector3(0.10, 1.9, 0.22), 0.02)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.29, 1.5), "bp": Vector3(0, 1.12, 0.35), "muzzle": 3.3, "ex": ex}
static func cn_hpm(l: int) -> Dictionary:
	var m := cn8(l); var hi := l == 0; var ex := PackedVector3Array([stack(m, Vector3(1.12, 1.35, -1.92), 0.95, 0.075)]); whip(m, Vector3(-1.0, 2.12, -2.3), 2.1); m.paint(c0, 0.75, 0.12).box(Vector3(0, 1.90, -0.95), Vector3(2.3, 1.22, 2.0), 0.05); m.box(Vector3(0, 1.62, 3.15), Vector3(2.3, 0.66, 1.2), 0.04)
	if hi: for s in [-1.0, 1.0]: grille(m, Vector3(s * 1.155, 1.95, -1.35), 0.8, 0.85, 10, Basis(Vector3.UP, PI * 0.5 * s) * Basis(Vector3.RIGHT, PI * 0.5)); door(m, s * 1.155, 1.9, -0.45, 0.95, 0.62); m.paint(Color(0.55, 0.42, 0.03), 0.6).box(Vector3(s * 1.16, 2.25, -0.45), Vector3(0.012, 0.18, 0.2)); m.paint(BLACK, 0.6); m.pipe([Vector3(s * 0.6, 2.5, -0.4), Vector3(s * 0.6, 2.62, 0.2), Vector3(s * 0.45, 1.9, 0.75)], 0.045, 8)
	if hi: grille(m, Vector3(0, 1.955, 3.15), 1.7, 0.9, 10); m.paint(BLACK, 0.8, 0.3).cyl(Vector3(0, 2.51, -1.1), Vector3(0, 2.56, -1.1), 0.5, 0.48, 22)
	var t := k(l); t.paint(dk, 0.72, 0.15).lathe(Vector3(0, -0.03, 0), Vector3.UP, [[0, 0.8], [0.16, 0.78], [0.25, 0.5], [0.95, 0.42], [0.95, 0]], 22); for s in [-1.0, 1.0]: t.paint(c0, 0.74, 0.14).box(Vector3(s * 0.62, 1.18, 0.05), Vector3(0.2, 1.05, 0.55), 0.04); t.box(Vector3(s * 0.4, 0.78, 0.05), Vector3(0.5, 0.2, 0.5), 0.03)
	t.team().box(Vector3(0, 0.955, 0.0), Vector3(0.4, 0.02, 0.25)); var g := k(l)                    # one big plate of emitters with a dark honeycomb
	g.paint(c0, 0.70, 0.14).box(Vector3(0, 0.42, 0.06), Vector3(2.75, 2.05, 0.30), 0.10); g.paint(Color(0.055, 0.06, 0.065), 0.35, 0.3).box(Vector3(0, 0.42, -0.10), Vector3(2.52, 1.84, 0.03), 0.01); g.paint(Color(0.16, 0.17, 0.17), 0.4, 0.5); if hi: for i in 11: for j in 8: g.cyl(Vector3(-1.13 + i * 0.226, -0.38 + j * 0.23, -0.11), Vector3(-1.13 + i * 0.226, -0.38 + j * 0.23, -0.145), 0.085, 0.06, 6)
	g.paint(dk, 0.7, 0.2).box(Vector3(0, 0.42, 0.32), Vector3(1.2, 1.0, 0.36), 0.05); if hi: g.paint(STEEL, 0.55, 0.5); for i in 7: g.box(Vector3(-0.48 + i * 0.16, 0.42, 0.53), Vector3(0.03, 0.9, 0.08))
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.29, 1.55), "bp": Vector3(0, 1.45, 0.05), "muzzle": 0.5, "ex": ex}
static func cn_mother(l: int) -> Dictionary:
	var m := cn8(l); var hi := l == 0; var ex := PackedVector3Array([stack(m, Vector3(1.12, 1.35, -1.92), 1.05, 0.075)]); whip(m, Vector3(-1.0, 2.12, -2.3), 2.4); whip(m, Vector3(0.0, 2.12, -2.3), 1.7)
	m.paint(c0, 0.75, 0.12).box(Vector3(0, 1.90, 0.98), Vector3(2.4, 1.24, 5.2), 0.05); m.paint(dk, 0.75, 0.15)
	for r in 3: for c in 2:                                       # six launch cells in the roof; four open with a drone inside
		var p := Vector3(c * 1.12 - 0.56, 2.52, -0.80 + r * 1.62); m.paint(BLACK, 0.9).box(p, Vector3(0.98, 0.03, 1.40)); m.paint(lt, 0.75, 0.12); for e in [-1.0, 1.0]: m.box(p + Vector3(e * 0.51, 0.03, 0), Vector3(0.05, 0.08, 1.48), 0.012); m.box(p + Vector3(0, 0.03, e * 0.72), Vector3(1.06, 0.08, 0.05), 0.012)
		if (r + c) % 3 != 2:
			T(m, Basis(Vector3.BACK, -0.95 if c == 0 else 0.95), p + Vector3(c * 1.06 - 0.53, 0.05, 0)); m.paint(lt, 0.75, 0.12).box(Vector3(-0.48 if c == 0 else 0.48, 0, 0), Vector3(0.96, 0.05, 1.40), 0.015); O(m)
			m.paint(Color(0.09, 0.09, 0.09), 0.5, 0.3).box(p + Vector3(0, 0.12, 0), Vector3(0.24, 0.12, 0.42), 0.03); for q in 4: var a := PI * 0.25 + q * PI * 0.5; var u := Vector3(cos(a) * 0.36, 0.16, sin(a) * 0.46); m.cyl(p + Vector3(0, 0.13, 0), p + u, 0.02, 0.02, 5); m.lathe(p + u, Vector3.UP, [[0, 0.04], [0.06, 0.04], [0.06, 0.20], [0.07, 0.20], [0.07, 0]], 12)
		else: m.paint(lt, 0.75, 0.12).box(p + Vector3(0, 0.06, 0), Vector3(1.0, 0.05, 1.42), 0.015)
	if hi:
		for s in [-1.0, 1.0]:
			for i in 7: m.paint(dk, 0.75, 0.15).box(Vector3(s * 1.21, 1.9, -1.45 + i * 0.81), Vector3(0.04, 1.16, 0.07), 0.01)
			grille(m, Vector3(s * 1.215, 1.75, 2.95), 0.62, 0.7, 8, Basis(Vector3.UP, PI * 0.5 * s) * Basis(Vector3.RIGHT, PI * 0.5)); m.paint(Color(0.10, 0.24, 0.26), 0.6).box(Vector3(s * 1.212, 2.28, 0.9), Vector3(0.02, 0.10, 3.4))
		ladder(m, Vector3(0.7, 1.2, 3.62), 1.3); m.paint(dk, 0.75, 0.15).box(Vector3(-0.3, 1.85, 3.60), Vector3(1.0, 1.05, 0.05), 0.02)
	m.paint(STEEL, 0.6, 0.4).cyl(Vector3(0, 2.1, -1.75), Vector3(0, 3.35, -1.75), 0.06, 0.045, 10); m.turn(12, Vector3(0, 3.3, -1.75)); m.paint(lt, 0.6, 0.15).box(Vector3(0, 3.5, -1.75), Vector3(0.62, 0.34, 0.10), 0.03); m.still(); m.team().box(Vector3(0, 2.545, 3.42), Vector3(1.4, 0.02, 0.14))
	return {"hull": m.done(), "ex": ex}

static func nu_patrol(l: int) -> Dictionary:                                # low wedge with a V belly
	var m := k(l); var hi := l == 0
	shell(m, [-1.62, 1.55], 0.56, 1.15, 0.36, [[-2.75, 0.70, 0.95, 0.80, 1.02, 0.68, 1.08], [-2.35, 0.85, 0.88, 0.98, 1.10, 0.82, 1.32], [-1.15, 0.92, 0.95, 1.06, 1.16, 0.90, 1.52], [-0.35, 0.94, 0.95, 1.08, 1.22, 0.72, 2.02], [1.35, 0.94, 0.95, 1.08, 1.22, 0.72, 2.02], [2.35, 0.90, 0.95, 1.04, 1.22, 0.78, 1.62], [2.52, 0.82, 0.98, 0.95, 1.20, 0.74, 1.50]], 0.60)
	for s in [-1.0, 1.0]:
		pane(m, Vector3(s * 0.40, 1.78, -0.77), Vector3(0.58, 0.46, 0.03), Basis(Vector3.RIGHT, 0.96)); m.paint(dk, 0.8, 0.08); for z in [-1.62, 1.55]: m.box(Vector3(s * 0.99, 1.20, z), Vector3(0.38, 0.06, 1.22), 0.025)
		if hi:
			for z in [-0.05, 0.85]: pane(m, Vector3(s * 0.905, 1.66, z), Vector3(0.52, 0.34, 0.03), Basis(Vector3.BACK, s * 0.42) * Basis(Vector3.UP, -s * PI * 0.5))
			door(m, s * 1.05, 1.12, 0.0, 0.30, 0.8); mirror(m, Vector3(s * 0.95, 1.40, -1.05)); smokes(m, Vector3(s * 0.80, 1.40, -1.15), s, 3); m.paint(Color(0.35, 0.28, 0.12), 0.7, 0.1); m.xf = Transform3D(Basis(Vector3.RIGHT, 0.06), Vector3(s * 1.09, 1.36, 0.45)); m.box(Vector3.ZERO, Vector3(0.05, 0.10, 1.9), 0.02); O(m)       # skis along the side
			bag(m, Vector3(s * 0.45, 1.85, 1.92), Vector3(0.7, 0.36, 0.62), canvas().darkened(0.06 + 0.05 * s))
	lampset(m, Vector3(0.70, 1.12, -2.68), 0.09); tails(m, 0.80, 1.18, 2.55)
	if hi: winch(m, Vector3(0, 0.90, -2.82)); m.paint(STEEL, 0.65, 0.45).box(Vector3(0, 0.80, -2.72), Vector3(1.7, 0.18, 0.12), 0.03); grille(m, Vector3(0, 1.44, -1.70), 0.95, 0.75, 8, Basis(Vector3.RIGHT, -0.165)); tyre(m, Vector3(0.02, 1.30, 2.72), 0.44, 0.28, dk, false)
	var ex := PackedVector3Array([Vector3(1.1, 1.45, -1.0)]); whip(m, Vector3(-0.6, 1.98, 1.25), 2.3); whip(m, Vector3(0.6, 1.98, 1.25), 1.9); m.team().box(Vector3(0, 1.40, -1.95) if not hi else Vector3(0, 1.36, -2.18), Vector3(0.7, 0.02, 0.18))
	var t := k(l); t.paint(c0, 0.74, 0.12).lathe(Vector3.ZERO, Vector3.UP, [[0, 0.44], [0.07, 0.44], [0.07, 0]], 20); t.box(Vector3(0, 0.22, 0.08), Vector3(0.34, 0.32, 0.42), 0.03); sight(t, Vector3(0.28, 0.44, -0.02), Vector3(0.20, 0.24, 0.30)); t.team().box(Vector3(0, 0.39, 0.1), Vector3(0.28, 0.02, 0.28))
	var g := k(l); g.paint(Color(0.05, 0.05, 0.05), 0.5, 0.5).box(Vector3(0, 0, 0.05), Vector3(0.12, 0.15, 0.6), 0.015); g.lathe(Vector3(0, 0.01, -0.22), Vector3.FORWARD, [[0, 0.04], [0.6, 0.038], [0.6, 0.022], [1.05, 0.02], [1.05, 0.03], [1.15, 0.03], [1.15, 0]], 10); g.paint(c0, 0.7, 0.15).box(Vector3(-0.22, -0.02, 0.0), Vector3(0.22, 0.26, 0.42), 0.02)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 2.02, 0.35), "bp": Vector3(0, 0.48, -0.15), "muzzle": 1.45, "ex": ex}

## Six-wheeled Nordic hauler with a faceted armoured cab.
static func nu6(l: int, z1 := 3.6) -> MeshKit:
	var m := k(l); var hi := l == 0; frame(m, [-2.35, 1.15, 2.45], 0.60, 1.26, -3.0, z1, 0.42); m.paint(c0, 0.75, 0.12)
	m.loft([sect(-3.72, [0.92, 1.0, 1.0, 1.22, 0.92, 1.42]), sect(-3.30, [1.08, 0.92, 1.18, 1.38, 0.88, 2.18]), sect(-3.05, [1.10, 0.92, 1.20, 1.42, 0.92, 2.32]), sect(-1.85, [1.10, 1.05, 1.20, 1.42, 0.92, 2.32]), sect(-1.70, [1.05, 1.08, 1.14, 1.42, 0.86, 2.20])])
	for s in [-1.0, 1.0]:
		pane(m, Vector3(s * 0.42, 1.78, -3.55), Vector3(0.72, 0.46, 0.03), Basis(Vector3.RIGHT, 0.50)); pane(m, Vector3(s * 1.075, 1.84, -2.55), Vector3(0.62, 0.40, 0.03), Basis(Vector3.BACK, s * 0.30) * Basis(Vector3.UP, -s * PI * 0.5)); m.paint(dk, 0.8, 0.08).box(Vector3(s * 1.06, 1.32, -2.35), Vector3(0.42, 0.07, 1.4), 0.03)
		if hi: door(m, s * 1.17, 1.62, -2.55, 0.95, 0.85); mirror(m, Vector3(s * 1.02, 1.72, -3.18)); smokes(m, Vector3(s * 0.72, 2.0, -3.35), s, 4, 0.2)
	lampset(m, Vector3(0.80, 1.18, -3.72), 0.10); m.paint(STEEL, 0.65, 0.45).box(Vector3(0, 0.86, -3.72), Vector3(2.3, 0.26, 0.16), 0.03); tow(m, 0.55, 0.8, -3.76, -1); tanks(m, 0.98, 0.92, -1.25, 0.15); m.team().box(Vector3(0, 2.33, -2.35), Vector3(0.85, 0.02, 0.34)); if hi: hatch(m, Vector3(0.45, 2.32, -2.85), 0.26, c0)
	return m
static func nu_archer(l: int) -> Dictionary:
	var m := nu6(l); var hi := l == 0; m.paint(c0, 0.76, 0.12).box(Vector3(0, 1.28, 1.1), Vector3(2.35, 0.18, 4.9), 0.02); var ex := PackedVector3Array([stack(m, Vector3(-1.08, 1.4, -1.45), 0.95, 0.07)]); whip(m, Vector3(0.82, 2.3, -1.95), 2.2)
	m.paint(dk, 0.75, 0.14); for s in [-1.0, 1.0]: m.slab(P([3.3, 1.2, 3.75, 1.15, 4.05, 0.45, 3.75, 0.40, 3.1, 1.0]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * 0.85, 0, 0)), 0.18, 0.02); m.paint(STEEL, 0.6, 0.5).box(Vector3(0, 0.55, 3.95), Vector3(2.2, 0.55, 0.07), 0.02)
	if hi: for s in [-1.0, 1.0]: tools(m, s * 1.05, 1.38, -1.2, 0.4)
	m.paint(dk, 0.7, 0.2).box(Vector3(0, 2.45, -1.85), Vector3(0.36, 0.22, 0.24), 0.03)
	var t := k(l); t.paint(dk, 0.72, 0.15).lathe(Vector3(0, -0.03, 0), Vector3.UP, [[0, 0.95], [0.16, 0.92], [0.26, 0.7], [0.26, 0]], 24); t.paint(c0, 0.76, 0.12)
	for s in [-1.0, 1.0]: t.loft([sect(-0.55, [0.16, 0.2, 0.18, 0.7, 0.10, 0.98]), sect(0.2, [0.20, 0.2, 0.24, 0.8, 0.14, 1.38]), sect(1.75, [0.20, 0.2, 0.24, 0.8, 0.14, 1.38]), sect(1.95, [0.16, 0.3, 0.20, 0.8, 0.12, 1.25])].map(func(r): return r.map(func(q): return q + Vector3(s * 0.86, 0, 0)))); if hi: t.paint(lt, 0.78, 0.1); t.box(Vector3(s * 1.09, 0.78, 0.55), Vector3(0.05, 0.62, 0.9), 0.02); t.box(Vector3(s * 1.09, 0.78, 1.4), Vector3(0.05, 0.62, 0.62), 0.02); t.paint(c0, 0.76, 0.12)
	t.paint(dk, 0.76, 0.12).box(Vector3(0, 0.62, 1.55), Vector3(1.35, 0.85, 0.7), 0.04); roll(t, Vector3(-0.6, 1.18, 1.55), Vector3(0.6, 1.18, 1.55), 0.14, canvas()); t.team().box(Vector3(0.86, 1.385, 1.0), Vector3(0.22, 0.02, 0.6)); t.box(Vector3(-0.86, 1.385, 1.0), Vector3(0.22, 0.02, 0.6)); rcws(t, Vector3(0.86, 1.40, 0.35), dk)
	var g := k(l); g.paint(c0, 0.74, 0.14).box(Vector3(0, 0.0, 0.25), Vector3(0.95, 0.62, 1.5), 0.05); g.box(Vector3(0, 0.02, -0.7), Vector3(0.56, 0.46, 0.6), 0.05); cannon(g, -0.9, 6.1, 0.115, 0.5, 1); g.paint(STEEL, 0.5, 0.6); for s in [-1.0, 1.0]: g.cyl(Vector3(s * 0.22, 0.20, -0.6), Vector3(s * 0.17, 0.18, -2.6), 0.06, 0.06, 10)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.37, 1.45), "bp": Vector3(0, 1.12, -0.05), "muzzle": 7.3, "ex": ex}
static func nu_lynx(l: int) -> Dictionary:
	var m := nu6(l); var hi := l == 0; m.paint(c0, 0.76, 0.12).box(Vector3(0, 1.28, 1.1), Vector3(2.35, 0.18, 4.9), 0.02); m.box(Vector3(0, 1.72, -0.85), Vector3(2.2, 0.72, 0.95), 0.04); var ex := PackedVector3Array([stack(m, Vector3(-1.08, 1.4, -1.45), 0.95, 0.07)]); whip(m, Vector3(0.82, 2.3, -1.95), 2.2); whip(m, Vector3(-0.95, 2.05, -0.6), 1.7)
	m.paint(STEEL, 0.6, 0.4).cyl(Vector3(0, 2.05, -0.85), Vector3(0, 3.05, -0.85), 0.11, 0.09, 12); m.turn(12, Vector3(0, 3.0, -0.85)); m.xf = Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 3.42, -0.85)); m.paint(lt, 0.62, 0.14).box(Vector3.ZERO, Vector3(1.3, 0.82, 0.18), 0.06); m.paint(Color(0.10, 0.11, 0.10), 0.5).box(Vector3(0, 0, -0.10), Vector3(1.16, 0.70, 0.02)); if hi: m.paint(Color(0.07, 0.075, 0.07), 0.6); for i in 7: m.box(Vector3(-0.48 + i * 0.16, 0, -0.113), Vector3(0.012, 0.69, 0.012))
	O(m); m.still(); if hi: ladder(m, Vector3(0.9, 0.9, 3.62), 0.6); for s in [-1.0, 1.0]: grille(m, Vector3(s * 1.105, 1.72, -0.85), 0.5, 0.75, 8, Basis(Vector3.UP, PI * 0.5 * s) * Basis(Vector3.RIGHT, PI * 0.5))
	var t := k(l); t.paint(dk, 0.72, 0.15).lathe(Vector3(0, -0.03, 0), Vector3.UP, [[0, 0.85], [0.16, 0.82], [0.24, 0.55], [0.75, 0.40], [0.75, 0]], 22); t.team().box(Vector3(0, 0.755, 0.1), Vector3(0.35, 0.02, 0.3)); for s in [-1.0, 1.0]: smokes(t, Vector3(s * 0.55, 0.35, 0.3), s, 3, 1.4)
	var g := k(l); g.paint(STEEL, 0.6, 0.4).cyl(Vector3(-0.6, 0, 0), Vector3(0.6, 0, 0), 0.13, 0.13, 12); g.paint(dk, 0.7, 0.2).box(Vector3(0, 0.0, 0), Vector3(0.45, 0.45, 0.9), 0.05); g.paint(GLASS, 0.04, 0.4).box(Vector3(0, 0.06, -0.46), Vector3(0.3, 0.2, 0.02))
	for i in 8:
		g.xf = Transform3D(Basis(), Vector3([-0.92, -0.48, 0.48, 0.92][i % 4], 0.23 if i < 4 else -0.23, 0)); g.paint(c0.lightened(0.02), 0.72, 0.1).box(Vector3(0, 0, -0.15), Vector3(0.40, 0.40, 2.75), 0.05); g.paint(c0.darkened(0.3), 0.7).box(Vector3(0, 0, -1.54), Vector3(0.30, 0.30, 0.03), 0.02); g.paint(dk, 0.7, 0.2); if hi: for z in [-1.2, -0.2, 0.8]: g.box(Vector3(0, 0, z), Vector3(0.43, 0.43, 0.07), 0.02)
	O(g); return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.37, 1.65), "bp": Vector3(0, 0.95, 0), "muzzle": 1.6, "ex": ex}
static func nu_layer(l: int) -> Dictionary:
	var m := nu6(l); var hi := l == 0; var ex := PackedVector3Array([stack(m, Vector3(-1.08, 1.4, -1.45), 0.95, 0.07)]); whip(m, Vector3(0.82, 2.3, -1.95), 2.2); m.paint(c0, 0.76, 0.12).box(Vector3(0, 1.28, 1.1), Vector3(2.35, 0.18, 4.9), 0.02)
	m.paint(dk, 0.72, 0.18)
	for s in [-1.0, 1.0]:                                          # racks full of round mines
		for z in [-1.05, 0.25, 1.55]: m.box(Vector3(s * 1.12, 1.95, z), Vector3(0.07, 1.3, 0.09), 0.01)
		for y in 4: m.box(Vector3(s * 0.62, 1.42 + y * 0.32, 0.25), Vector3(1.0, 0.03, 2.65))
	for y in 4: for s in [-1.0, 1.0]: for i in (7 if hi else 4): m.paint(Color(0.155, 0.165, 0.10) if (i + y) % 3 else Color(0.22, 0.19, 0.11), 0.7, 0.15).lathe(Vector3(s * 0.68, 1.44 + y * 0.32, -0.92 + i * (0.38 if hi else 0.72)), Vector3.UP, [[0, 0.17], [0.09, 0.17], [0.11, 0.14], [0.11, 0.06], [0.14, 0.055], [0.14, 0]], 12)
	m.paint(c0, 0.76, 0.12).box(Vector3(0, 2.62, 0.25), Vector3(2.35, 0.06, 2.75), 0.02); m.paint(STEEL, 0.6, 0.4); for s in [-1.0, 1.0]: m.pipe([Vector3(s * 0.22, 1.75, 1.6), Vector3(s * 0.22, 1.55, 3.2), Vector3(s * 0.22, 0.28, 4.35)], 0.035, 6); m.paint(Color(0.45, 0.32, 0.03), 0.6); m.box(Vector3(s * 0.95, 1.55, 3.45), Vector3(0.28, 0.36, 0.05), 0.01); m.paint(STEEL, 0.6, 0.4)
	for i in 7: var z := lerpf(1.7, 4.3, i / 6.0); var y := 1.72 - 0.10 * i * 0.35 if z < 3.2 else lerpf(1.55, 0.3, (z - 3.2) / 1.15); m.cyl(Vector3(-0.25, y, z), Vector3(0.25, y, z), 0.04, 0.04, 8)
	m.paint(Color(0.155, 0.165, 0.10), 0.7, 0.15); m.lathe(Vector3(0, 1.72, 2.1), Vector3.UP, [[0, 0.17], [0.09, 0.17], [0.11, 0.14], [0.11, 0]], 12); m.lathe(Vector3(0, 1.62, 2.85), Vector3.UP, [[0, 0.17], [0.09, 0.17], [0.11, 0.14], [0.11, 0]], 12)
	m.paint(dk, 0.75, 0.15); for s in [-1.0, 1.0]: m.slab(P([3.5, 0.95, 3.9, 0.95, 4.45, 0.25, 4.25, 0.12, 3.7, 0.35]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * 0.62, 0, 0)), 0.10, 0.01); Models.crate(m, Vector3(0.7, 1.68, 2.6), 0.62); Models.crate(m, Vector3(-0.75, 1.68, 2.45), 0.62); m.team().box(Vector3(0, 2.66, 0.25), Vector3(1.2, 0.02, 0.5))
	return {"hull": m.done(), "ex": ex}

static func uz_qoplon(l: int) -> Dictionary:                                # eight wheels, sharp face, firing ports
	var m := k(l); var hi := l == 0; var br := Color(0.32, 0.20, 0.075)
	shell(m, [-2.45, -1.15, 0.60, 1.90], 0.57, 1.40, 0.38, [[-3.72, 0.75, 1.08, 0.86, 1.16, 0.72, 1.20], [-3.25, 1.15, 0.95, 1.30, 1.18, 1.02, 1.36], [-2.05, 1.30, 1.0, 1.44, 1.26, 1.06, 1.80], [2.85, 1.30, 1.0, 1.44, 1.26, 1.06, 1.86], [3.22, 1.18, 0.95, 1.30, 1.26, 0.92, 1.62]])
	lampset(m, Vector3(0.92, 1.24, -3.36), 0.10); tow(m, 0.55, 0.92, -3.45, -1); tails(m, 1.05, 1.38, 3.24)
	T(m, Basis(Vector3.RIGHT, -0.36), Vector3(0, 1.56, -2.80)); m.paint(lt, 0.8, 0.1).box(Vector3.ZERO, Vector3(1.75, 0.05, 0.75), 0.02); O(m); for s in [-1.0, 1.0]: pane(m, Vector3(s * 0.40, 1.66, -2.45), Vector3(0.52, 0.22, 0.03), Basis(Vector3.RIGHT, 1.18))
	if hi:
		for s in [-1.0, 1.0]:
			hatch(m, Vector3(s * 0.50, 1.84, -1.62), 0.27, c0); hatch(m, Vector3(s * 0.52, 1.88, 2.15), 0.30, c0); m.paint(BLACK, 0.7, 0.2)
			for i in 3: m.xf = Transform3D(Basis(Vector3.BACK, s * 0.56), Vector3(s * 1.27, 1.55, 0.35 + i * 0.72)); m.paint(dk, 0.7, 0.2).cyl(Vector3.ZERO, Vector3(s * 0.05, 0, 0), 0.11, 0.10, 12); m.paint(BLACK, 0.6, 0.3).cyl(Vector3(s * 0.05, 0, 0), Vector3(s * 0.30, 0.02, 0), 0.02, 0.018, 6); m.paint(GLASS, 0.05, 0.3).box(Vector3(s * 0.02, 0.17, 0), Vector3(0.02, 0.08, 0.2)); O(m)       # soldiers fire through these
			m.paint(br, 0.5, 0.5).box(Vector3(s * 1.435, 1.24, -0.2), Vector3(0.03, 0.05, 5.0), 0.008); m.paint(dk, 0.8, 0.1).box(Vector3(s * 1.40, 1.44, -1.30), Vector3(0.24, 0.34, 0.85), 0.04); mirror(m, Vector3(s * 1.05, 1.55, -2.55)); m.paint(Color(0.13, 0.14, 0.08), 0.75, 0.1); can(m, Vector3(s * 1.30, 1.62, 2.72))
		winch(m, Vector3(0, 1.0, -3.72)); grille(m, Vector3(0, 1.845, -0.95), 1.2, 0.62, 8); m.paint(dk, 0.78, 0.1).box(Vector3(0, 1.25, 3.26), Vector3(1.2, 0.85, 0.07), 0.03); ladder(m, Vector3(-0.72, 0.8, 3.34), 0.85); bag(m, Vector3(0, 2.0, 2.75), Vector3(1.5, 0.30, 0.5), canvas())
	m.team().box(Vector3(0, 1.865, 1.55), Vector3(0.9, 0.02, 0.18)); var t := k(l); t.paint(c0, 0.77, 0.10).lathe(Vector3(0, -0.04, 0), Vector3.UP, [[0, 0.85], [0.10, 0.85], [0.10, 0]], 24)
	var o := [0.24, -1.05, 0.72, -0.55, 0.92, 0.25, 0.70, 0.98]; t.loft([plan(0.05, 0.94, o), plan(0.14, 1.0, o), plan(0.42, 0.95, o), plan(0.60, 0.66, [0.24, -0.6, 0.72, -0.3, 0.92, 0.25, 0.70, 0.9])])
	for s in [-1.0, 1.0]: smokes(t, Vector3(s * 0.74, 0.42, -0.42), s, 3); whip(t, Vector3(s * 0.55, 0.52, 0.8), 2.1)
	for y in 2: t.paint(dk, 0.7, 0.2).lathe(Vector3(0.98, 0.28 + y * 0.23, 0.62), Vector3.FORWARD, [[0, 0.0], [0, 0.10], [1.25, 0.10], [1.25, 0.08], [1.2, 0]], 12)
	sight(t, Vector3(-0.32, 0.76, -0.12), Vector3(0.32, 0.32, 0.38)); hatch(t, Vector3(0.28, 0.60, 0.28), 0.25, c0); t.team().box(Vector3(-0.25, 0.61, 0.55), Vector3(0.35, 0.02, 0.25))
	var g := k(l); g.paint(dk, 0.74, 0.14).loft([rect2(0.18, -0.15, 0.17, 0.30), rect2(0.17, -0.15, 0.17, -0.30), rect2(0.10, -0.09, 0.10, -0.5)]); autogun(g, -0.45, 2.5, 0.048)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0, 1.84, 0.05), "bp": Vector3(0, 0.32, -0.85), "muzzle": 3.0, "ex": PackedVector3Array([Vector3(1.4, 1.65, -1.0)])}

static func uz_otov(l: int) -> Dictionary:                                 # a yurt on wheels
	var m := k(l); var hi := l == 0; frame(m, [-2.75, -1.50, 1.35, 2.60], 0.56, 1.28, -3.3, 3.7); cab(m, -3.75, -2.05, 1.22, 0.98, 2.45, 0.22, true); tanks(m, 0.98, 0.86, -0.6, 0.55); var ex := PackedVector3Array([stack(m, Vector3(1.05, 1.1, -1.85), 1.35, 0.07)])
	m.paint(dk, 0.78, 0.12).box(Vector3(0, 1.20, 1.0), Vector3(2.6, 0.18, 5.5), 0.03); var felt := Color(0.60, 0.58, 0.52) if Art.winter else Color(0.47, 0.42, 0.31); var c := Vector3(0, 1.29, 1.05); var rn := [[0, 1.52], [0.25, 1.56], [1.05, 1.52], [1.12, 1.56], [1.55, 1.18], [1.88, 0.62], [1.98, 0.34], [2.02, 0.34], [2.06, 0]]
	m.paint(felt, 0.98); var rs := []                                                          # felt roof, slightly longer than wide
	for q in rn:
		var r := []; for i in (28 if hi else 14): var a := TAU * i / (28.0 if hi else 14.0); var w := 1.0 + (0.012 * sin(a * 14.0) if hi else 0.0); r.append(c + Vector3(cos(a) * minf(q[1], 1.34) * w, q[0], -sin(a) * q[1] * 1.45 * w))
		rs.append(r)
	m.loft(rs)
	m.paint(Color(0.30, 0.045, 0.03), 0.95); for y in [0.98, 1.10]: var q := []; for i in 29: var a := TAU * i / 28.0; q.append(c + Vector3(cos(a) * 1.355, y, -sin(a) * 2.225)); m.pipe(q, 0.03, 4)          # woven band
	if hi: m.paint(Color(0.62, 0.55, 0.40), 0.9); for i in 28: var a := TAU * (i + 0.5) / 28.0; T(m, Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI * 0.25), c + Vector3(cos(a) * 1.365, 1.04, -sin(a) * 2.235)); m.box(Vector3.ZERO, Vector3(0.03, 0.07, 0.07), 0.004)
	O(m); m.paint(Color(0.24, 0.13, 0.06), 0.8)                                                  # carved door at the back
	m.box(c + Vector3(0, 0.55, 2.22), Vector3(0.92, 1.12, 0.10), 0.02); m.paint(Color(0.05, 0.20, 0.22), 0.7); for s in [-1.0, 1.0]: m.box(c + Vector3(s * 0.21, 0.55, 2.275), Vector3(0.32, 0.88, 0.02), 0.01)
	m.paint(Color(0.10, 0.085, 0.07), 0.6, 0.5); m.pipe([c + Vector3(0.55, 1.6, -0.9), c + Vector3(0.55, 2.55, -0.9)], 0.075, 10); m.lathe(c + Vector3(0.55, 2.55, -0.9), Vector3.UP, [[0, 0.075], [0.03, 0.14], [0.12, 0.02], [0.12, 0]], 10); ex.append(c + Vector3(0.55, 2.75, -0.9))
	for s in [-1.0, 1.0]:
		redcross(m, c + Vector3(s * 1.36, 0.62, 0.0), 0.62, Basis(Vector3.BACK, -s * PI * 0.5)); T(m, Basis(Vector3.BACK, s * -0.65), c + Vector3(s * 0.88, 1.62, 0.45)); m.paint(Color(0.02, 0.035, 0.075), 0.12, 0.4).box(Vector3.ZERO, Vector3(0.62, 0.03, 1.15), 0.01); m.paint(STEEL, 0.5, 0.5); if hi: for i in 4: m.box(Vector3(0, 0.018, -0.43 + i * 0.29), Vector3(0.62, 0.006, 0.012))
		O(m); if hi: Models.crate(m, Vector3(s * 1.02, 1.55, -1.45), 0.5); m.paint(Color(0.25, 0.27, 0.27), 0.4, 0.6).lathe(Vector3(s * 0.45, 1.3, -1.48), Vector3.UP, [[0, 0.16], [0.62, 0.16], [0.72, 0.08], [0.8, 0.06], [0.8, 0]], 12)
	whip(m, Vector3(-0.98, 2.45, -2.25), 2.0); m.team().box(c + Vector3(0, 2.065, 0), Vector3(0.40, 0.02, 0.55)); if hi: ladder(m, Vector3(0, 0.65, 3.80), 0.6); tools(m, -1.05, 1.31, -1.6, -0.4)
	return {"hull": m.done(), "ex": ex}

# --- engineers --------------------------------------------------------------------------------------------------------

static func us_dozer(l: int) -> Dictionary:                                # armoured bulldozer; the blade goes up and down
	var m := k(l); var hi := l == 0; track(m, 1.12, 0.58, [-1.25, -0.62, 0.0, 0.62, 1.25], 0.25, Vector3(-1.85, 0.52, 0.42), Vector3(1.85, 0.52, 0.42), dk); m.paint(BLACK, 0.8, 0.2).box(Vector3(0, 0.85, 0.1), Vector3(1.5, 0.75, 3.5), 0.05)
	m.paint(c0, 0.74, 0.12).loft([sect(-2.25, [0.58, 0.75, 0.62, 1.45, 0.52, 1.52]), sect(-2.05, [0.66, 0.70, 0.70, 1.62, 0.58, 1.72]), sect(-0.55, [0.70, 0.70, 0.74, 1.70, 0.60, 1.80])]); for s in [-1.0, 1.0]: m.box(Vector3(s * 1.05, 1.28, 0.5), Vector3(0.62, 0.42, 2.2), 0.04)
	m.loft([sect(-0.62, [0.92, 1.05, 0.95, 1.75, 0.92, 1.80]), sect(-0.42, [0.95, 1.05, 1.0, 1.80, 0.86, 2.72]), sect(1.12, [0.95, 1.05, 1.0, 1.80, 0.86, 2.72]), sect(1.25, [0.9, 1.05, 0.95, 1.8, 0.8, 2.55])]); m.paint(dk, 0.78, 0.1).box(Vector3(0, 2.78, 0.35), Vector3(1.95, 0.08, 2.0), 0.03)
	for s in [-1.0, 1.0]: pane(m, Vector3(s * 0.40, 2.26, -0.55), Vector3(0.62, 0.62, 0.03), Basis(Vector3.RIGHT, 0.20)); pane(m, Vector3(s * 0.95, 2.26, 0.35), Vector3(0.75, 0.55, 0.03), Basis(Vector3.BACK, s * 0.15) * Basis(Vector3.UP, -s * PI * 0.5))
	if hi:
		m.paint(STEEL, 0.6, 0.4); for i in 6: m.cyl(Vector3(-0.75 + i * 0.3, 1.95, -0.72), Vector3(-0.75 + i * 0.3, 2.6, -0.58), 0.014, 0.014, 5)
		for s in [-1.0, 1.0]: for i in 5: m.cyl(Vector3(s * 1.08, 1.95, -0.05 + i * 0.2), Vector3(s * 1.0, 2.6, -0.05 + i * 0.2), 0.014, 0.014, 5)       # bars against rockets
		for s in [-1.0, 1.0]: grille(m, Vector3(s * 0.735, 1.35, -1.35), 0.55, 1.1, 9, Basis(Vector3.UP, PI * 0.5 * s) * Basis(Vector3.RIGHT, PI * 0.5)); ladder(m, Vector3(s * 1.05, 0.95, 1.68), 0.6)
		grille(m, Vector3(0, 1.12, -2.262), 0.95, 0.62, 9, Basis(Vector3.RIGHT, -PI * 0.5)); m.paint(Color(0.9, 0.35, 0.03), 0.25).lathe(Vector3(0.7, 2.82, 0.9), Vector3.UP, [[0, 0.07], [0.10, 0.065], [0.13, 0.03], [0.13, 0]], 12); roll(m, Vector3(-0.75, 2.92, 0.95), Vector3(0.35, 2.92, 0.95), 0.12, canvas())
	m.paint(STEEL, 0.6, 0.5).box(Vector3(0, 0.95, 2.05), Vector3(1.3, 0.35, 0.3), 0.04); for x in [-0.5, 0.0, 0.5]: m.slab(P([2.0, 1.25, 2.35, 1.25, 2.62, 0.45, 2.45, 0.22, 2.30, 0.42, 2.12, 0.95]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, 0, 0)), 0.12, 0.015)       # ripper teeth
	lampset(m, Vector3(0.62, 1.85, -1.9), 0.08, false); lampset(m, Vector3(0.75, 2.88, -0.62), 0.075, false); var ex := PackedVector3Array([stack(m, Vector3(0.42, 1.72, -1.45), 0.85, 0.08)]); whip(m, Vector3(-0.8, 2.82, 1.15), 1.8); m.team().box(Vector3(0, 2.83, 0.15), Vector3(0.85, 0.02, 0.5))
	var g := k(l); g.paint(c0, 0.7, 0.2); for s in [-1.0, 1.0]: g.slab(P([0.0, -0.12, 0.0, 0.14, -2.72, 0.08, -2.72, -0.20]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * 1.58, 0, 0)), 0.16, 0.03); g.paint(Color(0.45, 0.45, 0.45), 0.2, 0.9).cyl(Vector3(s * 0.62, 1.0, -1.45), Vector3(s * 0.72, 0.35, -2.75), 0.045, 0.045, 10); g.paint(BLACK, 0.5, 0.4).cyl(Vector3(s * 0.60, 1.12, -1.18), Vector3(s * 0.68, 0.62, -2.15), 0.08, 0.08, 10); g.paint(c0, 0.7, 0.2)
	var rs := []; for q in [[-2.88, -0.52], [-3.02, -0.30], [-3.06, 0.05], [-2.98, 0.42], [-2.82, 0.70]]: rs.append([Vector3(-1.92, q[1], q[0]), Vector3(1.92, q[1], q[0]), Vector3(1.92, q[1], q[0] + 0.12), Vector3(-1.92, q[1], q[0] + 0.12)])
	g.paint(c0, 0.72, 0.2).loft(rs); g.paint(STEEL, 0.4, 0.7).box(Vector3(0, -0.52, -2.95), Vector3(3.9, 0.16, 0.10), 0.01); if hi: g.paint(dk, 0.7, 0.2); for i in 7: g.box(Vector3(-1.6 + i * 0.533, 0.05, -2.80), Vector3(0.10, 1.0, 0.16), 0.01)
	return {"hull": m.done(), "turret": k(l).done(), "barrel": g.done(), "tp": Vector3(0, 0.62, 0.3), "bp": Vector3.ZERO, "muzzle": 3.2, "ex": ex}
static func cn_dozer(l: int) -> Dictionary:                                # tank chassis with crane and bridge pieces
	var m := k(l); var hi := l == 0
	thull(m, [-2.0, -1.20, -0.40, 0.40, 1.20, 2.0], 0.32, 1.30, 0.48, Vector3(-2.75, 0.68, 0.28), Vector3(2.70, 0.66, 0.30), 1.56, [[-3.15, 1.45, 0.82, 1.0], [-2.95, 1.52, 0.94, 1.12], [-2.3, 1.56, 0.96, 1.36], [-2.1, 1.56, 0.96, 1.40], [2.90, 1.56, 0.96, 1.40], [3.05, 1.50, 0.65, 1.32]]); guards(m, 1.30, 0.48, 0.90, -3.1, 3.06); tails(m, 1.35, 1.2, 3.08)
	m.paint(c0, 0.76, 0.12).loft([sect(-1.85, [0.68, 1.38, 0.70, 1.62, 0.62, 1.68]), sect(-1.55, [0.70, 1.38, 0.72, 1.65, 0.60, 2.42]), sect(-0.25, [0.70, 1.38, 0.72, 1.65, 0.60, 2.45]), sect(-0.15, [0.66, 1.38, 0.68, 1.65, 0.56, 2.35])].map(func(r): return r.map(func(q): return q + Vector3(-0.78, 0, 0)))); pane(m, Vector3(-0.78, 2.02, -1.72), Vector3(0.95, 0.55, 0.03), Basis(Vector3.RIGHT, 0.36)); pane(m, Vector3(-1.45, 2.02, -0.9), Vector3(0.72, 0.5, 0.03), Basis(Vector3.BACK, -0.15) * Basis(Vector3.UP, PI * 0.5))
	m.paint(c0, 0.74, 0.18); var rs := []; for q in [[-3.45, 0.30], [-3.62, 0.55], [-3.60, 0.90], [-3.42, 1.22]]: rs.append([Vector3(-1.75, q[1], q[0]), Vector3(1.75, q[1], q[0]), Vector3(1.75, q[1], q[0] + 0.10), Vector3(-1.75, q[1], q[0] + 0.10)])
	m.loft(rs); m.paint(STEEL, 0.45, 0.7).box(Vector3(0, 0.30, -3.50), Vector3(3.55, 0.12, 0.10), 0.01); m.paint(BLACK, 0.6, 0.4); for s in [-1.0, 1.0]: m.pipe([Vector3(s * 0.9, 0.8, -3.0), Vector3(s * 0.9, 0.72, -3.42)], 0.08, 8)
	lampset(m, Vector3(1.1, 1.42, -2.55), 0.095); var ex := PackedVector3Array([stack(m, Vector3(1.35, 1.35, -1.7), 0.85, 0.07)]); whip(m, Vector3(-1.2, 2.4, -0.4), 1.9); star(m, Vector3(-0.5, 2.46, -0.6), 0.16, Color(0.62, 0.05, 0.03)); m.team().box(Vector3(-0.95, 2.455, -1.0), Vector3(0.5, 0.02, 0.42))
	for i in 3: m.paint(STEEL.lerp(c0, 0.4), 0.6, 0.4).box(Vector3(-0.95, 1.52 + i * 0.16, 1.5), Vector3(0.9, 0.12, 2.4), 0.02); if hi: m.paint(BLACK, 0.8); for q in 6: m.box(Vector3(-0.95, 1.585 + i * 0.16, 0.5 + q * 0.4), Vector3(0.7, 0.008, 0.16))
	if hi: grille(m, Vector3(0.85, 1.405, 2.3), 1.0, 0.8, 8); tools(m, 1.45, 1.42, -0.6, 1.6); Models.crate(m, Vector3(-0.3, 1.65, 0.05), 0.5)
	var t := k(l); t.paint(dk, 0.72, 0.18).lathe(Vector3(0, -0.02, 0), Vector3.UP, [[0, 0.52], [0.16, 0.50], [0.20, 0.34], [0.95, 0.30], [0.95, 0]], 18); t.paint(Color(0.55, 0.40, 0.03), 0.5, 0.2).box(Vector3(0, 0.88, 0), Vector3(0.42, 0.34, 0.55), 0.04)
	var g := k(l); g.paint(Color(0.55, 0.40, 0.03), 0.5, 0.2); g.slab(P([0.35, -0.14, 0.35, 0.16, -0.2, 0.22, -2.3, 0.10, -2.3, -0.10]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO), 0.30, 0.03); g.box(Vector3(0, 0.0, -2.85), Vector3(0.20, 0.16, 1.3), 0.02); g.paint(BLACK, 0.5, 0.4).cyl(Vector3(0, -0.55, 0.05), Vector3(0, -0.25, -0.85), 0.07, 0.07, 10); g.paint(STEEL, 0.5, 0.6); for s in [-1.0, 1.0]: g.cyl(Vector3(s * 0.05, -0.05, -3.42), Vector3(s * 0.05, -1.0, -3.42), 0.012, 0.012, 5); g.cyl(Vector3(-0.09, -0.05, -3.42), Vector3(0.09, -0.05, -3.42), 0.10, 0.10, 12); g.box(Vector3(0, -1.08, -3.42), Vector3(0.16, 0.2, 0.12), 0.03); g.pipe([Vector3(0, -1.18, -3.42), Vector3(0.10, -1.30, -3.42), Vector3(0, -1.40, -3.42), Vector3(-0.08, -1.33, -3.42)], 0.03, 6)
	return {"hull": m.done(), "turret": t.done(), "barrel": g.done(), "tp": Vector3(0.80, 1.41, 0.35), "bp": Vector3(0, 0.95, 0), "muzzle": 3.4, "ex": ex}
static func nu_dozer(l: int) -> Dictionary:                                # wheel loader with bucket and fork
	var m := k(l); var hi := l == 0
	for s in [-1.0, 1.0]: for z in [-1.35, 1.45]: tyre(m, Vector3(s * 1.05, 0.72, z), 0.72, 0.56, dk)
	m.paint(BLACK, 0.8, 0.2).box(Vector3(0, 0.95, 0), Vector3(1.0, 0.55, 3.4), 0.05); m.paint(c0, 0.74, 0.12).box(Vector3(0, 1.32, -1.35), Vector3(1.25, 0.72, 1.3), 0.05); m.loft([sect(0.65, [0.78, 1.0, 0.85, 1.75, 0.72, 1.92]), sect(2.35, [0.78, 1.0, 0.85, 1.62, 0.70, 1.78]), sect(2.58, [0.70, 1.05, 0.76, 1.50, 0.62, 1.62])])
	m.loft([sect(-0.72, [0.72, 1.25, 0.78, 1.72, 0.74, 1.76]), sect(-0.52, [0.75, 1.25, 0.82, 1.75, 0.70, 2.75]), sect(0.78, [0.75, 1.25, 0.82, 1.75, 0.70, 2.78]), sect(0.86, [0.72, 1.25, 0.78, 1.75, 0.66, 2.65])]); for s in [-1.0, 1.0]: pane(m, Vector3(s * 0.33, 2.24, -0.64), Vector3(0.54, 0.76, 0.03), Basis(Vector3.RIGHT, 0.19)); pane(m, Vector3(s * 0.785, 2.26, 0.12), Vector3(0.78, 0.72, 0.03), Basis(Vector3.BACK, s * 0.11) * Basis(Vector3.UP, -s * PI * 0.5)); m.paint(dk, 0.8, 0.08); for z in [-1.35, 1.45]: m.box(Vector3(s * 1.05, 1.50, z), Vector3(0.58, 0.06, 1.35), 0.025)
	if hi: for s in [-1.0, 1.0]: grille(m, Vector3(s * 0.845, 1.42, 1.55), 0.5, 1.1, 9, Basis(Vector3.UP, PI * 0.5 * s) * Basis(Vector3.RIGHT, PI * 0.5)); ladder(m, Vector3(s * 0.98, 0.75, 0.05), 0.7); mirror(m, Vector3(s * 0.75, 1.95, -0.65))
	if hi: grille(m, Vector3(0, 1.32, 2.59), 1.1, 0.42, 6, Basis(Vector3.RIGHT, PI * 0.5)); m.paint(Color(0.9, 0.35, 0.03), 0.25).lathe(Vector3(0.4, 2.80, 0.5), Vector3.UP, [[0, 0.07], [0.10, 0.065], [0.13, 0.03], [0.13, 0]], 12); roll(m, Vector3(-0.55, 1.98, 1.95), Vector3(0.55, 1.98, 1.95), 0.13, canvas())
	lampset(m, Vector3(0.58, 2.72, -0.60), 0.08, false); lampset(m, Vector3(0.52, 1.52, -2.0), 0.09); tails(m, 0.6, 1.2, 2.62); var ex := PackedVector3Array([stack(m, Vector3(-0.45, 1.75, 1.25), 0.8, 0.07)]); whip(m, Vector3(0.62, 2.75, 0.7), 1.9); m.team().box(Vector3(0, 2.79, 0.12), Vector3(0.85, 0.02, 0.45))
	var g := k(l); g.paint(c0, 0.7, 0.2); for s in [-1.0, 1.0]: g.slab(P([0.10, 0.02, 0.0, 0.26, -1.05, 0.22, -2.25, -0.62, -2.35, -0.85, -1.05, -0.08]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s * 0.52, 0, 0)), 0.14, 0.02); g.paint(BLACK, 0.5, 0.4).cyl(Vector3(s * 0.32, -0.42, -0.25), Vector3(s * 0.36, -0.12, -1.15), 0.075, 0.075, 10); g.paint(Color(0.45, 0.45, 0.45), 0.2, 0.9).cyl(Vector3(0, 0.42, -0.35), Vector3(0, -0.10, -2.2), 0.045, 0.045, 10); g.paint(c0, 0.7, 0.2)
	var bk := P([-2.30, -0.25, -2.42, -0.98, -2.62, -1.12, -3.35, -1.12, -3.40, -1.06, -2.68, -1.00, -2.52, -0.88, -2.42, -0.25]); g.paint(c0.darkened(0.05), 0.65, 0.3).slab(bk, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO), 2.75, 0.0); for s in [-1.36, 1.36]: g.slab(P([-2.30, -0.25, -2.42, -0.98, -2.62, -1.12, -3.35, -1.12, -2.85, -0.45]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(s, 0, 0)), 0.05, 0.0)
	g.paint(STEEL, 0.45, 0.7); for i in 7: g.box(Vector3(-1.2 + i * 0.4, -1.10, -3.45), Vector3(0.12, 0.05, 0.26), 0.01)
	return {"hull": m.done(), "turret": k(l).done(), "barrel": g.done(), "tp": Vector3(0, 1.52, -1.15), "bp": Vector3.ZERO, "muzzle": 3.2, "ex": ex}

# --- helicopters ------------------------------------------------------------------------------------------------------

static func rotor(m: MeshKit, p: Vector3, n: int, r: float, chord := 0.36, tips := Color(0.42, 0.33, 0.03)) -> void:
	m.paint(STEEL, 0.5, 0.5).cyl(p - Vector3(0, 0.62, 0), p, 0.14, 0.10, 12); m.turn(8, p)
	m.paint(Color(0.06, 0.06, 0.06), 0.65, 0.2).lathe(p - Vector3(0, 0.10, 0), Vector3.UP, [[0, 0.16], [0.05, 0.30], [0.16, 0.30], [0.26, 0.13], [0.26, 0]], 18)
	for i in n:
		m.xf = Transform3D(Basis(Vector3.UP, TAU * i / n), p + Vector3(0, 0.03, 0)); m.paint(STEEL, 0.55, 0.5).box(Vector3(0, 0, -0.58), Vector3(0.13, 0.09, 0.72), 0.02); if m.lod == 0: m.cyl(Vector3(0.12, -0.18, -0.18), Vector3(0.13, 0.0, -0.75), 0.018, 0.018, 5)
		m.paint(Color(0.055, 0.055, 0.052), 0.65, 0.2); var c := chord * 0.5; foil(m, [Vector3(-c, 0.0, -0.90), Vector3(c, 0.0, -0.90)], [Vector3(-c, -0.05, -r * 0.93), Vector3(c, -0.05, -r * 0.93)], 0.055); m.paint(tips, 0.6); foil(m, [Vector3(-c, -0.05, -r * 0.93), Vector3(c, -0.05, -r * 0.93)], [Vector3(-c * 0.1, -0.07, -r), Vector3(c, -0.07, -r)], 0.03)
	O(m); m.still()
static func tailrotor(m: MeshKit, p: Vector3, n: int, r: float) -> void:
	m.turn(1, p); for i in n: m.xf = Transform3D(Basis(Vector3.RIGHT, TAU * i / n), p); m.paint(Color(0.06, 0.06, 0.06), 0.65, 0.2).box(Vector3(0, r * 0.55, 0), Vector3(0.025, r * 0.9, 0.17), 0.008)
	O(m); m.paint(STEEL, 0.5, 0.5).cyl(p - Vector3(0.12, 0, 0), p + Vector3(0.12, 0, 0), 0.09, 0.08, 12); m.still()
static func missiles4(m: MeshKit, p: Vector3) -> void:
	m.paint(STEEL, 0.6, 0.4).box(p, Vector3(0.10, 0.36, 1.2), 0.02); for i in 4: var o := p + Vector3((i % 2) * 0.28 - 0.14, (i / 2) * 0.26 - 0.13, 0); m.paint(Color(0.10, 0.11, 0.08), 0.55, 0.15).lathe(o + Vector3(0, 0, 0.78), Vector3.FORWARD, [[0, 0], [0, 0.09], [1.42, 0.09], [1.50, 0.075], [1.60, 0.02], [1.61, 0]], 12); if m.lod == 0: m.paint(BLACK, 0.7); for q in 4: var u := Vector3(cos(PI * 0.25 + q * PI * 0.5), sin(PI * 0.25 + q * PI * 0.5), 0); m.box(o + u * 0.12 + Vector3(0, 0, 0.55), Vector3(0.03, 0.03, 0.16))
static func pod(m: MeshKit, p: Vector3, r := 0.23) -> void:
	m.paint(dk, 0.6, 0.2).lathe(p + Vector3(0, 0, 0.88), Vector3.FORWARD, [[0, r * 0.7], [0.12, r], [1.62, r], [1.68, r * 0.92], [1.66, 0]], 20); m.paint(Color(0.015, 0.015, 0.015), 0.9)
	if m.lod == 0: for i in 19: var a := TAU * i / 12.0 if i < 12 else TAU * i / 6.0; var o := Vector3(cos(a), sin(a), 0) * (r * 0.76 if i < 12 else (r * 0.40 if i < 18 else 0.0)); m.cyl(p + o + Vector3(0, 0, -0.77), p + o + Vector3(0, 0, -0.805), r * 0.15, r * 0.15, 8)
static func nacelle(m: MeshKit, x: float, y: float, z0: float, z1: float, r: float, out := 0.4) -> void:
	var s := signf(x); m.paint(dk, 0.6, 0.15).loft([rung(z0, r * 0.72, y - r * 0.72, y + r * 0.72, 0.8, 14, x), rung(z0 + 0.3, r, y - r, y + r, 0.75, 14, x), rung(z1 - 0.7, r, y - r, y + r, 0.75, 14, x), rung(z1, r * 0.72, y - r * 0.75, y + r * 0.7, 0.85, 14, x)])
	m.paint(Color(0.02, 0.02, 0.02), 0.9).lathe(Vector3(x, y, z0 + 0.02), Vector3.FORWARD, [[0, r * 0.64], [0.04, r * 0.58], [0.02, r * 0.3], [0.12, 0.0]], 16); m.paint(Color(0.075, 0.062, 0.05), 0.55, 0.6).lathe(Vector3(x, y, z1 - 0.15), Vector3(s * out, 0.12, 0.9), [[0, r * 0.68], [0.50, r * 0.64], [0.50, r * 0.52], [0.2, r * 0.5], [0.2, 0]], 16)
static func leg(m: MeshKit, a: Vector3, b: Vector3, r := 0.32) -> void: m.paint(STEEL, 0.55, 0.5); m.pipe([a, b + Vector3(-signf(b.x) * 0.14, 0.05, 0)], 0.065, 10); tyre(m, b, r, 0.20, dk, false)
static func hglass(m: MeshKit, rows: Array) -> void:           # rows of [z, half width, low, high]
	var rs := []; for q in rows: rs.append(rung(q[0], q[1], q[2], q[3], 0.55))
	m.paint(GLASS, 0.03, 0.3).loft(rs); if m.lod == 0: m.paint(dk, 0.6, 0.15); for q in rows.slice(1): m.pipe(rung(q[0], q[1] + 0.008, q[2], q[3] + 0.008, 0.55).slice(0, 9), 0.022, 5)

static func us_apache(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	m.paint(c0, 0.62, 0.12).loft([rung(-4.55, 0.16, -0.62, -0.28, 0.5), rung(-4.25, 0.34, -0.78, 0.02, 0.5), rung(-3.3, 0.46, -0.86, 0.10, 0.45), rung(-2.0, 0.52, -0.88, 0.42, 0.45), rung(-0.9, 0.60, -0.86, 0.98, 0.45), rung(0.9, 0.60, -0.80, 1.02, 0.45), rung(2.1, 0.46, -0.45, 0.80, 0.55), rung(3.4, 0.30, -0.02, 0.62, 0.7), rung(6.0, 0.22, 0.20, 0.64, 0.75), rung(7.6, 0.13, 0.34, 0.80, 0.8)])
	hglass(m, [[-3.95, 0.26, 0.0, 0.10], [-3.55, 0.40, -0.05, 0.62], [-2.75, 0.43, -0.05, 0.70]]); hglass(m, [[-2.78, 0.34, 0.30, 0.62], [-2.35, 0.44, 0.32, 1.16], [-1.35, 0.46, 0.34, 1.20], [-1.05, 0.40, 0.5, 1.10]])
	for s in [-1.0, 1.0]:
		nacelle(m, s * 0.92, 0.78, -0.95, 1.55, 0.36); m.paint(c0, 0.62, 0.12).box(Vector3(s * 0.62, -0.45, -1.85), Vector3(0.36, 0.55, 2.7), 0.10); foil(m, [Vector3(s * 0.5, 0.12, -0.72), Vector3(s * 0.5, 0.12, 0.38)], [Vector3(s * 2.55, 0.02, -0.55), Vector3(s * 2.55, 0.02, 0.32)], 0.18)
		missiles4(m, Vector3(s * 2.15, -0.35, -0.10)); m.paint(dk, 0.7, 0.2).box(Vector3(s * 1.45, -0.12, -0.05), Vector3(0.09, 0.26, 0.75), 0.02); pod(m, Vector3(s * 1.45, -0.45, -0.1)); leg(m, Vector3(s * 0.55, -0.55, -0.75), Vector3(s * 1.12, -1.35, -1.25), 0.34)
		foil(m.paint(c0, 0.62, 0.12), [Vector3(s * 0.1, 0.42, 7.05), Vector3(s * 0.1, 0.42, 7.75)], [Vector3(s * 1.55, 0.42, 7.15), Vector3(s * 1.55, 0.42, 7.72)], 0.09); m.team().box(Vector3(s * 0.245, 0.42, 5.1), Vector3(0.03, 0.26, 0.55))
		if hi: m.paint(STEEL, 0.6, 0.4); m.box(Vector3(s * 0.62, 0.20, 1.3), Vector3(0.05, 0.05, 0.9)); door(m, s * 0.605, 0.15, 0.4, 0.55, 0.7)
	m.paint(c0, 0.62, 0.12); foil(m, [Vector3(0, 0.6, 6.7), Vector3(0, 0.6, 7.75)], [Vector3(0, 2.35, 7.75), Vector3(0, 2.35, 8.35)], 0.20); foil(m, [Vector3(0, 0.3, 7.0), Vector3(0, 0.3, 7.6)], [Vector3(0, -0.45, 7.35), Vector3(0, -0.45, 7.75)], 0.12); leg(m, Vector3(0, 0.1, 7.1), Vector3(0.001, -0.65, 7.55), 0.2)
	m.paint(c0.darkened(0.25), 0.55, 0.2).lathe(Vector3(0, -0.10, -4.42), Vector3.UP, [[0, 0.17], [0.12, 0.18], [0.24, 0.12], [0.24, 0]], 14); m.box(Vector3(0, -0.45, -4.62), Vector3(0.52, 0.34, 0.34), 0.06); m.paint(GLASS, 0.03, 0.4); for x in [-0.15, 0.15]: m.cyl(Vector3(x, -0.45, -4.79), Vector3(x, -0.45, -4.81), 0.10, 0.10, 12)
	m.paint(STEEL, 0.5, 0.5).box(Vector3(0, -1.0, -2.75), Vector3(0.22, 0.26, 0.7), 0.04); m.lathe(Vector3(0, -1.04, -3.1), Vector3.FORWARD, [[0, 0.05], [1.15, 0.038], [1.15, 0.06], [1.32, 0.06], [1.32, 0]], 10); Models2.lamps(m, Vector3(0.0, -0.80, -3.75), 0.09)
	rotor(m, Vector3(0, 1.85, 0), 4, 6.2, 0.40); m.paint(c0.lightened(0.05), 0.5, 0.15).lathe(Vector3(0, 2.0, 0), Vector3.UP, [[0, 0.12], [0.06, 0.12], [0.08, 0.42], [0.20, 0.52], [0.36, 0.50], [0.46, 0.32], [0.48, 0]], 22); tailrotor(m, Vector3(-0.24, 2.1, 8.0), 4, 1.25)          # radar dome on the mast
	return {"hull": m.done()}
static func cn_z10(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	m.paint(c0, 0.62, 0.12).loft([rung(-4.85, 0.10, -0.38, -0.16, 0.8), rung(-4.5, 0.28, -0.58, 0.0, 0.7), rung(-3.6, 0.42, -0.72, 0.18, 0.6), rung(-2.2, 0.48, -0.80, 0.50, 0.55), rung(-1.0, 0.55, -0.80, 0.98, 0.55), rung(0.8, 0.56, -0.74, 1.02, 0.55), rung(2.4, 0.38, -0.28, 0.80, 0.7), rung(5.2, 0.22, 0.22, 0.72, 0.8), rung(7.5, 0.12, 0.48, 0.86, 0.85)])
	hglass(m, [[-4.1, 0.22, 0.05, 0.14], [-3.6, 0.38, 0.0, 0.66], [-2.7, 0.41, 0.05, 0.78]]); hglass(m, [[-2.75, 0.32, 0.4, 0.70], [-2.25, 0.42, 0.42, 1.14], [-1.35, 0.42, 0.44, 1.20], [-1.0, 0.36, 0.6, 1.12]])
	for s in [-1.0, 1.0]:
		nacelle(m, s * 0.62, 1.02, -0.9, 1.7, 0.30, 0.7); foil(m.paint(c0, 0.62, 0.12), [Vector3(s * 0.45, 0.10, -0.62), Vector3(s * 0.45, 0.10, 0.42)], [Vector3(s * 2.25, -0.10, -0.35), Vector3(s * 2.25, -0.10, 0.32)], 0.16); missiles4(m, Vector3(s * 1.95, -0.45, -0.05)); pod(m, Vector3(s * 1.22, -0.45, -0.05), 0.19); m.paint(dk, 0.7, 0.2).box(Vector3(s * 1.22, -0.16, 0), Vector3(0.08, 0.24, 0.7), 0.02)
		leg(m, Vector3(s * 0.45, -0.55, -1.6), Vector3(s * 0.98, -1.30, -1.85), 0.30); foil(m.paint(c0, 0.62, 0.12), [Vector3(s * 0.12, 0.62, 6.0), Vector3(s * 0.12, 0.62, 6.75)], [Vector3(s * 1.35, 0.62, 6.25), Vector3(s * 1.35, 0.62, 6.75)], 0.08); star(m, Vector3(s * 0.40, 0.25, 2.35), 0.17, Color(0.62, 0.05, 0.03), Basis(Vector3.BACK, -s * PI * 0.5)); m.team().box(Vector3(s * 0.262, 0.48, 4.6), Vector3(0.03, 0.24, 0.5))
	m.paint(c0, 0.62, 0.12); foil(m, [Vector3(0, 0.62, 6.55), Vector3(0, 0.62, 7.75)], [Vector3(0, 2.45, 7.7), Vector3(0, 2.45, 8.25)], 0.18); leg(m, Vector3(0, 0.35, 6.4), Vector3(0.001, -0.5, 6.95), 0.18)
	m.paint(c0.darkened(0.25), 0.55, 0.2).ball(Vector3(0, -0.62, -4.45), Vector3(0.27, 0.27, 0.27), 16); m.paint(GLASS, 0.03, 0.4).cyl(Vector3(0.06, -0.60, -4.68), Vector3(0.06, -0.60, -4.72), 0.11, 0.10, 12); m.paint(STEEL, 0.5, 0.5).lathe(Vector3(0, -0.80, -3.3), Vector3.DOWN, [[0, 0.2], [0.2, 0.16], [0.24, 0]], 14); m.lathe(Vector3(0, -0.98, -3.2), Vector3.FORWARD, [[0, 0.07], [0.5, 0.06], [0.5, 0.035], [1.5, 0.03], [1.5, 0.05], [1.62, 0.05], [1.62, 0]], 10); Models2.lamps(m, Vector3(0.0, -0.74, -3.6), 0.09)
	if hi: m.paint(STEEL, 0.6, 0.4).cyl(Vector3(0, -0.1, -4.8), Vector3(0, -0.1, -5.5), 0.015, 0.01, 5); m.paint(lt, 0.65, 0.12).loft([rung(-0.9, 0.26, 0.9, 1.30, 0.7), rung(0.0, 0.34, 0.9, 1.50, 0.7), rung(1.6, 0.22, 0.85, 1.20, 0.8), rung(2.8, 0.10, 0.7, 0.95)])
	rotor(m, Vector3(0, 1.85, 0), 5, 6.0, 0.34, Color(0.45, 0.06, 0.04)); tailrotor(m, Vector3(0.24, 2.2, 7.95), 4, 1.15); return {"hull": m.done()}
static func nu_tiger(l: int) -> Dictionary:
	var m := k(l); var hi := l == 0
	m.paint(c0, 0.62, 0.12).loft([rung(-4.35, 0.12, -0.42, -0.18, 0.9), rung(-4.0, 0.34, -0.66, 0.02, 0.8), rung(-3.0, 0.50, -0.78, 0.22, 0.7), rung(-1.7, 0.55, -0.82, 0.66, 0.65), rung(-0.7, 0.60, -0.82, 1.05, 0.6), rung(0.9, 0.58, -0.74, 1.08, 0.6), rung(2.6, 0.30, -0.12, 0.78, 0.75), rung(5.6, 0.20, 0.32, 0.74, 0.85), rung(7.4, 0.12, 0.52, 0.86, 0.9)])
	hglass(m, [[-3.85, 0.24, 0.0, 0.10], [-3.25, 0.42, -0.02, 0.62], [-2.55, 0.46, 0.05, 0.86], [-1.75, 0.46, 0.30, 1.16], [-0.95, 0.42, 0.55, 1.24], [-0.65, 0.36, 0.7, 1.15]])
	for s in [-1.0, 1.0]:
		nacelle(m, s * 0.55, 1.10, -0.75, 1.8, 0.32, 0.2); foil(m.paint(c0, 0.62, 0.12), [Vector3(s * 0.5, 0.20, -0.55), Vector3(s * 0.5, 0.20, 0.45)], [Vector3(s * 2.35, -0.22, -0.35), Vector3(s * 2.35, -0.22, 0.32)], 0.16); missiles4(m, Vector3(s * 1.35, -0.42, 0.0)); m.paint(Color(0.42, 0.42, 0.40), 0.5, 0.1); for q in 2: m.lathe(Vector3(s * (2.18 + q * 0.26), -0.42, 0.75), Vector3.FORWARD, [[0, 0], [0, 0.06], [1.5, 0.06], [1.62, 0.03], [1.64, 0]], 10)
		leg(m, Vector3(s * 0.45, -0.6, -1.1), Vector3(s * 0.98, -1.32, -1.25), 0.30); foil(m.paint(c0, 0.62, 0.12), [Vector3(s * 0.1, 0.60, 5.9), Vector3(s * 0.1, 0.60, 6.6)], [Vector3(s * 1.7, 0.60, 6.0), Vector3(s * 1.7, 0.60, 6.55)], 0.08); foil(m, [Vector3(s * 1.7, 0.2, 6.05), Vector3(s * 1.7, 0.2, 6.6)], [Vector3(s * 1.7, 1.15, 6.25), Vector3(s * 1.7, 1.15, 6.7)], 0.07); m.team().box(Vector3(s * 0.245, 0.52, 4.6), Vector3(0.03, 0.24, 0.5))
	m.paint(c0, 0.62, 0.12); foil(m, [Vector3(0, 0.6, 6.5), Vector3(0, 0.6, 7.6)], [Vector3(0, 2.3, 7.6), Vector3(0, 2.3, 8.15)], 0.18); leg(m, Vector3(0, 0.4, 6.9), Vector3(0.001, -0.45, 7.2), 0.18)
	m.paint(dk, 0.55, 0.2).lathe(Vector3(0, -0.62, -3.75), Vector3.DOWN, [[0, 0.22], [0.12, 0.2], [0.26, 0.08], [0.26, 0]], 14); m.paint(STEEL, 0.5, 0.5).lathe(Vector3(0, -0.76, -3.8), Vector3.FORWARD, [[0, 0.07], [0.4, 0.06], [0.4, 0.035], [1.45, 0.03], [1.45, 0.05], [1.56, 0.05], [1.56, 0]], 10); Models2.lamps(m, Vector3(0.0, -0.74, -3.1), 0.09)
	if hi: m.paint(STEEL, 0.6, 0.4).cyl(Vector3(0, -0.15, -4.3), Vector3(0, -0.15, -4.9), 0.015, 0.01, 5); m.box(Vector3(0.0, 1.30, -0.45), Vector3(0.34, 0.24, 0.3), 0.05)
	rotor(m, Vector3(0, 1.95, 0.1), 4, 6.1, 0.42); m.paint(dk, 0.5, 0.2).ball(Vector3(0, 2.42, 0.1), Vector3(0.30, 0.26, 0.30), 18); m.paint(GLASS, 0.03, 0.4).box(Vector3(0, 2.44, -0.18), Vector3(0.30, 0.20, 0.06), 0.02); tailrotor(m, Vector3(0.22, 2.05, 7.85), 3, 1.2); return {"hull": m.done()}
## Cabin helicopter: fat body with a door open, seats and a stretcher inside.
static func cabin_heli(l: int, w: float, z0: float, h: float) -> MeshKit:
	var m := k(l); var hi := l == 0
	m.paint(c0, 0.62, 0.12).loft([rung(z0, 0.18, -0.50, -0.20, 0.8), rung(z0 + 0.4, w * 0.62, -0.82, 0.10, 0.6), rung(z0 + 1.15, w * 0.94, -0.95, 0.42, 0.45), rung(z0 + 1.9, w, -0.98, h, 0.40), rung(1.6, w, -0.98, h, 0.40), rung(2.7, w * 0.62, -0.45, h - 0.05, 0.55), rung(4.0, 0.34, 0.05, h - 0.22, 0.7), rung(7.1, 0.18, 0.35, 0.86, 0.8)])
	m.paint(GLASS, 0.03, 0.3); for s in [-1.0, 1.0]: m.xf = Transform3D(Basis(Vector3.RIGHT, 0.72), Vector3(s * w * 0.42, 0.42, z0 + 1.12)); m.box(Vector3.ZERO, Vector3(w * 0.72, 0.78, 0.05), 0.02); m.xf = Transform3D(Basis(Vector3.UP, 0.0), Vector3(s * (w + 0.002), 0.35, z0 + 2.05)); m.box(Vector3.ZERO, Vector3(0.03, 0.55, 0.62), 0.02)
	O(m); m.paint(Color(0.02, 0.02, 0.02), 0.95); for s in [-1.0, 1.0]: m.box(Vector3(s * (w - 0.02), 0.02, z0 + 3.45), Vector3(0.07, 1.30, 1.42), 0.02)
	if hi:
		for s in [-1.0, 1.0]:
			m.paint(c0, 0.62, 0.12).box(Vector3(s * (w + 0.06), 0.02, z0 + 4.75), Vector3(0.06, 1.32, 1.20), 0.02); m.paint(GLASS, 0.03, 0.3).box(Vector3(s * (w + 0.095), 0.28, z0 + 4.75), Vector3(0.02, 0.5, 0.78), 0.01); m.paint(STEEL, 0.6, 0.4).box(Vector3(s * (w + 0.05), 0.72, z0 + 4.2), Vector3(0.05, 0.05, 2.7))
			m.paint(Color(0.45, 0.10, 0.03), 0.9).box(Vector3(s * (w - 0.01), -0.32, z0 + 3.45), Vector3(0.09, 0.10, 1.15), 0.02); m.paint(Color(0.55, 0.54, 0.50), 0.95).box(Vector3(s * (w - 0.01), -0.24, z0 + 3.42), Vector3(0.09, 0.09, 0.95), 0.03)
		m.paint(Color(0.55, 0.40, 0.03), 0.5, 0.3).box(Vector3(w + 0.16, h - 0.16, z0 + 3.3), Vector3(0.34, 0.18, 0.34), 0.05); m.paint(STEEL, 0.5, 0.5).cyl(Vector3(w + 0.26, h - 0.25, z0 + 3.3), Vector3(w + 0.26, h - 0.75, z0 + 3.3), 0.012, 0.012, 5)      # rescue winch
		m.paint(BLACK, 0.8); for s in [-1.0, 1.0]: m.pipe([Vector3(s * 0.12, 0.12, z0 + 0.72), Vector3(s * w * 0.40, 0.62, z0 + 1.2)], 0.014, 4)
	for s in [-1.0, 1.0]: nacelle(m, s * 0.55, h + 0.18, z0 + 2.6, 1.7, 0.33, 0.7)
	m.paint(lt, 0.65, 0.12).loft([rung(z0 + 2.3, 0.22, h - 0.15, h + 0.15, 0.7), rung(-0.2, 0.40, h - 0.1, h + 0.46, 0.6), rung(1.6, 0.30, h - 0.1, h + 0.34, 0.7), rung(3.2, 0.12, h - 0.25, h, 0.8)])
	for s in [-1.0, 1.0]: redcross(m, Vector3(s * (w + 0.012 + (0.09 if hi else 0.0)), -0.30, z0 + 4.75), 0.52, Basis(Vector3.BACK, -s * PI * 0.5)); redcross(m, Vector3(0, -0.52, z0 + 0.62), 0.42, Basis(Vector3.RIGHT, -1.15)); m.team().box(Vector3(s * 0.28, 0.50, 5.0), Vector3(0.03, 0.26, 0.6))
	Models2.lamps(m, Vector3(0.0, -0.92, z0 + 0.95), 0.10); return m
static func us_medevac(l: int) -> Dictionary:
	var m := cabin_heli(l, 0.98, -4.5, 0.92)
	for s in [-1.0, 1.0]: leg(m, Vector3(s * 0.75, -0.55, -1.75), Vector3(s * 1.22, -1.32, -1.95), 0.33); foil(m.paint(c0, 0.62, 0.12), [Vector3(s * 0.08, 0.52, 6.9), Vector3(s * 0.08, 0.52, 7.7)], [Vector3(s * 1.95, 0.52, 7.1), Vector3(s * 1.95, 0.52, 7.65)], 0.10)
	m.paint(c0, 0.62, 0.12); foil(m, [Vector3(0, 0.55, 6.6), Vector3(0, 0.55, 7.7)], [Vector3(0, 2.35, 7.8), Vector3(0, 2.35, 8.4)], 0.20); leg(m, Vector3(0, 0.25, 5.0), Vector3(0.001, -0.75, 5.35), 0.22); rotor(m, Vector3(0, 1.98, 0.1), 4, 6.6, 0.42); tailrotor(m, Vector3(0.24, 2.15, 8.05), 4, 1.3); return {"hull": m.done()}
static func nu_rescue(l: int) -> Dictionary:
	var m := cabin_heli(l, 1.12, -4.4, 1.10); var hi := l == 0
	for s in [-1.0, 1.0]: m.paint(c0, 0.62, 0.12).loft([rung(-0.2, 0.12, -0.92, -0.5, 0.8, 14, s * 1.15), rung(0.3, 0.34, -1.02, -0.32, 0.7, 14, s * 1.25), rung(1.5, 0.34, -1.02, -0.32, 0.7, 14, s * 1.25), rung(2.2, 0.12, -0.9, -0.5, 0.8, 14, s * 1.15)]); leg(m, Vector3(s * 1.2, -0.85, 0.9), Vector3(s * 1.35, -1.38, 1.0), 0.34); foil(m.paint(c0, 0.62, 0.12), [Vector3(s * 0.08, 0.95, 7.0), Vector3(s * 0.08, 0.95, 7.7)], [Vector3(s * 1.2, 1.05, 7.2), Vector3(s * 1.2, 1.05, 7.7)], 0.10); if hi: m.paint(Color(0.55, 0.20, 0.03), 0.6).box(Vector3(s * 0.29, 0.66, 4.35), Vector3(0.12, 0.10, 0.5), 0.02)
	m.paint(dk, 0.7, 0.15); m.xf = Transform3D(Basis(Vector3.RIGHT, -0.42), Vector3(0, -0.72, 2.45)); m.box(Vector3.ZERO, Vector3(1.5, 0.07, 1.5), 0.02); O(m); leg(m, Vector3(0, -0.6, -3.2), Vector3(0.001, -1.42, -3.3), 0.24)
	m.paint(c0, 0.62, 0.12); foil(m, [Vector3(0, 0.55, 6.4), Vector3(0, 0.55, 7.6)], [Vector3(0, 2.6, 7.6), Vector3(0, 2.6, 8.2)], 0.22); rotor(m, Vector3(0, 2.18, 0.1), 4, 6.9, 0.44); tailrotor(m, Vector3(-0.24, 2.3, 7.85), 4, 1.3); return {"hull": m.done()}

# --- aeroplanes and big drones -------------------------------------------------------------------------------------------

## Hinged piece behind a wing: a = inner hinge, b = outer hinge. kind 3 = flap or elevator, 5 = rudder.
static func flap(m: MeshKit, a: Vector3, b: Vector3, ca: float, cb: float, th := 0.07, kind := 3) -> void:
	m.turn(kind, (a + b) * 0.5); foil(m, [a + Vector3(0, 0, 0.015), a + Vector3(0, 0, ca)], [b + Vector3(0, 0, 0.015), b + Vector3(0, 0, cb)], th); m.still()
static func gear(m: MeshKit, a: Vector3, b: Vector3, r: float) -> void:
	m.turn(4, a); m.paint(Color(0.45, 0.45, 0.44), 0.4, 0.3).cyl(a, b, 0.065, 0.055, 10); m.paint(Color(0.62, 0.62, 0.60), 0.3, 0.4).cyl(a.lerp(b, 0.45), b + Vector3(0, 0.02, 0), 0.045, 0.045, 8); m.paint(Color(0.045, 0.043, 0.04), 0.95).cyl(b - Vector3(0.11, 0, 0), b + Vector3(0.11, 0, 0), r, r, 18); m.paint(Color(0.42, 0.42, 0.41), 0.4, 0.4).cyl(b - Vector3(0.12, 0, 0), b + Vector3(0.12, 0, 0), r * 0.55, r * 0.55, 12); m.still()
## Engine nozzle with petals; the inside glows with thrust.
static func nozzle(m: MeshKit, p: Vector3, r: float) -> void:
	m.paint(Color(0.085, 0.078, 0.07), 0.45, 0.6).lathe(p, Vector3.BACK, [[0, r], [0.4, r * 1.02], [0.8, r * 0.90], [1.35, r * 0.70], [1.35, r * 0.63], [0.7, r * 0.68], [0.6, 0.0]], 22)
	if m.lod == 0: m.paint(Color(0.05, 0.045, 0.04), 0.5, 0.6); for i in 16: var a := TAU * i / 16; var u := Vector3(cos(a), sin(a), 0); m.pipe([p + Vector3(0, 0, 0.55) + u * r * 1.0, p + Vector3(0, 0, 1.34) + u * r * 0.71], 0.013, 4)
	m.paint(Color(1.0, 0.42, 0.13), 0.6); m.still(10); m.cyl(p + Vector3(0, 0, 0.62), p + Vector3(0, 0, 0.63), r * 0.62, r * 0.62, 18); m.still()
static func aam(m: MeshKit, p: Vector3) -> void:
	m.paint(Color(0.42, 0.42, 0.40), 0.5, 0.05).lathe(p + Vector3(0, 0, 1.25), Vector3.FORWARD, [[0, 0], [0, 0.085], [2.5, 0.085], [2.75, 0.05], [2.85, 0]], 12); for i in 4: var a := PI * 0.25 + PI * 0.5 * i; var u := Vector3(cos(a), sin(a), 0); foil(m, [p + u * 0.07 + Vector3(0, 0, 0.85), p + u * 0.07 + Vector3(0, 0, 1.22)], [p + u * 0.26 + Vector3(0, 0, 1.08), p + u * 0.26 + Vector3(0, 0, 1.22)], 0.02)
static func canopy(m: MeshKit, z0: float, z1: float, y: float, w: float, h: float, c: Color) -> void:
	m.paint(GLASS, 0.02, 0.3).loft([rung(z0, w * 0.3, y, y + h * 0.15), rung(lerpf(z0, z1, 0.22), w * 0.8, y - 0.02, y + h * 0.72, 0.85), rung(lerpf(z0, z1, 0.48), w, y, y + h, 0.85), rung(lerpf(z0, z1, 0.8), w * 0.9, y + 0.05, y + h * 0.92, 0.85), rung(z1, w * 0.6, y + 0.1, y + h * 0.65, 0.85)]); m.paint(c, 0.5, 0.12); m.pipe(rung(lerpf(z0, z1, 0.30), w * 0.875, y, y + h * 0.80, 0.85).slice(0, 8), 0.022, 5)
	if m.lod == 0: m.paint(Color(0.07, 0.08, 0.05), 0.8).ball(Vector3(0, y + h * 0.45, lerpf(z0, z1, 0.5)), Vector3(0.15, 0.17, 0.16), 10)
static func seams(m: MeshKit, zs: Array, x: float, y: float) -> void:
	if m.lod == 0: m.paint(Color(0.05, 0.05, 0.05), 0.8); for z in zs: for s in [-1.0, 1.0]: m.box(Vector3(s * x, y, z), Vector3(0.012, 0.012, 0.9)); m.box(Vector3(s * x * 0.8, y + 0.02, z + 0.45), Vector3(x * 0.4, 0.012, 0.012))

static func us_f35(l: int) -> Dictionary:
	var m := MeshKit.new(l); var c := Color(0.20, 0.215, 0.23); var c2 := c.darkened(0.14); var hi := l == 0; m.paint(c, 0.48, 0.15)
	m.loft([rung(-7.0, 0.04, -0.05, 0.03, 0.6), rung(-6.3, 0.36, -0.30, 0.30, 0.5), rung(-5.0, 0.66, -0.48, 0.52, 0.5), rung(-3.6, 0.84, -0.60, 0.72, 0.5), rung(-1.5, 1.05, -0.62, 0.86, 0.45), rung(1.5, 1.08, -0.60, 0.78, 0.45), rung(3.6, 0.86, -0.50, 0.62, 0.55), rung(4.6, 0.66, -0.42, 0.52, 0.7)]); canopy(m, -5.15, -2.75, 0.42, 0.40, 0.74, c2)
	for s in [-1.0, 1.0]:
		m.paint(c, 0.48, 0.15); var bx := func(z: float, x0: float, x1: float, y0: float, y1: float, sl := 0.0) -> Array: return [Vector3(s * x0, y0, z + sl), Vector3(s * x1, y0 + 0.18, z + sl * 0.6), Vector3(s * (x1 - 0.05), y1 - 0.25, z), Vector3(s * (x1 - 0.42), y1, z - 0.1), Vector3(s * x0, y1, z)]
		m.loft([bx.call(-3.7, 0.72, 1.40, -0.52, 0.62, 0.35), bx.call(-1.8, 0.6, 1.50, -0.60, 0.66), bx.call(1.8, 0.3, 1.46, -0.56, 0.60), bx.call(4.3, 0.2, 1.05, -0.36, 0.44)], true, false); m.paint(Color(0.012, 0.012, 0.012), 0.9); m.quad(Vector3(s * 0.76, -0.50, -3.28), Vector3(s * 1.36, -0.32, -3.42), Vector3(s * 1.33, 0.36, -3.62), Vector3(s * 0.76, 0.58, -3.62), Vector3.FORWARD)
		m.paint(c, 0.48, 0.15); foil(m, [Vector3(s * 1.0, 0.18, -1.6), Vector3(s * 1.0, 0.18, 2.6)], [Vector3(s * 4.9, 0.12, 1.15), Vector3(s * 4.9, 0.12, 2.0)], 0.22); m.paint(c2, 0.5, 0.15); flap(m, Vector3(s * 1.45, 0.17, 2.55), Vector3(s * 3.1, 0.15, 2.30), 0.85, 0.65); flap(m, Vector3(s * 3.15, 0.15, 2.29), Vector3(s * 4.8, 0.12, 2.02), 0.65, 0.40)
		m.turn(3, Vector3(s * 1.1, 0.05, 4.6)); m.paint(c, 0.48, 0.15); foil(m, [Vector3(s * 0.95, 0.05, 3.9), Vector3(s * 0.95, 0.05, 5.9)], [Vector3(s * 3.2, 0.03, 5.2), Vector3(s * 3.2, 0.03, 5.95)], 0.12); m.still(); foil(m, [Vector3(s * 0.95, 0.42, 2.7), Vector3(s * 0.95, 0.42, 4.5)], [Vector3(s * 1.85, 2.25, 4.1), Vector3(s * 1.85, 2.25, 4.75)], 0.13); m.paint(c2, 0.5, 0.15); flap(m, Vector3(s * 0.98, 0.48, 4.5), Vector3(s * 1.76, 2.1, 4.72), 0.45, 0.30, 0.06, 5)
		m.team(); m.box(Vector3(s * 3.4, 0.245, 1.55), Vector3(0.55, 0.02, 0.5)); m.xf = Transform3D(Basis(Vector3.BACK, -s * 0.455), Vector3(s * 1.52, 1.55, 4.1)); m.box(Vector3.ZERO, Vector3(0.14, 0.28, 0.5)); O(m); gear(m, Vector3(s * 0.95, -0.45, 1.0), Vector3(s * 1.15, -1.25, 1.1), 0.34); if hi: m.paint(Color(0.05, 0.05, 0.05), 0.7).box(Vector3(s * 0.5, -0.615, 0.0), Vector3(0.014, 0.02, 2.8)); m.box(Vector3(s * 0.95, -0.60, 0.0), Vector3(0.014, 0.02, 2.8))
	seams(m, [-2.4, -0.6, 1.2], 0.72, 0.80); m.paint(GLASS, 0.03, 0.4).loft([rung(-6.35, 0.10, -0.42, -0.28, 0.6), rung(-6.05, 0.20, -0.52, -0.30, 0.6), rung(-5.7, 0.14, -0.50, -0.38, 0.6)]); nozzle(m, Vector3(0, 0.04, 4.5), 0.68); gear(m, Vector3(0, -0.45, -4.3), Vector3(0, -1.28, -4.45), 0.26); Models2.lamps(m, Vector3(0.0, -0.80, -4.42), 0.08); return {"hull": m.done()}
static func cn_j20(l: int) -> Dictionary:
	var m := MeshKit.new(l); var c := Color(0.135, 0.15, 0.165); var c2 := c.lightened(0.05); var hi := l == 0; m.paint(c, 0.48, 0.15)
	m.loft([rung(-8.6, 0.04, -0.02, 0.06, 0.6), rung(-7.7, 0.34, -0.26, 0.28, 0.5), rung(-6.2, 0.62, -0.42, 0.48, 0.5), rung(-4.6, 0.78, -0.50, 0.66, 0.5), rung(-2.0, 0.95, -0.52, 0.74, 0.45), rung(2.0, 1.05, -0.48, 0.66, 0.45), rung(4.8, 0.85, -0.32, 0.46, 0.6), rung(5.6, 0.5, -0.12, 0.32, 0.8)]); canopy(m, -6.7, -3.9, 0.38, 0.40, 0.72, c2)
	for s in [-1.0, 1.0]:
		m.paint(c, 0.48, 0.15); var bx := func(z: float, x0: float, x1: float, y0: float, y1: float, sl := 0.0) -> Array: return [Vector3(s * x0, y0, z + sl), Vector3(s * x1, y0 + 0.12, z + sl), Vector3(s * x1, y1 - 0.16, z), Vector3(s * (x1 - 0.25), y1, z), Vector3(s * x0, y1, z)]
		m.loft([bx.call(-4.4, 0.70, 1.38, -0.55, 0.50, 0.45), bx.call(-2.2, 0.6, 1.50, -0.58, 0.56), bx.call(2.0, 0.2, 1.50, -0.52, 0.52), bx.call(4.6, 0.1, 1.30, -0.40, 0.44)], true, false); m.paint(Color(0.012, 0.012, 0.012), 0.9); m.quad(Vector3(s * 0.74, -0.52, -3.90), Vector3(s * 1.34, -0.42, -3.90), Vector3(s * 1.34, 0.30, -4.28), Vector3(s * 0.74, 0.46, -4.28), Vector3.FORWARD)
		m.turn(3, Vector3(s * 1.4, 0.32, -2.6)); m.paint(c2, 0.5, 0.15); foil(m, [Vector3(s * 1.35, 0.30, -3.3), Vector3(s * 1.35, 0.30, -1.8)], [Vector3(s * 3.0, 0.52, -1.95), Vector3(s * 3.0, 0.52, -1.4)], 0.10); m.still(); m.paint(c, 0.48, 0.15)
		foil(m, [Vector3(s * 1.2, 0.22, -0.8), Vector3(s * 1.2, 0.22, 4.1)], [Vector3(s * 4.95, 0.10, 2.9), Vector3(s * 4.95, 0.10, 3.7)], 0.22); m.paint(c2, 0.5, 0.15); flap(m, Vector3(s * 1.55, 0.21, 4.05), Vector3(s * 3.1, 0.16, 3.90), 0.80, 0.65); flap(m, Vector3(s * 3.15, 0.16, 3.89), Vector3(s * 4.85, 0.10, 3.71), 0.65, 0.35)
		m.paint(c, 0.48, 0.15); foil(m, [Vector3(s * 1.15, 0.35, 3.9), Vector3(s * 1.15, 0.35, 5.6)], [Vector3(s * 1.75, 1.85, 5.2), Vector3(s * 1.75, 1.85, 5.85)], 0.12); flap(m.paint(c2, 0.5, 0.15), Vector3(s * 1.18, 0.42, 5.6), Vector3(s * 1.70, 1.72, 5.82), 0.40, 0.28, 0.05, 5); m.paint(c, 0.48, 0.15); foil(m, [Vector3(s * 1.05, -0.32, 4.1), Vector3(s * 1.05, -0.32, 5.4)], [Vector3(s * 1.45, -0.95, 4.9), Vector3(s * 1.45, -0.95, 5.5)], 0.08)
		nozzle(m, Vector3(s * 0.60, 0.04, 5.0), 0.50); star(m, Vector3(s * 3.3, 0.265, 2.7), 0.36, Color(0.50, 0.04, 0.03)); m.team().box(Vector3(s * 2.4, 0.33, 2.3), Vector3(0.5, 0.02, 0.5)); gear(m, Vector3(s * 0.95, -0.42, 1.6), Vector3(s * 1.2, -1.25, 1.75), 0.34); if hi: m.paint(Color(0.05, 0.05, 0.05), 0.7).box(Vector3(s * 0.55, -0.525, 0.0), Vector3(0.014, 0.02, 3.2))
	aam(m, Vector3(1.9, -0.28, 2.2)); aam(m, Vector3(-1.9, -0.28, 2.2)); m.paint(c2, 0.5, 0.15); for s in [-1.0, 1.0]: m.box(Vector3(s * 1.9, -0.06, 2.4), Vector3(0.07, 0.30, 0.9), 0.02)
	seams(m, [-2.8, -0.8, 1.4], 0.70, 0.70); gear(m, Vector3(0, -0.42, -5.2), Vector3(0, -1.28, -5.35), 0.26); Models2.lamps(m, Vector3(0.0, -0.80, -5.32), 0.08); return {"hull": m.done()}
static func nu_gripen(l: int) -> Dictionary:
	var m := MeshKit.new(l); var c := Color(0.30, 0.325, 0.345); var c2 := c.darkened(0.14); var hi := l == 0; m.paint(c2, 0.55, 0.1).loft([rung(-7.0, 0.03, 0.0, 0.06), rung(-6.4, 0.22, -0.16, 0.24), rung(-5.7, 0.36, -0.30, 0.36, 0.95)]); m.paint(c, 0.5, 0.12)
	m.loft([rung(-5.7, 0.36, -0.30, 0.36, 0.95), rung(-4.5, 0.50, -0.42, 0.54, 0.9), rung(-3.0, 0.62, -0.48, 0.70, 0.85), rung(-0.5, 0.74, -0.48, 0.76, 0.75), rung(2.4, 0.72, -0.44, 0.70, 0.8), rung(4.4, 0.56, -0.38, 0.52, 0.95)]); canopy(m, -4.95, -2.7, 0.40, 0.38, 0.70, c2)
	for s in [-1.0, 1.0]:
		m.paint(c, 0.5, 0.12); var bx := func(z: float, x0: float, x1: float, y0: float, y1: float, sl := 0.0) -> Array: return [Vector3(s * x0, y0, z + sl), Vector3(s * x1, y0, z + sl), Vector3(s * x1, y1 - 0.10, z), Vector3(s * (x1 - 0.1), y1, z), Vector3(s * x0, y1, z)]
		m.loft([bx.call(-3.0, 0.66, 1.08, -0.38, 0.36, 0.2), bx.call(-1.4, 0.5, 1.12, -0.42, 0.40), bx.call(1.8, 0.2, 1.00, -0.40, 0.42), bx.call(3.6, 0.1, 0.70, -0.32, 0.40)], true, false); m.paint(Color(0.012, 0.012, 0.012), 0.9); m.quad(Vector3(s * 0.69, -0.36, -2.79), Vector3(s * 1.05, -0.36, -2.79), Vector3(s * 1.05, 0.30, -2.98), Vector3(s * 0.69, 0.32, -2.98), Vector3.FORWARD)
		m.turn(3, Vector3(s * 1.1, 0.40, -1.9)); m.paint(c, 0.5, 0.12); foil(m, [Vector3(s * 1.0, 0.38, -2.7), Vector3(s * 1.0, 0.38, -1.2)], [Vector3(s * 2.45, 0.50, -1.45), Vector3(s * 2.45, 0.50, -0.95)], 0.09); m.still()
		foil(m, [Vector3(s * 0.85, 0.05, -1.2), Vector3(s * 0.85, 0.05, 3.1)], [Vector3(s * 4.2, 0.0, 2.05), Vector3(s * 4.2, 0.0, 2.75)], 0.20); m.paint(c2, 0.5, 0.12); flap(m, Vector3(s * 0.95, 0.05, 3.08), Vector3(s * 2.45, 0.03, 2.93), 0.62, 0.52); flap(m, Vector3(s * 2.5, 0.03, 2.92), Vector3(s * 4.1, 0.0, 2.76), 0.52, 0.35)
		aam(m, Vector3(s * 4.28, 0.0, 1.9)); for q in 2: m.paint(c2, 0.5, 0.15).box(Vector3(s * (1.7 + q * 1.2), -0.12, 1.5 + q * 0.5), Vector3(0.07, 0.26, 0.9), 0.02); aam(m, Vector3(s * (1.7 + q * 1.2), -0.32, 1.3 + q * 0.5))
		m.team().box(Vector3(s * 2.6, 0.115, 1.7), Vector3(0.5, 0.02, 0.5)); m.box(Vector3(s * 0.085, 1.75, 4.35), Vector3(0.02, 0.32, 0.5)); gear(m, Vector3(s * 0.6, -0.38, 1.1), Vector3(s * 0.98, -1.2, 1.25), 0.30)
	m.paint(c, 0.5, 0.12); foil(m, [Vector3(0, 0.55, 2.2), Vector3(0, 0.55, 4.6)], [Vector3(0, 2.75, 4.35), Vector3(0, 2.75, 5.0)], 0.16); flap(m.paint(c2, 0.5, 0.12), Vector3(0, 0.7, 4.62), Vector3(0, 2.6, 4.98), 0.55, 0.32, 0.08, 5); m.paint(c2, 0.5, 0.12).lathe(Vector3(0, -0.72, 1.6), Vector3.FORWARD, [[0, 0], [0.3, 0.2], [1.2, 0.27], [3.2, 0.27], [4.1, 0.1], [4.3, 0]], 16); m.box(Vector3(0, -0.45, 0.2), Vector3(0.10, 0.2, 1.2), 0.02)
	seams(m, [-2.0, -0.4, 1.4], 0.55, 0.72); nozzle(m, Vector3(0, 0.06, 4.3), 0.55); gear(m, Vector3(0, -0.40, -3.5), Vector3(0, -1.22, -3.35), 0.24); Models2.lamps(m, Vector3(0.0, -0.75, -3.55), 0.08); m.paint(c2, 0.5, 0.3).cyl(Vector3(0, 0.03, -6.95), Vector3(0, 0.03, -7.7), 0.016, 0.008, 6); return {"hull": m.done()}
static func prop(m: MeshKit, p: Vector3, n: int, r: float) -> void:        # pusher propeller, spins about the long axis
	m.paint(Color(0.07, 0.07, 0.07), 0.5, 0.3); m.turn(6, p); m.lathe(p, Vector3.BACK, [[0, 0.17], [0.25, 0.12], [0.36, 0]], 14); for i in n: m.xf = Transform3D(Basis(Vector3.BACK, TAU * i / n), p); m.box(Vector3(0, r * 0.55, 0.06), Vector3(0.17, r * 0.92, 0.03), 0.01)
	O(m); m.still()
static func us_reaper(l: int) -> Dictionary:
	var m := MeshKit.new(l); var c := Color(0.36, 0.375, 0.385); var c2 := c.darkened(0.15); m.paint(c, 0.5, 0.1)
	m.loft([rung(-4.7, 0.10, -0.12, 0.12), rung(-4.35, 0.36, -0.30, 0.42), rung(-3.6, 0.48, -0.36, 0.62), rung(-2.6, 0.44, -0.36, 0.48), rung(0.0, 0.42, -0.36, 0.36), rung(2.6, 0.38, -0.30, 0.42), rung(3.9, 0.24, -0.16, 0.36)]); m.loft([rung(1.6, 0.10, 0.3, 0.42), rung(2.0, 0.24, 0.3, 0.70), rung(3.5, 0.24, 0.25, 0.62), rung(4.0, 0.16, 0.1, 0.4)]); m.paint(BLACK, 0.9).box(Vector3(0, 0.55, 1.88), Vector3(0.28, 0.16, 0.05), 0.01)
	for s in [-1.0, 1.0]:
		m.paint(c, 0.5, 0.1); foil(m, [Vector3(s * 0.35, 0.05, -0.55), Vector3(s * 0.35, 0.05, 0.55)], [Vector3(s * 7.2, 0.28, 0.05), Vector3(s * 7.2, 0.28, 0.42)], 0.17); m.paint(c2, 0.5, 0.1); flap(m, Vector3(s * 0.8, 0.06, 0.55), Vector3(s * 3.6, 0.16, 0.50), 0.26, 0.22, 0.05); flap(m, Vector3(s * 3.7, 0.16, 0.50), Vector3(s * 7.0, 0.27, 0.43), 0.22, 0.14, 0.05); m.paint(c, 0.5, 0.1); foil(m, [Vector3(s * 7.2, 0.28, 0.05), Vector3(s * 7.2, 0.28, 0.42)], [Vector3(s * 7.35, 0.62, 0.30), Vector3(s * 7.35, 0.62, 0.50)], 0.04)
		foil(m, [Vector3(s * 0.15, 0.15, 2.9), Vector3(s * 0.15, 0.15, 3.75)], [Vector3(s * 1.75, 1.45, 3.55), Vector3(s * 1.75, 1.45, 4.0)], 0.10); m.paint(c2, 0.5, 0.1); flap(m, Vector3(s * 0.4, 0.36, 3.78), Vector3(s * 1.65, 1.37, 3.98), 0.24, 0.16, 0.04, 5); m.team().box(Vector3(s * 4.6, 0.265, 0.2), Vector3(0.55, 0.02, 0.34))
		for q in 2: missiles_rail(m, Vector3(s * (1.5 + q * 1.3), -0.22 + q * 0.04, 0.0), c2)
		gear(m, Vector3(s * 0.35, -0.3, 0.9), Vector3(s * 0.95, -1.15, 1.0), 0.24)
	m.paint(c, 0.5, 0.1); foil(m, [Vector3(0, -0.1, 3.2), Vector3(0, -0.1, 3.8)], [Vector3(0, -0.95, 3.6), Vector3(0, -0.95, 3.95)], 0.08); m.paint(dk, 0.5, 0.2).ball(Vector3(0, -0.52, -3.7), Vector3(0.27, 0.27, 0.27), 18); m.paint(GLASS, 0.03, 0.4).cyl(Vector3(0, -0.55, -3.95), Vector3(0, -0.55, -3.985), 0.14, 0.13, 14); prop(m, Vector3(0, 0.12, 4.0), 4, 1.15); gear(m, Vector3(0, -0.3, -2.7), Vector3(0, -1.18, -2.75), 0.2); return {"hull": m.done()}
static func missiles_rail(m: MeshKit, p: Vector3, c: Color) -> void:
	m.paint(c, 0.5, 0.15).box(p + Vector3(0, 0.12, 0), Vector3(0.06, 0.24, 0.6), 0.015); for s in [-1.0, 1.0]: m.paint(Color(0.10, 0.11, 0.08), 0.55, 0.15).lathe(p + Vector3(s * 0.14, -0.08, 0.72), Vector3.FORWARD, [[0, 0], [0, 0.085], [1.42, 0.085], [1.50, 0.07], [1.58, 0]], 12)
static func uz_semurgh(l: int) -> Dictionary:                              # bird-shaped wing, feathers at the tips, two tail booms
	var m := MeshKit.new(l); var c := Color(0.40, 0.40, 0.375); var c2 := c.darkened(0.14); var tq := Color(0.03, 0.26, 0.28); m.paint(c, 0.5, 0.1)
	m.loft([rung(-4.9, 0.04, -0.20, -0.10), rung(-4.55, 0.18, -0.22, 0.12), rung(-3.8, 0.38, -0.36, 0.46), rung(-2.4, 0.52, -0.42, 0.62), rung(-0.2, 0.60, -0.40, 0.58), rung(1.6, 0.46, -0.30, 0.52), rung(2.5, 0.24, -0.10, 0.40)]); m.paint(tq, 0.45, 0.2).loft([rung(-3.7, 0.12, 0.42, 0.50), rung(-2.8, 0.26, 0.44, 0.68), rung(-1.2, 0.22, 0.5, 0.68), rung(0.6, 0.08, 0.45, 0.56)])
	for s in [-1.0, 1.0]:
		m.paint(c, 0.5, 0.1); foil(m, [Vector3(s * 0.45, 0.10, -1.9), Vector3(s * 0.45, 0.10, 0.9)], [Vector3(s * 2.6, 0.62, -0.75), Vector3(s * 2.6, 0.62, 0.75)], 0.24); foil(m, [Vector3(s * 2.6, 0.62, -0.75), Vector3(s * 2.6, 0.62, 0.75)], [Vector3(s * 5.4, 0.42, 0.25), Vector3(s * 5.4, 0.42, 1.10)], 0.16)
		for q in 4: m.paint(tq if q % 2 else c2, 0.5, 0.1); foil(m, [Vector3(s * 5.35, 0.42, 0.25 + q * 0.21), Vector3(s * 5.35, 0.42, 0.47 + q * 0.21)], [Vector3(s * (6.9 - q * 0.28), 0.62 - q * 0.10, 0.85 + q * 0.34), Vector3(s * (6.9 - q * 0.28), 0.62 - q * 0.10, 1.0 + q * 0.34)], 0.04)
		m.paint(c2, 0.5, 0.1); flap(m, Vector3(s * 2.7, 0.62, 0.76), Vector3(s * 5.3, 0.43, 1.08), 0.30, 0.20, 0.05); m.paint(c, 0.5, 0.1); m.loft([rung(0.4, 0.12, 0.42, 0.66, 1.0, 12, s * 1.55), rung(1.2, 0.13, 0.40, 0.66, 1.0, 12, s * 1.55), rung(4.6, 0.07, 0.46, 0.60, 1.0, 12, s * 1.55)]); foil(m, [Vector3(s * 1.55, 0.5, 3.6), Vector3(s * 1.55, 0.5, 4.6)], [Vector3(s * 1.95, 1.75, 4.5), Vector3(s * 1.95, 1.75, 5.0)], 0.09); flap(m.paint(tq, 0.5, 0.1), Vector3(s * 1.60, 0.62, 4.62), Vector3(s * 1.92, 1.65, 4.98), 0.28, 0.2, 0.04, 5)
		m.team().box(Vector3(s * 3.7, 0.655, 0.30), Vector3(0.55, 0.02, 0.4)); missiles_rail(m, Vector3(s * 1.55, 0.05, -0.35), c2); missiles_rail(m, Vector3(s * 2.75, 0.25, 0.0), c2); gear(m, Vector3(s * 0.4, -0.3, 0.6), Vector3(s * 1.0, -1.12, 0.7), 0.24)
	m.paint(c2, 0.5, 0.1); foil(m, [Vector3(-1.55, 0.52, 4.0), Vector3(-1.55, 0.52, 4.55)], [Vector3(1.55, 0.52, 4.0), Vector3(1.55, 0.52, 4.55)], 0.07); m.paint(BLACK, 0.5, 0.2).ball(Vector3(0, -0.50, -3.2), Vector3(0.27, 0.27, 0.27), 18); m.paint(GLASS, 0.03, 0.4).cyl(Vector3(0, -0.53, -3.45), Vector3(0, -0.53, -3.485), 0.14, 0.13, 14); prop(m, Vector3(0, 0.16, 2.5), 3, 1.1); gear(m, Vector3(0, -0.3, -2.6), Vector3(0, -1.15, -2.65), 0.2); return {"hull": m.done()}

# --- robot dog -------------------------------------------------------------------------------------------------------

static func cn_dog(l: int) -> Dictionary:
	var m := MeshKit.new(l); var c := Color(0.115, 0.125, 0.12); var hi := l == 0; m.paint(c, 0.55, 0.25).box(Vector3(0, 0.62, 0), Vector3(0.34, 0.24, 0.92), 0.06); m.paint(c0, 0.7, 0.1).box(Vector3(0, 0.76, 0.05), Vector3(0.30, 0.08, 0.70), 0.03)
	m.paint(c, 0.55, 0.25).box(Vector3(0, 0.66, -0.55), Vector3(0.24, 0.20, 0.22), 0.05); m.paint(GLASS, 0.03, 0.4); for x in [-0.06, 0.06]: m.cyl(Vector3(x, 0.68, -0.66), Vector3(x, 0.68, -0.675), 0.035, 0.035, 10)
	m.team().box(Vector3(0, 0.802, 0.28), Vector3(0.18, 0.012, 0.16))
	m.paint(BLACK, 0.5, 0.5).box(Vector3(0, 0.90, -0.02), Vector3(0.09, 0.13, 0.46), 0.015); m.lathe(Vector3(0, 0.92, -0.22), Vector3.FORWARD, [[0, 0.028], [0.35, 0.026], [0.35, 0.016], [0.62, 0.014], [0.62, 0.024], [0.70, 0.024], [0.70, 0]], 10); m.paint(Color(0.13, 0.14, 0.08), 0.7, 0.15).box(Vector3(0.12, 0.88, 0.05), Vector3(0.13, 0.14, 0.22), 0.02); if hi: m.paint(STEEL, 0.5, 0.4).cyl(Vector3(0, 0.78, 0.05), Vector3(0, 0.86, 0.05), 0.07, 0.05, 10); sight(m, Vector3(-0.09, 0.96, 0.0), Vector3(0.07, 0.08, 0.14), c); m.paint(BLACK, 0.6, 0.2).cyl(Vector3(0.12, 0.8, 0.38), Vector3(0.12, 1.15, 0.38), 0.006, 0.004, 5)
	for i in 4:                                                    # hip, thigh, shin; the shader swings them
		var s := -1.0 if i % 2 == 0 else 1.0; var z := -0.36 if i < 2 else 0.36; var h := Vector3(s * 0.24, 0.62, z); var ph := 0.0 if i == 0 or i == 3 else 0.5
		m.paint(c, 0.5, 0.3).cyl(Vector3(s * 0.15, 0.62, z), Vector3(s * 0.30, 0.62, z), 0.085, 0.085, 12); m.turn(13, Vector3(h.x, h.y, h.z)); m.paint(c.lightened(0.04), 0.5, 0.25); m.pipe([h, h + Vector3(0, -0.30, 0.20)], 0.055, 8); m.paint(c, 0.5, 0.25); m.pipe([h + Vector3(0, -0.30, 0.20), h + Vector3(0, -0.58, 0.02)], 0.035, 8); m.paint(BLACK, 0.95).ball(h + Vector3(0, -0.585, 0.02), Vector3(0.04, 0.04, 0.04), 8); m.still()
	return {"hull": m.done()}
