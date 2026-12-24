class_name Icons
extends Node
## Takes a small picture of every unit and building for the buttons.
static var tex := {}
func make(list: Array) -> void:
	if not MeshKit.baking: stored(list)
	list = list.filter(func(q): return not tex.has(q)); if list.is_empty(): return
	var vps := {}; RenderingServer.global_shader_parameter_set("fog_on", 0.0)
	for k in list:
		var vp := SubViewport.new(); vp.size = Vector2i(160, 128); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(vp)
		var uk: String = k.get_slice("@", 0); var d := Art.get_model(k.get_slice("@", 1) if k.contains("@") else k, 0); var root := Node3D.new(); vp.add_child(root); var all := []
		var h := MeshInstance3D.new(); h.mesh = d.hull; root.add_child(h); all.append(h); var bb: AABB = d.hull.get_aabb()
		if d.has("turret"):
			var t := MeshInstance3D.new(); t.mesh = d.turret; t.position = d.tp; root.add_child(t); var g := MeshInstance3D.new(); g.mesh = d.barrel; g.position = d.bp; t.add_child(g); all.append(t); all.append(g); bb = bb.merge(AABB(d.tp - Vector3(1, 0, 1), Vector3(2, 1.4, 2)))
		for x in all: x.set_instance_shader_parameter("tint", Color(0.10, 0.32, 0.72, 0))
		if Data.UNITS.has(uk) and Data.UNITS[uk].has("inf") and not Data.UNITS[uk].has("robot"): h.set_instance_shader_parameter("pose", Vector4(Men.row(Men.clip(uk, "idle" if k == "droneop" else "aim"), 0.5), 0, 0, 0))
		var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.8, 2.6, 0); sun.light_energy = 1.7; vp.add_child(sun)
		var e := Environment.new(); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.6, 0.66, 0.75); e.ambient_light_energy = 0.7; e.tonemap_mode = Environment.TONE_MAPPER_ACES; var we := WorldEnvironment.new(); we.environment = e; vp.add_child(we)
		var c := Camera3D.new(); vp.add_child(c); c.fov = 26; var inf: bool = Data.UNITS.has(uk) and Data.UNITS[uk].has("inf") and not Data.UNITS[uk].has("robot"); var r := bb.size.length() * (0.5 if not inf else 0.30); var m := bb.get_center() + (Vector3(0, 0.35, 0) if inf else Vector3.ZERO)
		var dir := Vector3(-0.65, 0.5, -0.9).normalized() if not inf else Vector3(0.35, 0.12, -0.95).normalized(); c.look_at_from_position(m + dir * r * 4.2, m); vps[k] = vp
	for i in 3: await get_tree().process_frame
	RenderingServer.global_shader_parameter_set("fog_on", 1.0)
	for k in vps: tex[k] = ImageTexture.create_from_image(vps[k].get_texture().get_image()); vps[k].queue_free()

## The pictures are taken once by tests/icon_tool.gd and kept beside the models.
static func file() -> String: return "res://models/%s/icons.pics" % Art.look_key("")
static func stored(list: Array) -> void:
	if not FileAccess.file_exists(file()): return
	var h := FileAccess.open(file(), FileAccess.READ); var o: Dictionary = h.get_var()
	for k in list:
		if tex.has(k) or not o.has(k): continue
		var im := Image.new(); im.load_png_from_buffer(o[k]); tex[k] = ImageTexture.create_from_image(im)
