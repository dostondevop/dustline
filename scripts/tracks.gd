class_name Tracks extends SubViewport
## Wheel ruts and footprints. They are drawn once into a picture of the whole map that is never wiped, so they stay for the
## whole battle and any number of them costs the ground one look into this picture. Red = pressed down, green = pushed up at the edge,
## blue = blood.
var half := 200.0
var px := 0.1                    # metres for one dot of the picture
var art: Node2D
var v := PackedVector2Array()
var u := PackedVector2Array()
var c := PackedColorArray()
var wait := 0.0
var born := false
var strip: ImageTexture
## Kinds of mark side by side in the strip: name -> [first column, columns, half width in metres]
const KIND := {"belt": [0, 64, 2.1], "wheel": [64, 64, 1.45], "foot": [128, 16, 0.16], "smear": [144, 16, 0.19], "pool": [160, 16, 1.0]}
const WIDE := 176

func setup(land: Terrain) -> void:
	half = land.HALF; var n := 4096 if Cfg.v.quality > 1 else 2048; px = 2.0 * half / n
	size = Vector2i(n, n); disable_3d = true; transparent_bg = true; render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE; render_target_update_mode = SubViewport.UPDATE_ONCE
	msaa_2d = Viewport.MSAA_DISABLED; gui_disable_input = true; handle_input_locally = false; positional_shadow_atlas_size = 0
	art = Node2D.new(); art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; art.material = m; add_child(art); art.draw.connect(_draw_new)
	strip = _strip(); _old(land)

## Cross sections of a mark. Edges are never thinner than the dots of the picture.
func _strip() -> ImageTexture:
	var im := Image.create(WIDE, 16, false, Image.FORMAT_RGBA8); im.fill(Color(0, 0, 0, 1))
	for k in ["belt", "wheel"]:
		var d: Array = KIND[k]; var mid := 1.35 if k == "belt" else 0.95; var w := 0.27 if k == "belt" else 0.14; var soft := maxf(px * 0.7, 0.05)
		for i in d[1]:
			var x := absf((i + 0.5) / d[1] * 2.0 - 1.0) * float(d[2]); var a := absf(x - mid)
			var cut := smoothstep(w + soft, w - soft * 0.5, a); var rim := smoothstep(w, w + 0.10, a) * smoothstep(w + 0.36, w + 0.12, a)
			for j in 16: im.set_pixel(d[0] + i, j, Color(cut * (0.62 + 0.10 * (j % 4 / 2)), rim * 0.55, 0, 1))
	for j in 16:
		for i in 16: var q := Vector2((i - 7.5) / 6.5, (j - 7.5) / 7.0).length(); im.set_pixel(128 + i, j, Color(smoothstep(1.0, 0.55, q) * 0.8, smoothstep(0.75, 0.95, q) * smoothstep(1.15, 1.0, q) * 0.4, 0, 1))
	for j in 16:
		for i in 16:
			var x := absf(i - 7.5) / 7.5; var a := smoothstep(1.0, 0.35, x); im.set_pixel(144 + i, j, Color(a * 0.38, 0, a * (0.66 + 0.20 * sin(i * 2.7)), 1))
			var d := Vector2((i - 7.5) / 7.0, (j - 7.5) / 7.0); var q := d.length() * (1.0 + 0.16 * sin(d.angle() * 3.0 + 0.7) + 0.10 * sin(d.angle() * 7.0)); im.set_pixel(160 + i, j, Color(smoothstep(1.0, 0.5, q) * 0.3, 0, smoothstep(1.0, 0.45, q), 1))
	return ImageTexture.create_from_image(im)

func _quad(a: Vector2, b: Vector2, sa: Vector2, sb: Vector2, k: String, force: float) -> void:
	var d: Array = KIND[k]; var u0: float = (d[0] + 0.5) / WIDE; var u1: float = (d[0] + d[1] - 0.5) / WIDE; var o := Vector2(half, half); var col := Color(force, force, force)
	var q := [[a - sa, Vector2(u0, 0.03)], [a + sa, Vector2(u1, 0.03)], [b + sb, Vector2(u1, 0.97)], [b - sb, Vector2(u0, 0.97)]]
	for i in [0, 1, 2, 0, 2, 3]: v.append((q[i][0] + o) / px); u.append(q[i][1]); c.append(col)

