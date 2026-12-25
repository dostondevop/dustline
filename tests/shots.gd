extends Node
## Pictures of the real game. args: map= season= time= q= pre= list=base,close,town,fight,...  cap=max fps while waiting
var main: Node
var P0: Play
var a := {"map": "river", "season": "summer", "time": "day", "q": "1", "pre": "", "list": "base,close,town,fight", "scale": "1.0"}
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("D:/zero-hour/shots/%s%s.jpg" % [a.pre, n], 0.9)
func wait(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func fps(n: String) -> void:
	Engine.max_fps = 0; var t := Time.get_ticks_usec(); var k := 0
	while Time.get_ticks_usec() - t < 1000000: await get_tree().process_frame; k += 1
	print(n, " fps %.1f draws %d ktris %d" % [k * 1e6 / (Time.get_ticks_usec() - t), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000]); Engine.max_fps = 25
func view(n: String, p: Vector2, d: float, s := 1.2, yaw := 0.0) -> void: var c := P0.cam; c.at = p; c.dist = d; c.want = d; c.yaw = yaw; await wait(s); await fps(n); await snap(n)
func spot(p: Vector2) -> Vector2: return P0.w.land.cell_mid(P0.w.land.free_cell(P0.w.land.cell(P0.w.land.clamp_in(p, 8))))
func army(t: int, p: Vector2, yaw: float, kinds: Array, step := 7.0) -> Array:
	var l := []; for i in kinds.size(): l.append(P0.w.add_unit(kinds[i], t, spot(p + Vector2((i % 6 - 2.5) * step, (i / 6) * step * 0.8 * (1 if yaw == 0.0 else -1)).rotated(0)), yaw))
	return l
func _ready() -> void:
	for x in OS.get_cmdline_user_args(): if x.contains("="): a[x.get_slice("=", 0)] = x.get_slice("=", 1)
	Cfg.v.quality = int(a.q); Cfg.v.scale = float(a.scale); DisplayServer.window_set_size(Vector2i(1920, 1080)); Cfg.apply_view(); Engine.max_fps = 25; Cfg.v.map = a.map; Cfg.v.season = a.season; Cfg.v.time = a.time
	var list: Array = a.list.split(",")
	if "menu" in list:
		await main.open_menu(); await wait(2.5); await snap("menu")
		for n in ["solo", "net", "settings"]: main.menu.show_page(n); await wait(0.6); await snap("menu_" + n)
		main.menu.show_page("settings"); await wait(0.2)
		for x in main.menu.find_children("*", "", true, false): if x is SettingsUI and not x.is_queued_for_deletion(): x.show_page("Controls"); await wait(0.4); await snap("menu_controls"); break
		main.menu.show_page("net"); Net.open("ring", "autumn", "night", 47802); main.menu.show_page("lobby"); await wait(0.6); await snap("menu_lobby"); Net.close(); main.menu.show_page(""); main.menu.ask_quit(); await wait(0.3); await snap("menu_quit"); get_tree().quit(); return
	var t0 := Time.get_ticks_msec(); await main.start(World.duel(a.map, a.season, a.time, 1, 0)); print("start ms ", Time.get_ticks_msec() - t0, " renderer ", RenderingServer.get_current_rendering_method()); P0 = main.play; P0.autotest = true; var w := P0.w; var c := P0.cam; w.players[0].money = 30000; var b: Vector2 = w.players[0].home; var tn: Vector2 = w.land.towns_at[0]
	if "base" in list or "close" in list or "air" in list:
		for k in ["generator", "depot", "barracks", "factory", "dronepost", "tower", "sam", "airfield"]:
			for i in 400:
				var p := b + Vector2.from_angle(i * 2.4) * (16 + i * 0.09)
				if w.can_place(k, p, 0.0, 0): w.add_building(k, 0, p.snapped(Vector2.ONE), 0.0, true); break
		army(0, b + Vector2(0, 24), 0.4, ["tank", "tank", "aa", "arty", "gun", "droneop", "rifle", "rpg", "rifle"]); w.refresh(); w._zones()
	if "base" in list: P0.select(w.ents.filter(func(e): return e.team == 0 and e.kind == "digger")); await view("base", b + Vector2(2, 2), 125.0, 2.5); P0.select([])
	if "close" in list: await view("close", b + Vector2(0, 26), 30.0)
	if "town" in list: await view("town", tn, 95.0); await view("street", tn + Vector2(4, 4), 38.0)
	if "water" in list: var q := Vector2.ZERO; await view("water", q, 80.0)
	if "far" in list: await view("far", Vector2.ZERO, 200.0)
	if "sea" in list:
		var s := w.land.cell_mid(w.land.free_cell(w.land.cell(Vector2(60, 10)), w.land.sea)); for i in 3: w.add_unit(["ship", "boat", "boat"][i], 0, w.land.cell_mid(w.land.free_cell(w.land.cell(s + Vector2(i * 16 - 10, i * 7 - 8)), w.land.sea)), 1.4 + i * 0.2).give("move", s + Vector2(-90, 0)); await view("sea", s + Vector2(0, 2), 70.0, 2.5)
	if "air" in list:
		var h := w.add_unit("heli", 0, b + Vector2(-8, 34), 0.5); h.y = h.data.alt; w.add_unit("heli", 0, b + Vector2(12, 40), 0.8); var af: Building = null; for e in w.ents: if e.kind == "airfield": af = e
		if af: for i in 4: w.add_unit("jet", 0, af.p2 + Vector2(i, 0)).pad = af
		await view("air", b + Vector2(0, 34), 52.0, 3.0); if af: await view("airfield", af.p2, 48.0, 1.5)
	if "fight" in list:
		var f := tn + Vector2(0, 26); var A := army(0, f + Vector2(0, 26), 0.0, ["tank", "tank", "gun", "tank", "arty", "tank", "rifle", "rifle", "rpg", "rifle", "rifle", "rpg", "rifle", "rifle", "rifle", "rpg", "rifle", "rifle"], 5.0); var B := army(1, f + Vector2(0, -26), PI, ["tank", "gun", "tank", "tank", "gun", "tank", "rifle", "rifle", "rpg", "rifle", "rifle", "rpg", "rifle", "rifle", "rifle", "rpg", "rifle", "rifle"], 5.0)
		w.refresh(); w.order_move(A, f, true); w.order_move(B, f, true); c.at = f; c.dist = 105.0; c.want = 105.0; await wait(3.5); await fps("fight"); await snap("fight1"); w.players[0].powers["strike"] = 0.0; w.use_power(0, "strike", f + Vector2(4, -18)); await wait(3.0)
		for i in 8:
			if w.strikes.is_empty() or true: await wait(0.25)
			if i == 3: await snap("fight2")
		c.want = 45.0; c.at = f + Vector2(0, -14); await wait(1.4); await snap("fight3")
	if "tactics" in list:
		var f := spot(tn + Vector2(0, 34)); var A := army(0, f, 0.0, ["tank", "gun", "tank", "rpg", "rifle", "rifle"], 8.0); army(1, f + Vector2(0, -44), PI, ["tank", "gun"], 9.0).map(func(e): e.weap = {}); w.refresh(); P0.select([A[0]]); await wait(0.8); P0.view(true); await view("view1", f + Vector2(0, -20), 150.0, 1.0)
		w.add_smoke(f + Vector2(-4, -20), Data.SMOKE.r); w.add_smoke(f + Vector2(8, -20), Data.SMOKE.r); await view("view2", f + Vector2(0, -20), 150.0, 3.0); P0.view(false); await view("smoke", f + Vector2(0, -14), 75.0, 0.8)
		P0.select(A); w.cmd("reverse", [P0.ids([A[0], A[2]]), f + Vector2(0, 30)]); w.cmd("face", [P0.ids([A[1], A[3], A[4]]), f + Vector2(-28, 6), false, false, 1.2]); await wait(0.8); P0.hold(true); P0.turn_p = f + Vector2(20, 0); P0.test_mouse = P0.cam.unproject_position(w.land.pos3(f + Vector2(32, -8))); P0.turn_m = P0.test_mouse + Vector2(80, 0); await view("hold", f + Vector2(0, 2), 100.0, 0.8); P0.turn_p = Vector2.INF; P0.hold(false)
	if "fpv" in list:
		var op := w.add_unit("droneop", 0, spot(tn + Vector2(0, 58))); op.drone_cd = 0; var tk := w.add_unit("tank", 1, spot(tn + Vector2(4, 10)), 0.8); tk.weap = {}; w.refresh(); P0.select([op]); P0.fly(); var sh := P0.ship; sh.yaw = 0.0; sh.tilt = 0.35; await wait(1.1); sh.tilt = -0.16; await wait(0.7); await snap("fpv1")
		for i in 80:
			if not is_instance_valid(sh) or sh.dead: break
			var d := tk.mid() - sh.position; sh.yaw = atan2(-d.x, -d.z); sh.tilt = atan2(d.y, Vector2(d.x, d.z).length()); if d.length() < 13.0 and d.length() > 8.0: await snap("fpv2")
			await wait(0.04)
		await wait(0.25); await snap("fpv3")
	get_tree().quit()
