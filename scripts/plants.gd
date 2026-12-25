class_name Plants
## Trees, bushes and reeds: a trunk with branches, and cards with leaves painted by tools/plants/paint.py.
var V := PackedVector3Array()
var N := PackedVector3Array()
var C := PackedColorArray()
var X := PackedVector2Array()
static func has(n: String) -> bool: return n in ["leaf0", "leaf1", "leaf2", "pine", "bush", "reed", "palm", "palm0", "palm1"]
static func build(n: String, l: int) -> ArrayMesh:
	var p := Plants.new()
	if n == "pine": p.pine(l)
	elif n.begins_with("palm"): p.palm(l, 8 if n == "palm1" else 5, 5.2 if n == "palm1" else 7.0)
	elif n == "bush": p.bush(l)
	elif n == "reed": p.reed(l)
	else: p.leaf(int(n.right(1)), l)
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = p.V; a[Mesh.ARRAY_NORMAL] = p.N; a[Mesh.ARRAY_COLOR] = p.C; a[Mesh.ARRAY_TEX_UV] = p.X
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(0, Art.foliage); return m

func limb(a: Vector3, b: Vector3, r0: float, r1: float, c: Color, seg: int) -> void:
	var d := (b - a).normalized(); var u := d.cross(Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.UP).normalized(); var w := d.cross(u); c.a = 0.0
	for i in seg:
		var p: Array[Vector3] = []
		for k in [i, i + 1]: var t: float = TAU * k / seg; p.append(u * cos(t) + w * sin(t))
		for q in [[a, p[0], r0], [a, p[1], r0], [b, p[1], r1], [a, p[0], r0], [b, p[1], r1], [b, p[0], r1]]: V.append(q[0] + q[1] * q[2]); N.append(q[1]); C.append(c); X.append(Vector2.ZERO)

## A card: middle of its lower edge, up and side vectors (full size), picture 0-7. shade: position -> [normal, light].
func card(o: Vector3, up: Vector3, side: Vector3, pic: int, c: Color, shade: Callable) -> void:
	var u0 := (pic % 4) * 0.25 + 0.002; var v0 := (pic / 4) * 0.5 + 0.003; var q := [[o - side * 0.5, Vector2(u0, v0 + 0.494)], [o + side * 0.5, Vector2(u0 + 0.246, v0 + 0.494)], [o + side * 0.5 + up, Vector2(u0 + 0.246, v0)], [o - side * 0.5 + up, Vector2(u0, v0)]]
	for i in [0, 1, 2, 0, 2, 3]: var s: Array = shade.call(q[i][0]); V.append(q[i][0]); N.append(s[0]); C.append(Color(c.r * s[1], c.g * s[1], c.b * s[1], 1.0)); X.append(q[i][1])

