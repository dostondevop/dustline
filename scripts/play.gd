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
var paused := false
var won := false
var autotest := false

func setup(c: Dictionary) -> void:
	w = World.new(); add_child(w); w.setup(c)
	w.look = Look.new(); w.add_child(w.look); w.look.setup(w.land.biome, w.land.season); w.look.set_dark(w.dark, w.am); var st := Steady.new(); st.look = w.look; st.land = w.land; add_child(st); w.piloted.connect(_piloted)
	cam = CameraRig.new(); cam.land = w.land; cam.at = w.players[w.me].home + Vector2(6, -4); w.add_child(cam); w.cam = cam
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
	if not sel.is_empty() and sel[0] is Unit and own(sel[0]) and not add: var u: Unit = sel[0]; hud.radio.answer("pick", u.kind)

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

func order_at(p: Vector2, e: Ent, attack := false) -> bool:
	var u := units().filter(func(x): return x.team == w.me)
	if u.is_empty():
		for b in sel: if b is Building and own(b): b.rally = p; w.cmd("rally", [b.id, p]); mark(p, UI.GREEN)
		return false
	w.snd("order", Vector2.INF)
	if not attack and not (e and w.foe(e.team, w.me)) and e is Building and Shelter.may_enter(w, e, w.me) and u.any(func(x): return x.inf): hud.radio.say("enter")
	else: hud.radio.answer("attack" if attack or (e and w.foe(e.team, w.me)) else "move", u[0].kind)
	if e is Building and Shelter.owner(e) >= 0 and w.foe(Shelter.owner(e), w.me): attack = true
	if e and e is Unit and e.down > 0.0 and not w.foe(e.team, w.me) and u.any(func(x): return x.inf): w.cmd("aid", [ids(u.filter(func(x): return x.inf)), e.id]); mark(e.p2, UI.GREEN); return false
	if e and e is Unit and e.team == w.me and e.data.has("carry") and u.any(func(x): return x.inf and x != e): w.cmd("enter", [ids(u.filter(func(x): return x.inf)), e.id]); mark(e.p2, UI.GREEN); return false
	if e and (w.foe(e.team, w.me) or (e.team == World.NOBODY and attack)): w.cmd("attack", [ids(u), e.id]); mark(e.p2, UI.RED); return false
	if e is Building and w.mine(e) and (not e.done or e.hp < e.maxhp):
		var dg := u.filter(func(x): return x.data.has("builder"))
		if not dg.is_empty(): w.cmd("work", [ids(dg), e.id]); mark(e.p2, UI.GOLD); return false
	if e is Building and Shelter.may_enter(w, e, w.me):
		var so := u.filter(func(x): return x.inf)
		if not so.is_empty(): w.cmd("enter", [ids(so), e.id]); mark(e.p2, UI.GREEN); u = u.filter(func(x): return not x.inf); if u.is_empty(): return false
	var tr := u.filter(func(x): return x.data.has("haul"))
	if e is Building and own(e) and e.kind == "depot" and not tr.is_empty(): w.cmd("home", [ids(tr)]); u = u.filter(func(x): return not x.data.has("haul")); tr = []
	for d in w.dumps:
		if d.p.distance_to(p) < 7.0 and d.left > 0 and not tr.is_empty(): w.cmd("gather", [ids(tr), d.i]); mark(d.p, UI.GOLD); u = u.filter(func(x): return not x.data.has("haul")); break
	for k in w.wrecks:
		if k.p.distance_to(p) < 3.5 and k.t > 0 and k.value > 0:
			var dg := u.filter(func(x): return x.data.has("builder"))
			if not dg.is_empty(): w.cmd("salvage", [[dg[0].id], k.id]); u.erase(dg[0]); mark(k.p, UI.GOLD); break
	if u.is_empty(): return false
	w.cmd("move", [ids(u), p, attack]); mark(p, UI.RED if attack else UI.GREEN); return true

func own_units() -> Array: return units().filter(func(x): return x.team == w.me)
func reverse() -> void: if own_units().any(func(x): return x.can_reverse()): cancel(); aim = "reverse"
func reverse_to(p: Vector2) -> void:
	var u := own_units(); if u.is_empty(): return
	w.cmd("reverse", [ids(u), p]); mark(p, UI.GOLD); w.snd("order", Vector2.INF); hud.radio.answer("move", u[0].kind)

