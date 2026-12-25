class_name HUD
extends CanvasLayer
## Everything on top of the battlefield during play.
var g: Play
var w: World
var root := Control.new()
var over := Control.new()
var money := UI.label("", 30, UI.INK, true)
var power := UI.label("", 20)
var rank := UI.label("", 20)
var info := UI.label("", 17, UI.DIM)
var bar := PanelContainer.new()
var name_l := UI.label("", 25)
var desc_l := UI.label("", 17, UI.DIM)
var portrait := TextureRect.new()
var chips := HBoxContainer.new()
var grid := GridContainer.new()
var qbox := HBoxContainer.new()
var prog := ProgressBar.new()
var log_box := VBoxContainer.new()
var pw_box := VBoxContainer.new()
var tips := VBoxContainer.new()
var who := VBoxContainer.new()
var map := Control.new()
var map_tex: ImageTexture
var sig := ""
var hint := UI.label("", 22, UI.GOLD)
var t := 0.0
var feed := ColorRect.new()
var osd := UI.label("", 34, Color.WHITE, true)
var osd_mid := UI.label("", 34, Color.WHITE, true)
var osd_low := UI.label("", 34, Color.WHITE, true)
var cross := Control.new()
var btns := []
var shown_money := 0.0
var still := UI.label("PAUSED     You can still look and give orders     P goes on", 24, UI.GOLD, true)
var pause_b: Button
const TIPS := [["generator", "Select a digger (yellow) and build a Generator"], ["depot", "Build a Supply depot close to the crates"], ["barracks", "Build a Barracks and train a Rifle team"], ["town", "Send riflemen to a flag to take the town"], ["factory", "Build a Vehicle factory"], ["win", "Destroy every enemy building"]]

