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
var radio := Radio.new()
var hp_was := {}
const TIPS := [["generator", "Select your builder and build: %s"], ["depot", "Close to the crates, build: %s"], ["barracks", "Train riflemen in: %s"], ["town", "Send riflemen to a flag to take the town"], ["factory", "For vehicles, build: %s"], ["win", "Destroy every enemy building"]]
var works := false            # builder: buildings or field works
var pw_open := false

func _init() -> void: say_box.set_corner_radius_all(7); say_box.set_border_width_all(1); say_box.border_color = Color(0.9, 0.88, 0.75, 0.16)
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
	tv.add_child(th); tv.add_child(info); root.add_child(top)
	tips.position = Vector2(24, 116); tips.add_theme_constant_override("separation", 2); root.add_child(tips)
	who.position = Vector2(24, 176); who.add_theme_constant_override("separation", 0); root.add_child(who)
	log_box.set_anchors_preset(Control.PRESET_CENTER_TOP); log_box.offset_left = -400; log_box.offset_right = 400; log_box.offset_top = 18; root.add_child(log_box)
	add_child(radio); radio.line.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); radio.line.offset_left = -500; radio.line.offset_right = 500; radio.line.offset_top = -262; radio.line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; radio.line.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9)); radio.line.add_theme_constant_override("shadow_outline_size", 3); root.add_child(radio.line)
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

const NEWS := {"Under attack:": "base", "Town captured:": "town", " finished": "built"}
## After a change of language everything with words on it is made again.
func relang() -> void:
	sig = ""; for b in [tips, who, pw_box]: for c in b.get_children(): c.free()

## A soldier calls when somebody of the army is hit or a vehicle is gone.
func _calls() -> void:
	var now := {}; var hit := false
	for e in w.ents: if e.team == w.me and e is Unit and not e.dead: now[e.id] = [e.hp, e.inf]; hit = hit or (hp_was.has(e.id) and hp_was[e.id][0] > e.hp + 1.0)
	for i in hp_was: if not now.has(i) and not hp_was[i][1]: radio.say("fell", true)
	if hit: radio.say("hit", true)
	hp_was = now

func _say(s: String, at: Vector2, alert: bool) -> void:
	if at != Vector2.INF: w.last_alert = at
	for k in NEWS: if s.begins_with(k) or s.ends_with(k): radio.say(NEWS[k], true)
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
	power.text = Lang.f("Power  %d / %d", [p.used, p.made]); power.add_theme_color_override("font_color", UI.RED if p.used > p.made else UI.INK)
	rank.text = Lang.f("Rank %d", p.rank + 1) + ("   " + Lang.f("points to spend: %d", p.points) if p.points > 0 else ""); rank.add_theme_color_override("font_color", UI.GOLD if p.points > 0 else UI.DIM)
	info.visible = Cfg.on("mod_info")
	if t > 0.0: return
	t = 0.15
	if info.visible:
		var n := 0
		n = p.units
		info.text = "    ".join(["%02d:%02d" % [int(w.time) / 60, int(w.time) % 60], Lang.f("%d fps", Engine.get_frames_per_second()), Lang.f("%d units", n), Lang.f("+$%d a minute", p.per_min()), Lang.f("towns %d / %d", [w.towns.filter(func(x): return x.owner == w.me).size(), w.towns.size()]), Lang.f("%d destroyed", p.killed), Lang.f("%d lost", p.lost)])
	_powers(p); _tips(); _selection(); _roster(); _calls()

## Who is in this battle, shown when there are more than two sides or real people.
func _roster() -> void:
	var l := w.players.filter(func(q): return q.on)
	if l.size() < 3 and not w.net_on: return
	if who.get_child_count() == 0: for q in l: who.add_child(UI.label("", 17))
	for i in mini(l.size(), who.get_child_count()):
		var q: P = l[i]; var t2: Label = who.get_child(i); t2.text = "%s  %s" % [Lang.t(q.name), Lang.t("defeated" if q.out else ("ally" if q.id != w.me and not w.foe(q.id, w.me) else ""))]
		t2.add_theme_color_override("font_color", w.colors[q.id].lightened(0.45) if not q.out else UI.DIM); t2.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8)); t2.add_theme_constant_override("shadow_outline_size", 2)