func leaf(k: int, l: int) -> void:
	var g := RandomNumberGenerator.new(); g.seed = 40 + k; var h: float = [9.5, 11.5, 7.6][k]; var r: float = [3.3, 2.7, 3.1][k]; var bark: Color = [Color(0.155, 0.120, 0.090), Color(0.42, 0.40, 0.36), Color(0.135, 0.110, 0.085)][k]; var bare := Art.season == "winter"; var sg := 9 if l == 0 else 4
	var bend := Vector3(g.randf_range(-0.5, 0.5), 0, g.randf_range(-0.5, 0.5)); var blobs := []; var top := bend + Vector3(0, h * 0.62, 0)
	limb(Vector3(0, -0.3, 0), bend * 0.25 + Vector3(0, h * 0.16, 0), 0.34 if k != 1 else 0.24, 0.23 if k != 1 else 0.19, bark, sg); limb(bend * 0.25 + Vector3(0, h * 0.16, 0), top, 0.23 if k != 1 else 0.19, 0.10, bark, sg)
	for i in 9:
		var t := i / 8.0; var a := i * 2.4 + g.randf() * 0.6; var b := (bend * 0.25 + Vector3(0, h * 0.16, 0)).lerp(top, 0.28 + 0.70 * t); var out := r * (0.72 - 0.34 * absf(t - 0.35)) * g.randf_range(0.75, 1.05); var e := Vector3(cos(a) * out, h * lerpf(0.44, 0.84, t) + g.randf_range(-0.3, 0.4), sin(a) * out) + bend * t
		var mid := b.lerp(e, 0.5) - Vector3(0, 0.12, 0); limb(b, mid, 0.095, 0.06, bark, 5 if l == 0 else 3); limb(mid, e, 0.06, 0.025, bark, 4 if l == 0 else 3); blobs.append([e, r * g.randf_range(0.40, 0.54)])
	blobs.append([bend + Vector3(0, h * 0.86, 0), r * 0.46]); blobs.append([bend * 0.6 + Vector3(0, h * 0.62, 0), r * 0.55]); var cen := bend * 0.6 + Vector3(0, h * 0.64, 0)
	if bare:
		var gray := func(_p: Vector3) -> Array: return [Vector3(0.3, 0.9, 0.2).normalized(), 1.0]
		for b in blobs: for i in (5 if l == 0 else 2): var d := Vector3(g.randfn(), absf(g.randfn()) + 0.7, g.randfn()).normalized(); var s := d.cross(Vector3(g.randfn(), g.randfn(), g.randfn())).normalized(); var z: float = b[1] * g.randf_range(1.3, 1.9); card(b[0] - d * z * 0.25, d * z, s * z, 3, bark * 1.15, gray)
		return
	var pal: Array = {"spring": [[Color(0.150, 0.235, 0.045), Color(0.235, 0.32, 0.075)], [Color(0.19, 0.26, 0.06), Color(0.29, 0.35, 0.10)], [Color(0.13, 0.20, 0.04), Color(0.21, 0.28, 0.07)]], "summer": [[Color(0.062, 0.105, 0.026), Color(0.115, 0.165, 0.042)], [Color(0.090, 0.130, 0.038), Color(0.155, 0.195, 0.062)], [Color(0.055, 0.092, 0.028), Color(0.100, 0.140, 0.040)]], "autumn": [[Color(0.235, 0.075, 0.010), Color(0.315, 0.135, 0.014)], [Color(0.265, 0.165, 0.014), Color(0.330, 0.225, 0.024)], [Color(0.110, 0.100, 0.022), Color(0.215, 0.120, 0.018)]]}[Art.season][k]
	for b in blobs:
		var bc: Vector3 = b[0]; var br: float = b[1]; var tone := g.randf_range(0.82, 1.15)
		var shade := func(p: Vector3) -> Array:
			var n: Vector3 = ((p - cen) * Vector3(1, 1.15, 1) / r * 0.8 + (p - bc) / br * 0.55 + Vector3(0, 0.30, 0)).normalized(); var deep: float = clampf((p - cen).length() / (r * 1.15), 0.0, 1.0); return [n, lerpf(0.42, 1.0, deep) * lerpf(0.60, 1.12, clampf((p.y - h * 0.32) / (h * 0.55), 0.0, 1.0))]
		for i in (13 if l == 0 else 4):
			var d := Vector3(g.randfn(), g.randfn() * 0.85 + 0.12, g.randfn()).normalized(); var face := (d + Vector3(g.randfn(), g.randfn(), g.randfn()) * 0.55).normalized(); var s := face.cross(Vector3(g.randfn(), g.randfn(), g.randfn())).normalized(); var u := s.cross(face); var z := br * (g.randf_range(1.15, 1.6) if l == 0 else g.randf_range(1.9, 2.4)); var p: Vector3 = bc + d * br * (0.62 if l == 0 else 0.35)
			var c: Color = pal[0].lerp(pal[1], g.randf()) * tone; card(p - u * z * 0.5, u * z, s * z, 0 if g.randf() < 0.7 else 1, c, shade)