func setup(play: Play) -> void:
	g = play; w = g.w; layer = 5; process_mode = PROCESS_MODE_ALWAYS
	feed.material = ShaderMaterial.new(); feed.material.shader = load("res://shaders/feed.gdshader"); feed.set_anchors_preset(Control.PRESET_FULL_RECT); feed.mouse_filter = Control.MOUSE_FILTER_IGNORE; feed.visible = false; add_child(feed)
	root.theme = UI.theme; root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	over.set_anchors_preset(Control.PRESET_FULL_RECT); over.mouse_filter = Control.MOUSE_FILTER_IGNORE; over.draw.connect(_overlay); root.add_child(over)
	for l in [osd, osd_mid, osd_low]:                  # white letters with a black edge, like a flight controller draws them
		l.theme = UI.theme; l.set_anchors_preset(Control.PRESET_FULL_RECT); l.offset_left = 110; l.offset_right = -110; l.offset_top = 70; l.offset_bottom = -60; l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9)); l.add_theme_constant_override("outline_size", 7); l.visible = false; add_child(l)
	osd_mid.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; osd_low.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; osd_low.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	cross.set_anchors_preset(Control.PRESET_CENTER); cross.mouse_filter = Control.MOUSE_FILTER_IGNORE; cross.draw.connect(_horizon); cross.visible = false; add_child(cross)
	var top := PanelContainer.new(); top.position = Vector2(16, 14); var tv := VBoxContainer.new(); tv.add_theme_constant_override("separation", 0); top.add_child(tv); var th := HBoxContainer.new(); th.add_theme_constant_override("separation", 26)
	for l in [money, power, rank]: l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; th.add_child(l)
	if not w.net_on: pause_b = UI.button("Pause", func(): g.hold(not g.holding), 16, 92); pause_b.tooltip_text = "P: stop the battle, look around and give orders"; th.add_child(pause_b)
	still.set_anchors_preset(Control.PRESET_CENTER_TOP); still.offset_left = -500; still.offset_right = 500; still.offset_top = 190; still.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; still.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9)); still.add_theme_constant_override("shadow_outline_size", 3); still.visible = false; root.add_child(still)
	tv.add_child(th); tv.add_child(info); root.add_child(top)
	tips.position = Vector2(24, 116); tips.add_theme_constant_override("separation", 2); root.add_child(tips)
	who.position = Vector2(24, 176); who.add_theme_constant_override("separation", 0); root.add_child(who)
	log_box.set_anchors_preset(Control.PRESET_CENTER_TOP); log_box.offset_left = -400; log_box.offset_right = 400; log_box.offset_top = 18; root.add_child(log_box)
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); hint.offset_left = -500; hint.offset_right = 500; hint.offset_top = -300; hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; root.add_child(hint)
	pw_box.set_anchors_preset(Control.PRESET_TOP_RIGHT); pw_box.offset_left = -316; pw_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN; pw_box.offset_right = -16; pw_box.offset_top = 14; pw_box.add_theme_constant_override("separation", 6); root.add_child(pw_box)
	# minimap
	map.custom_minimum_size = Vector2(236, 236); map.draw.connect(_draw_map); map.gui_input.connect(_map_input); map.clip_contents = true
	var mp := PanelContainer.new(); mp.add_theme_stylebox_override("panel", UI.box(Color(0.045, 0.045, 0.04, 0.85), Color(1, 1, 1, 0.1), 6, 6)); mp.add_child(map); mp.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); mp.offset_top = -264; mp.offset_left = 16; mp.offset_bottom = -16; root.add_child(mp); _map_image()
	# command bar
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); bar.add_child(h); portrait.custom_minimum_size = Vector2(150, 120); portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; h.add_child(portrait)
	var v := VBoxContainer.new(); v.custom_minimum_size = Vector2(330, 0); v.add_child(name_l); v.add_child(desc_l); chips.add_theme_constant_override("separation", 4); v.add_child(chips); prog.show_percentage = false; prog.custom_minimum_size = Vector2(300, 7); prog.max_value = 1.0
	prog.add_theme_stylebox_override("background", UI.box(Color(0, 0, 0, 0.5), Color(1, 1, 1, 0.1), 3, 0)); prog.add_theme_stylebox_override("fill", UI.box(UI.GOLD, UI.GOLD, 3, 0)); v.add_child(prog); v.add_child(qbox); h.add_child(v)
	grid.columns = 7; grid.add_theme_constant_override("h_separation", 6); grid.add_theme_constant_override("v_separation", 6); h.add_child(grid)
	bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); bar.grow_vertical = Control.GROW_DIRECTION_BEGIN; bar.offset_left = 286; bar.offset_bottom = -16; bar.offset_top = -16; root.add_child(bar); bar.visible = false
	w.message.connect(_say); Cfg.changed.connect(func(): sig = "")

func osd_show(on: bool) -> void:
	for x in [osd, osd_mid, osd_low, cross]: x.visible = on

func _horizon() -> void:
	for pass_n in 2:
		var c := Color(0, 0, 0, 0.8) if pass_n == 0 else Color(1, 1, 1, 0.95); var t2 := 6.0 if pass_n == 0 else 2.5
		for s in [-1.0, 1.0]:
			cross.draw_line(Vector2(s * 14, 0), Vector2(s * 34, 0), c, t2); cross.draw_line(Vector2(s * 34, 0), Vector2(s * 34, 8), c, t2)
			for i in 3: cross.draw_line(Vector2(s * (120 + i * 34), 0), Vector2(s * (142 + i * 34), 0), c, t2)
		cross.draw_circle(Vector2.ZERO, t2 * 0.8, c)

func _say(s: String, at: Vector2, alert: bool) -> void:
	if at != Vector2.INF: w.last_alert = at
	var l := UI.label(s, 21, UI.RED if alert else UI.INK); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9)); l.add_theme_constant_override("shadow_offset_y", 1); l.add_theme_constant_override("shadow_outline_size", 3); log_box.add_child(l)
	if log_box.get_child_count() > 5: log_box.get_child(0).free()
	var tw := l.create_tween(); tw.tween_interval(5.5); tw.tween_property(l, "modulate:a", 0.0, 0.8); tw.tween_callback(l.queue_free)

