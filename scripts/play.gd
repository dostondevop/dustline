class_name Play
extends Node
## A battle with a person in it: selecting, orders, placing buildings, camera and flying drones.
signal leave
signal again
signal quit
var w: World
var cam: CameraRig
var hud: HUD
var sel: Array[Ent] = []
var hover: Ent
var aim := ""                    # "", amove, or a power name
var place_kind := ""
var place_yaw := PI
var ghost: Node3D
var ghost_mat: StandardMaterial3D
var drag := false
var pressing := false
var d0 := Vector2.ZERO
var d1 := Vector2.ZERO
var groups := {}
var last_key := {}
var marks := []                   # [pos, life, colour]
var flying := false
var ship: Drone
var fly_snd: AudioStreamPlayer
var dead_t := -1.0
var pause_ui: Control
var ended := false
var paused := false                # the menu is open
var holding := false              # the battle stands still, but orders can be given
var viewing := false              # the vision view key is held down
var view_t := 0.0
var turn_p := Vector2.INF         # right button is down on this spot: dragging chooses the final direction
var turn_m := Vector2.ZERO
var turn_attack := false
var won := false
var autotest := false

func setup(c: Dictionary) -> void:
	w = World.new(); add_child(w); w.setup(c)
	w.look = Look.new(); w.add_child(w.look); w.look.setup(w.land.biome, w.land.season); w.look.set_dark(w.dark); w.piloted.connect(_piloted)
	cam = CameraRig.new(); cam.land = w.land; cam.at = w.players[w.me].home + Vector2(6, -4); w.add_child(cam); w.cam = cam; cam.process_mode = PROCESS_MODE_ALWAYS
	RenderingServer.global_shader_parameter_set("fog_on", 1.0); w._seen()
	hud = HUD.new(); add_child(hud); hud.setup(self); w.ended.connect(_ended); process_mode = PROCESS_MODE_ALWAYS; w.process_mode = PROCESS_MODE_PAUSABLE if not c.get("net", false) else PROCESS_MODE_ALWAYS; hud.shown_money = w.players[w.me].money

var test_mouse := Vector2.INF
func mouse() -> Vector2: return get_viewport().get_mouse_position() if test_mouse == Vector2.INF else test_mouse
func mouse_ground() -> Vector2: var p := cam.on_ground(mouse()); return Vector2(p.x, p.z)

func pick(m: Vector2) -> Ent:
	var best: Ent = null; var bs := 1.0
	for e in w.ents:
		if not e.visible or e.is_b or e.armor == "drone": continue
		var c := e.mid(); if cam.is_position_behind(c): continue
		var s := maxf(11.0, (e.r + (0.35 if e.armor == "infantry" else 0.2)) * get_viewport().get_visible_rect().size.y / (2.0 * tan(deg_to_rad(cam.fov * 0.5)) * cam.position.distance_to(c)))
		var d := cam.unproject_position(c).distance_to(m) / s
		if d < bs: bs = d; best = e
	if best: return best
	var g := cam.on_ground(m); var o := cam.project_ray_origin(m); var dir := cam.project_ray_normal(m)
	for e in w.near(Vector2(g.x, g.z), 22.0):
		if not e.is_b or not e.visible: continue
		var inv := e.global_transform.affine_inverse(); var h: float = e.height_top() * maxf(e.body.scale.y, 0.15)
		if AABB(Vector3(-e.data.size.x * 0.5, 0, -e.data.size.y * 0.5), Vector3(e.data.size.x, h, e.data.size.y)).intersects_ray(inv * o, inv.basis * dir): return e
	return null

func select(list: Array, add := false) -> void:
	if not add: for e in sel: if is_instance_valid(e): e.select(false)
	if not add: sel.clear()
	for e in list: if not sel.has(e) and not e.dead: sel.append(e); e.select(true)
	if sel.size() > 1 and sel.any(func(e): return e is Unit):
		for e in sel.duplicate(): if e is Building: e.select(false); sel.erase(e)
	sel.sort_custom(func(a, b): return a.data.cost > b.data.cost); hud.sig = ""; insignia()

