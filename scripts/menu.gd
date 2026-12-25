class_name Menu
extends CanvasLayer
## Start screens: a short list on the left, one page at a time on the right.
signal battle(cfg: Dictionary)
signal look_changed
var root := Control.new()
var page: Control
var name_now := ""
var sure: Control
var note := ""
var enemies := 1
var teams := false
var flakes := ColorRect.new()    # snow in front of the picture when winter is chosen
func _flakes() -> void: flakes.visible = Cfg.v.season == "winter"; flakes.material.set_shader_parameter("size", get_viewport().get_visible_rect().size)

func _ready() -> void:
	layer = 10; root.theme = UI.theme; root.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(root)
	flakes.set_anchors_preset(Control.PRESET_FULL_RECT); flakes.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/flakes.gdshader"); flakes.material = sm; root.add_child(flakes); _flakes(); look_changed.connect(_flakes)
	var sh := TextureRect.new(); var gr := Gradient.new(); gr.colors = [Color(0.03, 0.03, 0.025, 0.90), Color(0.03, 0.03, 0.025, 0.0)]; var gt := GradientTexture2D.new(); gt.gradient = gr; sh.texture = gt; sh.set_anchors_preset(Control.PRESET_LEFT_WIDE); sh.offset_right = 760; sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sh.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(sh)
	_side()
	Net.lobby_changed.connect(_lobby_changed); Net.closed.connect(func(why): note = why; if name_now in ["net", "lobby"]: show_page("net"))

## The list on the left; built again when the language changes.
var side: Control
func _side() -> void:
	if side: side.queue_free()
	var v := VBoxContainer.new(); side = v; v.set_anchors_preset(Control.PRESET_CENTER_LEFT); v.offset_left = 100; v.offset_top = -260; v.add_theme_constant_override("separation", 12); root.add_child(v)
	v.add_child(UI.label("DUSTLINE", 84)); v.add_child(_gap(20)); v.add_child(UI.button("Battle", show_page.bind("solo"), 28)); v.add_child(UI.button("Network game", show_page.bind("net"), 28)); v.add_child(UI.button("Settings", show_page.bind("settings"), 28)); v.add_child(UI.button("Exit", ask_quit, 28))

func _gap(h: float) -> Control: var c := Control.new(); c.custom_minimum_size.y = h; return c
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		if sure: sure.queue_free(); sure = null
		elif page: _leave_page(); show_page("")
		else: ask_quit()
func _leave_page() -> void: if name_now == "lobby": Net.close()
func ask_quit() -> void:
	if sure: return
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.5); bg.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(bg); var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); bg.add_child(c); var p := PanelContainer.new(); c.add_child(p); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v); v.add_child(UI.label("Exit to Windows?", 34)); v.add_child(UI.button("Yes", func(): get_tree().quit())); v.add_child(UI.button("No", func(): sure.queue_free(); sure = null)); sure = bg

func show_page(n: String) -> void:
	if name_now == "lobby" and n != "lobby": Net.close()
	if name_now == "net" and n != "net": Net.search(false)
	if page: page.queue_free(); page = null
	name_now = n; if n == "": return
	if n == "settings": var s := SettingsUI.new(); page = _hold(s); s.closed.connect(show_page.bind("")); s.relang.connect(func(): _side(); show_page("settings")); return
	var p := PanelContainer.new(); var v := VBoxContainer.new(); v.custom_minimum_size = Vector2(980, 0); v.add_theme_constant_override("separation", 12); p.add_child(v); page = _hold(p)
	match n:
		"solo": _solo(v)
		"net": Net.search(true); _net(v)
		"lobby": _lobby(v)

func _hold(c: Control) -> Control:
	var h := CenterContainer.new(); h.set_anchors_preset(Control.PRESET_FULL_RECT); h.offset_left = 470; h.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(c); root.add_child(h); return h

func _row(v: Control, t: String) -> HBoxContainer: var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 6); var l := UI.label(t, 20, UI.DIM); l.custom_minimum_size.x = 128; h.add_child(l); v.add_child(h); return h
func _pick(h: Control, names: Array, at: int, f: Callable, wd := 118) -> void:
	for i in names.size(): var b := UI.button(names[i], f.bind(i), 19, wd); b.toggle_mode = true; b.set_pressed_no_signal(i == at); h.add_child(b)