func _map_image() -> void: map_tex = ImageTexture.create_from_image(Maps.preview(w.land.id, w.land.season))

func _draw_map() -> void:
	var s := map.size; map.draw_texture_rect(map_tex, Rect2(Vector2.ZERO, s), false); var hf := Terrain.HALF; var k := s.x / (2.0 * hf); var f := func(p: Vector2) -> Vector2: return (p + Vector2(hf, hf)) * k
	map.draw_texture_rect(w.land.ftex, Rect2(Vector2.ZERO, s), false, Color(1, 1, 1, 0.0))
	for d in w.dumps: if d.left > 0: map.draw_rect(Rect2(f.call(d.p) - Vector2(2.5, 2.5), Vector2(5, 5)), UI.GOLD)
	for tn in w.towns: map.draw_circle(f.call(tn.p), 6, Color.BLACK); map.draw_circle(f.call(tn.p), 4.5, w.colors[tn.owner].lightened(0.35))
	for c in w.crates: map.draw_circle(f.call(c.p), 3, Color.WHITE)
	for e in w.ents:
		if not e.visible or e.team > 7: continue
		var c := w.colors[e.team].lightened(0.25) if not e.sel else Color.WHITE; var p: Vector2 = f.call(e.p2)
		if e.is_b: map.draw_rect(Rect2(p - Vector2(4, 4), Vector2(8, 8)), c)
		else: map.draw_rect(Rect2(p - Vector2(1.6, 1.6), Vector2(3.2, 3.2)), c)
	if not g.flying:
		var pts := PackedVector2Array(); var vs := g.cam.get_viewport().get_visible_rect().size
		for c in [Vector2.ZERO, Vector2(vs.x, 0), vs, Vector2(0, vs.y), Vector2.ZERO]: var q := g.cam.on_ground(c); pts.append(f.call(Vector2(q.x, q.z)))
		map.draw_polyline(pts, Color(1, 1, 1, 0.75), 1.2)
	if w.time - w.last_alarm < 4.0 and fmod(w.time, 0.5) < 0.3: map.draw_arc(f.call(w.last_alert), 10, 0, TAU, 20, UI.RED, 2)

func _map_input(e: InputEvent) -> void:
	if e is InputEventMouse:
		var p: Vector2 = e.position / map.size * 2.0 * Terrain.HALF - Vector2(Terrain.HALF, Terrain.HALF)
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventMouseMotion and e.button_mask & 1):
			if g.aim != "" and e is InputEventMouseButton: g.click_ground(p)
			else: g.cam.at = p; g.cam.hold_on = false
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT: g.order_at(p, null)

func _process(dt: float) -> void:
	if w == null or not is_instance_valid(w): return
	over.queue_redraw(); map.queue_redraw(); t -= dt; var p := g.me()
	shown_money = lerpf(shown_money, p.money, 1.0 - exp(-dt * 10.0)); money.text = "$ %d" % int(round(shown_money))
	power.text = "Power  %d / %d" % [p.used, p.made]; power.add_theme_color_override("font_color", UI.RED if p.used > p.made else UI.INK)
	rank.text = "Rank %d%s" % [p.rank + 1, "   %d point%s to spend" % [p.points, "" if p.points == 1 else "s"] if p.points > 0 else ""]; rank.add_theme_color_override("font_color", UI.GOLD if p.points > 0 else UI.DIM)
	info.visible = Cfg.on("mod_info"); still.visible = g.holding and not g.paused; if pause_b: pause_b.text = "Go on" if g.holding else "Pause"
	if t > 0.0: return
	t = 0.15
	if info.visible:
		var n := 0
		n = p.units
		info.text = "%02d:%02d    %d fps    %d units    +$%d a minute    %d destroyed, %d lost" % [int(w.time) / 60, int(w.time) % 60, Engine.get_frames_per_second(), n, p.per_min(), p.killed, p.lost]
	_powers(p); _tips(); _selection(); _roster()