func insignia() -> void:
	for e in sel:
		if e.ring: e.ring.material_override.albedo_color = Color(0.75, 0.95, 1.0, 0.8); _star(e, Cfg.on("mod_insignia"))

func _star(e: Ent, on: bool) -> void:
	var s: MeshInstance3D = e.ring.get_node_or_null("star")
	if on and s == null:
		s = MeshInstance3D.new(); s.name = "star"; var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 10:
			for k in [Vector3.ZERO, _sp(i, e.r), _sp(i + 1, e.r)]: im.surface_add_vertex(k)
		im.surface_end(); s.mesh = im; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.albedo_color = Color(0.95, 0.9, 0.6, 0.55); s.material_override = m; s.position.y = 0.05; e.ring.add_child(s)
	if s: s.visible = on
func _sp(i: int, r: float) -> Vector3: var q := (r * 1.5 + 0.2) * (1.0 if i % 2 == 0 else 0.42); return Vector3(sin(i * PI / 5) * q, 0, -cos(i * PI / 5) * q)

func squad(e: Ent) -> Array:
	if not (e is Unit) or e.squad == 0: return [e]
	return w.ents.filter(func(x): return x is Unit and x.team == e.team and x.squad == e.squad)

func own(e: Ent) -> bool: return e != null and e.team == w.me
func ids(l: Array) -> Array: return l.map(func(x): return x.id)
func me() -> P: return w.players[w.me]
func units() -> Array: return sel.filter(func(e): return e is Unit and not e.dead)
func mark(p: Vector2, c: Color) -> void: marks.append([p, 0.5, c])

## Returns true if it became a move to open ground.
func order_at(p: Vector2, e: Ent, attack := false) -> bool:
	var u := units().filter(func(x): return x.team == w.me)
	if u.is_empty():
		for b in sel: if b is Building and own(b): b.rally = p; w.cmd("rally", [b.id, p]); mark(p, UI.GREEN)
		return false
	w.snd("order", Vector2.INF)
	if e and (w.foe(e.team, w.me) or (e.team == World.NOBODY and attack)): w.cmd("attack", [ids(u), e.id]); mark(e.p2, UI.RED); return false
	if e is Building and w.mine(e) and (not e.done or e.hp < e.maxhp):
		var dg := u.filter(func(x): return x.kind == "digger")
		if not dg.is_empty(): w.cmd("work", [ids(dg), e.id]); mark(e.p2, UI.GOLD); return false
	var tr := u.filter(func(x): return x.kind == "truck")
	if e is Building and own(e) and e.kind == "depot" and not tr.is_empty(): w.cmd("home", [ids(tr)]); u = u.filter(func(x): return x.kind != "truck"); tr = []
	for d in w.dumps:
		if d.p.distance_to(p) < 7.0 and d.left > 0 and not tr.is_empty(): w.cmd("gather", [ids(tr), d.i]); mark(d.p, UI.GOLD); u = u.filter(func(x): return x.kind != "truck"); break
	for k in w.wrecks:
		if k.p.distance_to(p) < 3.5 and k.t > 0 and k.value > 0:
			var dg := u.filter(func(x): return x.kind == "digger")
			if not dg.is_empty(): w.cmd("salvage", [[dg[0].id], k.id]); u.erase(dg[0]); mark(k.p, UI.GOLD); break
	if u.is_empty(): return false
	w.cmd("move", [ids(u), p, attack]); mark(p, UI.RED if attack else UI.GREEN); return true

func own_units() -> Array: return units().filter(func(x): return x.team == w.me)
func reverse_to(p: Vector2) -> void:
	var u := own_units(); if u.is_empty(): return
	w.cmd("reverse", [ids(u), p]); mark(p, UI.GOLD); w.snd("order", Vector2.INF)