## Direction chosen by dragging the right button, or INF if it was only a click.
var turn_p := Vector2.INF         # the right button is down on this spot
var turn_m := Vector2.ZERO
var turn_attack := false
func turn_yaw() -> float:
	if turn_p == Vector2.INF or mouse().distance_to(turn_m) < 22.0: return INF
	var d := mouse_ground() - turn_p; return atan2(-d.x, -d.y) if d.length() > 1.5 else INF

## Vision view: colours the ground the selected units really see and can shoot at, as long as W is held.
var viewing := false
var view_t := 0.0
func view(on: bool) -> void:
	if on == viewing: return
	viewing = on; view_t = 0.0; seeing = {}
	if not on: w.land.show_view(PackedByteArray(), PackedByteArray())
var seeing := {}                  # the picture being worked out, a little in every frame
func _show_view() -> void:
	var l := sel.filter(func(e): return e.team == w.me and not e.dead); if l.is_empty(): w.land.show_view(PackedByteArray(), PackedByteArray()); seeing = {}; view_t = 0.1; return
	if seeing.is_empty(): seeing = w.view_new(l)
	if w.view_go(seeing, 3000): w.land.show_view(seeing.sees, seeing.hits); seeing = {}; view_t = 0.3
func _notification(n: int) -> void: if n == NOTIFICATION_APPLICATION_FOCUS_OUT and viewing: view(false)      # the key may be let go elsewhere

func click_ground(p: Vector2) -> void:
	if aim == "amove": order_at(p, null, true)
	elif aim == "reverse": reverse_to(p)
	elif aim.begins_with("s:"): _use(aim.substr(2), p, pick(mouse()))
	elif aim.begins_with("super:"): w.cmd("super", [int(aim.substr(6)), p]); mark(p, UI.RED)
	elif aim == "scout":
		var o := units().filter(func(x): return x.kind == "droneop"); if not o.is_empty(): w.cmd("scout", [o[0].id, p]); mark(p, UI.GOLD)
	elif aim == "capture":
		var e := pick(mouse()); if e is Building and w.foe(e.team, w.me): w.cmd("capture", [ids(units()), e.id]); mark(e.p2, UI.GOLD)
	elif Data.POWERS.has(aim): w.cmd("power", [aim, p]); mark(p, UI.GOLD)
	aim = ""

func power(k: String) -> void:
	if not me().powers.has(k): w.cmd("buy", [k]); return
	if me().powers[k] <= 0.0 and Data.POWERS[k].has("cool"): cancel(); aim = k

## Use an ability: at once, on a place, or on somebody.
func skill(n: String) -> void:
	if Army.ABIL[n].at == "": _use(n, sel[0].p2, null)
	else: cancel(); aim = "s:" + n
func _use(n: String, p: Vector2, e: Ent) -> void:
	if Army.ABIL[n].at == "ent" and (e == null or not w.foe(e.team, w.me)): w.say(w.me, "Click on an enemy"); return
	w.cmd("skill", [ids(units()), n, p, e.id if e else 0]); mark(p, UI.GOLD)
func ready_skill(n: String) -> bool: return units().any(func(u): return u.data.get("abil", []).has(n) and u.abil_cd.get(n, 0.0) <= w.time and u.inside == null)
func aim_radius() -> float:
	if aim.begins_with("s:"): return {"stun": 7.0, "smoke": 8.5, "pulse": 15.0, "callair": 12.0, "layline": 6.0}.get(aim.substr(2), 3.0)
	if aim.begins_with("super:"): var b := w.get_ent(int(aim.substr(6))); return Army.SUPER[b.data.super[0]].r if b else 10.0
	return 14.0 if aim == "scout" else Data.POWERS.get(aim, {}).get("r", 3.0)

func aim_name() -> String:
	if aim.begins_with("s:"): return Army.ABIL[aim.substr(2)].name
	if aim.begins_with("super:"): return "Superweapon"
	return {"scout": "Scout drone", "capture": "Capture building"}.get(aim, Data.POWERS.get(aim, {}).get("name", ""))

func train(k: String) -> void:
	if sel.size() > 0 and sel[0] is Building: w.cmd("train", [sel[0].id, k]); hud.sig = ""
func untrain(b: Building, i: int) -> void: w.cmd("untrain", [b.id, i]); hud.sig = ""
func sell() -> void:
	if sel.size() == 1 and sel[0] is Building and own(sel[0]): var b := sel[0]; select([]); w.cmd("sell", [b.id])