func pine(l: int) -> void:
	var g := RandomNumberGenerator.new(); g.seed = 9; var h := 11.0; var bark := Color(0.125, 0.092, 0.070); limb(Vector3(0, -0.3, 0), Vector3(0, h * 0.9, 0), 0.23, 0.03, bark, 8 if l == 0 else 4)
	var c0 := Color(0.048, 0.082, 0.040); var c1 := Color(0.085, 0.120, 0.055); var tiers := 15 if l == 0 else 5
	for i in tiers:
		var f := (i + 0.2) / tiers; var y := lerpf(1.5, h * 0.93, f); var r := 2.75 * pow(1.0 - f, 0.82) + 0.32; var cnt := (7 if f < 0.7 else 5) if l == 0 else 5
		for j in cnt:
			var a := TAU * (j + g.randf() * 0.35) / cnt + i * 1.7; var d := Vector3(cos(a), 0, sin(a)); var q := r * g.randf_range(0.82, 1.12); var drop := lerpf(0.42, -0.10, f); var u := (d - Vector3(0, drop, 0)).normalized(); var s := Vector3(-d.z, 0, d.x) * q * (0.80 if l == 0 else 1.25)
			var shade := func(p: Vector3) -> Array: var o := Vector2(p.x, p.z).length() / r; return [(d * 0.75 + Vector3(0, 0.75, 0)).normalized(), lerpf(0.38, 1.10, clampf(o, 0.0, 1.0)) * lerpf(0.78, 1.1, f)]
			var root := Vector3(0, y, 0); var kink := root + u * q * 0.55; card2(root, kink, kink + (u + Vector3(0, 0.22, 0)).normalized() * q * 0.45, s, 2, c0.lerp(c1, g.randf()), shade)
	var sh := func(p: Vector3) -> Array: return [Vector3(p.x, 0.6, p.z).normalized(), 0.95]
	for i in (3 if l == 0 else 2): var a := PI * i / (3.0 if l == 0 else 2.0); card(Vector3(0, h * (0.80 if l == 0 else 0.12), 0), Vector3(0, h * (0.24 if l == 0 else 0.90), 0), Vector3(cos(a), 0, sin(a)) * (1.0 if l == 0 else 4.6), 2, c0.lerp(c1, 0.5), sh)

## The same with a bend in the middle, for boughs that hang and lift again at the tip.
func card2(a: Vector3, b: Vector3, e: Vector3, side: Vector3, pic: int, c: Color, shade: Callable) -> void:
	var u0 := (pic % 4) * 0.25 + 0.002; var v0 := (pic / 4) * 0.5 + 0.003
	for r in [[a, b, 0.494, 0.222], [b, e, 0.222, 0.0]]:
		var q := [[r[0] - side * 0.5, Vector2(u0, v0 + r[2])], [r[0] + side * 0.5, Vector2(u0 + 0.246, v0 + r[2])], [r[1] + side * 0.5, Vector2(u0 + 0.246, v0 + r[3])], [r[1] - side * 0.5, Vector2(u0, v0 + r[3])]]
		for i in [0, 1, 2, 0, 2, 3]: var s: Array = shade.call(q[i][0]); V.append(q[i][0]); N.append(s[0]); C.append(Color(c.r * s[1], c.g * s[1], c.b * s[1], 1.0)); X.append(q[i][1])

func bush(l: int) -> void:
	var g := RandomNumberGenerator.new(); g.seed = 3; var dry := Art.season == "winter"; var pal: Array = [Color(0.20, 0.17, 0.13), Color(0.26, 0.22, 0.17)] if dry else ([Color(0.20, 0.175, 0.075), Color(0.30, 0.25, 0.12)] if Art.biome == "desert" else ([Color(0.22, 0.135, 0.035), Color(0.34, 0.22, 0.06)] if Art.season == "autumn" else [Color(0.085, 0.125, 0.032), Color(0.15, 0.19, 0.055)]))
	var sh := func(p: Vector3) -> Array: return [Vector3(p.x * 0.7, 0.8, p.z * 0.7).normalized(), 0.45 + 0.75 * clampf(p.y / 0.9, 0.0, 1.0)]
	for i in (9 if l == 0 else 3):
		var a := TAU * i / (9.0 if l == 0 else 3.0) * 1.6 + g.randf(); var d := Vector3(cos(a), 0, sin(a)); var z := g.randf_range(0.75, 1.15); card(d * g.randf() * 0.32 * float(l == 0), (Vector3.UP + d * g.randf_range(-0.1, 0.45)).normalized() * z, Vector3(-d.z, 0, d.x) * z * 1.15, 3 if dry else 6, pal[0].lerp(pal[1], g.randf()), sh)
	if not dry and Art.biome == "green": for i in (8 if l == 0 else 2): var d := Vector3(g.randfn(), absf(g.randfn()) * 0.7 + 0.2, g.randfn()).normalized(); var s := d.cross(Vector3(g.randfn(), g.randfn(), g.randfn())).normalized(); var u := s.cross(d); card(Vector3(0, 0.32, 0) + d * 0.30 - u * 0.40, u * 0.8, s * 0.8, 1, pal[0].lerp(pal[1], g.randf()), sh)

