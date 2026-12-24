class_name MeshKit
## Builds detailed hard-surface meshes in code. Far versions (lod 1) skip bevels and small parts.
var V := PackedVector3Array()
var N := PackedVector3Array()
var C := PackedColorArray()
var U := PackedVector2Array()
var K := PackedFloat32Array()
var col := Color.WHITE
var ro := 0.8
var me := 0.0
var kind := 0.0
var piv := Vector3.ZERO
var xf := Transform3D.IDENTITY
var lod := 0
var camo := false              # painted hull colour gets a camouflage pattern
var base := Color.BLACK
var men := false
var X := PackedVector2Array()  # soft shadow, camouflage

func _init(l := 0) -> void: lod = l

func paint(c: Color, r := 0.8, m := 0.0) -> MeshKit:
	col = c; ro = r; me = m; return self

func team() -> MeshKit:
	col = Color(1, 1, 1, 0); ro = 0.7; me = 0.0; return self

func still(mat := 0.0) -> void:
	kind = 0.0; piv = Vector3(mat, 0, 0)

func turn(k: float, p: Vector3) -> void:
	kind = k; piv = p

func tri3(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, cl: Color) -> void:
	a = xf * a; b = xf * b; c = xf * c
	na = (xf.basis * na).normalized(); nb = (xf.basis * nb).normalized(); nc = (xf.basis * nc).normalized()
	if (c - a).cross(b - a).dot(na + nb + nc) < 0.0:
		var t := b; b = c; c = t
		t = nb; nb = nc; nc = t
	V.append(a); V.append(b); V.append(c)
	N.append(na); N.append(nb); N.append(nc)
	var cm := 0.0
	if camo and cl.a > 0.5 and cl.g > 0.05 and absf(cl.r / cl.g - base.r / base.g) < 0.07 and absf(cl.b / cl.g - base.b / base.g) < 0.09: cm = 1.0
	for i in 3:
		C.append(cl); U.append(Vector2(ro, me)); X.append(Vector2(1.0, cm if not men else 0.0))
		K.append(piv.x); K.append(piv.y); K.append(piv.z); K.append(kind)

func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, cl := col) -> void: tri3(a, b, c, n, n, n, cl)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, cl := col) -> void:
	tri3(a, b, c, n, n, n, cl); tri3(a, c, d, n, n, n, cl)

const FACES := [[0, 1, 5, 4], [2, 3, 7, 6], [0, 2, 6, 4], [1, 3, 7, 5], [0, 1, 3, 2], [4, 5, 7, 6]]
const EDGES := [[0, 1], [2, 3], [4, 5], [6, 7], [0, 2], [1, 3], [4, 6], [5, 7], [0, 4], [1, 5], [2, 6], [3, 7]]