func smoke_ready() -> bool: return sel.any(func(e): return e is Unit and not e.dead and e.has_smoke() and e.smoke_cd <= 0.0)
## First press asks where, the second press covers the units themselves.
func smoke() -> void:
	if aim == "smoke": aim = ""; _smoke_cmd(Vector2.ZERO, true)
	elif smoke_ready(): cancel(); aim = "smoke"
	elif sel.any(func(e): return e is Unit and e.has_smoke()): w.say(w.me, "Smoke is not ready yet")
func _smoke_cmd(p: Vector2, cover: bool) -> void:
	var u := own_units(); if u.is_empty(): return
	w.cmd("smoke", [ids(u), p, cover]); w.snd("order", Vector2.INF)
func reverse() -> void: if sel.any(func(e): return e is Unit and e.can_reverse()): cancel(); aim = "reverse"

## Direction chosen by dragging the right button, or INF if it was only a click.
func turn_yaw() -> float:
	if turn_p == Vector2.INF or mouse().distance_to(turn_m) < 22.0: return INF
	var d := mouse_ground() - turn_p; return atan2(-d.x, -d.y) if d.length() > 1.5 else INF


func click_ground(p: Vector2) -> void:
	if aim == "amove": order_at(p, null, true)
	elif aim == "reverse": reverse_to(p)
	elif aim == "smoke": _smoke_cmd(p, false); mark(p, Color.WHITE)
	elif Data.POWERS.has(aim): w.cmd("power", [aim, p]); mark(p, UI.GOLD)
	aim = ""

func power(k: String) -> void:
	if not me().powers.has(k): w.cmd("buy", [k]); return
	if me().powers[k] <= 0.0: cancel(); aim = k

func train(k: String) -> void:
	if sel.size() > 0 and sel[0] is Building: w.cmd("train", [sel[0].id, k]); hud.sig = ""
func untrain(b: Building, i: int) -> void: w.cmd("untrain", [b.id, i]); hud.sig = ""
func sell() -> void:
	if sel.size() == 1 and sel[0] is Building and own(sel[0]): var b := sel[0]; select([]); w.cmd("sell", [b.id])
func stop() -> void: w.cmd("stop", [ids(units())])
func ready_op() -> Unit:
	for e in sel: if e is Unit and e.kind == "droneop" and not e.dead and e.drone_cd <= 0.0 and e.drone == null: return e
	return null
func toggle_auto() -> void:
	var on := not sel.any(func(x): return x.kind == "droneop" and x.auto_drone); var l := sel.filter(func(x): return x.kind == "droneop")
	for x in l: x.auto_drone = on
	w.cmd("auto", [ids(l), on]); hud.sig = ""

func start_place(k: String) -> void:
	var d: Dictionary = Data.BUILDINGS[k]
	if me().money < d.cost: w.say(w.me, "Not enough money"); return
	if d.has("needs") and not w.has(w.me, d.needs): w.say(w.me, "Build a %s first" % Data.BUILDINGS[d.needs].name.to_lower()); return
	cancel(); place_kind = k; ghost = Node3D.new(); w.add_child(ghost); ghost_mat = StandardMaterial3D.new(); ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ghost_mat.emission_enabled = true; var m := Art.get_model(k, 1)
	var h := MeshInstance3D.new(); h.mesh = m.hull; h.material_override = ghost_mat; ghost.add_child(h); ghost.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; ghost.position.y = -90

func cancel() -> bool:
	if ghost: ghost.queue_free(); ghost = null; place_kind = ""; return true
	if aim != "": aim = ""; return true
	return false

# --- flying ------------------------------------------------------------------------------------------

func fly() -> void:
	var op := ready_op()
	if op == null or flying: return
	cancel(); var to := -op.p2; w.cmd("fly", [op.id, atan2(-to.x, -to.y)])