## One piece of rut from a to b. sa and sb point to the right side, so pieces join without a gap in a bend.
func rut(a: Vector2, b: Vector2, sa: Vector2, sb: Vector2, belt: bool, wide := 1.0, force := 1.0) -> void:
	var k := "belt" if belt else "wheel"; _quad(a, b, sa * float(KIND[k][2]) * wide, sb * float(KIND[k][2]) * wide, k, force)

## Two steps of one man between a and b.
func steps(a: Vector2, b: Vector2) -> void:
	var d := (b - a).normalized(); var s := d.orthogonal(); var w := maxf(0.16, px * 0.95); var l := maxf(0.24, px * 1.25)
	for i in 2: var p := a.lerp(b, 0.25 + i * 0.5) + s * (0.15 if i else -0.15); _quad(p - d * l, p + d * l, s * w, s * w, "foot", 1.0)

## The trail of a wounded man who crawls or is dragged, and what stays where he lies.
func smear(a: Vector2, b: Vector2, force: float) -> void:
	var s := (b - a).normalized().orthogonal() * maxf(KIND.smear[2], px * 1.6); _quad(a, b, s * randf_range(0.75, 1.1), s * randf_range(0.75, 1.1), "smear", force)
func pool(p: Vector2, r: float, force: float) -> void:
	var d := Vector2.from_angle(randf() * TAU) * maxf(r, px * 1.4); var s := d.orthogonal() * randf_range(0.7, 1.0); _quad(p - d, p + d, s, s, "pool", force)

func _draw_new() -> void:
	if not v.is_empty(): RenderingServer.canvas_item_add_triangle_array(art.get_canvas_item(), PackedInt32Array(range(v.size())), v, c, u, PackedInt32Array(), PackedFloat32Array(), strip.get_rid())
	v.clear(); u.clear(); c.clear()

func _process(dt: float) -> void:
	wait -= dt
	if wait > 0.0 or v.is_empty(): return
	wait = 0.12
	if born: render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	born = true; art.queue_redraw(); render_target_update_mode = SubViewport.UPDATE_ONCE

## Lorries drove here before the war: old trails between bases, supplies and towns, off the road.
func _old(land: Terrain) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 5; var at: Array[Vector2] = []; at.append_array(land.dumps_at); at.append_array(land.towns_at); at.append_array(land.BASES)
	if at.size() < 2: return
	for n in clampi(int(half / 8.0), 18, 40):
		var a: Vector2 = at[r.randi() % at.size()]; var l := at.duplicate(); l.sort_custom(func(x, y): return x.distance_squared_to(a) < y.distance_squared_to(a)); var b: Vector2 = l[mini(1 + r.randi() % 4, l.size() - 1)]
		var bend := (b - a).orthogonal() * r.randf_range(-0.38, 0.38); var from := a + Vector2.from_angle(r.randf() * TAU) * r.randf_range(8, 18); var to := b + Vector2.from_angle(r.randf() * TAU) * r.randf_range(8, 18)
		var cnt := maxi(4, int(from.distance_to(to) / 2.2)); var p0 := from; var s0 := Vector2.ZERO; var wob := r.randf() * 9.0; var force := r.randf_range(0.35, 0.8); var belt := r.randf() < 0.2
		for i in range(1, cnt + 1):
			var t := float(i) / cnt; var p := from.bezier_interpolate(from + bend + (to - from) * 0.3, to + bend * 0.6 - (to - from) * 0.3, to, t) + Vector2(sin(t * 9.0 + wob), cos(t * 7.0 + wob)) * 1.6
			var s := (p - p0).normalized().orthogonal(); if s0 == Vector2.ZERO: s0 = s
			var ok := absf(p.x) < half and absf(p.y) < half and land.ground(p.x, p.y) > Terrain.WATER + 0.5 and not land.nav.is_point_solid(land.cell(p)) and not land.nav.is_point_solid(land.cell((p + p0) * 0.5))
			if ok: rut(p0, p, s0, s, belt, 1.0, force * minf(1.0, minf(t, 1.0 - t) * 12.0 + 0.05))
			p0 = p; s0 = s
