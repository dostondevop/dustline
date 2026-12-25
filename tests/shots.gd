extends Node
## Pictures of the real game. args: map= season= time= q= pre= list=base,close,town,fight,...  cap=max fps while waiting
var main: Node
var P0: Play
var a := {"nat": "usa", "map": "river", "season": "summer", "time": "day", "q": "1", "pre": "", "at": "0,0", "list": "base,close,town,fight", "scale": "1.0", "out": "D:/zero-hour/shots/"}
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s%s%s.jpg" % [a.out, a.pre, n], 0.9)
func wait(s: float) -> void:                             # nothing is drawn while time passes, so slow machines still see the whole battle
	RenderingServer.render_loop_enabled = false; await get_tree().create_timer(s, true, false, true).timeout; RenderingServer.render_loop_enabled = true
func fps(n: String) -> void:
	Engine.max_fps = 0; var t := Time.get_ticks_usec(); var k := 0
	while Time.get_ticks_usec() - t < 1000000: await get_tree().process_frame; k += 1
	print(n, " fps %.1f draws %d ktris %d" % [k * 1e6 / (Time.get_ticks_usec() - t), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000]); Engine.max_fps = 25
func view(n: String, p: Vector2, d: float, s := 1.2, yaw := 0.0) -> void:
	if a.get("only", "") != "" and not n in a.only.split("+"): return
	var c := P0.cam; c.at = p; c.dist = d; c.want = d; c.yaw = yaw; await wait(s); P0.w._seen(); await wait(0.1); 
	if not "fast" in a.list: await fps(n)
	await snap(n)
func spot(p: Vector2) -> Vector2: return P0.w.land.cell_mid(P0.w.land.free_cell(P0.w.land.cell(P0.w.land.clamp_in(p, 8))))
func army(t: int, p: Vector2, yaw: float, kinds: Array, step := 7.0) -> Array:
	var l := []; for i in kinds.size(): l.append(P0.w.add_unit(kinds[i], t, spot(p + Vector2((i % 6 - 2.5) * step, (i / 6) * step * 0.8 * (1 if yaw == 0.0 else -1)).rotated(0)), yaw))
	return l