func _piloted(d: Drone) -> void:
	if flying: land_view()
	hold(false); view(false); turn_p = Vector2.INF; ship = d; ship.body.visible = false; flying = true; dead_t = -1.0
	cam.locked = true; cam.fov = 92.0; cam.near = 0.12; hud.root.visible = false; hud.feed.visible = true; hud.osd_show(true)
	if not autotest: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	fly_snd = AudioStreamPlayer.new(); fly_snd.stream = Snd.loop("fly"); fly_snd.volume_db = -14; add_child(fly_snd); fly_snd.play()

func land_view() -> void:
	flying = false; dead_t = -1.0; cam.locked = false; cam.fov = 26.0; cam.near = 0.5; hud.root.visible = true; hud.feed.visible = false; hud.osd_show(false); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(ship) and not ship.dead: ship.body.visible = true; w.cmd("unpilot", [ship.id]); ship.pilot = false
	if fly_snd: fly_snd.queue_free(); fly_snd = null

func _fly(dt: float) -> void:
	var m: ShaderMaterial = hud.feed.material; w.look.follow(0, true)
	if not is_instance_valid(ship) or ship.dead:
		if dead_t < 0.0: dead_t = 0.0; w.snd("static", Vector2.INF); if fly_snd: fly_snd.stop()
		dead_t += dt; m.set_shader_parameter("dead", clampf(dead_t * 5.0, 0.0, 1.0)); m.set_shader_parameter("signal", 0.1); hud.osd_mid.text = ""; hud.osd.text = ""; hud.osd_low.text = "NO SIGNAL"; hud.cross.visible = false
		if dead_t > 0.9: land_view()
		return
	var tr := ship.get_global_transform_interpolated(); var s := ship.signal_q(); cam.position = tr.origin + Vector3(0, 0.05, 0); cam.rotation = Vector3(ship.tilt, ship.yaw, clampf(-ship.vel.rotated(Vector3.UP, -ship.yaw).x * 0.02, -0.4, 0.4)); cam.at = ship.p2; cam.dist = 60.0; cam.want = 60.0
	if randf() < 0.3: cam.rotation += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.0025
	m.set_shader_parameter("signal", s); m.set_shader_parameter("dead", 0.0)
	Net.pilot(ship, dt)
	ship.throttle = clampf(ship.throttle + (Input.get_axis("ui_down", "ui_up") + float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S))) * dt * 0.9, 0.0, 1.0)
	if fly_snd: fly_snd.pitch_scale = 0.75 + ship.throttle * 0.6
	var dist := ship.position.distance_to(ship.op.position) if is_instance_valid(ship.op) else 0.0
	var fl := int(ship.age); var alt := maxf(0.0, ship.position.y - w.land.ground(ship.p2.x, ship.p2.y)); var volt := 25.2 * (0.84 + 0.16 * ship.life / 45.0)
	hud.osd.text = "DUST-%02d\nLQ %d\nRSSI -%d" % [ship.id % 90 + 10, int(s * 99), int(48 + (1.0 - s) * 52)]
	hud.osd_mid.text = "%03d\nALT %.1f M\n%d KM/H" % [int(fposmod(-rad_to_deg(ship.yaw), 360.0)), alt, int(ship.vel.length() * 3.6)]
	hud.osd_low.text = "%.1f V    %d M    %02d:%02d%s" % [volt, int(dist), fl / 60, fl % 60, "\nLOW BATTERY" if ship.life < 10.0 and fmod(w.time, 0.8) < 0.5 else ("\nWEAK SIGNAL" if s < 0.3 and fmod(w.time, 0.8) < 0.5 else ("\nMouse steers   W S speed   Click explodes   Esc autopilot" if ship.age < 7.0 else ""))]
	hud.cross.rotation = clampf(-ship.vel.rotated(Vector3.UP, -ship.yaw).x * 0.02, -0.4, 0.4); hud.cross.queue_redraw()

# --- input ---------------------------------------------------------------------------------------------