## Who is in this battle, shown when there are more than two sides or real people.
func _roster() -> void:
	var l := w.players.filter(func(q): return q.on)
	if l.size() < 3 and not w.net_on: return
	if who.get_child_count() == 0: for q in l: who.add_child(UI.label("", 17))
	for i in mini(l.size(), who.get_child_count()):
		var q: P = l[i]; var t2: Label = who.get_child(i); t2.text = "%s%s" % [q.name, "  defeated" if q.out else ("  ally" if q.id != w.me and not w.foe(q.id, w.me) else "")]
		t2.add_theme_color_override("font_color", w.colors[q.id].lightened(0.45) if not q.out else UI.DIM); t2.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8)); t2.add_theme_constant_override("shadow_outline_size", 2)

func _tips() -> void:
	if tips.get_child_count() == 0:
		for x in TIPS: tips.add_child(UI.label("", 18))
	var first := true
	for i in TIPS.size():
		var k: String = TIPS[i][0]; var done: bool = w.towns.any(func(q): return q.owner == w.me) if k == "town" else (w.over if k == "win" else w.has(w.me, k)); var l: Label = tips.get_child(i)
		l.visible = not done and (first or k == "win"); l.text = ("Next:  " if first and k != "win" else "Goal:  ") + TIPS[i][1]; l.add_theme_color_override("font_color", UI.GOLD if first else UI.DIM); l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8)); l.add_theme_constant_override("shadow_outline_size", 2)
		if not done: first = false

func _powers(p: P) -> void:
	if pw_box.get_child_count() == 0:
		for k in Data.POWERS:
			var b := UI.button("", func(): g.power(k), 18, 220); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.tooltip_text = Data.POWERS[k].desc; b.set_meta("k", k); pw_box.add_child(b)
	for b in pw_box.get_children():
		var k: String = b.get_meta("k"); var d: Dictionary = Data.POWERS[k]; var own := p.powers.has(k); var key: String = "[%s]  " % d.key if Cfg.on("mod_hotkeys") else ""
		b.visible = own or p.points >= d.cost; b.disabled = own and p.powers[k] > 0.0
		b.text = key + d.name + ("" if own and p.powers[k] <= 0.0 else ("   %ds" % int(p.powers[k]) if own else "   unlock (%d)" % d.cost))

func _selection() -> void:
	var s := g.sel; var k := "" if s.is_empty() else ("%s%d" % [s[0].kind, s.size()]); var b: Building = s[0] if s.size() == 1 and s[0] is Building else null
	for e in s: k += e.kind[0]
	if b: k += "%s%s%d" % [b.queue, b.done, b.id]
	if k + str(Cfg.v.mod_compact) != sig: sig = k + str(Cfg.v.mod_compact); _rebuild(b)
	if s.is_empty(): return
	var e := s[0]
	if s.size() == 1 or b: desc_l.text = "%d / %d health%s" % [ceil(e.hp), e.maxhp, "    " + Data.VET[e.level].name if e.level > 0 else ""]
	if b:
		prog.visible = not b.done or not b.queue.is_empty(); prog.value = b.prog if not b.done else (b.qt / Data.UNITS[b.queue[0]].time if not b.queue.is_empty() else 0.0)
		if not b.done: desc_l.text = "Under construction  %d %%" % int(b.prog * 100)
	else: prog.visible = false
	var pl := g.me()
	for x in btns: if is_instance_valid(x[0]): x[0].disabled = not x[1].call(pl)

