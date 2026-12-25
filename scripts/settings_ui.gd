class_name SettingsUI
extends PanelContainer
## Settings, with the optional mods on their own page.
signal closed
signal relang
var pages := {}
var tabs := HBoxContainer.new()
var holder := VBoxContainer.new()
var again: Button

func _init() -> void:
	custom_minimum_size = Vector2(860, 640); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); add_child(v)
	v.add_child(UI.label("Settings", 34)); v.add_child(tabs); holder.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(holder)
	var g := _page("Game"); var m := _page("Mods"); var k := _page("Controls")
	_choice(g, "Graphics", Cfg.LEVELS, Cfg.v.quality, func(i): Cfg.put("quality", i); _need(), "Low and Medium run on PCs without a gaming graphics card. High and Ultra need one: real beams of light, reflections, softer shadows, denser grass and smoke.")
	again = UI.button("Restart now to use it", Cfg.restart, 18, 300); g.add_child(again); _need()
	_choice(g, "3D resolution", ["100 %", "85 %", "70 %", "50 %"], [1.0, 0.85, 0.7, 0.5].find(Cfg.v.scale), func(i): Cfg.put("scale", [1.0, 0.85, 0.7, 0.5][i]); Cfg.apply_window(), "Lower is faster. Text stays sharp.")
	_choice(g, "Frame limit", ["30", "60", "None"], [30, 60, 0].find(Cfg.v.fps_cap), func(i): Cfg.put("fps_cap", [30, 60, 0][i]); Cfg.apply_window(), "")
	_check(g, "Steady frame rate", "Watches your graphics card and quietly saves on the finest effects in heavy moments", Cfg.v.steady, func(x): Cfg.put("steady", x))
	_check(g, "Full screen", "", Cfg.v.fullscreen, func(x): Cfg.put("fullscreen", x); Cfg.apply_window())
	var h := _row(g, "Volume", ""); var s := HSlider.new(); s.max_value = 1.0; s.step = 0.05; s.value = Cfg.v.volume; s.custom_minimum_size = Vector2(300, 30); s.focus_mode = FOCUS_NONE; s.value_changed.connect(func(x): Cfg.put("volume", x); Cfg.apply_window()); h.add_child(s)
	_check(g, "Voices", "Soldiers answer over the radio in your language", Cfg.v.voices, func(x): Cfg.put("voices", x))
	m.add_child(UI.label("Rebuilt from the add-ons in your own game folder. Turn any of them on or off, also during a battle.", 18, UI.DIM))
	for e in Cfg.MODS: _check(m, e[1], e[2], Cfg.v[e[0]], func(x): Cfg.put(e[0], x))
	var lines := [["Left click or drag", "Select. A double click selects all of that type on screen"], ["Right click", "Move, attack, enter, build, repair, collect, or set a rally point"], ["A, then click", "Move and attack everything on the way"], ["Hold right button and drag", "Move there and turn to face the way you drag"], ["R, then click", "Reverse: back away with the front armour to the enemy"], ["Hold W", "Vision view: the ground your selected units really see and can shoot at"], ["S", "Stop"], ["Mouse wheel", "Zoom to the pointer, from the whole front to one soldier"], ["Arrow keys, screen edge, middle drag", "Move the camera. Shift + middle drag, or Q and E with nothing selected, turns it"], ["Ctrl + 1 to 9", "Save a group. The number selects it, twice jumps to it"], ["Space", "Jump to the last alert"], ["F with a drone operator", "Fly an FPV drone: mouse steers, W and S speed, click explodes"], ["Tab while placing", "Turn the building"], ["Z   X   C", "Support powers"], ["Ctrl + right click", "Attack move, or attack a house"], ["Esc", "Cancel, or open the menu to leave"]]
	for l in lines: var r := HBoxContainer.new(); var a := UI.label(l[0], 18, UI.GOLD); a.custom_minimum_size.x = 370; r.add_child(a); r.add_child(UI.label(l[1], 18)); k.add_child(r)
	v.add_child(UI.button("Done", func(): closed.emit(), 22, 180)); show_page("Game")

func _need() -> void: again.visible = Cfg.needs_restart()

func _page(n: String) -> VBoxContainer:
	var p := VBoxContainer.new(); p.add_theme_constant_override("separation", 9); holder.add_child(p); pages[n] = p; var b := UI.button(n, func(): show_page(n), 20, 150); b.toggle_mode = true; tabs.add_child(b); p.set_meta("b", b); return p
func show_page(n: String) -> void:
	for k in pages: pages[k].visible = k == n; pages[k].get_meta("b").set_pressed_no_signal(k == n)
func _row(p: Control, n: String, d: String) -> HBoxContainer:
	var h := HBoxContainer.new(); var t := VBoxContainer.new(); t.add_theme_constant_override("separation", 0); t.size_flags_horizontal = SIZE_EXPAND_FILL; t.add_child(UI.label(n, 21))
	if d != "": var l := UI.label(d, 16, UI.DIM); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.add_child(l)
	h.add_child(t); p.add_child(h); return h
func _check(p: Control, n: String, d: String, on: bool, f: Callable) -> void:
	var b := CheckButton.new(); b.button_pressed = on; b.focus_mode = FOCUS_NONE; b.text = Lang.t("On" if on else "Off"); b.custom_minimum_size.x = 120; b.toggled.connect(func(x): b.text = Lang.t("On" if x else "Off"); f.call(x)); _row(p, n, d).add_child(b)
func _choice(p: Control, n: String, o: Array, at: int, f: Callable, d: String) -> void:
	var h := _row(p, n, d); var bs: Array[Button] = []
	for i in o.size(): var b := UI.button(o[i], _pick.bind(bs, i, f), 18, 100); b.toggle_mode = true; b.set_pressed_no_signal(i == at); bs.append(b); h.add_child(b)
func _pick(bs: Array, i: int, f: Callable) -> void:
	for q in bs.size(): bs[q].set_pressed_no_signal(q == i)
	f.call(i)