func empty() -> void:
	var l := {}
	for e in sel:
		if e is Building: l[e.id] = true
		elif e.inside: l[e.inside.id] = true
		elif not e.holds.is_empty(): l[e.id] = true
	for i in l: w.cmd("empty", [i])
func stop() -> void: w.cmd("stop", [ids(units())])
func ready_op() -> Unit:
	for e in sel: if e is Unit and e.kind == "droneop" and not e.dead and e.drone_cd <= 0.0 and e.drone == null: return e
	return null
func toggle_auto() -> void:
	var on := not sel.any(func(x): return x.kind == "droneop" and x.auto_drone); var l := sel.filter(func(x): return x.kind == "droneop")
	for x in l: x.auto_drone = on
	w.cmd("auto", [ids(l), on]); hud.sig = ""

func start_place(k: String) -> void:
	var d: Dictionary = me().eff(k)
	if me().money < d.cost: w.say(w.me, "Not enough money"); return
	if d.has("needs") and not w.has(w.me, d.needs): w.say(w.me, "Build this first: %s" % me().eff(d.needs).name); return
	cancel(); place_kind = k; shape = 0 if Data.BUILDINGS[k].has("dig") else 1; ghost = Node3D.new(); w.add_child(ghost); ghost_mat = StandardMaterial3D.new(); ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ghost_mat.emission_enabled = true; var m := Art.get_model(Models.look_of(k, me().d.of), 1)
	var h := MeshInstance3D.new(); h.mesh = m.hull; h.material_override = ghost_mat; ghost.add_child(h); ghost.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; ghost.position.y = -90

## Space holds the battle still. You can look round and give orders; they start when it goes on.
var still := false
func calm() -> void:
	still = not still; w.set_physics_process(not still); Engine.time_scale = 1.0; w.say(w.me, "Time stands still. Space goes on" if still else "The battle goes on")

func cancel() -> bool:
	line_a = Vector2.INF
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
	view(false); turn_p = Vector2.INF; ship = d; ship.body.visible = false; flying = true; dead_t = -1.0
	cam.locked = true; cam.fov = 92.0; cam.near = 0.12; hud.root.visible = false; hud.feed.visible = true; hud.osd_show(true)
	if not autotest: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.radio.say("fly"); fly_snd = AudioStreamPlayer.new(); fly_snd.stream = Snd.loop("fly"); fly_snd.volume_db = -14; add_child(fly_snd); fly_snd.play()

func land_view() -> void:
	flying = false; dead_t = -1.0; cam.locked = false; cam.fov = 26.0; cam.near = 0.5; hud.root.visible = true; hud.feed.visible = false; hud.osd_show(false); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(ship) and not ship.dead: ship.body.visible = true; w.cmd("unpilot", [ship.id]); ship.pilot = false
	if fly_snd: fly_snd.queue_free(); fly_snd = null

