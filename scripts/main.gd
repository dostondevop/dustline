extends Node
## Start screen, loading and switching between battles.
var play: Play
var demo: World
var menu: CanvasLayer
var load_l: Label
var demo_t := 0.0

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("test=") and ResourceLoader.exists("res://tests/%s.gd" % a.trim_prefix("test=")):
			var n: Node = load("res://tests/%s.gd" % a.trim_prefix("test=")).new(); UI.setup(); n.set("main", self); add_child(n); return
	UI.setup(); Cfg.apply_window()
	if "selfcheck" in OS.get_cmdline_user_args(): _selfcheck()
	else: open_menu()

## Checks a packaged copy: menu, then a battle, one picture of each in the user data folder, then quits.
func _selfcheck() -> void:
	await open_menu(); await get_tree().create_timer(4.0).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://check_menu.png")
	await start(false, 1); await get_tree().create_timer(12.0).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://check_battle.png"); print("SELFCHECK ok, fps ", Engine.get_frames_per_second(), ", ", play.w.ents.size(), " things, sounds ", play.w.audio.lib.size()); get_tree().quit()

func cover(t: String) -> CanvasLayer:
	var c := CanvasLayer.new(); c.layer = 50; var r := ColorRect.new(); r.color = Color(0.05, 0.05, 0.045); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.theme = UI.theme; c.add_child(r); var l := UI.label(t, 34, UI.DIM); l.set_anchors_preset(Control.PRESET_FULL_RECT); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; r.add_child(l); add_child(c); return c

func clear() -> void:
	get_tree().paused = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for x in [play, demo, menu]: if is_instance_valid(x): x.queue_free()
	play = null; demo = null; menu = null

func start(winter: bool, diff: int) -> void:
	clear(); var c := cover("Loading"); for i in 3: await get_tree().process_frame
	play = Play.new(); add_child(play); play.setup(winter, diff)
	if Icons.tex.is_empty() or Icons.tex.get("w") != winter: var ic := Icons.new(); add_child(ic); await ic.make(); ic.queue_free(); Icons.tex["w"] = winter
	play.leave.connect(open_menu); play.again.connect(func(): start(winter, diff)); for i in 3: await get_tree().process_frame
	c.queue_free()

func open_menu() -> void:
	clear(); Cfg.changed.emit(); var c := cover("Dustline"); for i in 3: await get_tree().process_frame
	demo = World.new(); add_child(demo); demo.setup(Cfg.v.theme == "winter" and Cfg.on("mod_winter"), 0); demo.look = Look.new(); demo.add_child(demo.look); demo.look.setup(demo.land.winter)
	RenderingServer.global_shader_parameter_set("fog_on", 0.0); var cam := CameraRig.new(); cam.land = demo.land; demo.add_child(cam); demo.cam = cam; cam.at = Vector2(-72, 58); cam.dist = 60.0; cam.want = 44.0
	var tn := Vector2(-68, 50)
	for i in 9: demo.add_unit("rifle", 0, tn + Vector2(-6 + (i % 3) * 3.4, 20 + (i / 3) * 3.0)).give("amove", tn + Vector2(4 + i, -4), tn + Vector2(4 + i, -4))
	for i in 2: demo.add_unit("tank", 0, tn + Vector2(-8 + i * 9, 40), 0.0).give("move", tn + Vector2(-2 + i * 8, 12), tn + Vector2(-2 + i * 8, 12))
	menu = CanvasLayer.new(); menu.layer = 10; add_child(menu); var root := Control.new(); root.theme = UI.theme; root.set_anchors_preset(Control.PRESET_FULL_RECT); menu.add_child(root)
	var sh := TextureRect.new(); var gr := Gradient.new(); gr.colors = [Color(0.03, 0.03, 0.025, 0.88), Color(0.03, 0.03, 0.025, 0.0)]; var gt := GradientTexture2D.new(); gt.gradient = gr; sh.texture = gt; sh.set_anchors_preset(Control.PRESET_LEFT_WIDE); sh.offset_right = 900; sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; root.add_child(sh)
	var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_CENTER_LEFT); v.offset_left = 110; v.offset_top = -330; v.add_theme_constant_override("separation", 12); root.add_child(v)
	v.add_child(UI.label("DUSTLINE", 92)); var sp := Control.new(); sp.custom_minimum_size.y = 26; v.add_child(sp)
	v.add_child(UI.label("Battlefield", 18, UI.DIM)); v.add_child(_choice(["Desert", "Winter"] if Cfg.on("mod_winter") else ["Desert"], 1 if Cfg.v.theme == "winter" and Cfg.on("mod_winter") else 0, func(i): Cfg.put("theme", ["desert", "winter"][i]); open_menu()))
	v.add_child(UI.label("Enemy", 18, UI.DIM)); v.add_child(_choice(["Easy", "Normal", "Hard"], Cfg.v.difficulty, func(i): Cfg.put("difficulty", i)))
	var s2 := Control.new(); s2.custom_minimum_size.y = 14; v.add_child(s2)
	v.add_child(UI.button("Start battle", func(): start(Cfg.v.theme == "winter" and Cfg.on("mod_winter"), Cfg.v.difficulty), 28)); v.add_child(UI.button("Settings and mods", _settings)); v.add_child(UI.button("Quit", func(): get_tree().quit()))
	for i in 3: await get_tree().process_frame
	c.queue_free()

func _choice(o: Array, at: int, f: Callable) -> HBoxContainer:
	var h := HBoxContainer.new(); var bs := []
	for i in o.size(): var b := UI.button(o[i], _flip.bind(bs, i, f), 20, 104); b.toggle_mode = true; b.set_pressed_no_signal(i == at); bs.append(b); h.add_child(b)
	return h
func _flip(bs: Array, i: int, f: Callable) -> void:
	for q in bs.size(): bs[q].set_pressed_no_signal(q == i)
	f.call(i)

func _settings() -> void:
	var s := SettingsUI.new(); var c := CenterContainer.new(); c.theme = UI.theme; c.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(s); menu.add_child(c); menu.get_child(0).visible = false; s.closed.connect(func(): open_menu())

func _process(dt: float) -> void:
	if is_instance_valid(demo) and demo.cam: demo.look.follow(demo.cam.dist); demo.cam.yaw += dt * 0.012