func _tips() -> void:
	if tips.get_child_count() == 0:
		for x in TIPS: tips.add_child(UI.label("", 18))
	var first := true
	for i in TIPS.size():
		var k: String = TIPS[i][0]; var done: bool = w.towns.any(func(q): return q.owner == w.me) if k == "town" else (w.over if k == "win" else w.has(w.me, k)); var l: Label = tips.get_child(i)
		l.visible = not done and (first or k == "win"); l.text = Lang.t("Next:" if first and k != "win" else "Goal:") + "  " + (Lang.t(TIPS[i][1]) if not TIPS[i][1].contains("%s") else Lang.f(TIPS[i][1], Lang.t(g.me().eff(k).name))); l.add_theme_color_override("font_color", UI.GOLD if first else UI.DIM); l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8)); l.add_theme_constant_override("shadow_outline_size", 2)
		if not done: first = false

func _powers(p: P) -> void:
	if pw_box.get_child_count() == 0:
		var head := UI.button("", func(): pw_open = not pw_open, 18, 220); head.alignment = HORIZONTAL_ALIGNMENT_LEFT; pw_box.add_child(head)
		for k in p.d.powers:
			var b := UI.button("", func(): g.power(k), 17, 220); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.tooltip_text = Lang.t(Data.POWERS[k].desc); b.set_meta("k", k); pw_box.add_child(b)
	for b in pw_box.get_children():
		if not b.has_meta("k"): b.text = "[P]  " + Lang.t("Command") + ("   " + Lang.f("points: %d", p.points) if p.points > 0 else ""); b.add_theme_color_override("font_color", UI.GOLD if p.points > 0 else UI.INK); continue
		var k: String = b.get_meta("k"); var d: Dictionary = p.d.powers[k]; var own := p.powers.has(k); var key: String = "[%s]  " % d.key if Cfg.on("mod_hotkeys") else ""
		var more: bool = p.points > 0 and p.can_buy(k); b.visible = (pw_open and (own or p.rank + 1 >= d.rank)) or (own and p.powers[k] <= 0.0); b.disabled = own and p.powers[k] > 0.0 or (not own and not more)
		b.text = key + Lang.t(d.name) + ("" if own and p.powers[k] <= 0.0 else ("   %ds" % int(p.powers[k]) if own else "   " + Lang.t("unlock")))

func _selection() -> void:
	var s := g.sel; var k := "" if s.is_empty() else ("%s%d" % [s[0].kind, s.size()]); var b: Building = s[0] if s.size() == 1 and s[0] is Building else null
	for e in s: k += e.kind[0]
	if b: k += "%s%s%d.%d" % [b.queue, b.done, b.id, b.holds.size()]
	else: for e in s: if e is Unit and e.inside: k += "i"
	if k + str(Cfg.v.mod_compact) != sig: sig = k + str(Cfg.v.mod_compact); _rebuild(b)
	if s.is_empty(): return
	var e := s[0]
	if s.size() == 1 or b: desc_l.text = Lang.f("%d / %d health", [ceil(e.hp), e.maxhp]) + ("    " + Lang.t(Data.VET[e.level].name) if e.level > 0 else "")
	if s.size() == 1 and e is Unit and e.inf: desc_l.text += "    " + Lang.t("In a trench" if e.inside and not e.hid else ("Inside" if e.hid else ("In cover" if not e.guards.is_empty() else "")))
	if s.size() == 1 and (not b or b.done): desc_l.text += _facts(e)
	if b:
		prog.visible = not b.done or not b.queue.is_empty(); prog.value = b.prog if not b.done else (b.qt / g.me().item(b.queue[0]).time if b.team == w.me and not b.queue.is_empty() else 0.0)
		if b.data.has("super") and b.done: prog.visible = true; prog.value = b.charge / b.data.super[1]
		if not b.done: desc_l.text = Lang.f("Under construction  %d %%", int(b.prog * 100))
	else: prog.visible = false
	var pl := g.me()
	for x in btns: if is_instance_valid(x[0]): x[0].disabled = not x[1].call(pl)

