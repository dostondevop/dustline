extends Node
## Uses the game like a person: real mouse and key events on the real screens.
var main: Node
var P0: Play
var ok := 0
var bad := 0
func t(n: String, c: bool, x: Variant = "") -> void:
	if c: ok += 1
	else: bad += 1; print("FAIL ", n, " ", x)
func wait(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func ev(e: InputEvent) -> void: get_viewport().push_input(e, true); await get_tree().process_frame; await get_tree().process_frame
func move(p: Vector2) -> void: get_viewport().warp_mouse(p); var m := InputEventMouseMotion.new(); m.position = p; m.global_position = p; await ev(m)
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
	var saved: Dictionary = Cfg.v.duplicate(); DisplayServer.window_set_size(Vector2i(1920, 1080)); await main.open_menu(); await wait(0.5)
	await press("Settings and mods"); await press("Mods"); await wait(0.2); t("mods listed", find(get_tree().root, "On") != null); await press("Done"); await wait(1.5)
	await press("Start battle"); while main.play == null or main.play.hud == null: await get_tree().process_frame
	await wait(2.0); P0 = main.play; P0.autotest = true; var w := P0.w; var b := Terrain.BASES[0]; P0.cam.want = 110; await wait(1.0)
	var dg: Unit; for e in w.ents: if e.kind == "digger" and e.team == 0: dg = e; break
	await click(P0.cam.unproject_position(dg.mid())); t("click selects digger", P0.sel.size() == 1 and P0.sel[0] == dg, P0.sel.size()); await wait(0.3)
	await press("Generator"); t("button starts placing", P0.place_kind == "generator"); var sp := at(b + Vector2(-22, 0)); await click(sp)
	var g: Building; for e in w.ents: if e.kind == "generator" and e.team == 0: g = e
	t("generator placed", g != null and w.players[0].money == 4400, w.players[0].money); await wait(4.0); t("digger is building", g != null and g.prog > 0.02, g.prog if g else 0)
	await key(KEY_B); t("hotkey starts placing", P0.place_kind == "barracks"); await click(sp, MOUSE_BUTTON_RIGHT); t("right click cancels", P0.place_kind == "")
	await click(at(b)); await wait(0.2); t("click selects HQ", P0.sel.size() == 1 and P0.sel[0].kind == "hq"); await key(KEY_D); t("hotkey trains", P0.sel[0].queue.size() == 1); await click(at(b + Vector2(12, 24)), MOUSE_BUTTON_RIGHT); t("rally point", P0.sel[0].rally != Vector2.INF)
	var a := at(b + Vector2(10, -19)); var c := at(b + Vector2(24, -9)); await move(a); await btn(a, 1, true); await move(a.lerp(c, 0.5)); await move(c); await btn(c, 1, false); t("box selects team", P0.sel.size() == 4, P0.sel.size())
	await key(KEY_1, true); var u: Unit = P0.sel[0]; await click(at(b + Vector2(24, -28)), MOUSE_BUTTON_RIGHT); await wait(2.0); t("right click moves", u.speed > 1.0 or u.p2.distance_to(b + Vector2(24, -28)) < 4, u.speed)
	await key(KEY_A); t("attack move aims", P0.aim == "amove"); await click(at(b + Vector2(10, -30))); t("attack move given", u.order == "amove", u.order)
	await click(at(b + Vector2(-36, 36))); t("empty click clears", P0.sel.is_empty(), P0.sel.size()); await key(KEY_1); t("group recalled", P0.sel.size() == 4)
	var d0 := P0.cam.want; await btn(Vector2(960, 400), MOUSE_BUTTON_WHEEL_UP, true); t("wheel zooms", P0.cam.want < d0)
	Cfg.v.mod_insignia = true; Cfg.v.mod_compact = true; Cfg.changed.emit(); P0.insignia(); await wait(0.4); t("star shown", u.ring.has_node("star")); t("compact bar", P0.hud.grid.columns == 9)
	var op := w.add_unit("droneop", 0, b + Vector2(-34, 30)); op.drone_cd = 0; w.refresh(); P0.select([op]); await key(KEY_F); t("F flies", P0.flying); await wait(1.0); var m := InputEventMouseMotion.new(); m.relative = Vector2(200, 0); var y := P0.ship.yaw; await ev(m); t("mouse steers", P0.ship.yaw < y - 0.2); await btn(Vector2(900, 500), 1, true); await wait(1.6); t("click explodes and returns", not P0.flying)
	await key(KEY_ESCAPE); t("esc pauses", get_tree().paused); var t0 := w.time; await wait(0.4); t("time stops", w.time == t0); await press("Continue"); t("continues", not get_tree().paused)
	w.players[0].points = 1; await wait(0.4); await key(KEY_X); await key(KEY_X); t("power aimed", P0.aim == "strike"); await click(at(b + Vector2(-20, -30))); t("power used", w.strikes.size() == 1)
	for e in w.ents.duplicate(): if e is Building and e.team == 1: w.hurt(e, 1e6, "blast", 0, null)
	await wait(4.0); t("victory screen", find(get_tree().root, "Play again") != null); await press("Main menu"); await wait(2.0); t("back at menu", find(get_tree().root, "Start battle") != null)
	Cfg.v = saved; Cfg.put("quality", saved.quality); print("INPUT ok=", ok, " bad=", bad); get_tree().quit()
