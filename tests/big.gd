extends Node
## The hard case, drawn: eight armies meet in the middle. args: n= units per army, q= quality, secs=
var main: Node
func _ready() -> void:
	var a := {"n": "100", "q": "1", "secs": "20", "map": "ring", "season": "summer", "time": "day", "out": "/tmp/", "levels": "0"}
	for s in OS.get_cmdline_user_args(): var kv := s.split("="); if kv.size() == 2: a[kv[0]] = kv[1]
	Cfg.v.quality = int(a.q); Cfg.apply_view(); Engine.max_fps = 0; var c := World.duel(a.map, a.season, a.time, 1, 254); for x in c.players: x.on = true
	seed(4); await main.start(c); var P0: Play = main.play; P0.autotest = true; var w := P0.w; var kinds := ["tank", "gun", "rifle", "rifle", "rpg", "tank", "rifle", "aa", "arty", "heli"]; var made := 0
	for i in 8:
		var h: Vector2 = w.players[i].home; var l: Array[Unit] = []
		for k in int(a.n):
			var p: Vector2 = h * 0.5 + Vector2((k % 12 - 6) * 5.0, (k / 12 - 4) * 5.0); var u := w.add_unit(kinds[k % 10], i, w.land.cell_mid(w.land.free_cell(w.land.cell(p)))); l.append(u); made += 1
		w.refresh(); w.order_move(l, h * 0.12, true)
	P0.cam.at = w.players[0].home * 0.35; P0.cam.dist = 95.0; P0.cam.want = 95.0; await get_tree().create_timer(3.0).timeout
	var t0 := Time.get_ticks_usec(); var last := t0; var l2 := []; var game0 := w.time
	while Time.get_ticks_usec() - t0 < int(a.secs) * 1000000: await get_tree().process_frame; var n := Time.get_ticks_usec(); l2.append((n - last) / 1000.0); last = n
	l2.sort(); print("BIG quality ", a.q, ": ", made, " units made, ", w.ents.filter(func(e): return e is Unit).size(), " left, fps %.1f, 95%% of frames under %.0f ms, slowest %.0f ms, game speed %.2f" % [l2.size() / float(a.secs), l2[int(l2.size() * 0.95)], l2[-1], (w.time - game0) / float(a.secs)])
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%sbig%s.jpg" % [a.out, a.q], 0.9)
	print("draws %d ktris %d" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000], " detailed ", w.ents.filter(func(e): return e.lod == 0 and e.visible).size())
	if a.levels == "1":
		var st := Steady.new(); st.look = w.look; st.land = w.land; w.add_child(st)
		for i in Steady.steps().size():
			st.use(i); w._seen(); for z in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%slevel%s_%d.jpg" % [a.out, a.q, i], 0.9)
			print("level ", i, " draws %d ktris %d" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000], " detailed ", w.ents.filter(func(e): return e.lod == 0 and e.visible).size())
	get_tree().quit()
