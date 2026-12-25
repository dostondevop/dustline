extends Node
## Start screen, loading and switching between battles.
var play: Play
var demo: World
var menu: Menu
var shade: CanvasLayer

func _ready() -> void:
	UI.setup(); get_tree().auto_accept_quit = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("test=") and ResourceLoader.exists("res://tests/%s.gd" % a.trim_prefix("test=")):
			var sc: GDScript = load("res://tests/%s.gd" % a.trim_prefix("test=")); if sc == null or not sc.can_instantiate(): print("test does not compile"); get_tree().quit(1); return
			var n: Node = sc.new(); n.set("main", self); add_child(n); return
	if "selfcheck" in OS.get_cmdline_user_args(): _selfcheck(); return
	if Cfg.needs_restart() and not OS.has_environment("DUSTLINE_AGAIN"): Cfg.restart(); return      # start with the renderer this PC should use
	Cfg.apply_window(); Net.starting.connect(start); open_menu()

## Checks a packaged copy: menu, then a battle, one picture of each in the user data folder, then quits.
func _selfcheck() -> void:
	await open_menu(); await get_tree().create_timer(4.0).timeout; await _snap("check_menu"); await start(World.duel("river", "summer", "day")); await get_tree().create_timer(12.0).timeout; await _snap("check_battle"); print("SELFCHECK ok, fps ", Engine.get_frames_per_second(), ", ", play.w.ents.size(), " things, sounds ", play.w.audio.lib.size(), ", renderer ", RenderingServer.get_current_rendering_method()); get_tree().quit()
func _snap(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://%s.png" % n)

func cover(t: String) -> CanvasLayer:
	var c := CanvasLayer.new(); c.layer = 50; var r := ColorRect.new(); r.color = Color(0.05, 0.05, 0.045); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.theme = UI.theme; c.add_child(r); var l := UI.label(t, 34, UI.DIM); l.set_anchors_preset(Control.PRESET_FULL_RECT); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; r.add_child(l); add_child(c); return c

func clear() -> void:
	get_tree().paused = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for x in [play, demo, menu]: if is_instance_valid(x): x.queue_free()
	play = null; demo = null; menu = null

func start(c: Dictionary) -> void:
	clear(); var sh := cover("Loading %s" % Maps.def(c.map).name); for i in 3: await get_tree().process_frame
	play = Play.new(); add_child(play); play.setup(c); var here := play; var k: String = play.w.land.biome + c.season
	if not Cfg.headless:
		await Art.warm(here.w); if not is_instance_valid(here): return
		if Icons.tex.get("w") != k: Icons.tex.clear()
		var me: P = play.w.players[play.w.me]; var need: Array = me.d.units.keys() + Army.FIELD + ["drone"]
		for b in me.d.buildings: if not Army.FIELD.has(b): need.append(b + "@" + Models.look_of(b, me.d.of))
		var ic := Icons.new(); add_child(ic); await ic.make(need); ic.queue_free(); Icons.tex["w"] = k
	play.leave.connect(func(): Net.close(); open_menu()); play.quit.connect(func(): Net.close(); get_tree().quit()); play.again.connect(func(): start(c)); for i in 3: await get_tree().process_frame
	if c.get("net", false):
		if not Net.on: sh.queue_free(); open_menu(); return
		(sh.get_child(0).get_child(0) as Label).text = Lang.t("Waiting for the others"); Net.closed.connect(_lost, CONNECT_ONE_SHOT); Net.go.connect(func(): sh.queue_free(), CONNECT_ONE_SHOT); Net.loaded(here.w)
	else: sh.queue_free()

func _lost(why: String) -> void:
	if play == null: return
	open_menu(); menu.note = why; menu.show_page("net")

## The menu appears at once; the living battlefield behind it is built a moment later.
func open_menu() -> void:
	clear(); menu = Menu.new(); add_child(menu); menu.battle.connect(start); menu.look_changed.connect(_backdrop); shade = null; for i in 2: await get_tree().process_frame
	_backdrop()

func _backdrop() -> void:
	var m := menu; if is_instance_valid(demo): demo.queue_free(); demo = null; await get_tree().process_frame
	if m == null or not is_instance_valid(m) or m != menu or is_instance_valid(demo): return
	var c := World.duel(Cfg.v.map if not MapGen.is_gen(Cfg.v.map) else ("cross" if Maps.def(Cfg.v.map).biome == "green" else "river"), Cfg.v.season, Cfg.v.time, 1, 0); c.empty = true; demo = World.new(); add_child(demo); demo.setup(c); demo.look = Look.new(); demo.add_child(demo.look); demo.look.setup(demo.land.biome, demo.land.season); demo.look.set_dark(demo.dark, demo.am); var st := Steady.new(); st.look = demo.look; st.land = demo.land; demo.add_child(st); demo.audio.process_mode = PROCESS_MODE_DISABLED
	RenderingServer.global_shader_parameter_set("fog_on", 0.0); var cam := CameraRig.new(); cam.land = demo.land; demo.add_child(cam); demo.cam = cam; var tn: Vector2 = demo.land.towns_at[0]; cam.at = tn + Vector2(-8, 6); cam.dist = 62.0; cam.want = 46.0; var free := func(p: Vector2) -> Vector2: return demo.land.cell_mid(demo.land.free_cell(demo.land.cell(p)))
	for i in 9: var u := demo.add_unit("rifle", 0, free.call(tn + Vector2(-6 + (i % 3) * 3.4, 26 + (i / 3) * 3.0))); u.lit = demo.dark > 0.3; u.give("move", tn + Vector2(4 + i, -4))
	for i in 3: var u := demo.add_unit(["tank", "gun", "tank"][i], 0, free.call(tn + Vector2(-12 + i * 9, 40))); u.lit = demo.dark > 0.3; u.give("move", free.call(tn + Vector2(-4 + i * 7, 4)))
	demo.add_building("tower", 0, free.call(tn + Vector2(24, 34)), 0.0, true)

func _process(dt: float) -> void:
	if is_instance_valid(demo) and demo.cam and demo.look: demo.look.follow(demo.cam.dist); demo.cam.yaw += dt * 0.012