const SE := ["spring", "summer", "autumn", "winter"]
const TI := ["morning", "day", "evening", "dusk", "night", "cycle"]
const TN := ["Morning", "Day", "Evening", "Dusk", "Night", "Changing"]
func _maps(v: Control, id: String, season: String, tod: String, f: Callable, people := 1) -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); v.add_child(h); var pic := TextureRect.new(); pic.texture = ImageTexture.create_from_image(Maps.preview(id, season)); pic.custom_minimum_size = Vector2(250, 250); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; h.add_child(pic)
	var starts: Array = Maps.all(Maps.def(id), "starts"); pic.draw.connect(func(): for s in starts: pic.draw_circle((s / Maps.def(id).half * 0.5 + Vector2(0.5, 0.5)) * 250.0, 6, Color.BLACK); pic.draw_circle((s / Maps.def(id).half * 0.5 + Vector2(0.5, 0.5)) * 250.0, 4.5, UI.GOLD))
	var r := VBoxContainer.new(); r.add_theme_constant_override("separation", 8); h.add_child(r); var g := GridContainer.new(); g.columns = 4; r.add_child(g)
	var gen := MapGen.is_gen(id); var zero := id.begins_with("zh_")            # three kinds: our maps, the original ones, invented ones
	for i in 3:
		var b := UI.button(["Dustline maps", "Original maps", "Map generator"][i], _map_kind.bind(i, f, people), 18, 200); b.toggle_mode = true; b.set_pressed_no_signal(i == (2 if gen else int(zero))); b.add_theme_color_override("font_color", UI.GOLD); g.add_child(b)
	if gen: _gen(r, id, f, people)
	else:                                                   # first how many armies, then the maps of that size
		var sizes := [2, 3, 4, 5, 6, 8] if zero else [2, 3, 4, 6, 8]; var now: int = Maps.def(id).players; g = GridContainer.new(); g.columns = 6; r.add_child(g)
		for n in sizes:
			var l2 := Maps.DEFS.keys().filter(func(q): return Maps.DEFS[q].players == n and q.begins_with("zh_") == zero); var b := UI.button(Lang.f("%d armies", n), f.bind("map", l2[0]), 17, 110); b.toggle_mode = true; b.set_pressed_no_signal(n == now); b.disabled = n < people; g.add_child(b)
		var g2 := GridContainer.new(); g2.columns = 5; r.add_child(g2)
		for k in Maps.DEFS: if Maps.DEFS[k].players == now and k.begins_with("zh_") == zero: var b := UI.button(Maps.DEFS[k].name, f.bind("map", k), 17, 136); b.toggle_mode = true; b.set_pressed_no_signal(k == id); g2.add_child(b)
	if not gen: r.add_child(UI.label(Maps.def(id).about, 18, UI.DIM))
	_pick(_row(r, "Season"), ["Spring", "Summer", "Autumn", "Winter"], SE.find(season), func(i): f.call("season", SE[i])); _pick(_row(r, "Time"), TN, TI.find(tod), func(i): f.call("time", TI[i]), 104)
	var l := UI.label(Lang.t(Seasons.RULES[season].text) + ("  " + Lang.t("Night: units see less far. Lamps are on near your own buildings and off everywhere else.") if tod == "night" else ""), 17, UI.GOLD); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(690, 48); r.add_child(l)

func _map_kind(i: int, f: Callable, people: int) -> void:
	if i == 2: f.call("map", MapGen.change(MapGen.FIRST, 6, randi() % 100000) if people < 3 else MapGen.name_of([2, 1, 1, 1, 1, 1, randi() % 100000]))
	elif i == 1: f.call("map", "zh_tournament_desert" if people < 3 else ("zh_golden_oasis" if people < 5 else "zh_whiteout"))
	else: f.call("map", "river" if people < 3 else ("cross" if people < 5 else "front"))

## Choices for an invented map. Every choice gives a new sketch at once.
func _gen(r: Control, id: String, f: Callable, people: int) -> void:
	var o := MapGen.parts(id); var k := MapGen.OPT.keys()
	for i in 6:
		var h := _row(r, MapGen.ROW[k[i]]); _pick(h, MapGen.OPT[k[i]], o[i], func(v): f.call("map", MapGen.change(id, i, v)), 118)
		if i == 0: for b in h.get_children(): if b is Button and int(b.text) < people: b.disabled = true
	var z := _row(r, "Number"); var e := LineEdit.new(); e.text = str(o[6]); e.max_length = 5; e.custom_minimum_size = Vector2(118, 38); e.text_submitted.connect(func(t): f.call("map", MapGen.change(id, 6, clampi(int(t), 0, 99999)))); z.add_child(e)
	z.add_child(UI.button("Another map", func(): f.call("map", MapGen.change(id, 6, randi() % 100000)), 18, 180))