func _rebuild(b: Building) -> void:
	for c in grid.get_children() + chips.get_children() + qbox.get_children(): c.queue_free()
	btns.clear(); bar.visible = not g.sel.is_empty()
	if g.sel.is_empty(): return
	var small := Cfg.on("mod_compact"); var e := g.sel[0]; portrait.texture = Icons.tex.get(e.kind); portrait.custom_minimum_size = Vector2(96, 76) if small else Vector2(150, 120); grid.columns = 9 if small else 7
	var kinds := {}
	for x in g.sel: kinds[x.kind] = kinds.get(x.kind, 0) + 1
	name_l.text = e.data.name if kinds.size() == 1 else "%d units" % g.sel.size()
	if e.kind == "rifle" or e.kind == "rpg": if kinds.size() == 1: name_l.text += "  x%d" % g.sel.size()
	if g.sel.size() > 1: desc_l.text = e.data.get("desc", "") if kinds.size() == 1 else ""
	if kinds.size() > 1:
		for k in kinds: var h := VBoxContainer.new(); var i := TextureRect.new(); i.texture = Icons.tex.get(k); i.custom_minimum_size = Vector2(48, 38); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; h.add_child(i); h.add_child(UI.label(str(kinds[k]), 16, UI.DIM)); chips.add_child(h)
	if e.team != w.me: return
	if b:
		if b.done:
			for k in Data.UNITS: if Data.UNITS[k].from == b.kind: var d: Dictionary = Data.UNITS[k]; _cmd(k, d.name, d.cost, d.key, d.desc + ("\nNeeds: " + Data.BUILDINGS[d.needs].name if d.has("needs") else ""), g.train.bind(k), func(p): return p.money >= d.cost and (not d.has("needs") or w.has(w.me, d.needs)) and b.queue.size() < 8)
			for i in b.queue.size(): var q := Button.new(); q.icon = Icons.tex.get(b.queue[i]); q.expand_icon = true; q.custom_minimum_size = Vector2(46, 40); q.tooltip_text = "Click to cancel and get the money back"; q.focus_mode = Control.FOCUS_NONE; q.pressed.connect(func(): g.untrain(b, i)); qbox.add_child(q)
		_cmd("", "Sell" if b.done else "Cancel", 0, "Del", "Get part of the cost back", g.sell, func(_p): return true)
	elif kinds.has("digger") and kinds.size() == 1:
		for k in Data.BUILDINGS:
			if k == "yard" and not w.land.has_sea: continue
			var d: Dictionary = Data.BUILDINGS[k]; _cmd(k, d.name, d.cost, d.key, d.desc + "\nPower %+d" % d.power + ("\nNeeds: " + Data.BUILDINGS[d.needs].name if d.has("needs") else ""), g.start_place.bind(k), func(p): return p.money >= d.cost and (not d.has("needs") or w.has(w.me, d.needs)))
	else:
		_cmd("", "Attack move", 0, "A", "Fight everything on the way", func(): g.aim = "amove", func(_p): return true); _cmd("", "Stop", 0, "S", "Stop and hold here", g.stop, func(_p): return true)
		if g.sel.any(func(x): return x is Unit and x.can_reverse()): _cmd("", "Reverse", 0, "R", "Drive backwards with the front armour to the enemy", g.reverse, func(_p): return true)
		if g.sel.any(func(x): return x is Unit and x.has_smoke()): _cmd("", "Smoke", 0, "E", "Smoke blocks sight: guns and rockets lose their target.\nPress E, then click. Press E twice to cover the units.\nReady again after %d seconds" % int(Data.SMOKE.reload), g.smoke, func(_p): return g.smoke_ready())
		if kinds.has("droneop"):
			_cmd("drone", "Fly FPV", 0, "F", "Fly the drone yourself. Ready every %d seconds" % int(Data.DRONE.reload), g.fly, func(_p): return g.ready_op() != null)
			_cmd("", "Auto: on" if g.sel.any(func(x): return x.kind == "droneop" and x.auto_drone) else "Auto: off", 0, "D", "Operators launch drones by themselves", g.toggle_auto, func(_p): return true)