func _unhandled_input(e: InputEvent) -> void:
	if w == null: return
	if ended:
		if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE and pause_ui: leave.emit()
		return
	if flying:
		if e is InputEventMouseMotion and is_instance_valid(ship): ship.steer(e.relative)
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and is_instance_valid(ship) and ship.age > 0.6: w.cmd("boom", [ship.id])
		elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE and dead_t < 0.0: land_view()
		return
	if paused:
		if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE: pause(false)
		return
	if e is InputEventMouseButton: _button(e)
	elif e is InputEventMouseMotion:
		if pressing: d1 = e.position; drag = drag or d0.distance_to(d1) > 7.0
		if e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			if e.alt_pressed or e.shift_pressed: cam.yaw -= e.relative.x * 0.005
			else: cam.pan(-e.relative / get_viewport().get_visible_rect().size.y * 0.75)
	elif e is InputEventKey and e.pressed and not e.echo: _key(e)
	elif e is InputEventKey and not e.pressed and e.keycode == KEY_W: view(false)

func _button(e: InputEventMouseButton) -> void:
	match e.button_index:
		MOUSE_BUTTON_WHEEL_UP: cam.zoom(1.0, e.position)
		MOUSE_BUTTON_WHEEL_DOWN: cam.zoom(-1.0, e.position)
		MOUSE_BUTTON_LEFT:
			if e.pressed:
				if place_kind != "": _place(e.shift_pressed); return
				if aim != "": click_ground(mouse_ground()); return
				pressing = true; drag = false; d0 = e.position; d1 = d0
				if e.double_click:
					var c := pick(e.position); pressing = false
					if own(c): select(w.ents.filter(func(x): return x.team == w.me and x.kind == c.kind and x.visible and get_viewport().get_visible_rect().has_point(cam.unproject_position(x.position))))
			elif pressing:
				pressing = false
				if drag:
					drag = false; var r := Rect2(d0, d1 - d0).abs(); var l := w.ents.filter(func(x): return x.team == w.me and x is Unit and r.has_point(cam.unproject_position(x.mid())))
					var more := []
					for u in l: for q in squad(u): if not more.has(q): more.append(q)
					var fight := more.filter(func(x): return x.kind != "truck" and x.kind != "digger"); select(fight if not fight.is_empty() else more, e.shift_pressed)
				else: var c := pick(e.position); select(squad(c) if own(c) else [], e.shift_pressed)
		MOUSE_BUTTON_RIGHT:
			if e.pressed:
				if cancel(): return
				var p := mouse_ground(); turn_p = p if order_at(p, pick(e.position), e.ctrl_pressed) else Vector2.INF; turn_m = mouse(); turn_attack = e.ctrl_pressed
			elif turn_p != Vector2.INF:
				var yaw := turn_yaw(); var u := own_units(); var at := turn_p; turn_p = Vector2.INF
				if yaw != INF and not u.is_empty(): w.cmd("face", [ids(u), at, turn_attack, e.alt_pressed, yaw])

func _place(keep: bool) -> void:
	var p := mouse_ground().snapped(Vector2.ONE); var dg: Unit = null; var bd := 1e9
	for u in w.ents: if u.team == w.me and u.kind == "digger" and (u.sel or not units().any(func(x): return x.kind == "digger")): var d: float = u.p2.distance_to(p) + (60.0 if u.order == "build" else 0.0); if d < bd: bd = d; dg = u
	if dg == null: cancel(); return
	if not w.can_place(place_kind, p, place_yaw, w.me): w.say(w.me, "Can't build there" if place_kind != "yard" else "A shipyard needs deep water next to it"); return
	w.cmd("place", [place_kind, p, place_yaw, dg.id]); w.snd("order", Vector2.INF)
	if not keep: cancel()