## Weapon, speed and sight of one selected unit or building.
func _facts(e: Ent) -> String:
	var l := []; var wp: Dictionary = e.weap if e.kind != "droneop" else Data.DRONE
	if wp.has("dmg"): l.append(Lang.f("Damage %d", roundi(wp.dmg * e.vet().dmg * e.m_dmg * wp.get("burst", 1)))); l.append(Lang.f("Range %d m", roundi(wp.range * e.m_rng if e.kind != "droneop" else e.drone_range())))
	if e is Unit: l.append(Lang.f("Speed %d km/h", roundi(e.data.speed * 3.6)))
	l.append(Lang.f("Sight %d m", roundi(w.sight_of(e))))
	if e is Building and e.data.has("teams") and e.team == w.me: l.append(Lang.f("Stretcher teams %d of %d", [w.ents.filter(func(x): return x is Unit and x.kind == "bearer" and x.team == e.team and x.p2.distance_to(e.p2) < Care.REACH).size(), e.data.teams])); l.append(Lang.f("In bed %d of %d", [Care.people(e).size(), e.data.ward])); l.append(Lang.f("Ambulance: %d of 4 on board", Care.people(e.van).size()) if is_instance_valid(e.van) and not e.van.dead else Lang.t("Ambulance: a new one is coming"))
	if e is Unit and e.data.has("ward") and e.team == w.me: l.append(Lang.f("%d of %d on board", [Care.people(e).size(), e.data.ward]))
	if e.downs > 0: l.append(Lang.f("Kills %d", e.downs))
	var out := ""; for i in l.size(): out += ("\n" if i % 3 == 0 else "    ") + l[i]
	return out