func _ready() -> void:
	for x in OS.get_cmdline_user_args(): if x.contains("="): a[x.get_slice("=", 0)] = x.get_slice("=", 1)
	Cfg.v.quality = int(a.q); Cfg.v.scale = float(a.scale); DisplayServer.window_set_size(Vector2i(1920, 1080)); Cfg.apply_view(); Engine.max_fps = 25; Cfg.v.map = a.map; Cfg.v.season = a.season; Cfg.v.time = a.time
	var list: Array = a.list.split(",")
	if "menu" in list or "menu1" in list:
		await main.open_menu(); await wait(2.5); await snap("menu"); if "menu1" in list: get_tree().quit(); return
		for n in ["solo", "net", "settings"]: main.menu.show_page(n); await wait(0.6); await snap("menu_" + n)
		main.menu.show_page("net"); Net.open("ring", "autumn", "night", 47802); main.menu.show_page("lobby"); await wait(0.6); await snap("menu_lobby"); Net.close(); main.menu.show_page(""); main.menu.ask_quit(); await wait(0.3); await snap("menu_quit"); get_tree().quit(); return
	var t0 := Time.get_ticks_msec(); var dl := World.duel(a.map, a.season, a.time, 1, 0); dl.players[0]["army"] = a.nat; await main.start(dl); print("start ms ", Time.get_ticks_msec() - t0, " renderer ", RenderingServer.get_current_rendering_method()); P0 = main.play; P0.autotest = true; var w := P0.w; var c := P0.cam; w.players[0].money = 30000; var b: Vector2 = w.players[0].home; var tn: Vector2 = w.land.towns_at[0]
	if a.has("thrift"): var st := Steady.new(); st.look = P0.w.look; st.land = P0.w.land; P0.add_child(st); st.use(int(a.thrift)); print("thrift ", st.level)
	if "base" in list or "close" in list or "air" in list:
		for k in ["generator", "depot", "barracks", "factory", "dronepost", "tower", "sam", "airfield"]:
			for i in 400:
				var p := b + Vector2.from_angle(i * 2.4) * (16 + i * 0.09)
				if w.can_place(k, p, 0.0, 0): w.add_building(k, 0, p.snapped(Vector2.ONE), 0.0, true); break
		army(0, b + Vector2(0, 24), 0.4, ["tank", "tank", "aa", "arty", "gun", "droneop", "rifle", "rpg", "rifle"]); w.refresh(); w._zones()
	if "base" in list: P0.select(w.ents.filter(func(e): return e.team == 0 and e.kind == "digger")); await view("base", b + Vector2(2, 2), 125.0, 2.5); P0.select([])
	if "close" in list: await view("close", b + Vector2(0, 26), 30.0)
	if "town" in list: await view("town", tn, 95.0); await view("street", tn + Vector2(4, 4), 38.0)
	if "shelter" in list:                                  # soldiers in a trench, a bunker, a house and behind walls
		var q := spot(b + Vector2(0, 38)); var j := Dig.face_out(Dig.lay("trench", q - Vector2(17, -5), q + Vector2(16, 4), 0), b); var tr: Building
		for i in j.size() - 1: var d := j[i + 1] - j[i]; var x := w.add_building("trench", 0, (j[i] + j[i + 1]) * 0.5, atan2(-d.y, d.x), true); if i == 2: tr = x
		var j2 := Dig.lay("comm", j[3], j[3] + (b - q).normalized() * 17.0, 0); for i in j2.size() - 1: var d := j2[i + 1] - j2[i]; w.add_building("comm", 0, (j2[i] + j2[i + 1]) * 0.5, atan2(-d.y, d.x), true)
		w.add_building("sap", 0, q + Vector2(-9, -11), 0.2, true); var bk := w.add_building("bunker", 0, spot(q + Vector2(17, -6)), 0.2, true); w.refresh()
		var tl := w.ents.filter(func(e): return Dig.is_line(e)); for i in 14: var e: Building = tl[i % tl.size()]; var u := w.add_unit("rifle" if i % 3 else "rpg", 0, e.p2); Shelter.enter(w, u, e); if u.inside: u.p2 = Shelter.spot(e, u.spot_n)
		for i in 5: Shelter.enter(w, w.add_unit("rifle", 0, q), bk)
		await view("trench", q, 26.0, 3.0); await view("trench2", q + Vector2(3, 0), 13.0, 1.0)
		var ho: Building; var hd := 1e9
		for e in w.ents: if e is Building and e.civ and e.p2.distance_to(tn) < hd: hd = e.p2.distance_to(tn); ho = e
		for i in 6: Shelter.enter(w, w.add_unit("rifle", 0, q), ho)
		await view("garrison", ho.p2, 42.0, 1.5)
	if "field" in list:                                    # open ground from near, middle and far
		var q := spot(b + Vector2(0, 38)); var tk := army(0, q + Vector2(6, 0), 0.4, ["tank", "rifle", "rifle"]); for n in 3:
			var lp := q + Vector2(-20, 4 + n * 4); var ls := Vector2.DOWN; for i in range(1, 30): var np := q + Vector2(-20 + i * 1.6, 4 + n * 4 + sin(i * (0.12 + n * 0.05)) * 6.0); var ns := (np - lp).normalized().orthogonal(); w.land.tracks.rut(lp, np, ls if i > 1 else ns, ns, n != 1); lp = np; ls = ns
		for n in 5: for i in 22: w.land.tracks.steps(q + Vector2(-14 + i * 1.5, -6 + n * 1.7 + sin(i * 0.3 + n) * 1.2), q + Vector2(-12.5 + i * 1.5, -6 + n * 1.7 + sin(i * 0.3 + 0.3 + n) * 1.2))
		w.refresh(); await view("field1", q, 24.0, 1.0); await view("field2", q, 58.0, 0.6); await view("field3", q, 120.0, 0.6)
	if "plan" in list:                                     # drawing a trench with the mouse
		var q := spot(b + Vector2(0, 38)); P0.select(w.ents.filter(func(e): return e.team == 0 and e.kind == "digger")); P0.start_place("trench"); P0.shape = int(a.get("shape", "0")); P0.cam.at = q; P0.cam.dist = 48.0; P0.cam.want = 48.0; await wait(0.5); P0.line_a = q + Vector2(-17, 2); P0.drawn = PackedVector2Array([P0.line_a]); P0.test_mouse = P0.cam.unproject_position(w.land.pos3(q + Vector2(17, -4))); await wait(1.0); await snap("plan"); P0.cancel()
	if "units" in list:                                    # every unit in rows, from close by
		var ks := ["rifle", "rpg", "droneop", "rifle", "gun", "tank", "aa", "arty", "truck", "digger"]; var q0 := b + Vector2(0, 30); w.look.set_dark(w.dark)
		for i in 4: w.add_unit(ks[i], 0, q0 + Vector2(-3.3 + i * 2.2, 4), 0.5 + PI)
		for i in range(4, 10): w.add_unit(ks[i], 0, q0 + Vector2(-22 + (i - 4) * 9, -9), 0.6 + PI)
		w.refresh(); await view("men", q0 + Vector2(0, 4), 9.0, 1.5); await view("machines", q0 + Vector2(0, -8), 30.0, 1.2)
	if "boom" in list:                                     # explosions frozen at three moments
		var q := b + Vector2(0, 34); var tk := w.add_unit("tank", 1, q + Vector2(6, 2), 0.7); tk.weap = {}; w.refresh(); w.set_physics_process(false); w.fx.set_process(false); w.fx.explosion(w.land.pos3(q), 1.9); w.fx.explosion(w.land.pos3(q + Vector2(-13, 3)), 1.0); w.fx.explosion(w.land.pos3(q + Vector2(15, -6)), 2.6)
		var bt: float = w.fx.now; tk.set_physics_process(false); for i in 19: w.fx.now = bt - i * 0.25; w.fx.burn(w.land.pos3(q + Vector2(6, 2)) + Vector3(0, 1.8, 0), 1.0, 1.0)
		w.fx.now = bt
		for l in w.fx.lights: l.visible = false
		for s in [0.18, 0.55, 1.6]: w.fx.mat.set_shader_parameter("now", w.fx.now + s); await view("boom%d" % int(s * 100), q, 40.0, 0.3)
	if "works" in list:                                    # all four industrial buildings side by side
		for i in 4: w.add_building("works%d" % i, World.NOBODY, tn + Vector2(-13 + (i % 2) * 27, -9 + (i / 2) * 20), 0.0, true)
		for e in w.ents: if e is Building and e.civ and not e.kind.begins_with("works") and e.p2.distance_to(tn) < 38.0: e.hide()
		await view("works", tn, 62.0, 1.5)
	if "ruin" in list:                                     # two destroyed blocks of flats and four houses
		var x := -33.0; for k in ["block1", "block0", "house0", "house1", "house3"]: var mi := MeshInstance3D.new(); mi.mesh = Art.get_model("ruin_" + k).hull; add_child(mi); mi.position = w.land.pos3(b + Vector2(x, 30.0)); mi.rotation.y = 0.0; x += 28.0 if k == "block1" else 21.0 if k == "block0" else 13.0
		await view("ruin", b + Vector2(-16, 33), 60.0, 0.4); await view("ruin2", b + Vector2(28, 33), 44.0, 0.4)
	if "yard" in list:                                     # one garden, one playground, one shed
		print("yards ", w.land.yards.size()); for k in ["5", "7", "8"]: for y in w.land.yards: if y[0] == k: await view("yard" + k, y[1], float(a.get("yz", "34"))); break
	if "village" in list:                                  # wooden houses near, three of them
		var seen := {}; for e in w.ents: if e is Building and e.kind.begins_with("house") and int(e.kind.trim_prefix("house")) % 4 != 0 and seen.size() < int(a.get("n", "2")) and not seen.has(e.kind): seen[e.kind] = 1; await view("vil%d" % seen.size(), e.p2, 27.0, 0.4, -e.rotation.y + 0.5 + PI)
	if "care" in list:                                     # wounded men: crawling, dragged into cover, treated, carried to the tent
		var q := spot(b + Vector2(0, 40)); var up := Vector2(0, -1); var tent := w.add_building("medtent", 0, spot(q + Vector2(-13, -7)), 0.0, true); w.refresh(); seed(5)
		var bad := w.add_unit("rifle", 1, spot(q + Vector2(14, -60))); bad.weap = {}; var hurt := []; var well := []
		for i in 7: hurt.append(w.add_unit(["rifle", "rifle", "rpg", "rifle", "rifle", "rifle", "rifle"][i], 0, q + [Vector2(2, 1), Vector2(6, 3), Vector2(4.5, -3), Vector2(-3, 6), Vector2(9, -1), Vector2(-9, 9), Vector2(12, 5)][i], i * 1.3))
		for i in 3: well.append(w.add_unit("rifle", 0, q + Vector2(1 + i * 5, 10)))
		w.add_unit("medic", 0, q + Vector2(3, 12)); for t in 2: Care.tent(w, tent); tent.crew_t = 0.0
		w._seen(); w.refresh(); for u in hurt: u.foe_at = up; u.last_hit = w.time; u.fall(); u.last_hit = w.time
		w.bubbles.clear(); var go := func(s: float): for i in int(s * 30.0): w.step(1.0 / 30.0)
		P0.cam.at = q; P0.cam.dist = 25.0
		for k in 5: go.call([2.5, 2.5, 3.0, 4.0, 6.0][k]); await view("care%d" % (k + 1), q + Vector2(3, 2), 21.0, 0.3)
		await view("tent1", tent.p2 + Vector2(1, -1), 21.0, 0.3, 0.5); go.call(7.0); await view("care6", q + Vector2(-4, 0), 30.0, 0.3); await view("tent2", tent.p2 + Vector2(0, -2), 16.0, 0.3, -0.5)
	if "van" in list:                                      # the ambulance: beside the tent, on its way, smoke, taking a man in, home
		var q := spot(b + Vector2(0, 44)); var tent := w.add_building("medtent", 0, spot(q + Vector2(-24, 6)), 0.0, true); w.refresh(); seed(5)
		for i in 3: var bad := w.add_unit("rifle", 1, spot(q + Vector2(8 + i * 3, -52))); bad.weap = {}; bad.hp = 9e5; bad.maxhp = 9e5; bad.p2 = spot(q + Vector2(30 + i * 3, -88))
		var go := func(s: float): for i in int(s * 30.0): w.step(1.0 / 30.0); w.fx._process(1.0 / 30.0)
		var u := w.add_unit("ambulance", 0, Care.stand(w, tent), 0.4); u.post = tent; tent.van = u; u.order = "bear"; u.park = u.p2; go.call(0.2); P0.cam.at = u.p2; P0.cam.dist = 12.0; if a.has("near"): await view("van1", u.p2, 11.0, 0.3, float(a.get("yaw", "0.7")))
		if a.has("near"): await view("van2", u.p2, 11.0, 0.3, float(a.get("yaw", "0.7")) + PI)
		var hurt := []; q = spot(q + Vector2(26, -34)); for p in [Vector2(2, -4), Vector2(5, 1), Vector2(-1, 2)]: hurt.append(w.add_unit("rifle", 0, spot(q + p), p.x))
		w._seen(); w.refresh(); w._foe_side(w.side[0]); for x in hurt: x.foe_at = Vector2(0.1, -1).normalized(); x.last_hit = w.time; x.fall(); x.last_hit = w.time; x.crawl_to = Vector2.INF
		P0.cam.at = q; P0.cam.dist = 20.0; var k := 3
		for i in 900:
			go.call(1.0 / 30.0)
			if (k == 3 and u.phase == "out" and i > 60) or (k == 4 and u.load_n == 3 and u.act_t > 5.5) or (k == 5 and not u.holds.is_empty() and u.load_n == 3) or (k == 6 and u.phase == "home") or (k == 7 and u.phase == "unload" and u.act_t > 1.2): await view("van%d" % k, u.p2, 15.0 if k != 6 else 26.0, 0.2, 0.5 if k != 4 else u.rotation.y + 0.45); k += 1
	if "drag" in list:                                     # under fire: crawling behind a bunker, smoke, dragged into cover
		var q := spot(b + Vector2(0, 44)); w.add_building("bunker", 0, q + Vector2(-2, -4), 0.0, true); w.add_building("bunker", 0, q + Vector2(12, -5), 0.3, true); w.refresh(); seed(5)
		for i in 3: var bad := w.add_unit("rifle", 1, spot(q + Vector2(6 + i * 3, -52))); bad.weap = {}; bad.hp = 9e5; bad.maxhp = 9e5
		var hurt := []; for p in [Vector2(5, 4), Vector2(6.5, -5), Vector2(-9, -4)]: hurt.append(w.add_unit("rifle", 0, q + p, p.x))
		for i in 2: w.add_unit("rifle", 0, q + Vector2(4 + i * 8, 11)); 
		w._seen(); w.refresh(); w._foe_side(w.side[0]); for u in hurt: u.foe_at = Vector2(0.1, -1).normalized(); u.last_hit = w.time; u.fall(); u.last_hit = w.time
		var go := func(s: float): for i in int(s * 30.0): w.step(1.0 / 30.0); w.fx._process(1.0 / 30.0)
		P0.cam.at = q; P0.cam.dist = 20.0
		for k in 6: go.call([2.6, 2.6, 3.0, 3.0, 4.0, 6.0][k]); await view("drag%d" % (k + 1), q + Vector2(4.5, 0), 18.0, 0.2)
	if "spot" in list: for i in a.at.get_slice_count(";"): var q: String = a.at.get_slice(";", i); await view("spot" + str(i if i else ""), Vector2(float(q.get_slice(",", 0)), float(q.get_slice(",", 1))), float(q.get_slice(",", 2) if q.get_slice_count(",") > 2 else a.get("z", "95")), 0.3 if a.at.contains(";") else 1.5)
	if "water" in list: var q := Vector2.ZERO; await view("water", q, 80.0)
	if "nation" in list:                                   # one country: its whole base, then its whole army
		var ad: Dictionary = Army.KIT[a.nat]; var fr := b + Vector2(0, 46)
		for k in ad.buildings:
			for i in 400:
				var p := b + Vector2.from_angle(i * 2.4) * (17 + i * 0.09)
				if w.can_place(k, p, 0.0, 0): w.add_building(k, 0, p.snapped(Vector2.ONE), 0.0, true); break
		w.refresh(); w._zones(); await view("nation_base", b + Vector2(0, 0), 135.0, 2.0); await view("nation_low", b + Vector2(0, 20), 62.0, 1.0, 0.6)
		var ks: Array = ad.units.filter(func(u): return Data.UNITS[u].get("layer", "") != "sea"); var big := ks.filter(func(u): return not Data.UNITS[u].has("inf")); var men := ks.filter(func(u): return Data.UNITS[u].has("inf"))
		for i in big.size(): var u := w.add_unit(big[i], 0, fr + Vector2((i % 5 - 2) * 11, (i / 5) * -11 - 4), PI + 0.5); u.weap = {}
		for i in men.size(): w.add_unit(men[i], 0, fr + Vector2((i - men.size() * 0.5) * 5.0, 9), PI + 0.3)
		w.refresh(); await view("nation_army", fr + Vector2(0, -6), 62.0, 2.5); await view("nation_men", fr + Vector2(-4, 9), 17.0, 0.8); P0.select([w.ents.back()]); await view("nation_mach", fr + Vector2(4, -8), 32.0, 0.8)
	if "far" in list: await view("far", Vector2.ZERO, 200.0)
	if "sea" in list:
		var s := w.land.cell_mid(w.land.free_cell(w.land.cell(Vector2(60, 10)), w.land.sea)); for i in 3: w.add_unit(["ship", "boat", "boat"][i], 0, w.land.cell_mid(w.land.free_cell(w.land.cell(s + Vector2(i * 16 - 10, i * 7 - 8)), w.land.sea)), 1.4 + i * 0.2).give("move", s + Vector2(-90, 0)); await view("sea", s + Vector2(0, 2), 70.0, 2.5)
	if "air" in list:
		var h := w.add_unit("heli", 0, b + Vector2(-8, 34), 0.5); h.y = h.data.alt; w.add_unit("heli", 0, b + Vector2(12, 40), 0.8); var af: Building = null; for e in w.ents: if e.kind == "airfield": af = e
		if af: for i in 4: w.add_unit("jet", 0, af.p2 + Vector2(i, 0)).pad = af
		await view("air", b + Vector2(0, 34), 52.0, 3.0); if af: await view("airfield", af.p2, 62.0, 1.5)
	if "fight" in list:
		var f := tn + Vector2(0, 26); var A := army(0, f + Vector2(0, 26), 0.0, ["tank", "tank", "gun", "tank", "arty", "tank", "rifle", "rifle", "rpg", "rifle", "rifle", "rpg", "rifle", "rifle", "rifle", "rpg", "rifle", "rifle"], 5.0); var B := army(1, f + Vector2(0, -26), PI, ["tank", "gun", "tank", "tank", "gun", "tank", "rifle", "rifle", "rpg", "rifle", "rifle", "rpg", "rifle", "rifle", "rifle", "rpg", "rifle", "rifle"], 5.0)
		w.refresh(); w.order_move(A, f, true); w.order_move(B, f, true); c.at = f; c.dist = 105.0; c.want = 105.0; await wait(3.5); await fps("fight"); await snap("fight1"); w.players[0].powers["strike"] = 0.0; w.use_power(0, "strike", f + Vector2(4, -18)); await wait(3.0)
		for i in 8:
			if w.strikes.is_empty() or true: await wait(0.25)
			if i == 3: await snap("fight2")
		c.want = 45.0; c.at = f + Vector2(0, -14); await wait(1.4); await snap("fight3")
	if "tactics" in list:                                  # vision view, vision view with smoke, reverse and the arrow
		var f := spot(tn + Vector2(0, 34)); var A := army(0, f, 0.0, ["tank", "gun", "tank", "rpg", "rifle", "rifle"], 8.0); army(1, f + Vector2(0, -44), PI, ["tank", "gun"], 9.0).map(func(e): e.weap = {}); w.refresh(); P0.select([A[0]]); await wait(0.8); P0.view(true); await view("view1", f + Vector2(0, -20), 150.0, 1.0)
		Skills.cloud(w, "smoke", f + Vector2(-8, -20), 9.0, 12.0); await view("view2", f + Vector2(0, -20), 150.0, 2.0); P0.view(false)
		P0.select(A); w.cmd("reverse", [P0.ids([A[0], A[2]]), f + Vector2(0, 30)]); await wait(1.0); P0.turn_p = f + Vector2(20, 0); P0.cam.at = f; P0.cam.dist = 100.0; P0.cam.want = 100.0; await wait(0.3); P0.test_mouse = P0.cam.unproject_position(w.land.pos3(f + Vector2(32, -8))); P0.turn_m = P0.test_mouse + Vector2(80, 0); await view("arrow", f, 100.0, 0.5); P0.turn_p = Vector2.INF
	if "fpv" in list:
		var op := w.add_unit("droneop", 0, spot(tn + Vector2(0, 58))); op.drone_cd = 0; var tk := w.add_unit("tank", 1, spot(tn + Vector2(4, 10)), 0.8); tk.weap = {}; w.refresh(); P0.select([op]); P0.fly(); var sh := P0.ship; sh.yaw = 0.0; sh.tilt = 0.35; await wait(1.1); sh.tilt = -0.16; await wait(0.7); await snap("fpv1")
		for i in 80:
			if not is_instance_valid(sh) or sh.dead: break
			var d := tk.mid() - sh.position; sh.yaw = atan2(-d.x, -d.z); sh.tilt = atan2(d.y, Vector2(d.x, d.z).length()); if d.length() < 13.0 and d.length() > 8.0: await snap("fpv2")
			await wait(0.04)
		await wait(0.25); await snap("fpv3")
	get_tree().quit()