func _key(e: InputEventKey) -> void:
	var k := e.keycode
	if k == KEY_ESCAPE:
		if not cancel(): pause(true)
	elif k == KEY_TAB: place_yaw = wrapf(place_yaw + PI * 0.25, 0, TAU)
	elif k == KEY_P or k == KEY_PAUSE: hold(not holding)
	elif k == KEY_W: view(true)
	elif k == KEY_SPACE: cam.at = w.last_alert; cam.want = minf(cam.want, 90.0)
	elif k == KEY_DELETE: sell()
	elif k >= KEY_1 and k <= KEY_9:
		if e.ctrl_pressed: groups[k] = sel.duplicate()
		elif groups.has(k):
			var l: Array = groups[k].filter(func(x): return is_instance_valid(x) and not x.dead); select(l)
			if not l.is_empty() and Time.get_ticks_msec() - last_key.get(k, 0) < 400: cam.at = l[0].p2
			last_key[k] = Time.get_ticks_msec()
	else:
		var c := OS.get_keycode_string(k)
		for n in Data.POWERS: if Data.POWERS[n].key == c and (me().powers.has(n) or me().points >= Data.POWERS[n].cost): power(n); return
		if sel.is_empty(): return
		var s := sel[0]
		if s is Building and s.done:
			for n in Data.UNITS: if Data.UNITS[n].from == s.kind and Data.UNITS[n].key == c: train(n); return
		elif s.kind == "digger" and units().all(func(x): return x.kind == "digger"):
			for n in Data.BUILDINGS: if Data.BUILDINGS[n].key == c: start_place(n); return
		elif c == "A": aim = "amove"
		elif c == "S" or c == "G": stop()
		elif c == "R": reverse()
		elif c == "E": smoke()
		elif c == "F": fly()
		elif c == "D": toggle_auto()

const HINTS := {"amove": "Attack where?", "reverse": "Reverse to where? The front keeps facing the enemy", "smoke": "Smoke where?     E again: right here, around the units"}
func _process(dt: float) -> void:
	if w == null: return
	for i in range(marks.size() - 1, -1, -1): marks[i][1] -= dt; if marks[i][1] <= 0: marks.remove_at(i)
	var n := sel.size(); sel = sel.filter(func(e): return is_instance_valid(e) and not e.dead)
	if sel.size() != n: hud.sig = ""
	if flying: _fly(dt); return
	if viewing: view_t -= dt; if view_t <= 0.0: view_t = 0.2; _show_view()
	w.look.follow(cam.dist)
	hud.hint.text = HINTS[aim] if HINTS.has(aim) else ("%s: click the target" % Data.POWERS[aim].name if aim != "" else ("Click to build    Tab turns it    Shift keeps building" if place_kind != "" else ""))
	if viewing and hud.hint.text == "": hud.hint.text = "Select a unit to see what it sees" if sel.is_empty() else "Blue: seen     Green: can also be shot at"
	if ended or paused: return
	var vs := get_viewport().get_visible_rect().size; var m := mouse(); var v := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if Cfg.on("mod_edge") and get_window().has_focus() and not pressing and Rect2(-2, -2, vs.x + 4, vs.y + 4).has_point(m) and not autotest:
		if m.x < 4: v.x -= 1
		elif m.x > vs.x - 5: v.x += 1
		if m.y < 4: v.y -= 1
		elif m.y > vs.y - 5: v.y += 1
	if sel.is_empty(): cam.yaw += (float(Input.is_physical_key_pressed(KEY_Q)) - float(Input.is_physical_key_pressed(KEY_E))) * dt * 1.4
	if v != Vector2.ZERO: cam.pan(v.limit_length() * dt * 1.1)
	hover = pick(m) if get_viewport().gui_get_hovered_control() == null else null
	if ghost:
		var p := mouse_ground().snapped(Vector2.ONE); ghost.position = w.land.pos3(p); ghost.rotation.y = place_yaw; var ok := w.can_place(place_kind, p, place_yaw, w.me); ghost_mat.albedo_color = Color(0.4, 0.9, 0.5, 0.45) if ok else Color(0.95, 0.25, 0.2, 0.45); ghost_mat.emission = ghost_mat.albedo_color * 0.4