func _rebuild(b: Building) -> void:
	for c in grid.get_children() + chips.get_children() + qbox.get_children(): c.queue_free()
	btns.clear(); bar.visible = not g.sel.is_empty()
	if g.sel.is_empty(): return
	var small := Cfg.on("mod_compact"); var e := g.sel[0]; portrait.texture = Icons.tex.get(_ic(e)); portrait.custom_minimum_size = Vector2(96, 76) if small else Vector2(150, 120); grid.columns = 9 if small else 7
	var kinds := {}
	for x in g.sel: kinds[x.kind] = kinds.get(x.kind, 0) + 1
	name_l.text = Lang.t(e.data.name) if kinds.size() == 1 else Lang.f("%d units", g.sel.size())
	if e.data.has("inf"): if kinds.size() == 1: name_l.text += "  x%d" % g.sel.size()
	if g.sel.size() > 1: desc_l.text = Lang.t(e.data.get("desc", "")) if kinds.size() == 1 else ""
	if kinds.size() > 1:
		for k in kinds: var h := VBoxContainer.new(); var i := TextureRect.new(); i.texture = Icons.tex.get(k); i.custom_minimum_size = Vector2(48, 38); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; h.add_child(i); h.add_child(UI.label(str(kinds[k]), 16, UI.DIM)); chips.add_child(h)
	if e.team != w.me: return
	if b:
		if b.done:
			var pl := g.me()
			if b.data.has("super"): _cmd("", "Launch", 0, "", b.data.desc, func(): g.cancel(); g.aim = "super:%d" % b.id, func(_p): return b.charge >= b.data.super[1])
			for k in pl.d.units: if pl.d.units[k].from == b.kind and (k not in ["boat", "ship"] or w.land.has_sea): var d: Dictionary = pl.eff(k); _cmd(k, d.name, d.cost, d.key, d.desc + ("\nNeeds: " + pl.eff(d.needs).name if d.has("needs") else ""), g.train.bind(k), func(p): return p.money >= d.cost and p.lacks(d, w) == "" and b.queue.size() < 8)
			for k in pl.d.ups: if pl.d.ups[k].at == b.kind and not pl.ups.has(k) and not b.queue.has("+" + k): var d: Dictionary = pl.d.ups[k]; _cmd("", d.name, d.cost, "", d.desc, g.train.bind("+" + k), func(p): return p.money >= d.cost and b.queue.size() < 8, true)
			for i in b.queue.size():
				var q := Button.new(); q.icon = Icons.tex.get(b.queue[i]); if q.icon == null: q.text = "+"
				q.expand_icon = true; q.custom_minimum_size = Vector2(46, 40); q.tooltip_text = Lang.t("Click to cancel and get the money back"); q.focus_mode = Control.FOCUS_NONE; q.pressed.connect(func(): g.untrain(b, i)); qbox.add_child(q)
		if Shelter.room(b) > 0 and not Shelter.people(b).is_empty(): _cmd("", "Everyone out", 0, "", "Soldiers leave", g.empty, func(_p): return true)
		_cmd("", "Sell" if b.done else "Cancel", 0, "Del", "Get part of the cost back", g.sell, func(_p): return true)
	elif e.data.has("builder") and kinds.size() == 1:
		_cmd("", "Buildings" if works else "Field works", 0, "Y", "Trenches, wire, mines, nets and nests. Pull a line with the mouse" if not works else "Buildings of the base", flip, func(_p): return true)
		for k in g.me().d.buildings:
			if Army.FIELD.has(k) != works: continue
			if k == "yard" and not w.land.has_sea: continue
			var d: Dictionary = g.me().eff(k); _cmd(k if Army.FIELD.has(k) else k + "@" + Models.look_of(k, g.me().d.of), d.name, d.cost, d.key, d.desc + ("\nPower %+d" % d.power if d.power != 0 else "") + ("\nNeeds: " + g.me().eff(d.needs).name if d.has("needs") else ""), g.start_place.bind(k), func(p): return p.money >= d.cost and (not d.has("needs") or w.has(w.me, d.needs)))
	else:
		_cmd("", "Attack move", 0, "A", "Fight everything on the way", func(): g.aim = "amove", func(_p): return true); _cmd("", "Stop", 0, "S", "Stop and hold here", g.stop, func(_p): return true)
		if g.sel.any(func(x): return x is Unit and x.can_reverse()): _cmd("", "Reverse", 0, "R" if not kinds.has("droneop") else "", "Drive backwards with the front armour to the enemy", g.reverse, func(_p): return true)
		if g.sel.any(func(x): return x is Unit and x.inside != null): _cmd("", "Leave", 0, "", "Come out of the building or trench", g.empty, func(_p): return true)
		if kinds.has("droneop"):
			_cmd("drone", "Fly FPV", 0, "F", "Fly the drone yourself. Ready every %d seconds" % int(Data.DRONE.reload), g.fly, func(_p): return g.ready_op() != null); _cmd("", "Scout drone", 0, "R", "A second drone that watches a place and finds hidden enemies", func(): g.cancel(); g.aim = "scout", func(_p): return g.units().any(func(x): return x.kind == "droneop" and x.abil_cd.get("scout", 0.0) <= w.time))
			_cmd("", "Auto: on" if g.sel.any(func(x): return x.kind == "droneop" and x.auto_drone) else "Auto: off", 0, "D", "Operators launch drones by themselves", g.toggle_auto, func(_p): return true)
		var ab := {}; var kt := {}
		for x in g.sel:
			for n in x.data.get("abil", []): ab[n] = true
			if x.addon == "": for n in x.data.get("addons", []): kt[n] = true
		for n in ab: var a: Dictionary = Army.ABIL[n]; _cmd("", a.name, 0, "T" if ab.keys()[0] == n else "V", a.desc + "\nEvery %d seconds" % int(a.cool), g.skill.bind(n), func(_p): return g.ready_skill(n), true)
		if g.sel.any(func(x): return x.data.has("capture")): _cmd("", "Capture building", 0, "C", "Riflemen take over an enemy building", func(): g.cancel(); g.aim = "capture", func(_p): return true)
		if g.sel.any(func(x): return x.data.has("carry") and not x.holds.is_empty()): _cmd("", "Unload", 0, "U", "Soldiers get out here", g.empty, func(_p): return true)
		for n in kt: var a: Dictionary = Army.ADDONS[n]; _cmd("", a.name, a.cost, "", a.desc + "\nFitted near your buildings", func(): w.cmd("kit", [g.ids(g.units()), n]); sig = "", func(p): return p.money >= a.cost, true)

