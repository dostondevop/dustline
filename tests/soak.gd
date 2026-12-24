extends Node
## Two computers fight in the real, drawn game at high speed; then the frame rate is measured in the late game.
var main: Node
func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(1920, 1080)); Cfg.v.scale = 0.85; Cfg.apply_window(); DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED); Engine.max_fps = 0
	var P0 := Play.new(); main.add_child(P0); P0.setup(false, 1, 3); P0.autotest = true; var w := P0.w; Engine.time_scale = 8.0; Engine.physics_ticks_per_second = 240; Engine.max_physics_steps_per_frame = 40
	var t0 := Time.get_ticks_msec()
	var lim := int(OS.get_environment("SOAK"))
	while Time.get_ticks_msec() - t0 < lim and not w.over:
		P0.cam.at = Terrain.xz(sin(w.time * 0.02) * 50, 0); if _nan(w): break
		await get_tree().process_frame
	Engine.time_scale = 1.0; Engine.physics_ticks_per_second = 30; var hot := Vector2(-60, 60); var bs := 0
	for e in w.ents: if e is Unit and e.team == 0: var n := w.near(e.p2, 20).size(); if n > bs: bs = n; hot = e.p2
	P0.cam.at = hot; P0.cam.want = 85; await get_tree().create_timer(1.5).timeout; var t := Time.get_ticks_usec(); var k := 0; var worst := 0; var l := t
	while Time.get_ticks_usec() - t < 4000000: await get_tree().process_frame; k += 1; worst = maxi(worst, Time.get_ticks_usec() - l); l = Time.get_ticks_usec()
	print("late game: minute %.1f, %d things, %.1f fps, slowest frame %.0f ms, over=%s" % [w.time / 60, w.ents.size(), k / 4.0, worst / 1000.0, w.over])
	var tp := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0; print("physics %.1f ms, script frame %.1f ms, draws %d, nodes %d" % [tp, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), get_tree().get_node_count()])
	P0.hud.process_mode = Node.PROCESS_MODE_DISABLED; P0.hud.visible = false; await _f("no hud"); w.process_mode = Node.PROCESS_MODE_DISABLED; await _f("frozen world"); P0.hud.visible = true
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("D:/zero-hour/shots/soak.jpg", 0.9); get_tree().quit()

func _nan(w: World) -> bool:
	for e in w.ents:
		var g := e.body.global_transform
		if not g.is_finite() or (e.barrel and not e.barrel.global_transform.is_finite()): print("NAN ", e.kind, " ", e.position, " rot ", e.rotation, " body ", e.body.rotation, " ", e.body.scale, " turret ", e.turret.rotation if e.turret else 0, " barrel ", [e.barrel.rotation, e.barrel.position] if e.barrel else 0, " up ", e.get("up"), " pitch ", e.get("pitch"), " ", e.get("pitch_v"), " bank ", e.get("bank"), " sp ", e.get("speed"), " t ", w.time); return true
	return false

func _f(n: String) -> void:
	var t := Time.get_ticks_usec(); var k := 0
	while Time.get_ticks_usec() - t < 1500000: await get_tree().process_frame; k += 1
	print(n, " %.1f fps" % (k / 1.5))