func _fly(dt: float) -> void:
	var m: ShaderMaterial = hud.feed.material; w.look.follow(0, true)
	if not is_instance_valid(ship) or ship.dead:
		if dead_t < 0.0: dead_t = 0.0; w.snd("static", Vector2.INF); if fly_snd: fly_snd.stop()
		dead_t += dt; m.set_shader_parameter("dead", clampf(dead_t * 5.0, 0.0, 1.0)); m.set_shader_parameter("signal", 0.1); hud.osd_mid.text = ""; hud.osd.text = ""; hud.osd_low.text = Lang.t("NO SIGNAL"); hud.cross.visible = false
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
	hud.osd_low.text = "%.1f V    %d M    %02d:%02d%s" % [volt, int(dist), fl / 60, fl % 60, "\n" + Lang.t("LOW BATTERY") if ship.life < 10.0 and fmod(w.time, 0.8) < 0.5 else ("\n" + Lang.t("WEAK SIGNAL") if s < 0.3 and fmod(w.time, 0.8) < 0.5 else ("\n" + Lang.t("Mouse steers   W S speed   Click explodes   Esc autopilot") if ship.age < 7.0 else ""))]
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
				if place_kind != "":
					if Data.BUILDINGS[place_kind].has("line"): line_a = Dig.snap(w, w.me, place_kind, mouse_ground()); drawn = PackedVector2Array([line_a]); line_key = ""
					else: _place(e.shift_pressed)
					return
				if aim != "": click_ground(mouse_ground()); return
				pressing = true; drag = false; d0 = e.position; d1 = d0
				if e.double_click:
					var c := pick(e.position); pressing = false
					if own(c): select(w.ents.filter(func(x): return x.team == w.me and x.kind == c.kind and x.visible and get_viewport().get_visible_rect().has_point(cam.unproject_position(x.position))))
			elif line_a != Vector2.INF:
				var a := line_a; line_a = Vector2.INF; if place_kind != "": _place(e.shift_pressed, a)
			elif pressing:
				pressing = false
				if drag:
					drag = false; var r := Rect2(d0, d1 - d0).abs(); var l := w.ents.filter(func(x): return x.team == w.me and x is Unit and not x.hid and not x.data.has("cross") and r.has_point(cam.unproject_position(x.mid())))
					var more := []
					for u in l: for q in squad(u): if not more.has(q): more.append(q)
					var fight := more.filter(func(x): return not x.data.has("haul") and not x.data.has("builder")); select(fight if not fight.is_empty() else more, e.shift_pressed)
				else:
					var c := pick(e.position)
					if c is Building and c.civ: select(Shelter.people(c).filter(own), e.shift_pressed); return
					select(squad(c) if own(c) else [], e.shift_pressed)
		MOUSE_BUTTON_RIGHT:
			if e.pressed:
				if cancel(): return
				var p := mouse_ground(); turn_p = p if order_at(p, pick(e.position), e.ctrl_pressed) else Vector2.INF; turn_m = mouse(); turn_attack = e.ctrl_pressed
			elif turn_p != Vector2.INF:
				var yaw := turn_yaw(); var u := own_units(); var at := turn_p; turn_p = Vector2.INF
				if yaw != INF and not u.is_empty(): w.cmd("face", [ids(u), at, turn_attack, e.alt_pressed, yaw])

var line_a := Vector2.INF
var drawn := PackedVector2Array()                          # the way the mouse went
var shape := 0                                             # Dig.SHAPES
var line_key := ""
var line_mesh: MeshInstance3D
func _line(to: Vector2) -> PackedVector2Array: return Dig.face_out(Dig.lay(place_kind, line_a if line_a != Vector2.INF else drawn[0], Dig.snap(w, w.me, place_kind, to), shape, drawn), me().home)
## The planned line on the ground: green where it can be dug, red where not.
func _show_line() -> void:
	if line_mesh == null:
		line_mesh = MeshInstance3D.new(); line_mesh.mesh = ImmediateMesh.new(); line_mesh.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var lm := StandardMaterial3D.new(); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; lm.vertex_color_use_as_albedo = true; lm.cull_mode = BaseMaterial3D.CULL_DISABLED; line_mesh.material_override = lm; w.add_child(line_mesh)
	var on := line_a != Vector2.INF and place_kind != "" and drawn.size() > 0; var p := mouse_ground(); line_mesh.visible = on and line_a.distance_to(p) > 2.0; if ghost: ghost.visible = not line_mesh.visible
	if not on: return
	if p.distance_to(drawn[-1]) > 1.0 and drawn.size() < 400: drawn.append(p)
	var key := "%s %d %s" % [p.snapped(Vector2(0.4, 0.4)), shape, place_kind]; if key == line_key: return
	line_key = key; var im: ImmediateMesh = line_mesh.mesh; im.clear_surfaces(); if not line_mesh.visible: return
	var j := _line(p); if j.size() < 2: return
	var hz: float = Data.BUILDINGS[place_kind].get("dig", Data.BUILDINGS[place_kind].size.y * 0.4); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); line_n = 0
	for i in j.size() - 1:
		var d := j[i + 1] - j[i]; var n := Vector2(d.y, -d.x).normalized(); var ok := w.can_place(place_kind, (j[i] + j[i + 1]) * 0.5, atan2(-d.y, d.x), w.me); var c := Color(0.35, 0.85, 0.5) if ok else Color(0.95, 0.25, 0.2); line_n += int(ok)
		for q in 6:
			var a := j[i] + d * (q / 6.0 + 0.004 * float(q == 0)); var b := j[i] + d * ((q + 1) / 6.0 - 0.010 * float(q == 5))
			for s in [[-hz, hz, 0.34], [hz, hz + 0.14, 0.95], [-hz - 0.05, -hz, 0.7]]:      # the thick edge is the side to shoot from
				im.surface_set_color(Color(c, s[2])); for v in [[a, s[0]], [b, s[0]], [b, s[1]], [a, s[0]], [b, s[1]], [a, s[1]]]: im.surface_add_vertex(w.land.pos3(v[0] + n * v[1]) + Vector3(0, 0.22, 0))
	im.surface_end()