func _cmd(ic: String, n: String, cost: int, key: String, tip: String, f: Callable, can: Callable, special := false) -> void:
	var small := Cfg.on("mod_compact"); var b := Button.new(); b.custom_minimum_size = Vector2(84, 62) if small else Vector2(118, 92); b.focus_mode = Control.FOCUS_NONE; b.tooltip_text = Lang.t(n) + ("   $%d" % cost if cost > 0 else "") + "\n" + Lang.t(tip); b.pressed.connect(func(): w.snd("click", Vector2.INF); f.call()); b.clip_contents = true
	if ic != "": var i := TextureRect.new(); i.texture = Icons.tex.get(ic, Icons.tex.get(ic.get_slice("@", 1) if ic.contains("@") else ic)); i.set_anchors_preset(Control.PRESET_FULL_RECT); i.offset_bottom = -24 if not small else -8; i.offset_top = 3; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(i)
	var l := UI.label(n, 13 if small else 15); l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE if ic != "" else Control.PRESET_FULL_RECT); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM if ic != "" else VERTICAL_ALIGNMENT_CENTER; l.offset_bottom = -4; l.grow_vertical = Control.GROW_DIRECTION_BEGIN
	if small and ic != "": l.text = ""
	else: _fit(l, 80.0 if small else 114.0)
	b.add_child(l)
	if Cfg.on("mod_hotkeys"): var q := UI.label(key, 15, UI.GOLD, true); q.position = Vector2(7, 3); b.add_child(q)
	if cost > 0: var c := UI.label(str(cost), 14, UI.DIM); c.set_anchors_preset(Control.PRESET_TOP_RIGHT); c.offset_left = -50; c.offset_right = -6; c.offset_top = 3; c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; b.add_child(c)
	if special: l.add_theme_color_override("font_color", UI.GOLD)
	b.disabled = not can.call(g.me()); grid.add_child(b); btns.append([b, can])

## Smaller letters when a word is longer than its button.
func _fit(l: Label, wd: float) -> void:
	var z := l.get_theme_font_size("font_size")
	while z > 9 and UI.theme.default_font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > wd: z -= 1
	l.add_theme_font_size_override("font_size", z)