func _solo(v: Control) -> void:
	v.add_child(UI.label("Battle", 34)); _maps(v, Cfg.v.map, Cfg.v.season, Cfg.v.time, func(k, x): Cfg.put(k, x); show_page("solo"); look_changed.emit())
	var n: int = Maps.def(Cfg.v.map).players - 1; enemies = clampi(enemies, 1, n)
	_pick(_row(v, "Opponents"), range(1, n + 1).map(func(i): return str(i)), enemies - 1, func(i): enemies = i + 1; show_page("solo"), 60)
	_army_row(v, "Your army", Cfg.v.army, func(a): Cfg.put("army", a); show_page("solo"))
	_army_row(v, "Enemies", Cfg.v.foe, func(a): Cfg.put("foe", a); show_page("solo"), true)
	if n > 1: _pick(_row(v, "Teams"), ["Everyone alone", "Two teams"], int(teams), func(i): teams = i == 1; show_page("solo"), 180)
	_pick(_row(v, "Strength"), ["Easy", "Normal", "Hard", "Brutal"], Cfg.v.difficulty, func(i): Cfg.put("difficulty", i); show_page("solo")); v.add_child(UI.button("Start", func(): battle.emit(solo_cfg()), 28))

## Country first, then one of its doctrines. Used for the battle page.
func _army_row(v: Control, t: String, at: String, f: Callable, any := false) -> void:
	var h := _row(v, t); var c := "" if at == "any" else Army.country(at); var small := OptionButton.new(); small.focus_mode = Control.FOCUS_NONE; small.custom_minimum_size = Vector2(300, 38)
	var names := Army.COUNTRIES.keys().map(func(k): return Army.COUNTRIES[k].name); if any: names.push_front("Surprise me")
	_pick(h, names, 0 if c == "" else Army.COUNTRIES.keys().find(c) + int(any), func(i): f.call("any" if any and i == 0 else Army.COUNTRIES.keys()[i - int(any)]), 132)
	if c == "": return
	var l := Army.list().filter(func(a): return Army.ARMIES[a].of == c)
	for i in l.size(): small.add_item(Lang.t("Regular army" if i == 0 else Army.ARMIES[l[i]].name.get_slice("  ", 1)))
	small.select(l.find(at)); small.item_selected.connect(func(i): f.call(l[i])); h.add_child(small)
	if not any: var d := UI.label(Lang.t(Army.COUNTRIES[c].about if at == c else Army.ARMIES[at].about), 17, UI.GOLD); d.custom_minimum_size.x = 940; d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(d)

func _lobby_army(q: int, mine: bool, s: Dictionary) -> void:
	var a: String = Army.list()[q]
	if mine: Cfg.put("army", a); Net.edit("army", a)
	else: _ai_edit(s, "army", a)

func solo_cfg() -> Dictionary:
	var c := World.duel(Cfg.v.map, Cfg.v.season, Cfg.v.time, Cfg.v.difficulty); var l: Array = c.players
	for i in l.size(): l[i].on = i <= enemies; l[i].ai = i > 0; l[i].army = Cfg.v.army if i == 0 else (Cfg.v.foe if Cfg.v.foe != "any" else Army.list().pick_random()); if teams and enemies > 1: l[i].side = i % 2
	return c

func _net(v: Control) -> void:
	v.add_child(UI.label("Network game", 34)); v.add_child(UI.label("For PCs and laptops on the same network. One person hosts, the others join.", 19, UI.DIM))
	if note != "": v.add_child(UI.label(note, 19, UI.RED)); note = ""
	var h := _row(v, "Your name"); var e := LineEdit.new(); e.text = Cfg.v.name; e.placeholder_text = Lang.t("Player"); e.max_length = 18; e.custom_minimum_size = Vector2(280, 40); e.text_changed.connect(func(t): Cfg.v.name = t); h.add_child(e)
	v.add_child(UI.button("Host a game", _host, 26)); v.add_child(UI.label("Games found", 20, UI.DIM)); var box := VBoxContainer.new(); box.name = "found"; box.custom_minimum_size.y = 130; v.add_child(box); _found(box)
	var j := _row(v, "Or address"); var ip := LineEdit.new(); ip.text = Cfg.v.ip; ip.placeholder_text = "192.168.1.20"; ip.custom_minimum_size = Vector2(280, 40); j.add_child(ip); j.add_child(UI.button("Join", func(): Cfg.put("ip", ip.text); _join(ip.text), 20, 120))

func _found(box: Control) -> void:
	for c in box.get_children(): c.queue_free()
	if Net.find.is_empty(): box.add_child(UI.label("Searching...", 19, UI.DIM))
	for ip in Net.find: var g: Dictionary = Net.find[ip]; var b := UI.button("%s     %s     %d of %d players" % [g.name, Maps.def(g.map).name, g.now, g.max], _join.bind(ip), 20, 700); b.disabled = g.now >= g.max; box.add_child(b)

func _host() -> void:
	if not Cfg.quiet: Cfg.save()
	if Net.open(Cfg.v.map, Cfg.v.season, Cfg.v.time): show_page("lobby")
	else: note = "Could not open a game. Another program is using port %d" % Net.PORT; show_page("net")
