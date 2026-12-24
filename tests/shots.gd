extends Node
## Plays through the real screens, saves pictures and measures the frame rate.
var main: Node
var P0: Play
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("D:/zero-hour/shots/%s.jpg" % n, 0.9)
func wait(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func fps(n: String) -> void:
	var t := Time.get_ticks_usec(); var k := 0
	while Time.get_ticks_usec() - t < 1500000: await get_tree().process_frame; k += 1
	print(n, " fps %.1f draws %d ktris %d" % [k / 1.5, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var win := "winter" in a; var pre := "w_" if win else ""
	for x in a: if x.begins_with("q="): Cfg.v.quality = int(x.trim_prefix("q="))
	DisplayServer.window_set_size(Vector2i(1920, 1080)); get_viewport().msaa_3d = [0, 1, 2][Cfg.v.quality]
	if "menu" in a: await main.open_menu(); await wait(3); await snap("menu"); main._settings(); main.menu.get_child(1).get_child(0).show_page("Mods"); await wait(0.3); await snap("mods"); get_tree().quit(); return
	await main.start(win, 1); P0 = main.play; P0.autotest = true; var w := P0.w; var c := P0.cam
	w.players[0].money = 30000; var b := Terrain.BASES[0]
	var spots := {"generator": Vector2(-24, -8), "depot": Vector2(-10, -30), "barracks": Vector2(18, -22), "factory": Vector2(24, 4), "dronepost": Vector2(-24, 10), "tower": Vector2(34, -20)}
	for k in spots: w.add_building(k, 0, b + spots[k], 0.0, true)
	for i in 3: w.add_unit("tank", 0, b + Vector2(-4 + i * 9, 20), 0.4)
	w.add_unit("arty", 0, b + Vector2(24, 21), 0.4); w.add_unit("gun", 0, b + Vector2(-13, 20), 0.4); w.add_unit("droneop", 0, b + Vector2(3, 27), 0.3)
	P0.select(w.ents.filter(func(e): return e.team == 0 and e.kind == "digger")); c.at = b + Vector2(4, 2); c.want = 118; await wait(2.0); await fps("base"); await snap(pre + "g_base")
	P0.select(w.ents.filter(func(e): return e is Unit and e.team == 0 and e.kind != "digger" and e.kind != "truck")); c.at = b + Vector2(8, 18); c.want = 34; await wait(1.2); await fps("close"); await snap(pre + "g_close")
	# a battle at the town
	var tn := Vector2(-62, 62)
	for i in 5: w.add_unit(["tank", "gun", "tank", "tank", "arty"][i], 0, tn + Vector2(-26 + i * 8, 44), 0.0)
	for i in 16: w.add_unit("rifle" if i % 4 else "rpg", 0, tn + Vector2(-20 + i * 2.2, 34), 0.0)
	for i in 5: w.add_unit(["tank", "gun", "tank", "gun", "tank"][i], 1, tn + Vector2(-26 + i * 9, -34), PI)
	for i in 16: w.add_unit("rifle" if i % 4 else "rpg", 1, tn + Vector2(-20 + i * 2.2, -26), PI)
	w.refresh(); w.order_move(w.ents.filter(func(e): return e is Unit and e.team == 0 and e.p2.distance_to(tn) < 60), tn + Vector2(0, 8), true); w.order_move(w.ents.filter(func(e): return e is Unit and e.team == 1 and e.p2.distance_to(tn) < 60), tn + Vector2(0, -4), true)
	P0.select([]); c.at = tn + Vector2(0, 4); c.want = 92; await wait(3.5); await snap(pre + "g_fight1"); await fps("battle"); w.players[0].powers["strike"] = 0.0; w.use_power(0, "strike", tn + Vector2(4, -20)); await wait(4.0); await snap(pre + "g_fight2"); c.want = 40; await wait(1.5); await snap(pre + "g_fight3")
	# fly a drone
	var op: Unit = null
	for e in w.ents: if e.kind == "droneop" and e.team == 0: op = e
	var fp := Vector2(-70, 92); op.p2 = fp; op.drone_cd = 0; op.drone = null; var tk := w.add_unit("tank", 1, fp + Vector2(6, -58), 0.8); tk.weap = {}; w.refresh(); P0.select([op]); P0.fly(); var sh := P0.ship; sh.yaw = -0.1; sh.tilt = 0.35; await wait(1.0); sh.tilt = -0.18; await wait(0.7); await snap(pre + "g_fpv"); print("alive ", is_instance_valid(sh), " t ", tk.p2)
	for i in 60:
		if not is_instance_valid(sh) or sh.dead: break
		var d := tk.mid() - sh.position; sh.yaw = atan2(-d.x, -d.z); sh.tilt = atan2(d.y, Vector2(d.x, d.z).length()); if i == 12: await snap(pre + "g_fpv2")
		await wait(0.05)
	print("tank dead ", not is_instance_valid(tk) or tk.dead); await wait(2.0)
	if P0.flying: P0.land_view()
	c.at = Vector2.ZERO; c.want = 200; await wait(1.5); await fps("far"); await snap(pre + "g_far"); get_tree().quit()