## Six-sided block. top = size of the top face relative to the bottom, off = shift of the top (x, z).
func box(c: Vector3, s: Vector3, bev := 0.0, top := Vector2.ONE, off := Vector2.ZERO) -> void:
	if lod > 0: bev = 0.0
	var h := s * 0.5
	var p: Array[Vector3] = []
	for i in 8:
		var sx := 1.0 if i & 1 else -1.0
		var sz := 1.0 if i & 2 else -1.0
		if i & 4: p.append(c + Vector3(sx * h.x * top.x + off.x, h.y, sz * h.z * top.y + off.y))
		else: p.append(c + Vector3(sx * h.x, -h.y, sz * h.z))
	var fn: Array[Vector3] = []
	var ins: Array[Dictionary] = []
	for f in FACES:
		var a := p[f[0]]; var b := p[f[1]]; var d := p[f[2]]; var e := p[f[3]]
		var n := (d - a).cross(e - b)
		if n.length_squared() < 1e-10: n = Vector3.UP
		n = n.normalized()
		if n.dot((a + b + d + e) * 0.25 - c) < 0.0: n = -n
		fn.append(n)
		var m := {}
		for i in 4:
			var q := p[f[i]]
			var u := (p[f[(i + 1) % 4]] - q); var w := (p[f[(i + 3) % 4]] - q)
			m[f[i]] = q + u.normalized() * minf(bev, u.length() * 0.45) + w.normalized() * minf(bev, w.length() * 0.45)
		ins.append(m)
		quad(m[f[0]], m[f[1]], m[f[2]], m[f[3]], n)
	if bev <= 0.0: return
	var ec := Color(minf(col.r * 1.28 + 0.03, 1), minf(col.g * 1.28 + 0.03, 1), minf(col.b * 1.28 + 0.03, 1), col.a)
	for ed in EDGES:
		var fs: Array[int] = []
		for i in 6:
			if ins[i].has(ed[0]) and ins[i].has(ed[1]): fs.append(i)
		var n2 := (fn[fs[0]] + fn[fs[1]]).normalized()
		quad(ins[fs[0]][ed[0]], ins[fs[0]][ed[1]], ins[fs[1]][ed[1]], ins[fs[1]][ed[0]], n2, ec)
	for i in 8:
		var t: Array[Vector3] = []; var n3 := Vector3.ZERO
		for j in 6:
			if ins[j].has(i): t.append(ins[j][i]); n3 += fn[j]
		tri(t[0], t[1], t[2], n3.normalized(), ec)

