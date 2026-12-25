extends Node
## What a frame costs, part by part. args: q= quality, n= extra units a side, map=, at= wait seconds, dist= camera height, secs=
func _ready() -> void:
	var a := {"n": "20", "q": "2", "map": "river", "secs": "10", "at": "8", "dist": "60", "step": "-1", "season": "summer", "out": ""}
	for s in OS.get_cmdline_user_args(): var kv := s.split("="); if kv.size() == 2: a[kv[0]] = kv[1]
	Cfg.v.quality = int(a.q); Cfg.apply_view(); Engine.max_fps = 0; var c := World.duel(a.map, a.season, "day", 1, 254); seed(4)
	var t0 := Time.get_ticks_msec(); await get_parent().start(c); print("load ms ", Time.get_ticks_msec() - t0); var P0: Play = get_parent().play; P0.autotest = true; var w := P0.w
	var kinds := ["tank", "gun", "rifle", "rifle", "rpg", "truck", "rifle", "aa", "arty", "heli"]
	for i in 2:
		var h: Vector2 = w.players[i].home; var l: Array[Unit] = []
		for k in int(a.n): l.append(w.add_unit(kinds[k % 10], i, w.land.cell_mid(w.land.free_cell(w.land.cell(h * 0.75 + Vector2((k % 8 - 4) * 5.0, (k / 8 - 3) * 5.0))))))
		w.refresh(); w.order_move(l, h * (0.6 if i == 0 else 0.5), true)
	P0.cam.at = w.land.towns_at[int(a.town)] if a.has("town") else w.players[0].home * 0.8; P0.cam.dist = float(a.dist); P0.cam.want = float(a.dist)
	if int(a.step) >= 0:
		var st := Steady.new(); st.look = w.look; st.land = w.land; w.add_child(st); st.use(int(a.step)); st.vp = get_viewport().get_viewport_rid(); st._log(100.0)
	for i in int(a.at): await get_tree().process_frame
	var vp := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true)
	if a.has("cpu"):                                       # game code between the start of a frame and the start of drawing
		var q := [0, 0, 0, 0]; get_tree().process_frame.connect(func(): q[0] = Time.get_ticks_usec()); RenderingServer.frame_pre_draw.connect(func(): q[1] += Time.get_ticks_usec() - q[0]; q[2] += 1)
		get_tree().physics_frame.connect(func(): q[3] += 1)
		for i in int(a.cpu): await get_tree().process_frame
		print("CPU frame code %.2f ms, world step %.2f ms, things %d" % [q[1] / 1000.0 / q[2], w.load_ms, w.ents.size()])
		for part: Array in [["units", w.ents], ["hud", [P0.hud, P0.hud.over, P0.hud.map]], ["play", [P0, P0.cam]], ["fx", [w.fx]], ["land", [w.land]]]:
			var l: Array = part[1].filter(func(x): return is_instance_valid(x) and x.has_method("_process")); var t := Time.get_ticks_usec(); for x in l: x._process(0.001)
			print("   %-6s %.2f ms (%d)" % [part[0], (Time.get_ticks_usec() - t) / 1000.0, l.size()])
		var t2 := Time.get_ticks_usec(); w._seen(); print("   seen   %.2f ms" % ((Time.get_ticks_usec() - t2) / 1000.0))
	var sums := {}; var n := 0; var end := Time.get_ticks_msec() + int(float(a.secs) * 1000)
	while Time.get_ticks_msec() < end or n < 4:
		await get_tree().process_frame; n += 1
		var m := {"process": Performance.get_monitor(Performance.TIME_PROCESS) * 1000, "physics": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, "world step": w.load_ms, "render cpu": RenderingServer.viewport_get_measured_render_time_cpu(vp), "render gpu": RenderingServer.viewport_get_measured_render_time_gpu(vp), "setup": RenderingServer.get_frame_setup_time_cpu()}
		for k in m: sums[k] = sums.get(k, 0.0) + m[k]
	var o := ""; for k in sums: o += "%s %.2f  " % [k, sums[k] / n]
	print("PERF q%s frames %d: " % [a.q, n], o)
	var R := RenderingServer; print("draws %d objects %d ktris %d | video MB %d textures %d buffers %d | nodes %d things %d" % [R.get_rendering_info(R.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), R.get_rendering_info(R.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME), R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, R.get_rendering_info(R.RENDERING_INFO_VIDEO_MEM_USED) >> 20, R.get_rendering_info(R.RENDERING_INFO_TEXTURE_MEM_USED) >> 20, R.get_rendering_info(R.RENDERING_INFO_BUFFER_MEM_USED) >> 20, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), w.ents.size()])
	for ty in [[R.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, "seen"], [R.VIEWPORT_RENDER_INFO_TYPE_SHADOW, "shadow"]]: print("  ", ty[1], " draws ", R.viewport_get_render_info(vp, ty[0], R.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), " ktris ", R.viewport_get_render_info(vp, ty[0], R.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000)
	if a.has("try"):
		var env := w.look.env; var v := get_viewport(); var land := w.land; var hide := func(l: Array, on: bool) -> void: for x in l: if x is Node3D: x.visible = on
		var trees := land.get_children().filter(func(x): return x is MultiMeshInstance3D and x != land.grass and x != land.stones)
		var flat_ := StandardMaterial3D.new(); var ground := land.find_children("*", "MeshInstance3D", true, false).filter(func(x): return x.material_override is ShaderMaterial and x.material_override.shader.resource_path.ends_with("terrain.gdshader"))
		var L := [["as it is", func(): pass], ["ground plain", func(): for x in ground: x.material_override = flat_], ["ground hidden", func(): hide.call(ground, false)], ["and no grass", func(): hide.call([land.grass], false)], ["and no stones", func(): hide.call([land.stones], false)], ["and no trees", func(): hide.call(trees, false)], ["and no units", func(): hide.call(w.ents.filter(func(e): return e is Unit), false)], ["and no buildings", func(): hide.call(w.ents, false)], ["and no shadow", func(): w.look.sun.shadow_enabled = false]]
		for q in L:
			q[1].call(); for i in 3: await get_tree().process_frame
			var g := 0.0; for i in 2: await get_tree().process_frame; g += RenderingServer.viewport_get_measured_render_time_gpu(vp) / 2.0
			print("TRY %-28s gpu %6.0f ms  ktris %d" % [q[0], g, R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	if a.out != "": await R.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%sperf%s.jpg" % [a.out, a.q], 0.9)
	get_tree().quit()
