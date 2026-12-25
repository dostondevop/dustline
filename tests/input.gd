extends Node
## Uses the game like a person: real mouse and key events on the real screens.
var main: Node
var P0: Play                      # its world is hidden: only screens, clicks and keys are tested, and drawing without a graphics card is very slow
var ok := 0
var bad := 0
func t(n: String, c: bool, x: Variant = "") -> void:
	if c: ok += 1; print("ok ", n, " ", Time.get_ticks_msec() / 1000)
	else: bad += 1; print("FAIL ", n, " ", x)
func wait(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
## Waits for something to become true; slow drawing needs longer.
func till(c: Callable, s := 12.0) -> void:
	var t0 := Time.get_ticks_msec()
	while not c.call() and Time.get_ticks_msec() - t0 < s * 1000: await get_tree().process_frame
	await get_tree().process_frame; await get_tree().process_frame
func ev(e: InputEvent) -> void: get_viewport().push_input(e, true); await get_tree().process_frame; await get_tree().process_frame
func move(p: Vector2) -> void:
	if is_instance_valid(P0): P0.test_mouse = p
	var m := InputEventMouseMotion.new(); m.position = p; m.global_position = p; await ev(m)
func btn(p: Vector2, b: int, down: bool, dbl := false) -> void: var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = b; e.pressed = down; e.double_click = dbl; await ev(e)
func click(p: Vector2, b := MOUSE_BUTTON_LEFT) -> void: await move(p); await btn(p, b, true); await btn(p, b, false)
func key(k: int, ctrl := false) -> void:
	for d in [true, false]: var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = d; e.ctrl_pressed = ctrl; await ev(e)
func at(p: Vector2) -> Vector2: return P0.cam.unproject_position(P0.w.land.pos3(p))
func find(n: Node, text: String) -> Button:
	for c in n.find_children("*", "Button", true, false):
		if c.is_visible_in_tree() and (c.text == text or c.find_children("*", "Label", true, false).any(func(l): return l.text == text)): return c
	return null
func press(text: String) -> void:
	var b := find(get_tree().root, text); t("button " + text, b != null); if b: await click(b.get_global_rect().get_center())
func _ready() -> void:
	var saved: Dictionary = Cfg.v.duplicate(); Cfg.v.quality = 0; Cfg.v.scale = 0.4; Cfg.apply_view()
	get_tree().create_timer(280.0, true, false, true).timeout.connect(func(): print("INPUT too slow, stopped"); get_tree().quit(1)); DisplayServer.window_set_size(Vector2i(960, 540)); await main.open_menu(); await wait(0.5)
	if "quick" in OS.get_cmdline_user_args():
		await main.start(World.duel("river", "winter", "night")); await wait(1.0); P0 = main.play; P0.autotest = true; P0.w.hide(); var ww := P0.w
		for e in ww.ents.duplicate(): if e is Building and e.team == 1: ww.hurt(e, 1e6, "blast", 0, null)
		await wait(4.0); await press("Play again"); await wait(3.0); P0 = main.play; P0.autotest = true; P0.w.hide(); await key(KEY_ESCAPE); await wait(0.2); await press("Main menu"); await wait(0.2); await press("Yes")
		for i in 12: await wait(0.5); print(i, " play ", main.play, " menu ", main.menu, " battle ", find(get_tree().root, "Battle"), " paused ", get_tree().paused)
		get_tree().quit(); return
	await press("Settings"); await wait(0.3); await press("Mods"); await wait(0.2); t("mods listed", find(get_tree().root, "On") != null); await press("Done"); await wait(0.5)
	await key(KEY_ESCAPE); await wait(0.2); t("esc on the start screen asks", find(get_tree().root, "Yes") != null); await press("No"); await wait(0.2); t("no goes back", find(get_tree().root, "Yes") == null)
	await press("Battle"); await wait(0.3); await press("Winter"); await wait(0.2); await press("Night"); await wait(1.0); await press("Start"); while main.play == null or main.play.hud == null: await get_tree().process_frame
	await wait(2.0); P0 = main.play; P0.autotest = true; P0.w.hide(); var w := P0.w; var b: Vector2 = w.players[0].home; t("season and time chosen", w.land.season == "winter" and w.dark > 0.5); P0.cam.want = 110; await wait(1.0); var cash: int = w.players[0].money
	var dg: Unit; for e in w.ents: if e.kind == "digger" and e.team == 0: dg = e; break
	await till(func(): return absf(P0.cam.dist - P0.cam.want) < 0.5); await wait(0.5); await click(P0.cam.unproject_position(dg.mid())); t("click selects digger", P0.sel.size() == 1 and P0.sel[0] == dg, [P0.sel.size(), P0.cam.dist, P0.cam.want, dg.p2, P0.cam.unproject_position(dg.mid()), Engine.get_frames_per_second()]); await wait(0.3)
	var pd: Dictionary = w.players[0].d; var kc := func(s: String) -> int: return OS.find_keycode_from_string(s)
	await press(pd.buildings.generator.name); t("button starts placing", P0.place_kind == "generator"); var sp := at(b + Vector2(-22, 0)); await click(sp)
	var g: Building; for e in w.ents: if e.kind == "generator" and e.team == 0: g = e
	t("generator placed", g != null and w.players[0].money == cash - int(w.players[0].eff("generator").cost), w.players[0].money); await till(func(): return g != null and g.prog > 0.02, 25.0); t("digger is building", g != null and g.prog > 0.02, g.prog if g else 0)
	await key(kc.call(pd.buildings.barracks.key)); t("hotkey starts placing", P0.place_kind == "barracks"); await click(sp, MOUSE_BUTTON_RIGHT); t("right click cancels", P0.place_kind == "")
	P0.select([dg]); P0.start_place("trench"); var tp := b + Vector2(-26, -26); await move(at(tp)); await btn(at(tp), 1, true); await move(at(tp + Vector2(9, 0))); await wait(0.3); t("a line is shown", P0.line_mesh.visible and P0.line_n > 0, P0.line_n); await key(KEY_TAB); t("Tab changes the shape", P0.shape == 1); await move(at(tp + Vector2(19, 1))); await btn(at(tp + Vector2(19, 1)), 1, false)
	var tl := w.ents.filter(func(e): return Dig.is_line(e)); t("letting go orders the trench", tl.size() >= 2 and tl.size() == P0.line_n and P0.place_kind == "", tl.size())
	await click(at(b)); await wait(0.2); t("click selects HQ", P0.sel.size() == 1 and P0.sel[0].kind == "hq"); await key(kc.call(pd.units.digger.key)); t("hotkey trains", P0.sel[0].queue.size() == 1); await click(at(b + Vector2(12, 24)), MOUSE_BUTTON_RIGHT); t("rally point", P0.sel[0].rally != Vector2.INF)
	var bx := Rect2(); for e in w.ents: if e.kind == "rifle" and e.team == 0: var q := P0.cam.unproject_position(e.mid()); bx = Rect2(q, Vector2.ZERO) if bx == Rect2() else bx.expand(q)
	var a := bx.position - Vector2(16, 16); var c := bx.end + Vector2(16, 16); await move(a); await btn(a, 1, true); await move(a.lerp(c, 0.5)); await move(c); await btn(c, 1, false); t("box selects team", P0.sel.size() == 4, P0.sel.size())
	await key(KEY_1, true); var u: Unit = P0.sel[0]; await click(at(b + Vector2(24, -28)), MOUSE_BUTTON_RIGHT); await wait(2.0); t("right click moves", u.speed > 1.0 or u.p2.distance_to(b + Vector2(24, -28)) < 4, u.speed)
	await key(KEY_A); t("attack move aims", P0.aim == "amove"); await click(at(b + Vector2(10, -30))); t("attack move given", u.order == "amove", u.order)
	# the right button dragged chooses the final direction, R drives backwards, W shows what is seen
	var q0 := at(b + Vector2(20, -16)); await move(q0); await btn(q0, 2, true); await move(q0 + Vector2(60, 0)); await move(q0 + Vector2(120, 0)); t("arrow while dragging", P0.turn_yaw() != INF); await btn(q0 + Vector2(120, 0), 2, false); t("drag sets the direction", u.face != INF and absf(angle_difference(u.face, -PI / 2)) < 0.4, u.face); await click(at(b + Vector2(18, -18)), MOUSE_BUTTON_RIGHT); t("plain click has no direction", u.face == INF)
	var tank := w.add_unit("tank", 0, w.land.cell_mid(w.land.free_cell(w.land.cell(b + Vector2(22, -22))))); w.refresh(); P0.select([tank]); await wait(0.3); await key(KEY_R); t("R aims reverse", P0.aim == "reverse"); await click(at(b + Vector2(8, -26))); t("reverse given", tank.back and tank.order == "move", [tank.back, tank.order]); await press("Reverse"); t("button aims reverse", P0.aim == "reverse"); await key(KEY_ESCAPE); t("esc drops it", P0.aim == "" and not get_tree().paused)
	var kw := InputEventKey.new(); kw.keycode = KEY_W; kw.pressed = true; await ev(kw); await wait(0.5); t("W shows the view", P0.viewing and P0.hud.hint.text.begins_with("Blue"), P0.hud.hint.text); kw = InputEventKey.new(); kw.keycode = KEY_W; await ev(kw); t("letting go hides it", not P0.viewing); await key(KEY_1)
	await click(at(b + Vector2(-36, 36))); t("empty click clears", P0.sel.is_empty(), P0.sel.size()); await key(KEY_1); t("group recalled", P0.sel.size() == 4)
	var d0 := P0.cam.want; await btn(Vector2(960, 400), MOUSE_BUTTON_WHEEL_UP, true); t("wheel zooms", P0.cam.want < d0)
	Cfg.v.mod_insignia = true; Cfg.v.mod_compact = true; Cfg.changed.emit(); P0.insignia(); await wait(0.4); t("star shown", u.ring.has_node("star")); t("compact bar", P0.hud.grid.columns == 9)
	var op := w.add_unit("droneop", 0, b + Vector2(-34, 30)); op.drone_cd = 0; w.refresh(); P0.select([op]); await key(KEY_F); t("F flies", P0.flying); await till(func(): return not is_instance_valid(P0.ship) or P0.ship.age > 0.8); var m := InputEventMouseMotion.new(); m.relative = Vector2(200, 0); var y := P0.ship.yaw; await ev(m); t("mouse steers", P0.ship.yaw < y - 0.2); await btn(Vector2(900, 500), 1, true); await till(func(): return not P0.flying); t("click explodes and returns", not P0.flying)
	await key(KEY_ESCAPE); t("esc pauses", get_tree().paused); var t0 := w.time; await wait(0.4); t("time stops", w.time == t0); await press("Continue"); t("continues", not get_tree().paused)
	w.players[0].points = 1; await wait(0.4); var pn := ""
	for n in pd.powers: if pn == "" and pd.powers[n].has("r") and w.players[0].can_buy(n): pn = n
	await key(KEY_P); await wait(0.3); await key(kc.call(pd.powers[pn].key)); if P0.aim != pn: await key(kc.call(pd.powers[pn].key))
	t("power aimed", P0.aim == pn, [pn, P0.aim]); await click(at(b + Vector2(-20, -30))); t("power used", w.players[0].powers.get(pn, 0.0) > 0.0, [pn, w.players[0].powers])
	for e in w.ents.duplicate(): if e is Building and e.team == 1: w.hurt(e, 1e6, "blast", 0, null)
	var t9 := Time.get_ticks_msec(); await till(func(): return P0.pause_ui != null, 20.0); if P0.pause_ui == null: print("LEFT ", w.ents.filter(func(e): return e.team == 1).map(func(e): return [e.kind, e is Building, e.get("done")]), " out ", w.players[1].out, " time ", w.time, " real ", Time.get_ticks_msec() - t9)
	t("victory screen", find(get_tree().root, "Play again") != null); await press("Play again"); await wait(1.0); while main.play == null or main.play.hud == null: await get_tree().process_frame
	await wait(2.0); P0 = main.play; P0.autotest = true; P0.w.hide(); await key(KEY_ESCAPE); await wait(0.2); await press("Main menu"); await wait(0.2); t("asks before leaving", find(get_tree().root, "Yes") != null); await press("Yes"); print("pressed ", Time.get_ticks_msec()); for i in 8: await wait(0.25); print("tick ", i, " ", main.play, " ", main.demo)
	t("back at menu", main.play == null and find(get_tree().root, "Battle") != null, [main.play, main.menu, find(get_tree().root, "Yes"), find(get_tree().root, "Continue"), find(get_tree().root, "Main menu"), get_tree().paused])
	Cfg.v = saved; print("INPUT ok=", ok, " bad=", bad); get_tree().quit()