func cyl(a: Vector3, b: Vector3, r0: float, r1 := -1.0, seg := 12, caps := true) -> void:
	if r1 < 0.0: r1 = r0
	if lod > 0: seg = clampi(seg / 2, 4, seg) if maxf(r0, r1) < 0.7 else maxi(10, seg * 2 / 3)      # big round things stay round far away
	var ax := (b - a).normalized()
	var u := ax.cross(Vector3.UP if absf(ax.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := ax.cross(u)
	for i in seg:
		var t0 := TAU * i / seg; var t1 := TAU * (i + 1) / seg
		var d0 := u * cos(t0) + w * sin(t0); var d1 := u * cos(t1) + w * sin(t1)
		tri3(a + d0 * r0, a + d1 * r0, b + d1 * r1, d0, d1, d1, col)
		tri3(a + d0 * r0, b + d1 * r1, b + d0 * r1, d0, d1, d0, col)
		if caps:
			if r0 > 0.0: tri(a, a + d0 * r0, a + d1 * r0, -ax)
			if r1 > 0.0: tri(b, b + d0 * r1, b + d1 * r1, ax)

## Rounded body part through a row of upright rings: [centre, half width, half depth]. Closed at both ends.
func tube(rings: Array, seg := 14) -> void:
	if lod > 0: seg = maxi(6, seg / 2)
	var n := rings.size(); var pts := []; var nor := []
	for j in n:
		var c: Vector3 = rings[j][0]; var a: Vector3 = rings[maxi(0, j - 1)][0]; var b: Vector3 = rings[mini(n - 1, j + 1)][0]; var dy := maxf(absf(b.y - a.y), 0.001); var dr: float = (rings[mini(n - 1, j + 1)][1] - rings[maxi(0, j - 1)][1]) / dy; var row := []; var nr := []
		for i in seg + 1: var t := TAU * i / seg; row.append(c + Vector3(cos(t) * rings[j][1], 0, sin(t) * rings[j][2])); nr.append(Vector3(cos(t) / rings[j][1], -dr / maxf(rings[j][1], 0.01), sin(t) / rings[j][2]).normalized())
		pts.append(row); nor.append(nr)
	for j in n - 1:
		for i in seg: tri3(pts[j][i], pts[j][i + 1], pts[j + 1][i + 1], nor[j][i], nor[j][i + 1], nor[j + 1][i + 1], col); tri3(pts[j][i], pts[j + 1][i + 1], pts[j + 1][i], nor[j][i], nor[j + 1][i + 1], nor[j + 1][i], col)
	for i in seg: tri(rings[0][0], pts[0][i], pts[0][i + 1], Vector3.DOWN); tri(rings[n - 1][0], pts[n - 1][i], pts[n - 1][i + 1], Vector3.UP)

func ball(c: Vector3, s: Vector3, seg := 10, half := false) -> void:
	if lod > 0: seg = maxi(6, seg / 2)
	var rings := maxi(3, seg / 2)
	for j in rings:
		var a0 := PI * (0.5 if half else 1.0) * j / rings; var a1 := PI * (0.5 if half else 1.0) * (j + 1) / rings
		for i in seg:
			var t0 := TAU * i / seg; var t1 := TAU * (i + 1) / seg
			var p := [Vector3(sin(a0) * cos(t0), cos(a0), sin(a0) * sin(t0)), Vector3(sin(a0) * cos(t1), cos(a0), sin(a0) * sin(t1)),
				Vector3(sin(a1) * cos(t1), cos(a1), sin(a1) * sin(t1)), Vector3(sin(a1) * cos(t0), cos(a1), sin(a1) * sin(t0))]
			if j > 0: tri3(c + p[0] * s, c + p[1] * s, c + p[2] * s, p[0], p[1], p[2], col)
			tri3(c + p[0] * s, c + p[2] * s, c + p[3] * s, p[0], p[2], p[3], col)

## Side profile (z, y) pushed out between x0 and x1.
func prism(poly: PackedVector2Array, x0: float, x1: float) -> void:
	var idx := Geometry2D.triangulate_polygon(poly)
	for i in range(0, idx.size(), 3):
		var a := poly[idx[i]]; var b := poly[idx[i + 1]]; var c := poly[idx[i + 2]]
		tri(Vector3(x0, a.y, a.x), Vector3(x0, b.y, b.x), Vector3(x0, c.y, c.x), Vector3(signf(x0 - x1), 0, 0))
		tri(Vector3(x1, a.y, a.x), Vector3(x1, b.y, b.x), Vector3(x1, c.y, c.x), Vector3(signf(x1 - x0), 0, 0))
	var cw := Geometry2D.is_polygon_clockwise(poly)
	for i in poly.size():
		var a := poly[i]; var b := poly[(i + 1) % poly.size()]
		var e := b - a
		var n := Vector3(0, -e.x, e.y).normalized() * (-1.0 if cw else 1.0)
		quad(Vector3(x0, a.y, a.x), Vector3(x1, a.y, a.x), Vector3(x1, b.y, b.x), Vector3(x0, b.y, b.x), n)

## Turned part: profile = [along the axis, radius] pairs around the line from p in direction ax.
func lathe(p: Vector3, ax: Vector3, prof: Array, seg := 20) -> void:
	if lod > 0: seg = maxi(6, seg / 2)
	ax = ax.normalized(); var u := ax.cross(Vector3.UP if absf(ax.y) < 0.9 else Vector3.RIGHT).normalized(); var w := ax.cross(u)
	for j in prof.size() - 1:
		var a: Array = prof[j]; var b: Array = prof[j + 1]; var sl := Vector2(b[1] - a[1], b[0] - a[0]); if sl.length() < 1e-5: continue
		sl = sl.normalized()
		for i in seg:
			var t0 := TAU * i / seg; var t1 := TAU * (i + 1) / seg; var d0 := u * cos(t0) + w * sin(t0); var d1 := u * cos(t1) + w * sin(t1); var n0 := d0 * sl.y - ax * sl.x; var n1 := d1 * sl.y - ax * sl.x; var pa: Vector3 = p + ax * a[0]; var pb: Vector3 = p + ax * b[0]
			if a[1] > 0.0005: tri3(pa + d0 * a[1], pa + d1 * a[1], pb + d1 * b[1], n0, n1, n1, col)
			if b[1] > 0.0005: tri3(pa + d0 * a[1], pb + d1 * b[1], pb + d0 * b[1], n0, n1, n0, col)

## Skin over a row of rings with the same number of points. Edges sharper than about 35 degrees stay sharp.
func loft(rings: Array, closed := true, caps := true) -> void:
	var from := V.size(); var n: int = rings[0].size(); var mid := Vector3.ZERO; var cnt := 0
	for r in rings: for q in r: mid += q; cnt += 1
	mid /= cnt
	for j in rings.size() - 1:
		var ca := Vector3.ZERO; for i in n: ca += rings[j][i] + rings[j + 1][i]
		ca /= n * 2.0
		for i in (n if closed else n - 1):
			var k := (i + 1) % n; var a: Vector3 = rings[j][i]; var b: Vector3 = rings[j][k]; var c: Vector3 = rings[j + 1][k]; var d: Vector3 = rings[j + 1][i]
			for t in [[a, b, c], [a, c, d]]:
				var nn: Vector3 = (t[1] - t[0]).cross(t[2] - t[0]); if nn.length_squared() < 1e-12: continue
				nn = nn.normalized(); if nn.dot((t[0] + t[1] + t[2]) / 3.0 - ca) < 0.0: nn = -nn
				tri(t[0], t[1], t[2], nn)
	if caps:
		for e in [[rings[0], rings[1]], [rings[-1], rings[-2]]]:
			var c := Vector3.ZERO; var c2 := Vector3.ZERO; for i in n: c += e[0][i] / n; c2 += e[1][i] / n
			for i in n: var nn: Vector3 = (e[0][i] - c).cross(e[0][(i + 1) % n] - c); if nn.length_squared() > 1e-12: nn = nn.normalized(); tri(c, e[0][i], e[0][(i + 1) % n], nn if nn.dot(c - c2) > 0.0 else -nn)
	smooth(from)

func smooth(from: int, lim := 0.80) -> void:
	var at := {}
	for i in range(from, V.size()): var k := Vector3i((V[i] * 2000.0).round()); if not at.has(k): at[k] = []
	for i in range(from, V.size()): at[Vector3i((V[i] * 2000.0).round())].append(i)
	var old := N.duplicate()
	for k in at:
		for i in at[k]:
			var s := Vector3.ZERO; for j in at[k]: if old[i].dot(old[j]) > lim: s += old[j]
			N[i] = s.normalized()

## Flat plate: outline (2D) laid on xf's x-y plane, thickness along its z, chamfered front edge.
func slab(poly: PackedVector2Array, t: Transform3D, th: float, bev := 0.015) -> void:
	var o := xf; xf = o * t; var n := poly.size(); if Geometry2D.is_polygon_clockwise(poly): poly.reverse()
	if lod > 0: bev = 0.0
	var ins := poly
	if bev > 0.0: var r := Geometry2D.offset_polygon(poly, -bev, Geometry2D.JOIN_MITER); if r.size() == 1 and r[0].size() == n: ins = _match(poly, r[0])
	var h := th * 0.5; var idx := Geometry2D.triangulate_polygon(ins); var v := func(q: Vector2, z: float) -> Vector3: return Vector3(q.x, q.y, z)
	for i in range(0, idx.size(), 3): tri(v.call(ins[idx[i]], h), v.call(ins[idx[i + 1]], h), v.call(ins[idx[i + 2]], h), Vector3.BACK); tri(v.call(poly[idx[i]], -h), v.call(poly[idx[i + 1]], -h), v.call(poly[idx[i + 2]], -h), Vector3.FORWARD)
	var ec := Color(minf(col.r * 1.18 + 0.015, 1), minf(col.g * 1.18 + 0.015, 1), minf(col.b * 1.18 + 0.015, 1), col.a)
	for i in n:
		var k := (i + 1) % n; var e := poly[k] - poly[i]; var nn := Vector3(e.y, -e.x, 0).normalized(); quad(v.call(poly[i], -h), v.call(poly[k], -h), v.call(poly[k], h - bev), v.call(poly[i], h - bev), nn)
		if bev > 0.0: quad(v.call(poly[i], h - bev), v.call(poly[k], h - bev), v.call(ins[k], h), v.call(ins[i], h), (nn + Vector3.BACK).normalized(), ec)
	xf = o
static func _match(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for p in a:
		var q := b[0]
		for r in b: if r.distance_squared_to(p) < q.distance_squared_to(p): q = r
		o.append(q)
	return o

func pipe(pts: Array, r: float, seg := 6) -> void:
	for i in pts.size() - 1: cyl(pts[i], pts[i + 1], r, r, seg, i == 0 or i == pts.size() - 2)

## Soft shadows baked into the corners: marks which small cubes of space are filled, then looks around from every corner.
static var baking := false
func soft() -> void:
	if V.is_empty(): return
	var box := AABB(V[0], Vector3.ZERO); for v in V: box = box.expand(v)
	var s := clampf(maxf(box.size.x, maxf(box.size.y, box.size.z)) / 72.0, 0.05, 0.30); box = box.grow(s * 2.0); var nx := int(box.size.x / s) + 1; var ny := int(box.size.y / s) + 1; var nz := int(box.size.z / s) + 1
	var g := PackedByteArray(); g.resize(nx * ny * nz); var o := box.position
	for i in range(0, V.size(), 3):
		if K[i * 4 + 3] > 6.5 and (K[i * 4 + 3] < 8.5 or K[i * 4] > 20.5): continue                       # leaves and rotors cast none
		var a := V[i]; var b := V[i + 1] - a; var c := V[i + 2] - a; var nu := ceili(b.length() / s * 1.1) + 1; var nv := ceili(c.length() / s * 1.1) + 1
		for u in nu + 1:
			for v in nv + 1:
				var fu := float(u) / nu; var fv := float(v) / nv
				if fu + fv > 1.0: break
				var q := (a + b * fu + c * fv - o) / s; g[int(q.y) * nx * nz + int(q.z) * nx + int(q.x)] = 1
	var dirs: Array[Vector3] = []
	for i in 20: var y := 1.0 - (i + 0.5) / 10.0; var r := sqrt(maxf(0.0, 1.0 - y * y)); dirs.append(Vector3(cos(i * 2.39996) * r, y, sin(i * 2.39996) * r))
	var far := [1.7, 3.0, 4.8, 7.4, 11.0]
	for i in V.size():
		if K[i * 4 + 3] > 6.5 and (K[i * 4 + 3] < 8.5 or K[i * 4] > 20.5): continue
		var n := N[i]; var t := i - i % 3; var mid := (V[t] + V[t + 1] + V[t + 2]) / 3.0; var p := V[i] + (mid - V[i]).limit_length(0.30) + n * s * 0.9; var sum := 0.0; var tot := 0.0
		for d in dirs:
			var w := d.dot(n)
			if w < 0.12: continue
			tot += w
			for k in 5:
				var q: Vector3 = (p + d * s * far[k] - o) / s; var hit := false
				if q.x < 0 or q.y < 0 or q.z < 0 or q.x >= nx or q.y >= ny or q.z >= nz:
					if p.y + d.y * s * far[k] > 0.0 or box.position.y < -0.9: break
					hit = true
				else: hit = g[int(q.y) * nx * nz + int(q.z) * nx + int(q.x)] > 0
				if hit: sum += w * (1.0 - k * 0.15); break
		X[i].x = clampf(1.0 - 1.05 * sum / maxf(tot, 0.01), 0.12, 1.0)

func done() -> ArrayMesh:
	if baking and lod == 0: soft()
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_TEX_UV] = X
	a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_COLOR] = C
	a[Mesh.ARRAY_TEX_UV2] = U; a[Mesh.ARRAY_CUSTOM0] = K
	var m := ArrayMesh.new()
	if V.is_empty(): return m
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	m.surface_set_material(0, Art.surface)
	return m