var line_n := 0
func _place(keep: bool, from := Vector2.INF) -> void:
	var p := mouse_ground().snapped(Vector2.ONE); var dg: Unit = null; var bd := 1e9
	for u in w.ents: if u.team == w.me and u.data.has("builder") and (u.sel or not units().any(func(x): return x.data.has("builder"))): var d: float = u.p2.distance_to(p) + (60.0 if u.order == "build" else 0.0); if d < bd: bd = d; dg = u
	if dg == null: cancel(); return
	if from != Vector2.INF and from.distance_to(p) > 2.0 + 1.5 * float(shape != 3):
		w.cmd("line", [place_kind, _line(mouse_ground()), dg.id]); w.snd("order", Vector2.INF); hud.radio.say("build"); if not keep: cancel()
		return
	if not w.can_place(place_kind, p, place_yaw, w.me): w.say(w.me, "Can't build there" if place_kind != "yard" else "A shipyard needs deep water next to it"); return
	w.cmd("place", [place_kind, p, place_yaw, dg.id]); w.snd("order", Vector2.INF); hud.radio.say("build")
	if not keep: cancel()

func _key(e: InputEventKey) -> void:
	var k := e.keycode
	if k == KEY_ESCAPE:
		if not cancel(): pause(true)
	elif k == KEY_TAB and place_kind != "" and Data.BUILDINGS[place_kind].has("line") and (line_a != Vector2.INF or Data.BUILDINGS[place_kind].has("dig")): shape = (shape + 1) % Dig.SHAPES.size(); line_key = ""
	elif k == KEY_TAB: place_yaw = wrapf(place_yaw + PI * 0.25, 0, TAU)
	elif k == KEY_SPACE and not w.net_on: calm()
	elif k == KEY_SPACE: cam.at = w.last_alert; cam.want = minf(cam.want, 90.0)
	elif k == KEY_DELETE: sell()
	elif k == KEY_W: view(true)
	elif k >= KEY_1 and k <= KEY_9:
		if e.ctrl_pressed: groups[k] = sel.duplicate()
		elif groups.has(k):
			var l: Array = groups[k].filter(func(x): return is_instance_valid(x) and not x.dead); select(l)
			if not l.is_empty() and Time.get_ticks_msec() - last_key.get(k, 0) < 400: cam.at = l[0].p2
			last_key[k] = Time.get_ticks_msec()
	else:
		var c := OS.get_keycode_string(k)
		if hud.pw_open: for n in me().d.powers: if me().d.powers[n].key == c and (me().powers.has(n) or (me().points > 0 and me().can_buy(n))): power(n); return
		if c == "P" or k == KEY_QUOTELEFT: hud.pw_open = not hud.pw_open; return
		if sel.is_empty(): return
		var s := sel[0]
		if s is Building and s.done:
			for n in me().d.units: if me().d.units[n].from == s.kind and me().d.units[n].key == c: train(n); return
		elif s.data.has("builder") and units().all(func(x): return x.data.has("builder")):
			for n in me().d.buildings: if Army.FIELD.has(n) == hud.works and me().d.buildings[n].key == c: start_place(n); return
			if c == "Y": hud.flip()
		elif c == "A": aim = "amove"
		elif c == "S" or c == "G": stop()
		elif c == "F": fly()
		elif c == "D": toggle_auto()
		elif c == "R" and units().any(func(x): return x.kind == "droneop"): cancel(); aim = "scout"
		elif c == "R": reverse()
		elif c == "C" and units().any(func(x): return x.data.has("capture")): cancel(); aim = "capture"
		elif c == "U": empty()
		elif c == "T" or c == "V":
			var ab := {}; for x in sel: for q in x.data.get("abil", []): ab[q] = true
			var l := ab.keys(); if c == "T" and l.size() > 0: skill(l[0])
			elif c == "V" and l.size() > 1: skill(l[1])