func _cmd(ic: String, n: String, cost: int, key: String, tip: String, f: Callable, can: Callable) -> void:
	var small := Cfg.on("mod_compact"); var b := Button.new(); b.custom_minimum_size = Vector2(84, 62) if small else Vector2(118, 92); b.focus_mode = Control.FOCUS_NONE; b.tooltip_text = n + ("   $%d" % cost if cost > 0 else "") + "\n" + tip; b.pressed.connect(func(): w.snd("click", Vector2.INF); f.call()); b.clip_contents = true
	if ic != "": var i := TextureRect.new(); i.texture = Icons.tex.get(ic); i.set_anchors_preset(Control.PRESET_FULL_RECT); i.offset_bottom = -24 if not small else -8; i.offset_top = 3; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(i)
	var l := UI.label(n, 13 if small else 15); l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE if ic != "" else Control.PRESET_FULL_RECT); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM if ic != "" else VERTICAL_ALIGNMENT_CENTER; l.offset_bottom = -4; l.grow_vertical = Control.GROW_DIRECTION_BEGIN
	if small and ic != "": l.text = ""
	b.add_child(l)
	if Cfg.on("mod_hotkeys"): var q := UI.label(key, 15, UI.GOLD, true); q.position = Vector2(7, 3); b.add_child(q)
	if cost > 0: var c := UI.label(str(cost), 14, UI.DIM); c.set_anchors_preset(Control.PRESET_TOP_RIGHT); c.offset_left = -50; c.offset_right = -6; c.offset_top = 3; c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; b.add_child(c)
	b.disabled = not can.call(g.me()); grid.add_child(b); btns.append([b, can])

func _overlay() -> void:
	if g.flying: return
	var cam := g.cam; var vs := over.size
	for e in w.ents:
		if not e.visible or (e.civ_like() and e.hp >= e.maxhp) or e.armor == "drone": continue
		if not (e.sel or e == g.hover or (e.hp < e.maxhp * 0.98 and cam.dist < 130.0 and e.team < 8)): continue
		var p3 := e.position + Vector3(0, (e.height_top() if e is Building else (2.3 if e.armor == "infantry" else 3.6)), 0)
		if cam.is_position_behind(p3): continue
		var p := cam.unproject_position(p3); if p.x < 0 or p.y < 0 or p.x > vs.x or p.y > vs.y: continue
		var wd := clampf(e.r * 2.0 / cam.dist * vs.y * 1.4, 18.0, 130.0); var f := clampf(e.hp / e.maxhp, 0, 1); var c := UI.GREEN if f > 0.6 else (UI.GOLD if f > 0.3 else UI.RED)
		if w.foe(e.team, w.me): c = Color(0.95, 0.35, 0.28)
		over.draw_rect(Rect2(p.x - wd * 0.5 - 1, p.y - 1, wd + 2, 5), Color(0, 0, 0, 0.65)); over.draw_rect(Rect2(p.x - wd * 0.5, p.y, wd * f, 3), c)
		for i in e.level: over.draw_colored_polygon(PackedVector2Array([p + Vector2(-wd * 0.5 + i * 9, -4), p + Vector2(-wd * 0.5 + 4 + i * 9, -10), p + Vector2(-wd * 0.5 + 8 + i * 9, -4)]), UI.GOLD)
		if e.sel and e.kind == "truck" and e.load_n > 0: for i in e.load_n: over.draw_rect(Rect2(p.x - wd * 0.5 + i * 7, p.y + 6, 5, 5), UI.GOLD)
	for tn in w.towns:
		if tn.prog > 0.01: var p := cam.unproject_position(w.land.pos3(tn.p) + Vector3(0, 11, 0)); over.draw_arc(p, 20, -PI / 2, -PI / 2 + TAU * tn.prog, 32, w.colors[tn.by].lightened(0.4), 5)
	if Cfg.on("mod_ranges"):
		var n := 0
		for e in g.sel:
			var rg: float = e.weap.get("range", 0.0) if e.kind != "droneop" else e.drone_range()
			if rg <= 0.0 or (e is Unit and e.inf and n > 0 and e.kind != "droneop"): continue
			n += 1; if n > 5: break
			_circle(e.p2, rg, Color(1, 1, 1, 0.28)); if e.weap.has("min"): _circle(e.p2, e.weap.min, Color(1, 0.4, 0.3, 0.3))
	if g.sel.size() == 1 and g.sel[0] is Building:
		var b: Building = g.sel[0]; _rect(b.p2, b.data.size + Vector2(1, 1), b.rotation.y, Color(0.75, 0.95, 1.0, 0.9))
		if b.rally != Vector2.INF: var a := cam.unproject_position(b.position); var c := cam.unproject_position(w.land.pos3(b.rally)); over.draw_dashed_line(a, c, Color(1, 1, 1, 0.5), 1.5, 8); over.draw_circle(c, 5, UI.GREEN)
	for m in g.marks: _circle(m[0], 0.6 + m[1] * 2.6, Color(m[2], m[1] * 2.0))
	if g.drag: var r := Rect2(g.d0, g.d1 - g.d0).abs(); over.draw_rect(r, Color(0.7, 0.9, 1.0, 0.10)); over.draw_rect(r, Color(0.8, 0.95, 1.0, 0.8), false, 1.2)
	if g.holding:                                           # where everyone is going, while there is time to look
		for e in g.sel:
			if not e is Unit or e.team != w.me or (e.arrived and e.order == "idle"): continue
			var to: Vector2 = e.job if e.order == "amove" and e.job is Vector2 else e.dest; var a3 := e.position; var b3 := w.land.pos3(to)
			if cam.is_position_behind(a3) or cam.is_position_behind(b3): continue
			var c := Color(1.0, 0.45, 0.35, 0.75) if e.order in ["amove", "attack"] else (Color(1.0, 0.82, 0.4, 0.75) if e.back else Color(0.55, 1.0, 0.6, 0.75))
			over.draw_dashed_line(cam.unproject_position(a3), cam.unproject_position(b3), c, 1.6, 9); over.draw_circle(cam.unproject_position(b3), 3.5, c)
			if e.face != INF: _arrow(to, e.face, 5.0, c)
	var ty := g.turn_yaw(); if ty != INF: _arrow(g.turn_p, ty, maxf(8.0, g.turn_p.distance_to(g.mouse_ground())), UI.GREEN if not g.turn_attack else UI.RED)
	if g.aim == "smoke": _circle(g.mouse_ground(), Data.SMOKE.r, Color(1, 1, 1, 0.8))
	if g.aim != "" and g.aim != "amove" and Data.POWERS.has(g.aim): _circle(g.mouse_ground(), 9.0 if g.aim == "drop" else (26.0 if g.aim == "strike" else 32.0), UI.GOLD)