# --- pause and end ---------------------------------------------------------------------------------------

## Stops the battle but not the player: look around, select and give orders. Only against the computer.
func hold(on: bool) -> void:
	if on == holding: return
	if on and w.net_on: w.say(w.me, "No pause in a network game"); return
	if on and (ended or w.over or flying): return
	holding = on; get_tree().paused = on or (paused and not w.net_on); hud.sig = ""

## Vision view: colours the ground the selected units really see.
func view(on: bool) -> void:
	if on == viewing: return
	viewing = on; view_t = 0.0
	if not on: w.land.show_view(PackedByteArray(), PackedByteArray())
func _show_view() -> void:
	var l := sel.filter(func(e): return e.team == w.me and not e.dead); if l.is_empty(): w.land.show_view(PackedByteArray(), PackedByteArray()); return
	var v := w.view_of(l); w.land.show_view(v[0], v[1])
func _notification(n: int) -> void: if n == NOTIFICATION_APPLICATION_FOCUS_OUT and viewing: view(false)      # the key may be let go elsewhere

func pause(on: bool) -> void:
	paused = on; view(false); turn_p = Vector2.INF
	if not w.net_on: get_tree().paused = on or holding
	if pause_ui: pause_ui.queue_free(); pause_ui = null
	if not on: insignia(); return
	var l := [["Continue", func(): pause(false)], ["Settings", _settings]]
	if not w.net_on: l.append(["Restart", _sure.bind("Restart this battle?", func(): again.emit())])
	l.append(["Main menu", _sure.bind("Leave this battle?" if not w.net_on else "Leave this battle? The computer takes over your army.", func(): leave.emit())])
	l.append(["Exit game", _sure.bind("Exit to Windows?", func(): quit.emit())])
	pause_ui = _sheet("Menu" if w.net_on else "Paused", "The battle goes on" if w.net_on else "", l)

func _sure(q: String, f: Callable) -> void:
	if pause_ui: pause_ui.queue_free()
	pause_ui = _sheet(q, "", [["Yes", _yes.bind(f)], ["No", _no]])
func _yes(f: Callable) -> void: get_tree().paused = false; f.call()
func _no() -> void:
	if ended: pause(false); _score()
	else: pause(true)

func _settings() -> void:
	var s := SettingsUI.new(); var c := CenterContainer.new(); c.theme = UI.theme; c.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(s); hud.add_child(c); pause_ui.visible = false; s.closed.connect(func(): c.queue_free(); if pause_ui: pause_ui.visible = true)

func _sheet(title: String, text: String, bs: Array) -> Control:
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.45); bg.set_anchors_preset(Control.PRESET_FULL_RECT); bg.theme = UI.theme; var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); bg.add_child(c); var p := PanelContainer.new(); c.add_child(p); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); p.add_child(v)
	var t := UI.label(title, 40); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	if text != "": v.add_child(UI.label(text, 20, UI.DIM))
	for b in bs: v.add_child(UI.button(b[0], b[1]))
	hud.add_child(bg); return bg

func _ended(win: bool) -> void:
	if ended: return
	if flying: land_view()
	cancel(); hold(false); view(false); turn_p = Vector2.INF
	if pause_ui: pause(false)
	ended = true; won = win; w.snd("rank" if win else "alarm", Vector2.INF); await get_tree().create_timer(2.5).timeout; _score()

func _score() -> void:
	var p := me(); var l := []
	if not w.net_on: l.append(["Play again", func(): again.emit()])
	l.append(["Main menu", func(): leave.emit()]); l.append(["Exit game", _sure.bind("Exit to Windows?", func(): quit.emit())])
	pause_ui = _sheet("Victory" if won else "Defeat", "Time  %d:%02d\nEnemies destroyed  %d\nLosses  %d\nMoney earned  $%d" % [int(w.time) / 60, int(w.time) % 60, p.killed, p.lost, p.earned], l)
