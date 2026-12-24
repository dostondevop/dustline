extends Node
var cam: CameraRig
var look: Look
var fx: FX
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var w := "winter" in a
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	get_viewport().msaa_3d = Viewport.MSAA_2X
	var t0 := Time.get_ticks_msec()
	Art.setup(w); print("art ", Time.get_ticks_msec() - t0)
	var land := Terrain.new(); add_child(land); land.setup(w); print("land ", Time.get_ticks_msec() - t0)
	look = Look.new(); add_child(look); look.setup(w)
	fx = FX.new(); add_child(fx); fx.setup(w); land.set_process(true)
	for h in land.houses_at: mdl(h.kind, land.pos3(h.p), h.rot)
	for d in land.dumps_at: mdl("supply", land.pos3(d), 0)
	for d in land.towns_at: mdl("flag", land.pos3(d), 0)
	var b := Vector2(-104, 104); var i := 0
	for n in Data.BUILDINGS: mdl(n, land.pos3(b + Vector2(-28 + (i % 4) * 22, -24 + (i / 4) * 22)), 0.0); i += 1
	i = 0
	for n in ["tank", "arty", "gun", "truck", "digger", "car"]: mdl(n, land.pos3(b + Vector2(-24 + i * 9, 18)), 0.6 + PI); i += 1
	i = 0
	for n in ["rifle", "rpg", "droneop", "rifle", "drone"]: mdl(n, land.pos3(b + Vector2(-26 + i * 1.6, 25)) + Vector3(0, 1.5 if n == "drone" else 0.0, 0), 0.4 + PI); i += 1
	cam = CameraRig.new(); cam.land = land; add_child(cam)
	print("ready ", Time.get_ticks_msec() - t0)
	for s in [["base", b + Vector2(4, 0), 120.0], ["veh", b + Vector2(-8, 18), 42.0], ["inf", b + Vector2(-22.5, 25), 9.0], ["town", land.towns_at[0], 95.0], ["village", Vector2(-8, 0), 170.0], ["fire", b + Vector2(20, 30), 75.0], ["bridge", Terrain.xz(-10, -80), 60.0]]:
		cam.at = s[1]; cam.dist = s[2]; cam.want = s[2]; look.follow(s[2])
		if s[0] == "fire": fx.explosion(land.pos3(s[1]), 2.2); land.crater(s[1], 4.0, 1.4); land.paint(s[1], 7.0, 1, 0.9)
		var n := 40; var t := Time.get_ticks_usec()
		for k in n: await get_tree().process_frame
		print(s[0], " fps ", snappedf(n * 1e6 / (Time.get_ticks_usec() - t), 0.1), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		if s[0] == "fire": fx.explosion(land.pos3(s[1] + Vector2(-6, -6)), 1.5); for k in 12: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_jpg("D:/zero-hour/shots/%s%s.jpg" % ["w_" if w else "", s[0]], 0.88)
	get_tree().quit()
func mdl(n: String, p: Vector3, r: float) -> void:
	var d := Art.get_model(n, 0); var root := Node3D.new(); root.position = p; root.rotation.y = r; add_child(root)
	var h := MeshInstance3D.new(); h.mesh = d.hull; root.add_child(h)
	var all := [h]
	if d.has("turret"):
		var t := MeshInstance3D.new(); t.mesh = d.turret; t.position = d.tp; root.add_child(t); var g := MeshInstance3D.new(); g.mesh = d.barrel; g.position = d.bp; t.add_child(g); all.append(t); all.append(g)
	for x in all: x.set_instance_shader_parameter("tint", Color(0.12, 0.35, 0.75, 0.0))
