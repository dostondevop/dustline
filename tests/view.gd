extends Node
## Quick look at single models under game light. what=rifle,tank  pose=idle,run  cols=4 step=1.6 dist=6 pitch=30 yaw=25 look=green_summer q=1 dark=0
var main: Node
var a := {"what": "rifle", "pose": "", "cols": "5", "step": "1.5", "dist": "7", "pitch": "32", "yaw": "25", "look": "green_summer", "q": "1", "out": "", "name": "view", "at": "0.35", "lod": "0", "dark": "0", "fov": "30", "turn": "200", "h": "0.8", "ground": "0"}
func _ready() -> void:
	for x in OS.get_cmdline_user_args(): if x.contains("="): a[x.get_slice("=", 0)] = x.get_slice("=", 1)
	var bio: String = a.look.get_slice("_", 0); var sea: String = a.look.get_slice("_", 1); Cfg.v.quality = int(a.q); Cfg.v.scale = 1.0; Cfg.apply_view(); for i in 3: await get_tree().process_frame
	for c in main.get_children(): if c != self: c.free()
	Art.setup(sea == "winter", bio, sea); MeshKit.baking = true; var root := Node3D.new(); add_child(root); var l := Look.new(); root.add_child(l); l.setup(bio, sea); l.set_dark(float(a.dark)); l.follow(float(a.dist)); RenderingServer.global_shader_parameter_set("fog_on", 0.0)
	var pl := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(300, 300); pl.mesh = q; var gm := StandardMaterial3D.new(); gm.albedo_color = Color(0.62, 0.64, 0.68) if sea == "winter" else (Color(0.46, 0.36, 0.25) if bio == "desert" else Color(0.17, 0.18, 0.09)); gm.roughness = 1.0; pl.mesh.material = gm; root.add_child(pl)
	var ws: Array = a.what.split(","); var ps: Array = a.pose.split(",") if a.pose != "" else [""]; var n := maxi(ws.size(), ps.size()); var cols := int(a.cols); var st := float(a.step); var tris := 0; var t0 := Time.get_ticks_msec()
	for i in n:
		var k: String = ws[i % ws.size()]; var d := Models.build(k, int(a.lod)); var u := Node3D.new(); root.add_child(u); var rows := ceili(float(n) / cols); u.position = Vector3((i % cols - (mini(n, cols) - 1) * 0.5) * st, 0, (i / cols - (rows - 1) * 0.5) * st * 1.15); u.rotation.y = deg_to_rad(float(a.turn))
		var h := MeshInstance3D.new(); h.mesh = d.hull; u.add_child(h); var all := [h]
		if d.has("turret"): var t := MeshInstance3D.new(); t.mesh = d.turret; t.position = d.tp; u.add_child(t); var b := MeshInstance3D.new(); b.mesh = d.barrel; b.position = d.bp; t.add_child(b); all.append_array([t, b])
		for x in all: x.set_instance_shader_parameter("tint", Color(0.10, 0.32, 0.72, 0)); if x.mesh.get_surface_count(): tris += x.mesh.surface_get_array_len(0) / 3
		if ps[0] != "": var c := Men.clip(k, ps[i % ps.size()].get_slice(":", 0)); var at := float(ps[i % ps.size()].get_slice(":", 1)) if ps[i % ps.size()].contains(":") else float(a.at); h.set_instance_shader_parameter("pose", Vector4(Men.row(c, at), 0, 0, 0))
	print("VIEW triangles ", tris, " built in ms ", Time.get_ticks_msec() - t0)
	var cam := Camera3D.new(); root.add_child(cam); cam.fov = float(a.fov); cam.current = true; var dir := Vector3(0, 0, 1).rotated(Vector3.RIGHT, -deg_to_rad(float(a.pitch))).rotated(Vector3.UP, deg_to_rad(float(a.yaw))); var m := Vector3(0, float(a.h), 0); cam.look_at_from_position(m + dir * float(a.dist), m)
	for i in int(a.get("wait", "12")): await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(a.out + a.name + ".jpg", 0.92); get_tree().quit()