func _join(ip: String) -> void:
	if ip.strip_edges() == "": return
	if Net.join(ip): note = "Connecting to %s..." % ip; show_page("net")
func _lobby_changed() -> void:
	if Net.on and not Net.lobby.is_empty(): show_page("lobby")
	elif name_now == "net" and page:
		var b := page.find_child("found", true, false)
		if b: _found(b)

func _lobby(v: Control) -> void:
	var lb := Net.lobby; if lb.is_empty(): return
	v.add_child(UI.label("%s's game" % lb.slots[0].name, 34)); var people: int = lb.slots.filter(func(s): return s.kind == "human").size()
	if Net.host: _maps(v, lb.map, lb.season, lb.time, _lobby_opt, people)
	else: v.add_child(UI.label("%s,  %s,  %s" % [Lang.t(Maps.def(lb.map).name), Lang.t(lb.season), Lang.t(TN[TI.find(lb.time)].to_lower())], 22)); v.add_child(UI.label(Seasons.RULES[lb.season].text, 17, UI.GOLD))
	for i in lb.slots.size():
		var s: Dictionary = lb.slots[i]; var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h); var mine: bool = i == Net.slot; var ed: bool = mine or (Net.host and s.kind == "ai")
		if Net.host and s.kind != "human": var b := UI.button({"open": "Open", "ai": "Computer", "closed": "Closed"}[s.kind], func(): s.kind = {"open": "ai", "ai": "closed", "closed": "open"}[s.kind]; Net.push(), 18, 260); h.add_child(b)
		else: var l := UI.label({"human": s.name, "open": "Open", "ai": "Computer", "closed": "Closed"}[s.kind], 20, UI.INK if s.kind == "human" else UI.DIM); l.custom_minimum_size.x = 260; h.add_child(l)
		if s.kind in ["open", "closed"]: continue
		var c := UI.button(World.COLOR_NAMES[s.color], func(): _next_color(i), 18, 120); c.add_theme_color_override("font_color", World.PALETTE[s.color].lightened(0.45)); c.add_theme_color_override("font_disabled_color", World.PALETTE[s.color].lightened(0.45)); c.disabled = not ed; h.add_child(c)
		var ar := OptionButton.new(); ar.focus_mode = Control.FOCUS_NONE; ar.custom_minimum_size = Vector2(300, 36); ar.clip_text = true; ar.disabled = not ed; h.add_child(ar)
		for a in Army.list(): ar.add_item(Army.ARMIES[a].name)
		ar.select(maxi(0, Army.list().find(s.get("army", "uz")))); ar.item_selected.connect(_lobby_army.bind(mine, s))
		var t := UI.button("Team %d" % (s.side + 1), func(): Net.edit("side", (s.side + 1) % lb.slots.size()) if mine else _ai_edit(s, "side", (s.side + 1) % lb.slots.size()), 18, 110); t.disabled = not ed; h.add_child(t)
		if s.kind == "ai": var d := UI.button(["Easy", "Normal", "Hard", "Brutal"][s.diff], func(): _ai_edit(s, "diff", (s.diff + 1) % 4), 18, 110); d.disabled = not Net.host; h.add_child(d)
		elif i > 0: h.add_child(UI.label("Ready" if s.ready else "Not ready", 19, UI.GREEN if s.ready else UI.DIM))
	if Net.host:
		var why := Net.can_start(); var b := UI.button("Start" if why == "" else why, Net.begin, 26, 460); b.disabled = why != ""; v.add_child(b); var ips := []
		for a in IP.get_local_addresses(): if a.begins_with("192.168.") or a.begins_with("10.") or (a.begins_with("172.") and int(a.get_slice(".", 1)) in range(16, 32)): ips.append(a)
		v.add_child(UI.label("If a friend does not see this game, they can type: %s" % ",  ".join(ips), 17, UI.DIM))
	else: var r: bool = lb.slots[Net.slot].ready; v.add_child(UI.button("Not ready" if r else "Ready", func(): Net.edit("ready", not r), 26))
	v.add_child(UI.button("Leave", func(): Net.close(); show_page("net"), 20, 180))

func _lobby_opt(k: String, x: String) -> void:
	if k == "map": Net.set_map(x)
	else: Net.lobby[k] = x; Net.push()
func _ai_edit(s: Dictionary, k: String, x: Variant) -> void: s[k] = x; Net.push()
func _next_color(i: int) -> void:
	var l: Array = Net.lobby.slots; var c: int = l[i].color
	for k in 8:
		c = (c + 1) % 8
		if not l.any(func(q): return q != l[i] and q.kind in ["human", "ai"] and q.color == c): break
	if i == Net.slot: Net.edit("color", c)
	else: _ai_edit(l[i], "color", c)