func _overlay() -> void:
	if g.flying: return
	var ty := g.turn_yaw(); if ty != INF: _arrow(g.turn_p, ty, maxf(8.0, g.turn_p.distance_to(g.mouse_ground())), UI.GREEN if not g.turn_attack else UI.RED)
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
		if e.sel and e.data.has("haul") and e.load_n > 0: for i in e.load_n: over.draw_rect(Rect2(p.x - wd * 0.5 + i * 7, p.y + 6, 5, 5), UI.GOLD)
	for e in w.ents:                                       # one mark for each place in an occupied house, bunker or trench
		if not e.is_b or e.holds.is_empty() or not (w.land.visible_to(w.me, e.p2)): continue
		var n := Shelter.people(e).size(); if n == 0: continue
		var own: int = Shelter.owner(e); var p3 := e.position + Vector3(0, e.height_top() + 1.2, 0); if cam.is_position_behind(p3): continue
		var p := cam.unproject_position(p3); var rn := Shelter.room(e); var c := w.colors[own].lightened(0.35)
		for i in rn: var q := Rect2(p.x - rn * 4.0 + i * 8.0, p.y - 9.0, 6, 8); over.draw_rect(q.grow(1), Color(0, 0, 0, 0.6)); if i < n: over.draw_rect(q, c)
	for tn in w.towns:
		if tn.prog > 0.01: var p := cam.unproject_position(w.land.pos3(tn.p) + Vector3(0, 11, 0)); over.draw_arc(p, 20, -PI / 2, -PI / 2 + TAU * tn.prog, 32, w.colors[tn.by].lightened(0.4), 5)
	if Cfg.on("mod_ranges"):
		var n := 0
		for e in g.sel:
			var rg: float = e.weap.get("range", 0.0) * e.m_rng if e.kind != "droneop" else e.drone_range()
			if rg <= 0.0 or (e is Unit and e.inf and n > 0 and e.kind != "droneop"): continue
			n += 1; if n > 5: break
			_circle(e.p2, rg, Color(1, 1, 1, 0.28)); if e.weap.has("min"): _circle(e.p2, e.weap.min, Color(1, 0.4, 0.3, 0.3))
	if g.sel.size() == 1 and g.sel[0] is Building:
		var b: Building = g.sel[0]; _rect(b.p2, b.data.size + Vector2(1, 1), b.rotation.y, Color(0.75, 0.95, 1.0, 0.9)); if b.data.has("teams") and b.done: _circle(b.p2, Care.REACH, Color(0.45, 1.0, 0.5, 0.45)); if b.rally != Vector2.INF: _circle(b.rally, Care.VAN_REACH, Color(0.45, 1.0, 0.5, 0.45))
		if b.rally != Vector2.INF: var a := cam.unproject_position(b.position); var c := cam.unproject_position(w.land.pos3(b.rally)); over.draw_dashed_line(a, c, Color(1, 1, 1, 0.5), 1.5, 8); over.draw_circle(c, 5, UI.GREEN)
	for e in w.ents: if e is Building and e.team == w.me and e.data.has("van") and e.done and e.rally != Vector2.INF: _aid_sign(e.rally)
	for m in g.marks: _circle(m[0], 0.6 + m[1] * 2.6, Color(m[2], m[1] * 2.0))
	if g.drag: var r := Rect2(g.d0, g.d1 - g.d0).abs(); over.draw_rect(r, Color(0.7, 0.9, 1.0, 0.10)); over.draw_rect(r, Color(0.8, 0.95, 1.0, 0.8), false, 1.2)
	if g.aim != "" and g.aim != "amove": _circle(g.mouse_ground(), g.aim_radius(), UI.GOLD)
	_signs()

## White disc with a green cross on the ground: the ambulance waits here.
func _aid_sign(at: Vector2) -> void:
	if g.cam.is_position_behind(w.land.pos3(at)): return
	var p := g.cam.unproject_position(w.land.pos3(at)); _circle(at, 2.6, Color(1, 1, 1, 0.55)); over.draw_circle(p, 10.0, Color(0.92, 0.94, 0.9, 0.92)); var c := Color(0.05, 0.42, 0.14)
	over.draw_rect(Rect2(p - Vector2(6.5, 2.2), Vector2(13, 4.4)), c); over.draw_rect(Rect2(p - Vector2(2.2, 6.5), Vector2(4.4, 13)), c)

func _ic(e: Ent) -> String: return e.kind if not (e is Building) or e.civ or Icons.tex.has(e.kind) and e.kind == e.mdl else e.kind + "@" + e.mdl
func flip() -> void: works = not works; sig = ""