func _process(dt: float) -> void:
	if w == null: return
	for i in range(marks.size() - 1, -1, -1): marks[i][1] -= dt; if marks[i][1] <= 0: marks.remove_at(i)
	var n := sel.size(); sel = sel.filter(func(e): return is_instance_valid(e) and not e.dead)
	if sel.size() != n: hud.sig = ""
	if flying: _fly(dt); return
	w.look.follow(cam.dist)
	if viewing: view_t -= dt; if view_t <= 0.0: _show_view()
	hud.hint.text = Lang.t("Attack where?") if aim == "amove" else (Lang.t("Reverse to where? The front keeps facing the enemy") if aim == "reverse" else (Lang.f("%s: click the target", Lang.t(aim_name())) if aim != "" else ((Lang.t("Click to build    Tab turns it    Shift keeps building") if not Data.BUILDINGS[place_kind].has("line") else Lang.f("Drag a line    Tab: %s    Shift keeps building", Lang.t(Dig.SHAPES[shape]))) if place_kind != "" else "")))
	if viewing and hud.hint.text == "": hud.hint.text = Lang.t("Select a unit to see what it sees") if sel.is_empty() else Lang.t("Blue: seen     Green: can also be shot at")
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
	if ghost or line_mesh: _show_line()
	if ghost:
		var p := mouse_ground().snapped(Vector2.ONE)
		ghost.position = w.land.pos3(p); ghost.rotation.y = place_yaw; var ok := w.can_place(place_kind, p, place_yaw, w.me); ghost_mat.albedo_color = Color(0.4, 0.9, 0.5, 0.45) if ok else Color(0.95, 0.25, 0.2, 0.45); ghost_mat.emission = ghost_mat.albedo_color * 0.4

# --- pause and end ---------------------------------------------------------------------------------------

func pause(on: bool) -> void:
	paused = on; view(false); turn_p = Vector2.INF
	if not w.net_on: get_tree().paused = on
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
	var s := SettingsUI.new(); var c := CenterContainer.new(); c.theme = UI.theme; c.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(s); hud.add_child(c); pause_ui.visible = false; s.closed.connect(func(): c.queue_free(); if pause_ui: pause_ui.visible = true); s.relang.connect(func(): c.queue_free(); hud.relang(); pause(true); _settings())

func _sheet(title: String, text: String, bs: Array, table: Control = null) -> Control:
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.45); bg.set_anchors_preset(Control.PRESET_FULL_RECT); bg.theme = UI.theme; var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); bg.add_child(c); var p := PanelContainer.new(); c.add_child(p); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); p.add_child(v)
	var t := UI.label(title, 40); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	if text != "": v.add_child(UI.label(text, 20, UI.DIM))
	for b in bs: var q := UI.button(b[0], b[1]); q.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(q)
	if table: v.add_child(table); v.move_child(table, 1)
	hud.add_child(bg); return bg

func _ended(win: bool) -> void:
	if ended: return
	if flying: land_view()
	cancel(); view(false); turn_p = Vector2.INF
	if pause_ui: pause(false)
	ended = true; won = win; w.snd("rank" if win else "alarm", Vector2.INF); hud.radio.free_at = 0.0; hud.radio.say("win" if win else "lose", true); await get_tree().create_timer(2.5).timeout; _score()

func _score() -> void:
	var l := []
	if not w.net_on: l.append(["Play again", func(): again.emit()])
	l.append(["Main menu", func(): leave.emit()]); l.append(["Exit game", _sure.bind("Exit to Windows?", func(): quit.emit())])
	pause_ui = _sheet("Victory" if won else "Defeat", "", l, _table())

## Everyone's numbers after the battle, best army first.
func _table() -> Control:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); var tl := UI.label(Lang.f("Battle time  %s", "%d:%02d" % [int(w.time) / 60, int(w.time) % 60]), 20, UI.DIM); tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(tl)
	var g := GridContainer.new(); g.columns = 7; g.add_theme_constant_override("h_separation", 34); g.add_theme_constant_override("v_separation", 8); v.add_child(g)
	for h in ["", "Trained", "Destroyed", "Lost", "Buildings", "Towns taken", "Earned"]: g.add_child(UI.label(h, 17, UI.DIM))
	var ps := w.players.filter(func(q): return q.on); ps.sort_custom(func(a, b): return int(w.side[a.id] == w.winner) * 1000000 + _sum(a)[1] > int(w.side[b.id] == w.winner) * 1000000 + _sum(b)[1])
	for q in ps:
		var n := UI.label("", 21, w.colors[q.id].lightened(0.45)); n.text = Lang.t(q.name); g.add_child(n); var s := _sum(q)
		for i in 6: var x := UI.label("$%d" % s[i] if i == 5 else str(s[i]), 21, UI.INK); x.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; g.add_child(x)
	return v
func _sum(q: P) -> Array: return q.tally if q.tally.size() == 6 else q.sums()