func reed(l: int) -> void:
	var g := RandomNumberGenerator.new(); g.seed = 12; var pal: Array = [Color(0.30, 0.25, 0.14), Color(0.40, 0.34, 0.20)] if Art.season in ["winter", "autumn"] else [Color(0.12, 0.16, 0.05), Color(0.24, 0.24, 0.09)]
	var sh := func(p: Vector3) -> Array: return [Vector3(p.x * 0.4, 0.9, p.z * 0.4).normalized(), 0.5 + 0.35 * p.y]
	for i in (8 if l == 0 else 3): var a := g.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var z := g.randf_range(1.4, 2.1); card(d * g.randf() * 0.55, Vector3(d.x * 0.10, 1, d.z * 0.10) * z, Vector3(-d.z, 0, d.x) * 1.35, 5, pal[0].lerp(pal[1], g.randf()), sh)

## Date palm: a ringed trunk, arching fronds and dry ones hanging below.
func palm(l: int, sd: int, tall: float) -> void:
	var g := RandomNumberGenerator.new(); g.seed = sd; var p := Vector3(0, -0.2, 0); var n := 8 if l == 0 else 3; var bark := Color(0.20, 0.155, 0.105); var lean := 0.7 if sd == 5 else -1.1
	for i in n: var f := float(i + 1) / n; var q := Vector3(lean * f * f, tall * f, 0.15 * sin(f * 3.0)); limb(p, q, 0.27 - 0.09 * f + 0.05, 0.25 - 0.10 * f, bark * (0.85 + 0.3 * float(i % 2)), 9 if l == 0 else 4); p = q
	var cnt := 34 if l == 0 else 13; var green := Color(0.085, 0.125, 0.036); var dry := Color(0.27, 0.20, 0.10); var sg := 5 if l == 0 else 3
	for i in cnt:
		var a := i * 2.39996 + g.randf() * 0.3; var t := (i + 0.5) / cnt; var up := lerpf(1.35, -0.75, t); var ln := g.randf_range(2.7, 3.4) * (0.85 + 0.15 * sin(PI * t)); var d := Vector3(cos(a), 0, sin(a)); var side := Vector3(-d.z, 0, d.x); var c := green.lerp(Color(0.16, 0.175, 0.055), g.randf()); if t > 0.80: c = dry * g.randf_range(0.7, 1.1)
		var pts := []; for k in sg + 1: var u := float(k) / sg; pts.append(p + (d * cos(up) + Vector3(0, sin(up), 0)) * ln * u + Vector3(0, -1.25 * u * u * (1.2 - 0.4 * up) if t < 0.8 else -0.5 * u, 0))
		for k in sg:
			var e: Vector3 = pts[k + 1] - pts[k]; var nn := side.cross(e).normalized(); nn = nn if nn.y > 0.0 else -nn; var w := side * 1.15; var u0 := 0.752; var sh := lerpf(0.55, 1.05, float(k) / sg) * lerpf(1.1, 0.8, t); var cc := Color(c.r * sh, c.g * sh, c.b * sh, 1.0); var v0 := 0.997 - 0.494 * k / sg; var v1 := 0.997 - 0.494 * (k + 1) / sg; var dn := nn * -0.16      # leaflets fold down from the rib
			for s in [-0.5, 0.5]:
				var q := [[pts[k], Vector2(u0 + 0.123, v0)], [pts[k] + w * s + dn, Vector2(u0 + 0.123 + 0.246 * s, v0)], [pts[k + 1] + w * s + dn, Vector2(u0 + 0.123 + 0.246 * s, v1)], [pts[k + 1], Vector2(u0 + 0.123, v1)]]
				for z in [0, 1, 2, 0, 2, 3]: V.append(q[z][0]); N.append((nn + side * s * 0.7 + d * 0.2).normalized()); C.append(cc); X.append(q[z][1])