var say_box := StyleBoxFlat.new()
## Small marks: wounded men with their time, incoming drones, hidden own units, superweapon clocks, unspent orders.
func _signs() -> void:
	var cam := g.cam; var f := UI.theme.default_font
	for e in w.ents:
		if not e.visible or e.team > 7: continue
		var ours: bool = not w.foe(e.team, w.me)
		if e is Drone and not ours:
			if cam.is_position_behind(e.position): continue
			var p := cam.unproject_position(e.position); var c := Color(1.0, 0.25, 0.15, 0.9)
			for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: over.draw_line(p + s * 13.0, p + s * 13.0 - Vector2(s.x * 6.0, 0), c, 2.0); over.draw_line(p + s * 13.0, p + s * 13.0 - Vector2(0, s.y * 6.0), c, 2.0)
		elif e is Unit and e.down > 0.0 and ours:
			var p := cam.unproject_position(e.position + Vector3(0, 1.0, 0)); var c := UI.RED if e.down < 14.0 else UI.GOLD
			over.draw_circle(p, 9.0, Color(0, 0, 0, 0.6)); over.draw_rect(Rect2(p - Vector2(5.5, 1.7), Vector2(11, 3.4)), Color.WHITE); over.draw_rect(Rect2(p - Vector2(1.7, 5.5), Vector2(3.4, 11)), Color.WHITE)
			over.draw_arc(p, 11.5, -PI / 2, -PI / 2 + TAU * clampf(e.down / Data.DOWN_TIME, 0, 1), 28, c, 2.5); if e.aid > 0.01: over.draw_arc(p, 14.5, -PI / 2, -PI / 2 + TAU * minf(1.0, e.aid), 28, UI.GREEN, 2.5)
		elif e.cloaked and ours and not e.is_b and (e.sel or cam.dist < 90.0):
			var p := cam.unproject_position(e.position + Vector3(0, 2.7 if e.armor == "infantry" else 4.0, 0)); over.draw_arc(p, 6.0, PI * 1.15, PI * 1.85, 10, Color(0.8, 0.95, 1.0, 0.9), 2.0); over.draw_circle(p + Vector2(0, -3.4), 2.0, Color(0.8, 0.95, 1.0, 0.9)); over.draw_line(p + Vector2(-6, 2), p + Vector2(6, -8), Color(0.8, 0.95, 1.0, 0.9), 1.6)
		if e is Building and e.cap > 0.02: var p := cam.unproject_position(e.position + Vector3(0, e.height_top() + 2.0, 0)); over.draw_arc(p, 16.0, -PI / 2, -PI / 2 + TAU * e.cap, 32, w.colors[e.cap_by].lightened(0.4), 5.0)
	for q in w.bubbles:                                    # what men shout
		var left: float = 2.9 - (w.time - q.t); if left <= 0.0 or not is_instance_valid(q.u) or q.u.dead or not q.u.visible or q.u.hid or cam.dist > 150.0: continue
		var p3: Vector3 = q.u.position + Vector3(0, 2.6 if q.u.down <= 0.0 else 1.7, 0); if cam.is_position_behind(p3): continue
		var tx := Lang.t(q.s); var wd := f.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x; var p := cam.unproject_position(p3); var al := clampf(left * 3.0, 0.0, 1.0); var rc := Rect2(p + Vector2(-wd * 0.5 - 8.0, -34.0), Vector2(wd + 16.0, 23.0))
		say_box.bg_color = Color(0.03, 0.035, 0.03, 0.72 * al); over.draw_style_box(say_box, rc); over.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -11.5), p + Vector2(5, -11.5), p + Vector2(0, -5)]), say_box.bg_color); over.draw_string(f, rc.position + Vector2(8, 16.5), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.96, 0.95, 0.88, al))
	var y := 0
	for e in w.ents:
		if not (e is Building) or not e.done or not e.data.has("super"): continue
		if w.foe(e.team, w.me) and not e.known: continue
		var left: float = e.data.super[1] - e.charge; var tx := "%s  %s" % [Lang.t(e.data.name), "%d:%02d" % [int(left) / 60, int(left) % 60] if left > 0.5 else Lang.t("ready")]
		over.draw_string_outline(f, Vector2(over.size.x - 330, over.size.y - 40 - y * 24), tx, HORIZONTAL_ALIGNMENT_RIGHT, 314, 18, 5, Color(0, 0, 0, 0.7)); over.draw_string(f, Vector2(over.size.x - 330, over.size.y - 40 - y * 24), tx, HORIZONTAL_ALIGNMENT_RIGHT, 314, 18, w.colors[e.team].lightened(0.45)); y += 1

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
