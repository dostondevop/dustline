class_name Lamps
extends Node
## Draws every light into one top-down picture that follows the camera (see lights.gdshaderinc).
var vp := SubViewport.new()
var c := Node2D.new()
var w: World
var cone: ImageTexture
var spot: ImageTexture
var pane: ImageTexture
var glass := {}                    # building id: lit windows [place, direction, floor, colour]
var at := Vector2.ZERO
var half := 100.0
var flashes := []                 # [pos, radius, colour, life, full life]
var real: Array[SpotLight3D] = []
const FAR := 26.0

func setup(world: World) -> void:
	w = world; var n: int = [256, 512, 1024, 1024][Cfg.v.quality]
	vp.size = Vector2i(n, n); vp.disable_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.transparent_bg = false; vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS; add_child(vp)
	var bg := ColorRect.new(); bg.color = Color.BLACK; bg.size = Vector2(n, n); vp.add_child(bg)
	var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; c.material = m; c.draw.connect(_draw_all); vp.add_child(c); _tex()
	RenderingServer.global_shader_parameter_set("light_tex", vp.get_texture())
	for i in [0, 0, 6, 14][Cfg.v.quality]:                   # real shadow-casting beams for the closest vehicles on strong graphics cards
		var s := SpotLight3D.new(); s.spot_range = 34.0; s.spot_angle = 27.0; s.light_color = Color(1.0, 0.9, 0.72); s.light_energy = 5.0; s.shadow_enabled = Cfg.v.quality > 2 and i < 6; s.visible = false; s.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; s.light_volumetric_fog_energy = 2.5; add_child(s); real.append(s)

func _tex() -> void:
	var a := Image.create(64, 64, false, Image.FORMAT_RGBA8); var b := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var u := (x + 0.5) / 64.0; var v := (y + 0.5) / 32.0 - 1.0; var wd := 0.05 + u * 0.52; var k := smoothstep(1.0, 0.35, absf(v) / wd) * pow(1.0 - u, 0.8) * smoothstep(0.0, 0.06, u); a.set_pixel(x, y, Color(k, k, k, 1))
			var r := Vector2(x - 31.5, y - 31.5).length() / 32.0; var q := pow(clampf(1.0 - r, 0, 1), 1.4); b.set_pixel(x, y, Color(q, q, q, 1))
	var g := Image.create(64, 64, false, Image.FORMAT_RGBA8)       # light through a window: widens, fades, with the shadow of the bars
	for y in 64:
		for x in 64:
			var u := (x + 0.5) / 64.0; var v := (y + 0.5) / 32.0 - 1.0; var wd := 0.22 + u * 0.62; var s := v / wd; var k := smoothstep(1.0, 0.72, absf(s)) * pow(1.0 - u, 0.9) * smoothstep(0.0, 0.10, u) * (1.0 - 0.45 * smoothstep(0.10, 0.03, absf(s))) * (1.0 - 0.4 * smoothstep(0.045, 0.015, absf(u - 0.42)))
			g.set_pixel(x, y, Color(k, k, k, 1))
	pane = ImageTexture.create_from_image(g); cone = ImageTexture.create_from_image(a); spot = ImageTexture.create_from_image(b)

func flash(p: Vector2, r: float, col: Color, life := 0.25) -> void: if flashes.size() < 60: flashes.append([p, r, col, life, life])

func _process(dt: float) -> void:
	for i in range(flashes.size() - 1, -1, -1): flashes[i][3] -= dt; if flashes[i][3] <= 0.0: flashes.remove_at(i)
	if w.cam == null: return
	half = clampf(w.cam.dist * 1.25, 34.0, 260.0); var px := 2.0 * half / vp.size.x; at = (w.cam.at / px).round() * px    # whole pixels, so lights do not crawl
	RenderingServer.global_shader_parameter_set("light_rect", Vector4(at.x, at.y, half, w.dark)); RenderingServer.global_shader_parameter_set("cam_at", Vector4(w.cam.at.x, w.cam.at.y, w.cam.dist, 0))
	c.visible = w.dark > 0.01; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if c.visible else SubViewport.UPDATE_DISABLED; if c.visible: c.queue_redraw(); _real()
	else: for s in real: s.visible = false

func _put(t: Texture2D, p: Vector2, sz: Vector2, col: Color, yaw := 0.0) -> void:
	var k := vp.size.x / (2.0 * half); var q := (p - at + Vector2(half, half)) * k
	c.draw_set_transform(q, yaw, Vector2.ONE); c.draw_texture_rect(t, Rect2(Vector2(0.0 if t != spot else -sz.x * k, -sz.y * k), Vector2(sz.x * (1.0 if t != spot else 2.0) * k, sz.y * 2.0 * k)), false, col)