## An arrow lying on the ground.
func _arrow(at: Vector2, yaw: float, ln: float, col: Color) -> void:
	var f := Vector2(-sin(yaw), -cos(yaw)); var s := f.orthogonal(); var tip := at + f * ln; var hd := minf(ln * 0.35, 4.0); var pts := []
	for q in [at, tip, tip - f * hd + s * hd * 0.6, tip - f * hd - s * hd * 0.6]:
		var p := w.land.pos3(q) + Vector3(0, 0.3, 0); if g.cam.is_position_behind(p): return
		pts.append(g.cam.unproject_position(p))
	over.draw_line(pts[0], pts[1], col, 3.0, true); over.draw_line(pts[1], pts[2], col, 3.0, true); over.draw_line(pts[1], pts[3], col, 3.0, true)

func _circle(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array(); var n := 56
	for i in n + 1:
		var q := c + Vector2(cos(TAU * i / n), sin(TAU * i / n)) * r; var p := w.land.pos3(q); p.y += 0.2
		if g.cam.is_position_behind(p): return
		pts.append(g.cam.unproject_position(p))
	over.draw_polyline(pts, col, 1.6, true)

func _rect(c: Vector2, s: Vector2, yaw: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]: pts.append(g.cam.unproject_position(w.land.pos3(c + (k * s * 0.5).rotated(-yaw)) + Vector3(0, 0.3, 0)))
	over.draw_polyline(pts, col, 1.6, true)
