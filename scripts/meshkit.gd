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
	for i in 3:
		C.append(cl); U.append(Vector2(ro, me))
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
	if lod > 0: seg = maxi(4, seg / 2)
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

func ball(c: Vector3, s: Vector3, seg := 10, half := false) -> void:
	if lod > 0: seg = maxi(4, seg / 2)
	var rings := maxi(2, seg / 2)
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

func done() -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_COLOR] = C
	a[Mesh.ARRAY_TEX_UV2] = U; a[Mesh.ARRAY_CUSTOM0] = K
	var m := ArrayMesh.new()
	if V.is_empty(): return m
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	m.surface_set_material(0, Art.surface)
	return m