## Windows that glow at night, found once for each building.
func _glass(e: Building) -> Array:
	if glass.has(e.id): return glass[e.id]
	var o := []; var sd := fposmod(e.p2.x * 0.137 + e.p2.y * 0.291, 1.0); var l: Array = Models.panes(e.kind) if e.civ else Bases.panes(e.kind)
	for q in l:
		var id := fposmod(q[3] + sd, 1.0)
		if e.civ and id < 0.45: continue
		if q[2] > 1: continue                              # too high up to light the street
		o.append([e.p2 + q[0].rotated(-e.rotation.y), q[1].rotated(-e.rotation.y), q[2], Color(1.0, 0.84, 0.60) if id < 0.93 or not e.civ else Color(0.75, 0.86, 1.0)])
	glass[e.id] = o; return o

func _draw_all() -> void:
	var reach := half * 1.42 + 20.0; var dk: float = smoothstep(0.15, 0.6, w.dark)
	for e in w.ents:
		if not e.visible or absf(e.p2.x - at.x) > reach or absf(e.p2.y - at.y) > reach: continue
		if e.is_b:
			if not e.done or e.dead or (not e.civ and w.players[e.team].rate() < 0.5): continue
			for q in _glass(e): _put(pane, q[0], Vector2(6.5 + 4.0 * q[2], 3.0 + 1.4 * q[2]), q[3] * dk * (1.25 if q[2] == 0 else 0.75), q[1].angle())
			if e.civ: continue        # no power, no lamps
			var s: Vector2 = e.data.size * 0.5; var col := Color(1.0, 0.87, 0.68) * dk * 0.62
			for q in [Vector2(-s.x, -s.y), Vector2(s.x, -s.y), Vector2(0, -s.y - 3.0)]: _put(spot, e.p2 + q.rotated(-e.rotation.y), Vector2(12, 12), col)
			_put(spot, e.p2, Vector2(s.x + 11.0, s.x + 11.0), col * 0.55)
		elif e.lit:
			var p := e.get_global_transform_interpolated(); var f := Vector2(-p.basis.z.x, -p.basis.z.z); var g := Vector2(p.origin.x, p.origin.z); var a := f.angle()
			if e.armor == "infantry": _put(cone, g + f * 0.4, Vector2(13.0, 6.5), Color(0.85, 0.92, 1.0) * dk * 0.62, a)
			elif e.armor == "drone": _put(spot, g, Vector2(5, 5), Color(1.0, 0.25, 0.15) * dk * 0.55); _put(cone, g, Vector2(17, 8), Color(0.9, 0.95, 1.0) * dk * 0.5, a)
			elif e.armor == "air": _put(cone, g + f * 3.0, Vector2(30, 15), Color(0.9, 0.95, 1.0) * dk * 0.7, a); _put(spot, g, Vector2(7, 7), Color(1.0, 0.3, 0.2) * dk * 0.35)
			else:
				var o := f.orthogonal() * 0.75
				for s in [-1.0, 1.0]: _put(cone, g + f * (e.r * 0.8) + o * s, Vector2(FAR, 11.0), Color(1.0, 0.88, 0.66) * dk * 0.66, a)
				_put(spot, g - f * e.r * 1.05, Vector2(3.5, 3.5), Color(1.0, 0.12, 0.06) * dk * 0.55)
	for l in w.street:
		if l.alive and absf(l.p.x - at.x) < reach and absf(l.p.y - at.y) < reach: _put(spot, l.p, Vector2(15, 15), Color(1.0, 0.88, 0.70) * dk * 0.98)
	for k in w.wrecks: if k.t > 45.0: _put(spot, k.p, Vector2(9, 9), Color(1.0, 0.45, 0.15) * dk * (0.55 + 0.2 * sin(w.time * 17.0 + k.p.x)))
	for x in flashes: _put(spot, x[0], Vector2(x[1], x[1]), x[2] * (x[3] / x[4]))
	c.draw_set_transform(Vector2.ZERO)

func _real() -> void:
	if real.is_empty(): return
	var l := []
	for e in w.ents: if e.lit and e.visible and not e.is_b and e.armor != "infantry": l.append(e)
	l.sort_custom(func(a, b): return a.p2.distance_squared_to(w.cam.at) < b.p2.distance_squared_to(w.cam.at))
	for i in real.size():
		var s := real[i]; s.visible = i < l.size()
		if s.visible: var t: Transform3D = l[i].get_global_transform_interpolated(); s.position = t.origin + Vector3(0, 1.4, 0) - t.basis.z * l[i].r; s.basis = t.basis * Basis(Vector3.RIGHT, -0.10 if l[i].armor != "air" else -0.6); s.light_energy = 3.0 * w.dark
