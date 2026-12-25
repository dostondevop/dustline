class_name World
extends Node3D
## One battle for up to eight players. The host (or a single player) runs the rules here.
## On a joined PC the same class is a "puppet": it draws what the host reports and sends orders back.
signal message(text: String, at: Vector2, alert: bool)
signal ended(win: bool)
signal piloted(d: Drone)
const NOBODY := 8
const PALETTE: Array[Color] = [Color(0.10, 0.32, 0.72), Color(0.72, 0.10, 0.07), Color(0.12, 0.45, 0.16), Color(0.80, 0.50, 0.05), Color(0.42, 0.14, 0.60), Color(0.05, 0.48, 0.50), Color(0.78, 0.72, 0.12), Color(0.75, 0.32, 0.48)]
const COLOR_NAMES := ["Blue", "Red", "Green", "Orange", "Purple", "Teal", "Yellow", "Pink"]
var cfg := {}
var land: Terrain
var fx: FX
var look: Look
var cam: CameraRig
var audio: Snd
var lamps: Lamps
var colors: Array[Color] = []
var players: Array[P] = []
var me := 0
var puppet := false
var side := PackedInt32Array([0, 1, 2, 3, 4, 5, 6, 7, 8])
var sides: Array[int] = []
var ents: Array[Ent] = []
var by_id := {}
var next_id := 1
var grid := {}
var fine := {}                  # ground units in 4 m squares, for keeping apart
var foes := []                 # for each side: enemies it can see, in 24 m squares
var pace := 1                  # far units think every so many steps when there are very many
var shots := []
var dumps := []                # {p, left, full, node}
var towns := []                # {p, owner, prog, by, node}
var crates := []               # {id, p, value, node, chute}
var wrecks := []               # {id, p, node, value, t}
var corpses := []
var strikes := []              # planes in flight
var ruins := []
var street := []               # lamp posts
var zones := []                # for each side: map squares near its buildings
var time := 0.0
var dark := 0.0
var sight_mul := 1.0
var path_us := 0
var over := false
var winner := -1               # winning side
var slow_t := 0.0
var income_t := 0.0
var crate_t := 70.0
var squads := 0
var last_alarm := -99.0
var last_alert := Vector2.ZERO
var headless := false
var shot_count := 0
var ticks := 0
var events := []               # what happened since the last network message (host only)
var shot_log := []
var net_on := false
var smokes := []               # {k, p, r, t} clouds nobody can aim through
var smoky := false
var fields := []               # {k, p, r, t, dps, team} burning ground
var guards := []               # units that shoot missiles down
var jammers := []
var watches := []              # {side, p, r, t} places seen from above
var plans := []                # {t, f} things that happen later
var wires := []
var nets := []
var planes := []               # flyovers without bombs
var wounded := true            # soldiers may be saved by medics
var lying := []                # men waiting for help
var bubbles := []              # {u, s, t} words over men's heads
var _aura_t := 0.0

## The usual two-player setup against the computer.
static func duel(map := "river", season := "summer", tod := "day", diff := 1, ai_mask := 2) -> Dictionary:
	var l := []
	for i in Maps.def(map).players: l.append({"name": "You" if i == 0 else "Computer %d" % i, "color": i, "side": i, "ai": bool(ai_mask & (1 << i)), "diff": diff, "start": i, "on": i < 2})
	return {"map": map, "season": season, "time": tod, "players": l, "me": 0}

func setup(c: Dictionary) -> void:
	cfg = c; me = c.get("me", 0); puppet = c.get("puppet", false); net_on = c.get("net", false); headless = Cfg.headless
	Art.setup(c.season == "winter", Maps.def(c.map).biome, c.season)
	land = Terrain.new(); add_child(land); land.setup(c.map, c.season); sight_mul = Seasons.RULES[c.season].sight
	fx = FX.new(); add_child(fx); fx.setup(land)
	audio = Snd.new(); audio.w = self; add_child(audio)
	for i in 8:
		var p := P.new(); p.id = i; var s: Dictionary = c.players[i] if i < c.players.size() else {}; p.on = s.get("on", true) and not s.is_empty(); p.name = s.get("name", ""); p.start = s.get("start", i); side[i] = s.get("side", i); p.set_army(s.get("army", "uz"))
		colors.append(PALETTE[s.get("color", i)]); players.append(p); if p.on and not sides.has(side[i]): sides.append(side[i])
	colors.append(Color(0.62, 0.60, 0.55)); land.side_of = side; land.eye_side = side[me]; _hour(0.0)
	for i in 8: zones.append({}); foes.append({})
	for i in land.dumps_at.size():
		var n := MeshInstance3D.new(); n.mesh = Art.get_model("supply", 0).hull; n.position = land.pos3(land.dumps_at[i]); add_child(n)
		var full: int = [120, 160, 90][i % 3]; dumps.append({"p": land.dumps_at[i], "left": full, "full": full, "node": n, "i": i})
	for p in land.towns_at:
		var n := MeshInstance3D.new(); n.mesh = Art.get_model("flag", 0).hull; n.position = land.pos3(p); add_child(n); n.set_instance_shader_parameter("tint", Color(0.62, 0.6, 0.55, 0)); towns.append({"p": p, "owner": NOBODY, "prog": 0.0, "by": -1, "node": n})
	for h in land.houses_at: add_building(h.kind, NOBODY, h.p, h.rot, true)
	for t in land.trees: if t.k == "lamp": street.append(t)
	for i in 8: if players[i].on and not c.get("empty", false): _base(i)
	if not puppet: for i in 8: if players[i].on and c.players[i].get("ai", false): give_ai(i, c.players[i].get("diff", 1))
	if not headless: lamps = Lamps.new(); add_child(lamps); lamps.setup(self)
	events.clear(); refresh()
	for s in sides: _fog_side(s)
	_seen()

func _base(i: int) -> void:
	var b: Vector2 = land.BASES[players[i].start]; players[i].home = b; var yaw := atan2(b.x, b.y); var turn := roundf(yaw / (PI * 0.5)) * PI * 0.5; var f := func(v: Vector2) -> Vector2: return b + v.rotated(-turn)
	add_building("hq", i, b, PI, true)
	var pl := players[i]
	for k in 2: add_unit(pl.role("builder"), i, f.call(Vector2(-6 + k * 12, -15)), yaw)
	add_unit(pl.role("haul"), i, f.call(Vector2(-14, 6)), yaw); squads += 1
	for k in 4: add_unit(pl.role("takes"), i, f.call(Vector2(14 + k * 1.6, -14)), yaw).squad = squads

func give_ai(i: int, diff: int) -> void:
	var p := players[i]; p.ai = AI.new(); p.ai.setup(self, p, diff)

func foe(a: int, b: int) -> bool: return a != b and a < 8 and b < 8 and side[a] != side[b]
func mine(e: Ent) -> bool: return e.team < 8 and side[e.team] == side[me]
func eye(p: Vector2) -> bool: return not headless and land.visible_to(me, p)
func wet(p: Vector2) -> bool: return not land.ice and land.ground(p.x, p.y) < Terrain.WATER - 0.1 and not land.on_bridge(p.x, p.y)
func get_ent(id: int) -> Ent:
	var e: Variant = by_id.get(id); return e if is_instance_valid(e) and not e.dead else null
func ev(a: Array) -> void: if net_on and not puppet: events.append(a)

## Tell one player (or everyone with t = -1) something.
func say(t: int, text: String, p := Vector2.INF, alert := false) -> void:
	if t == me or t == -1: message.emit(text, p, alert)
	if t != me: ev(["say", t, text, p, alert])
func snd(n: String, p: Vector2, vol := 0.0) -> void:
	if not headless and (p == Vector2.INF or land.visible_to(me, p)): audio.play(n, p, cam, vol)
func ring_bell(t: int, n: String) -> void:
	if t == me: snd(n, Vector2.INF)
	else: ev(["bell", t, n])

func _reg(e: Ent, id: int) -> void:
	if id > 0: next_id = maxi(next_id, id + 1)
	else: id = next_id; next_id += 1
	e.id = id; by_id[id] = e

func add_building(k: String, t: int, p: Vector2, yaw: float, ready := false, id := 0) -> Building:
	var b := Building.new(); _reg(b, id); add_child(b); b.setup(self, k, t, p, yaw, ready); ents.append(b); if ready and b.data.has("open"): works_changed()
	_stand(b, true); ev(["b", k, t, b.id, p, yaw, ready]); return b

func add_unit(k: String, t: int, p: Vector2, yaw := 0.0, id := 0) -> Unit:
	var u: Unit = Air.new() if Data.UNITS[k].get("layer", "") == "air" else Unit.new(); _reg(u, id); add_child(u); u.setup(self, k, t, p, yaw); ents.append(u); u.reset_physics_interpolation(); u.visible = mine(u) or land.visible_to(me, p); ev(["u", k, t, u.id, p, yaw]); return u

func spawn_drone(t: int, p: Vector3, tg: Ent, op: Unit, pilot := false, id := 0) -> Drone:
	var d := Drone.new(); _reg(d, id); add_child(d); d.setup(self, t, p, tg, op); d.pilot = pilot; ents.append(d); d.reset_physics_interpolation(); ev(["d", t, d.id, p, op.id if op else 0, pilot])
	if pilot and t == me: piloted.emit(d)
	return d

func gone(e: Ent) -> void:
	if e is Unit and is_instance_valid(e.inside): e.inside.holds.erase(e)
	if not e.holds.is_empty(): Shelter.empty(self, e)
	e.dead = true; e.sel = false; ents.erase(e); by_id.erase(e.id); lying.erase(e); ev(["g", e.id]); e.queue_free()

func near(p: Vector2, rad: float) -> Array[Ent]:
	var out: Array[Ent] = []; var x0 := floori((p.x - rad) * 0.1); var x1 := floori((p.x + rad) * 0.1); var y1 := floori((p.y + rad) * 0.1)
	for j in range(floori((p.y - rad) * 0.1), y1 + 1):
		for i in range(x0, x1 + 1):
			var l: Variant = grid.get(j * 1000 + i)
			if l == null: continue
			for e in l:
				if is_instance_valid(e) and not e.dead and e.p2.distance_squared_to(p) < (rad + e.r) * (rad + e.r): out.append(e)
	return out

func refresh() -> void:
	grid.clear(); fine.clear(); var n := 0
	for e in ents:
		if e.hid: n += 1; continue
		if not e.is_b:
			n += 1
			if e.layer == "" and e.armor != "drone":
				var f := floori(e.p2.y * 0.25) * 4096 + floori(e.p2.x * 0.25); var q: Variant = fine.get(f)
				if q == null: fine[f] = [e]
				else: q.append(e)
		var c := floori(e.p2.y * 0.1) * 1000 + floori(e.p2.x * 0.1); var l: Variant = grid.get(c)
		if l == null: grid[c] = [e]
		else: l.append(e)
	pace = (1 if n < 200 else (2 if n < 480 else 3)) + (1 if n > 120 and load_ms > 13.0 else 0)

## Enemies a side can see right now. Rebuilt together with its fog.
func _foe_side(s: int) -> void:
	var g := {}
	for e in ents:
		if e.hid or e.dead: continue
		var own: int = e.team
		if own > 7:                                          # a house counts as an enemy while enemy soldiers hold it
			if not e.is_b or e.holds.is_empty(): continue
			own = Shelter.owner(e); if own < 0: continue
		if side[own] == s or not land.visible_to_side(s, e.p2) or e.hidden_from(s): continue
		var c := floori(e.p2.y / 24.0) * 1000 + floori(e.p2.x / 24.0); var l: Variant = g.get(c)
		if l == null: g[c] = [e]
		else: l.append(e)
	foes[s] = g

## Visible enemies around p, nearest squares first. Stops after a good handful.
func foes_near(team: int, p: Vector2, rad: float, enough := 22) -> Array[Ent]:
	var out: Array[Ent] = []; var g: Dictionary = foes[side[team]]
	if g.is_empty(): return out
	var cx := floori(p.x / 24.0); var cy := floori(p.y / 24.0); var rings := ceili(rad / 24.0)
	if g.size() < (2 * rings + 1) * (2 * rings + 1) / 2:        # few squares in use: look at those
		for c in g:
			var j := floori((c + 500) / 1000.0); var i: int = c - j * 1000
			if maxi(absi(i - cx), absi(j - cy)) <= rings: _pick_near(g[c], p, rad, out)
		return out
	for k in rings + 1:
		for j in range(-k, k + 1):
			var st := 1 if absi(j) == k or k == 0 else 2 * k
			for i in range(-k, k + 1, st):
				var l: Variant = g.get((cy + j) * 1000 + cx + i)
				if l != null: _pick_near(l, p, rad, out)
		if out.size() >= enough: break
	return out
func _pick_near(l: Array, p: Vector2, rad: float, out: Array[Ent]) -> void:
	for e in l:
		if is_instance_valid(e) and not e.dead and e.p2.distance_squared_to(p) < (rad + e.r) * (rad + e.r): out.append(e)

var load_ms := 0.0             # what a step has been costing lately; a slow processor lets far units think less often
func _physics_process(dt: float) -> void:
	var t := Time.get_ticks_usec(); step(dt); load_ms = lerpf(load_ms, (Time.get_ticks_usec() - t) / 1000.0, 0.04)

func step(dt: float) -> void:
	time += dt; ticks += 1; path_us = 0; refresh(); _hour(dt)
	if puppet:
		if players[me].dirty: players[me].dirty = false; for e in ents: if e.team == me and not (e is Drone): e.fit()
		for e in ents: if not e.dead: e.puppet_tick(dt)
	else:
		for p in players: p.clock = time
		for e in ents.duplicate():
			if e.dead: continue
			var n: int = e.every()
			if n > 1 and (ticks + e.id) % n != 0:
				if e.glide != Vector3.ZERO: e.position += e.glide
				continue
			if not is_instance_valid(e.target): e.target = null       # it may have been removed since last step
			e.beat = n; e.call("tick", dt * n)
	_aura_t -= dt
	if _aura_t <= 0.0 and not puppet: _aura_t = 0.5; Skills.auras(self)
	if not smokes.is_empty() or not fields.is_empty(): Skills.step_clouds(self, dt)
	for i in range(plans.size() - 1, -1, -1): if plans[i].t <= time: var pn: Dictionary = plans[i]; plans.remove_at(i); pn.f.call()
	_shots(dt); _air(dt); _crates(dt)
	if puppet:
		if ticks % 8 == 0: _fog_side(side[me]); _seen()
	else:
		var k := maxi(8, sides.size()); if ticks % k < sides.size(): _fog_side(sides[ticks % k])
		if ticks % 8 == 7: _seen()
	slow_t -= dt
	if slow_t <= 0.0:
		slow_t = 0.5; _zones()
		if not puppet: _towns(0.5); _check()
	if not puppet:
		income_t += dt
		if income_t >= Data.TOWN_EVERY:
			income_t = 0.0
			for d in dumps: if d.left < d.full and d.left > 0 or (d.left == 0 and randf() < 0.3): d.left += 1; show_dump(d)
			for t in towns: if t.owner < 8: players[t.owner].earn(Data.TOWN_INCOME * (1.5 if players[t.owner].flag("silk") else 1.0))
	for p in players:
		if not p.on: continue
		for k in p.powers: p.powers[k] = maxf(0.0, p.powers[k] - dt)
		if p.ai and not over and not p.out and not puppet: p.ai.tick(dt)
	_remains(dt)

## Fixed hour, or a full day every ten minutes. am = 1 means the light is that of a morning.
var am := 0.0
func _hour(_dt: float) -> void:
	var k := 0.0
	match cfg.time:
		"night": k = 1.0
		"evening": k = 0.42
		"morning": k = 0.24; am = 1.0
		"dusk": k = 0.60
		"cycle": k = smoothstep(-0.35, 0.35, -cos((time / 600.0 + 0.36) * TAU)); am = maxf(0.0, -sin((time / 600.0 + 0.36) * TAU))
	dark = k
	if look: look.set_dark(k, am)

func sight_of(e: Ent) -> float:
	if e.is_b and not e.done: return 14.0
	return e.sight * sight_mul * (1.0 - dark * (0.12 if e.lit or e.is_b else 0.32))

func _fog_side(s: int) -> void:
	var eyes := []
	for e in ents: if e.team < 8 and side[e.team] == s: eyes.append([e.p2, sight_of(e)])
	for tw in towns: if tw.owner < 8 and side[tw.owner] == s: eyes.append([tw.p, 36.0])
	for i in range(watches.size() - 1, -1, -1):
		var q: Dictionary = watches[i]
		if q.t < time: watches.remove_at(i)
		elif q.side == s:
			eyes.append([q.p, q.r])
			for e in near(q.p, q.r): if e.cloaked: e.spotted |= 1 << s
	land.update_fog(s, eyes); _foe_side(s)

## What the vision view shows: [seen, can be shot at] for these units, by the same rules the battle uses:
## range, walls, hills and smoke. Units standing close together look the same way, so one of them is enough.
## It is worked out in small pieces: view_go(view_new(units), microseconds) until it says true.
func view_of(list: Array) -> Array: var v := view_new(list); view_go(v, 1 << 40); return [v.sees, v.hits]
func view_new(list: Array, most := 12) -> Dictionary:
	var eyes := []; var guns := []; var done := {}
	for e in list:
		eyes.append([e.p2, sight_of(e)]); if e.weap.is_empty() or (e.is_b and not e.done) or e.weap.has("only_air"): continue
		var key := "%d %d %d %s" % [int(e.p2.x / 8.0), int(e.p2.y / 8.0), int(e.reach()), e.weap.has("arc")]
		if not done.has(key) and guns.size() < most: done[key] = true; guns.append(e)
	var sees := land.look(eyes); var hits := PackedByteArray(); hits.resize(sees.size()); return {"sees": sees, "hits": hits, "guns": guns, "row": -1}
func view_go(v: Dictionary, us: int) -> bool:
	var t0 := Time.get_ticks_usec(); var n: int = land.fn; var ours: PackedByteArray = land.fog[side[me]]; var hits: PackedByteArray = v.hits; var sees: PackedByteArray = v.sees; var guns: Array = v.guns
	while not guns.is_empty():
		if not is_instance_valid(guns[0]) or guns[0].dead: guns.pop_front(); v.row = -1; continue
		var e: Ent = guns[0]
		var far := e.reach(); var least: float = e.weap.get("min", 0.0); var over: bool = e.weap.has("arc"); var from := e.muzzle(); var skip: int = e.inside.id if e is Unit and e.inside else e.id
		for j in range(maxi(v.row, maxi(0, int((e.p2.y - far + Terrain.HALF) * 0.25))), mini(n, int((e.p2.y + far + Terrain.HALF) * 0.25) + 1)):
			if Time.get_ticks_usec() - t0 > us: v.row = j; v.hits = hits; v.sees = sees; return false
			for i in range(maxi(0, int((e.p2.x - far + Terrain.HALF) * 0.25)), mini(n, int((e.p2.x + far + Terrain.HALF) * 0.25) + 1)):
				var k := j * n + i; if hits[k] > 0 or ours[k] == 0: continue          # nobody on our side sees it, so nobody can aim there
				var q := Vector2((i + 0.5) * 4.0 - Terrain.HALF, (j + 0.5) * 4.0 - Terrain.HALF); var d := q.distance_to(e.p2); if d > far or d < least: continue
				if smoky and veiled(e.p2, q): continue
				if not over: var st := stopped(from, land.pos3(q) + Vector3(0, 1.3, 0), skip, 0); if not st.is_empty() and Vector2(st[0].x, st[0].z).distance_to(q) > 4.0: continue
				hits[k] = 255; sees[k] = 255
		guns.pop_front(); v.row = -1
	v.hits = hits; v.sees = sees; return true

func _seen() -> void:
	if headless: return
	var full: float = [24.0, 55.0, 90.0, 130.0][Cfg.v.quality]; var rich := []
	for e in ents:
		var v := mine(e) or (land.visible_to(me, e.p2) and not e.net_hidden and not e.hidden_from(side[me]))
		if e.is_b: e.known = e.known or v or e.civ; e.visible = e.known and not e.hidden_from(side[me])
		else: e.visible = v and not e.hid
		if cam and v:
			var far := cam.position.distance_to(e.position) - e.r * 1.5
			if far < (full * 1.4 if e.is_b else full): rich.append([far * (0.85 if e.lod == 0 else 1.0) - (30.0 if e.is_b else 0.0), e])
			else: e.set_lod(1)
	rich.sort_custom(func(a, b): return a[0] < b[0]); var room: float = [90e3, 320e3, 700e3, 1200e3][Cfg.v.quality] * Steady.part      # the nearest things get full detail, as many as the graphics card can take
	for q in rich: room -= q[1].model.get("tris", 0) if q[1].lod == 0 else Art.tris(q[1].mdl); q[1].set_lod(0 if room > 0.0 else 1)
	if cam:
		land.plant_lod(cam.position); fx.pressers = []; fx.turf = land.grass.material_override if land.grass else null
		if fx.turf and Cfg.v.quality > 0 and cam.dist < 120.0:
			var eye: Vector2 = cam.at; fx.pressers = ents.filter(func(e): return e is Unit and not e.inf and e.visible and e.layer != "sea" and e.armor != "drone" and not e.data.has("jet") and not e.data.has("plane") and e.p2.distance_squared_to(eye) < 6400.0)
			fx.pressers.sort_custom(func(a, b): return a.p2.distance_squared_to(eye) < b.p2.distance_squared_to(eye)); fx.pressers.resize(mini(fx.pressers.size(), 14))

## Squares of ground that belong to a side: lights are on there and off everywhere else.
func _zones() -> void:
	for z in zones: z.clear()
	for e in ents:
		if e.is_b and e.team < 8:
			var c := Vector2i((e.p2 / 16.0).floor()); var z: Dictionary = zones[side[e.team]]
			for j in range(-3, 4): for i in range(-3, 4): if i * i + j * j < 11: z[c + Vector2i(i, j)] = true
	for t in towns: if t.owner < 8: for j in range(-2, 3): for i in range(-2, 3): zones[side[t.owner]][Vector2i((t.p / 16.0).floor()) + Vector2i(i, j)] = true
	if not puppet: for p in players: p.units = 0
	for e in ents:
		if e.is_b or e.team > 7: continue
		if not puppet and not e.data.has("cross"): players[e.team].units += 1
		if not puppet: e.lit = dark > 0.3 and zones[side[e.team]].has(Vector2i((e.p2 / 16.0).floor()))

func paint_town(t: Dictionary) -> void: var c := colors[t.owner]; t.node.set_instance_shader_parameter("tint", Color(c.r, c.g, c.b, 0))

func _towns(dt: float) -> void:
	for t in towns:
		var by := -1; var mixed := false
		for e in near(t.p, 13.0):
			if e.team < 8 and not e.is_b and e.data.has("takes") and e.down <= 0.0 and not e.hid:
				if by >= 0 and foe(by, e.team): mixed = true
				if by < 0 or e.team == t.owner: by = e.team
		if mixed: continue
		if by >= 0 and (t.owner > 7 or foe(by, t.owner)):
			if t.by != by: t.by = by; t.prog = 0.0
			t.prog += dt / 8.0
			if t.prog >= 1.0:
				var old: int = t.owner; t.owner = by; players[by].taken += 1; t.prog = 0.0; t.by = -1; paint_town(t); players[by].add_xp(300, self); say(by, "Town captured: +$%d a minute" % int(Data.TOWN_INCOME * (1.5 if players[by].flag("silk") else 1.0) * 60 / Data.TOWN_EVERY), t.p); ring_bell(by, "ready")
				if old < 8: say(old, "%s took one of your towns" % players[by].name, t.p, true); ring_bell(old, "alarm")
		else: t.prog = maxf(0.0, t.prog - dt / 8.0)

func _check() -> void:
	if over or sides.size() < 2: return
	var alive := {}; var has_b := {}
	for e in ents: if e.is_b and e.team < 8 and not e.data.has("field"): has_b[e.team] = true
	for p in players:
		if not p.on or p.out: continue
		if has_b.has(p.id): alive[side[p.id]] = true
		else: knock_out(p.id)
	if alive.size() < 2: finish(alive.keys()[0] if alive.size() == 1 else -1)

func finish(s: int) -> void:
	if over: return
	over = true; winner = s; for p in players: p.tally = p.sums()
	ev(["sum", players.map(func(p): return p.tally)]); ev(["end", s]); ended.emit(s == side[me])

## A player without buildings is out. Their last units give up.
func knock_out(i: int) -> void:
	var p := players[i]; p.out = true; say(-1, "%s is defeated" % p.name, p.home)
	for e in ents.duplicate(): if e.team == i and not e.dead: kill(e, -1, null)
	ev(["gone", i])

# --- weapons ---------------------------------------------------------------------------------------

## Which building stands on each two-metre square, for shots that fly along the ground.
const WC := 2.0
var stands := PackedInt32Array()
var wn := 0
func _stand(b: Building, on: bool) -> void:
	if b.data.has("open"): return
	if stands.is_empty(): wn = ceili(Terrain.HALF * 2.0 / WC); stands.resize(wn * wn)
	var h: Vector2 = b.data.size * 0.5; var rad := h.length()
	for j in range(maxi(0, int((b.p2.y - rad + Terrain.HALF) / WC)), mini(wn, int((b.p2.y + rad + Terrain.HALF) / WC) + 1)):
		for i in range(maxi(0, int((b.p2.x - rad + Terrain.HALF) / WC)), mini(wn, int((b.p2.x + rad + Terrain.HALF) / WC) + 1)):
			var q := (Vector2((i + 0.5) * WC - Terrain.HALF, (j + 0.5) * WC - Terrain.HALF) - b.p2).rotated(b.rotation.y)
			if absf(q.x) < h.x and absf(q.y) < h.y and (on or stands[j * wn + i] == b.id): stands[j * wn + i] = b.id if on else 0

## First thing in the way of a straight shot: [place, building or null for the ground], or an empty list.
func stopped(a: Vector3, b: Vector3, skip: int, skip2: int) -> Array:
	var n := int(Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z)) / WC); if n < 2: return []
	var st := (b - a) / n; var q := a
	for i in n - 1:
		q += st
		if q.y > 22.0: continue
		if i > 1 and i < n - 3 and land.height(q.x, q.z) > q.y + 1.0: return [q, null]
		if wn == 0: continue
		var x := int((q.x + Terrain.HALF) / WC); var y := int((q.z + Terrain.HALF) / WC); if x < 0 or y < 0 or x >= wn or y >= wn: continue
		var id := stands[y * wn + x]
		if id == 0 or id == skip or id == skip2: continue
		var o := get_ent(id)
		if o is Building and q.y < o.position.y + o.height_top() * clampf(o.prog, 0.1, 1.0): return [q, o]
	return []

func shoot(by: Ent, tg: Ent, wp: Dictionary, from: Vector3) -> void:
	shot_count += 1
	var to := tg.mid(); var ok := true; var dir := (to - from).normalized(); var dist := from.distance_to(to); var up := tg.armor == "drone" or tg.armor == "air"
	if tg.is_b:                                             # aim at the wall, not the middle
		to -= dir * minf(tg.r * 0.8, dist * 0.5); to.y = tg.position.y + randf_range(0.8, 2.6)
	if wp.has("acc"):
		var acc: float = wp.acc * (1.0 - 0.35 * dist / wp.range) if not up else (0.16 if tg.armor == "drone" else 0.45)
		if tg.armor == "infantry" and tg.crouch > 0.5: acc *= 0.8
		ok = randf() < acc or tg.is_b
		if not ok: to += Vector3(randf_range(-1.8, 1.8), 0, randf_range(-1.8, 1.8)); to.y = land.height(to.x, to.z) if not up else to.y
	elif wp.has("spread"): var a := randf() * TAU; to += Vector3(cos(a), 0, sin(a)) * wp.spread * randf(); to.y = land.height(to.x, to.z)
	elif tg is Unit and absf(tg.speed) > 0.5: to += Vector3(tg.fwd().x, 0, tg.fwd().y) * tg.speed * dist / wp.speed
	if not wp.has("arc") and not wp.has("only_air"):       # a wall or a hill in the way takes the shot
		var st := stopped(from, to, by.inside.id if by is Unit and by.inside else by.id, tg.id)
		if not st.is_empty(): to = st[0]; ok = false
	if smoky and not wp.has("arc") and veiled(by.p2, tg.p2): ok = false; to += Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))
	if net_on: shot_log.append([by.id, tg.id, wp.i, to, ok, by.p2, tg.p2])
	fire(by, tg, wp, from, to, ok, wp.dmg * by.vet().dmg * by.m_dmg)

## The visible part of a shot; the same on every PC.
func fire(by: Ent, tg: Ent, wp: Dictionary, from: Vector3, to: Vector3, ok: bool, dmg: float) -> void:
	var dist := from.distance_to(to); var dir := (to - from).normalized()
	shots.append({"a": from, "b": to, "t": 0.0, "d": maxf(dist / wp.speed, 0.02), "w": wp, "by": by, "team": by.team, "tg": tg, "ok": ok, "arc": dist * (0.30 if wp.has("arc") else (0.42 if wp.has("dive") and dist > 14.0 else 0.012)), "dmg": dmg, "p": from, "smoke": 0.0})
	if eye(by.p2):
		if by is Unit and by.inf: by.kick = 1.0; if not by.hid and not by.act.is_empty(): from = by.body.global_transform * (Men.bone(int(Men.row(by.act, by.at)), Men.GUN) * Vector3(0, 0.1, -0.78 if Men.hold(by.kind) == "rifle" else -0.9))
		fx.muzzle(from, dir if not wp.has("arc") else (dir + Vector3(0, 0.9, 0)).normalized(), 1.5 if wp.has("recoil") else (0.8 if wp.has("trail") else 0.38)); snd(wp.snd, by.p2)
		if lamps and dark > 0.1: lamps.flash(by.p2 + Vector2(dir.x, dir.z) * by.r, 16.0 if wp.has("recoil") else 6.0, Color(1.0, 0.7, 0.35) * (1.0 if wp.has("recoil") else 0.5), 0.12)
	if wp.has("recoil") and by is Unit:
		var l := (Vector2(dir.x, dir.z)).rotated(by.rotation.y); by.pitch_v += -l.y * 1.1 * wp.recoil; by.bank_v += -l.x * 0.9 * wp.recoil

func _shots(dt: float) -> void:
	var draw := []; var show := not headless
	for i in range(shots.size() - 1, -1, -1):
		var s: Dictionary = shots[i]; s.t += dt; var f: float = s.t / s.d; var wp: Dictionary = s.w
		var tg: Ent = s.tg if is_instance_valid(s.tg) else null
		if tg and not tg.dead and s.ok and wp.has("trail") and not tg.is_b: s.b = s.b.lerp(tg.mid(), 0.2 if not wp.has("only_air") else 0.4)
		if wp.has("trail") and s.team < 8 and not guards.is_empty() and f > 0.15 and f < 1.0:
			var g := _guard_for(s)
			if g:
				shots[i] = shots[-1]; shots.pop_back(); ev(["zap", g.id, s.p]); zap(g, s.p); continue
		if f >= 1.0:
			shots[i] = shots[-1]; shots.pop_back(); var by: Ent = s.by if is_instance_valid(s.by) else null
			var hits: bool = tg != null and not tg.dead and s.ok and (tg.is_b or tg.mid().distance_to(s.b) < tg.r + 1.4)
			if wp.has("field") and not puppet: Skills.burn(self, wp.field[0], Vector2(s.b.x, s.b.z), wp.field[1], wp.field[2], wp.field[3], s.team, by)
			var above: bool = wp.has("arc") or (wp.has("dive") and s.arc > 4.0)
			if wp.has("splash"):
				if hits: hurt(tg, s.dmg, wp.type, s.team, by, Vector2(s.b.x - s.a.x, s.b.z - s.a.z), above)
				blast(s.b, wp.splash, s.dmg * (0.55 if not wp.has("arc") else 0.9), wp.type, s.team, by, (1.9 if wp.has("arc") else (1.05 if wp.has("recoil") else 0.85)) * wp.get("big", 1.0), tg if hits else null)
			else:
				if hits: hurt(tg, s.dmg, wp.type, s.team, by, Vector2(s.b.x - s.a.x, s.b.z - s.a.z), above)
				if eye(Vector2(s.b.x, s.b.z)): fx.hit(s.b, hits and tg.armor != "infantry" and not tg.is_b)
			continue
		var q: Vector3 = s.a.lerp(s.b, f); q.y += 4.0 * s.arc * f * (1.0 - f)
		var d: Vector3 = (q - s.p).normalized() if s.t > dt else (s.b - s.a).normalized()
		if show and eye(Vector2(q.x, q.z)):
			if wp.has("beam"): draw.append([s.a.lerp(s.b, 0.5), (s.b - s.a).normalized(), s.a.distance_to(s.b), 0.10, wp.beam])
			elif wp.has("trail"):
				draw.append([q, d, 1.6, 0.16, Color(1.0, 0.7, 0.3)])
				for k in 2: fx.puff(q.lerp(s.p, k * 0.5), fx.rnd(0.4), 0.25, 1.3, 1.4, Color(0.75, 0.73, 0.7, 0.42))
				if lamps and dark > 0.1: lamps.flash(Vector2(q.x, q.z), 7.0, Color(1.0, 0.6, 0.3) * 0.5, 0.08)
			elif wp.has("arc"): draw.append([q, d, 1.4, 0.12, Color(0.6, 0.45, 0.3)])
			elif wp.has("recoil"): draw.append([q, d, 5.0, 0.16, Color(1.0, 0.62, 0.25)])
			else: draw.append([q, d, 4.0, 0.045, Color(1.0, 0.78, 0.4)])
		s.p = q
	for i in range(beams.size() - 1, -1, -1):
		var b: Dictionary = beams[i]; b.t -= dt; draw.append([b.a.lerp(b.b, 0.5), (b.b - b.a).normalized(), b.a.distance_to(b.b), b.w, b.c])
		if b.t <= 0.0: beams.remove_at(i)
	if show and cam: fx.tracers(draw, cam.position)

func hurt(e: Ent, amount: float, type: String, team: int, by: Ent, dir := Vector2.ZERO, above := false) -> void:
	if e.dead or puppet: return
	if e.armor == "infantry": amount *= Shelter.share(e, type, dir)
	elif e.is_b and not e.holds.is_empty(): Shelter.pass_on(self, e, amount, type, team, by, dir)
	amount *= e.guard_now()
	if e.data.has("era") and type in ["rocket", "shell"]: amount *= e.data.era
	if type == "drone" and e.data.has("cage"): amount *= e.data.cage
	if e is Unit and e.layer == "" and not e.inf and in_pit(e.p2): amount *= 0.55
	if e is Unit and not above and dir.length() > 1.0: amount *= Data.facing(e.armor, type, e.fwd(), dir)       # thick in front, thin behind
	e.hp -= Data.damage(amount, type, e.armor); e.last_hit = time; e.hit_team = team
	if e.armor == "infantry" and e is Unit: if by and not by.dead and by.p2 != e.p2: e.foe_at = (by.p2 - e.p2).normalized()
	if e.team < 8 and foe(e.team, team) and (e.is_b or e.data.has("haul") or e.data.has("builder")):
		var p := players[e.team]
		if time - p.last_alarm > 14.0: p.last_alarm = time; say(e.team, "Under attack: %s" % e.data.name, e.p2, true); ring_bell(e.team, "alarm")
	if e.hp <= 0.0:
		var whole: bool = not (type in ["shell", "rocket", "missile"] and not above and dir.length() > 0.5)      # hit by the shell itself: nothing left to save
		if wounded and whole and e is Unit and e.inf and e.down <= 0.0 and not e.data.has("robot") and not e.data.has("cross") and (e.inside == null or Shelter.open(e.inside)) and e.team < 8 and e.hp > -e.maxhp * 1.2 and (e.data.has("hero") or randf() < (0.62 if type == "bullet" else 0.5)): e.fall(); ev(["dn", e.id]); return
		kill(e, team, by, dir); return
	if by and not by.dead and foe(by.team, e.team) and e is Unit and e.target == null and e.can_hit(by) and e.order == "idle" and e.inside == null and e.gap_to(by) < 75.0:
		e.target = by
		if not e.in_range(by) or not e.clear_to(by): e.give("amove", by.p2, by.p2)

func kill(e: Ent, team: int, by: Ent, dir := Vector2.ZERO) -> void:
	if e.dead: return
	if e is Unit and not e.holds.is_empty() and not puppet: _bail(e, team, by)
	if e.down > 0.0 or not lying.is_empty(): lying.erase(e)
	e.dead = true; by_id.erase(e.id); var cost: float = e.data.get("cost", 0) / float(e.data.get("count", 1)); ev(["k", e.id, dir, e.boom if e is Unit else 0.0, by.id if by and not by.dead else 0])
	if team >= 0 and team < 8 and foe(team, e.team):
		players[team].killed += 1; players[team].razed += int(e.is_b); players[team].add_xp(cost * 0.8, self)
		if by and not by.dead: by.gain(clampf(cost / 700.0, 0.12, 2.0))
	if e.team < 8: players[e.team].lost += 1
	var p := e.position; var show := eye(e.p2)
	if e is Drone:
		if show: fx.explosion(p, 0.6)
		e.sel = false; ents.erase(e); e.queue_free(); return
	if e is Building:
		if not puppet: Shelter.bury(self, e, team, by)
		_collapse(e); return
	ents.erase(e); e.select(false); e.lit = false
	if e is Unit and e.inside:
		if is_instance_valid(e.inside): e.inside.holds.erase(e)
		if e.hid: e.queue_free(); return
	if e.data.has("robot"):
		if show: fx.explosion(p + Vector3(0, 0.5, 0), 0.45); fx.chunk(p + Vector3(0, 0.6, 0), Vector3(dir.x, 0, dir.y).normalized() * 3.0 + Vector3(0, 5, 0), e.model.hull, Color(0.1, 0.1, 0.1, 0.8), 14.0, true)
		e.queue_free(); return
	if e.armor == "infantry":
		if show: snd("hurt", e.p2, -8.0); if land.tracks and not e.hid: land.tracks.pool(e.p2, randf_range(0.30, 0.46), 0.75)
		var u: Unit = e; var f: float = u.boom; var dr := Vector3(dir.x, 0, dir.y).normalized()
		corpses.append({"n": e, "v": dr * (1.2 + f * randf_range(3, 6)) + Vector3(0, f * randf_range(5, 9), 0), "t": 0.0, "a": 0.0, "side": 1.0 if randf() < 0.5 else -1.0, "spin": f * randf_range(-6, 6), "die": Men.clip(e.kind, "die1" if randf() < 0.55 else "die2") if not headless else [], "pace": randf_range(1.0, 1.25)})
		if corpses.size() > 60: corpses[0].n.queue_free(); corpses.pop_front()
		return
	e.tint(1.0)
	if show:
		fx.explosion(p + Vector3(0, 0.6, 0), {"heavy": 1.8, "ship": 2.6}.get(e.armor, 1.4)); snd("boom", e.p2); shake(e.p2, 0.7)
		if e.turret and e.armor == "heavy" and randf() < 0.65:
			var tr := e.turret.global_transform; var b := fx.chunk(tr.origin + Vector3(0, 0.7, 0), Vector3(randf_range(-3, 3), randf_range(9, 14), randf_range(-3, 3)), e.model.turret, Color(0.1, 0.1, 0.1, 1.0), 25.0, true)
			if b: e.turret.visible = false
	var fall := 0.0
	if e.armor == "air": fall = maxf(0.0, p.y - land.height(e.p2.x, e.p2.y) - 0.6)
	elif e.armor != "ship": land.paint(e.p2, e.r * 1.5, 1, 0.8)
	wrecks.append({"id": e.id, "p": e.p2, "node": e, "value": int(cost * 0.2) if e.armor != "ship" else 0, "t": 80.0 if e.armor != "ship" else 14.0, "s": 0.0, "fall": fall, "v": Vector3(e.fwd().x, 0, e.fwd().y) * minf(e.speed, 26.0), "sink": e.armor == "ship"})
	if wrecks.size() > 70: wrecks[0].node.queue_free(); wrecks.pop_front()

func drop_wreck(wk: Dictionary) -> void: wk.t = 0.0; ev(["wr", wk.id])

func _collapse(b: Building) -> void:
	if not b.civ: works_changed.call_deferred()
	if b.data.has("open") or b.data.has("low"):                                 # a trench caves in; the scar in the ground stays
		if eye(b.p2): for i in 8: fx.puff(b.position + Vector3(randf_range(-6, 6), 0.4, 0).rotated(Vector3.UP, b.rotation.y), fx.rnd(1.5) + Vector3(0, 2, 0), 1.5, 5.0, 2.5, Color(fx.dust, 0.6), 0, 0.1, 1.2)
		if b.team == me: message.emit("Lost: %s" % b.data.name, b.p2, true)
		ents.erase(b); by_id.erase(b.id); _stand(b, false); if not b.data.has("open"): land.block_rect(b.p2, b.data.size, b.rotation.y, false, 0.8)
		b.queue_free(); return
	var show := eye(b.p2) or (b.civ and not headless); var sz: Vector2 = b.data.size
	if show:
		for i in int(sz.x * sz.y / 24.0) + 3:
			var q := b.position + Vector3(randf_range(-0.5, 0.5) * sz.x, 0.6, randf_range(-0.5, 0.5) * sz.y).rotated(Vector3.UP, b.rotation.y)
			fx.puff(q, fx.rnd(2.5) + Vector3(0, randf_range(1.5, 5), 0), 2.0, 8.5, randf_range(2.8, 5.5), Color(fx.dust.lerp(Color(0.45, 0.42, 0.4), randf()), 0.6), 0, 0.1, 1.2)
		if not b.civ: fx.explosion(b.position + Vector3(0, 1.5, 0), 2.6)
		for i in int(12 * fx.scale_n): fx.chunk(b.position + Vector3(randf_range(-0.4, 0.4) * sz.x, randf_range(2, 5), randf_range(-0.4, 0.4) * sz.y), fx.rnd(5.0) + Vector3(0, 5, 0))
		snd("collapse", b.p2, 3.0); shake(b.p2, 1.4)
	if b.kind == "works2":                                 # fuel goes up in one huge ball of fire
		if show: fx.explosion(b.position + Vector3(0, 3, 0), 5.0)
		if not puppet: blast.call_deferred(b.position + Vector3(0, 1, 0), 17.0, 260.0, "blast", NOBODY, null, 2.5)
	var n := MeshInstance3D.new(); n.mesh = Art.get_model("ruin_" + (b.kind if b.civ or Data.BUILDINGS0.has(b.kind) else "factory"), 0).hull; n.position = b.position; n.rotation.y = b.rotation.y; n.scale = Vector3(sz.x / 18.0, 0.05, sz.y / 14.0) if not (b.civ or Data.BUILDINGS0.has(b.kind)) else Vector3(1.0, 0.05, 1.0); add_child(n); n.set_instance_shader_parameter("tint", Color(0.5, 0.5, 0.5, 0.25))
	ruins.append({"n": n, "h": b, "t": 0.0, "civ": b.civ}); land.paint(b.p2, sz.length() * 0.6, 1, 0.6)
	ents.erase(b); by_id.erase(b.id); _stand(b, false)
	for c in b.get_children(): if c is StaticBody3D: c.queue_free()
	if not b.civ:
		if not b.data.has("open"): land.block_rect(b.p2, sz, b.rotation.y, false, 0.8)
		players[b.team].recount(self)
		if b.team == me: message.emit("Lost: %s" % b.data.name, b.p2, true)
		elif b.known and foe(b.team, me): message.emit("Enemy building destroyed: %s" % b.data.name, b.p2, false)

func shake(p: Vector2, s: float) -> void:
	if cam: cam.shake = maxf(cam.shake, s * clampf(1.4 - cam.at.distance_to(p) / 110.0, 0.0, 1.0))

func blast(p: Vector3, rad: float, dmg: float, type: String, team: int, by: Ent, vis := 1.0, skip: Ent = null) -> void:
	if puppet: return                                       # the host reports it as an event
	ev(["x", p, rad, vis]); var c := Vector2(p.x, p.z)
	for e in near(c, rad):
		if e == skip or e.dead: continue
		var d: float = maxf(0.0, e.p2.distance_to(c) - e.r * 0.8)
		if d > rad or ((e.armor == "drone" or e.armor == "air") and absf(e.position.y - p.y) > rad): continue
		var a := dmg * (1.0 - 0.7 * d / rad) * (1.0 if foe(e.team, team) or e.team == NOBODY else 0.3)
		if e is Unit: e.boom = vis; e.rock(c, vis * 3.0 * (1.0 - 0.6 * d / rad))
		hurt(e, a, type, team, by, e.p2 - c, true)
		if is_instance_valid(e) and e is Unit and not e.dead: e.boom = 0.0
	blast_fx(p, rad, vis)

func blast_fx(p: Vector3, rad: float, vis: float) -> void:
	var c := Vector2(p.x, p.z); var gy := land.height(c.x, c.y); var water := wet(c)
	if p.y < gy + 2.2 and vis > 0.9 and not water:
		var hard := false
		for e in near(c, 0.5): if e.is_b: hard = true
		if not hard: land.crater(c, vis * 1.9, vis * 0.55); land.paint(c, vis * 3.3, 1, 0.75)
	for t in land.trees_near(c, rad * 0.8): fell(t, Vector3(t.p.x - c.x, 0, t.p.y - c.y))
	if eye(c):
		if water and p.y < Terrain.WATER + 1.5: fx.splash(Vector3(p.x, Terrain.WATER, p.z), vis); snd("splash", c)
		else: fx.explosion(p, vis, true, p.y > gy + 4.0); snd("boom" if vis > 0.95 else "pop", c, 0.0 if vis < 1.5 else 3.0)
		shake(c, vis * 0.45); if lamps and dark > 0.1: lamps.flash(c, 12.0 + vis * 16.0, Color(1.0, 0.62, 0.28) * 1.3, 0.55)

func fell(t: Dictionary, dir: Vector3, tell := false) -> void:
	if not t.alive: return
	if tell: ev(["t", land.trees.find(t), dir])
	land.drop_tree(t)
	if not headless: fx.fell(t, dir)

func _remains(dt: float) -> void:
	for i in range(corpses.size() - 1, -1, -1):
		var c: Dictionary = corpses[i]; var n: Node3D = c.n; c.t += dt
		if c.t < 3.0:
			var g := land.height(n.position.x, n.position.z); c.v.y -= 14.0 * dt; n.position += c.v * dt
			if n.position.y <= g: n.position.y = g; c.v = c.v * 0.6; c.v.y = 0.0; c.spin *= 0.8
			n.rotation.y += c.spin * dt * 0.5; if not headless and n.visible: n.hull.set_instance_shader_parameter("pose", Vector4(Men.row(c.die, c.t * c.pace), Men.row(n.act, n.at), maxf(0.0, 1.0 - c.t * 6.0), 0)); if n.mate: n.mate.set_instance_shader_parameter("pose", Vector4(Men.row(c.die, c.t * c.pace * 0.9), Men.row(n.act, n.at), maxf(0.0, 1.0 - c.t * 6.0), 0)); n.bed.position.y = maxf(0.1, n.bed.position.y - dt * 2.0)
		elif c.t > 26.0: n.position.y -= dt * 0.12
		if c.t > 30.0: n.queue_free(); corpses.remove_at(i)
	for i in range(wrecks.size() - 1, -1, -1):
		var k: Dictionary = wrecks[i]; k.t -= dt; k.s -= dt; var nd: Node3D = k.node
		if k.fall > 0.0:                                        # shot-down aircraft spin to the ground
			k.v.y -= 11.0 * dt; nd.position += k.v * dt; nd.rotation.y += dt * 4.0; nd.rotation.z = move_toward(nd.rotation.z, 0.5, dt); k.p = Vector2(nd.position.x, nd.position.z); var g := land.height(k.p.x, k.p.y)
			if eye(k.p): fx.puff(nd.position, Vector3(0, 0.5, 0), 0.8, 3.0, 2.2, Color(0.12, 0.11, 0.1, 0.7)); fx.puff(nd.position, k.v * 0.3, 0.9, 0.5, 0.4, Color(1.0, 0.45, 0.12, 0.9), 3.2)
			if nd.position.y <= g + 0.4: nd.position.y = g + 0.4; k.fall = 0.0; land.paint(k.p, 4.0, 1, 0.8); if eye(k.p): fx.explosion(nd.position, 1.5); snd("boom", k.p)
			continue
		if k.sink: nd.position.y -= dt * 0.22; nd.rotation.z += dt * 0.03; nd.rotation.x += dt * 0.012
		if k.s < 0.0 and k.t > (18.0 if not k.sink else 3.0) and eye(k.p):
			k.s = 0.25; fx.burn(nd.position + Vector3(0, 1.4, 0), 1.0, 1.0 if k.t > 45.0 or k.sink else 0.0, nd.basis.z.normalized())
		if k.t < 0.0: nd.position.y -= dt * 0.5
		if k.t < -5.0: nd.queue_free(); wrecks.remove_at(i)
	for i in range(ruins.size() - 1, -1, -1):
		var q: Dictionary = ruins[i]; q.t += dt
		if q.h:
			q.h.position.y -= dt * (3.0 + q.t * 9.0); q.h.rotation.z += dt * 0.06; q.n.scale.y = minf(1.0, q.n.scale.y + dt * 1.1)
			if q.t > 1.7: q.h.queue_free(); q.h = null
		if not q.civ and q.t > 60.0: q.n.position.y -= dt * 0.4
		if not q.civ and q.t > 66.0: q.n.queue_free(); ruins.remove_at(i)

# --- supplies ----------------------------------------------------------------------------------------

func best_depot(team: int, p: Vector2) -> Building:
	var best: Building = null; var bd := 1e9
	for e in ents:
		if e.is_b and e.team == team and e.done and e.kind == "depot" and not e.dead and e.p2.distance_to(p) < bd: bd = e.p2.distance_to(p); best = e
	return best

var haulers: Array[Unit] = []
var haul_n := -1
func send_truck(u: Unit) -> void:
	if u.load_n > 0: u.order = "gather"; u.phase = "home"; u.job = dumps[0]; return
	var from := best_depot(u.team, u.p2); var c: Vector2 = from.p2 if from else u.p2; var best: Variant = null; var bs := 1e9
	if haul_n != ticks:                                     # who works where: counted once a step, for all trucks
		haul_n = ticks; haulers.clear()
		for e in ents: if e.data.has("haul") and not e.dead and e.order == "gather": haulers.append(e)
	for d in dumps:
		if d.left <= 0: continue
		var s: float = c.distance_to(d.p)
		if s >= bs: continue
		for e in haulers: if e != u and e.team == u.team and is_same(e.job, d): s += 9.0
		if s < bs: bs = s; best = d
	if best == null or from == null: u.order = "idle"; return
	u.give("gather", best.p + (u.p2 - best.p).normalized() * 7.0, best)

func take_box(d: Dictionary) -> void: d.left -= 1; show_dump(d)
func show_dump(d: Dictionary) -> void:
	var f: float = float(d.left) / d.full; d.node.scale = Vector3(0.55 + 0.45 * f, 0.25 + 0.75 * f, 0.55 + 0.45 * f); d.node.visible = d.left > 0; ev(["dump", d.i, d.left])

func add_crate(p: Vector2, value: int, id := 0) -> void:
	if id == 0: id = next_id; next_id += 1
	ev(["c", id, p, value])
	var n := Node3D.new(); add_child(n); var m := MeshKit.new(0); Models.crate(m, Vector3(0, 0.7, 0), 1.5)
	var a := MeshInstance3D.new(); a.mesh = m.done(); n.add_child(a); var k := MeshKit.new(0); k.paint(Color(0.80, 0.78, 0.70), 0.9).ball(Vector3(0, 4.6, 0), Vector3(2.4, 1.6, 2.4), 16, true)
	for i in 8: k.paint(Color(0.2, 0.2, 0.2)).cyl(Vector3(cos(i * PI / 4) * 2.4, 4.6, sin(i * PI / 4) * 2.4), Vector3(0, 1.3, 0), 0.015, 0.015, 4, false)
	var c := MeshInstance3D.new(); c.mesh = k.done(); n.add_child(c); n.position = land.pos3(p) + Vector3(0, 48, 0); n.reset_physics_interpolation(); crates.append({"id": id, "p": p, "value": value, "node": n, "chute": c})

func _crates(dt: float) -> void:
	crate_t -= dt
	if crate_t < 0.0 and not puppet and not cfg.get("empty", false):   # a neutral air drop somewhere in the middle
		crate_t = 95.0; var h := Terrain.HALF * 0.42; var c := land.cell_mid(land.free_cell(land.cell(Vector2(randf_range(-h, h), randf_range(-h, h)))))
		if not wet(c): add_crate(c, 500); say(-1, "Supply drop: $500 to whoever gets there first", c)
	for i in range(crates.size() - 1, -1, -1):
		var k: Dictionary = crates[i]; var n: Node3D = k.node; var g := land.height(k.p.x, k.p.y)
		if n.position.y > g:
			n.position.y = maxf(g, n.position.y - dt * 7.0); n.rotation.y += dt * 0.2
			if n.position.y <= g: k.chute.visible = false; n.reset_physics_interpolation()
		if puppet or n.position.y > g + 0.5: continue
		for e in near(k.p, 2.6):
			if e is Unit and e.team < 8 and e.armor != "air": players[e.team].earn(k.value); say(e.team, "+$%d supplies" % k.value, k.p); ring_bell(e.team, "cash"); ev(["cx", k.id]); n.queue_free(); crates.remove_at(i); break

# --- powers -------------------------------------------------------------------------------------------

func use_power(t: int, n: String, p: Vector2) -> bool:
	var pl := players[t]
	if not pl.powers.has(n) or pl.powers[n] > 0.0: return false
	pl.powers[n] = Data.POWERS[n].cool; Skills.power(self, t, n, p); return true
func _warn(t: int, p: Vector2, text: String) -> void:
	for i in 8: if players[i].on and foe(i, t) and land.visible_to(i, p): say(i, text, p, true)

## Bombs from a plane: how many, how far apart, how strong.
func bombs(t: int, p: Vector2, d: Vector2, n: int, gap: float, dmg: float, splash: float) -> void: ev(["st", t, p, d, n, gap, splash]); strike(t, p, d, n, gap, splash, dmg)
func strike(t: int, p: Vector2, d: Vector2, n := 7, gap := 8.0, splash := 8.5, dmg := 420.0) -> void:
	var m := _plane(p, d); strikes.append({"n": m, "d": d, "p": p, "s": -260.0, "team": t, "k": 0, "c": n, "gap": gap, "splash": splash, "dmg": dmg})
func _plane(p: Vector2, d: Vector2) -> Node3D:
	var m := MeshInstance3D.new(); m.mesh = Art.get_model("plane", 0).hull; add_child(m); m.position = Vector3(p.x - d.x * 260, 46, p.y - d.y * 260); m.rotation.y = atan2(-d.x, -d.y); m.reset_physics_interpolation(); snd("jet", Vector2.INF); return m
## A plane that only flies over, or circles for twenty seconds.
func flyby(t: int, p: Vector2, d: Vector2, rounds := false) -> void: ev(["fly", t, p, d, rounds]); planes.append({"n": _plane(p, d), "p": p, "d": d, "s": -260.0, "c": rounds, "t": time})

func _air(dt: float) -> void:
	for i in range(strikes.size() - 1, -1, -1):
		var s: Dictionary = strikes[i]; s.s += dt * 95.0; var q: Vector2 = s.p + s.d * s.s; s.n.position = Vector3(q.x, 46.0, q.y); var half: float = (s.c - 1) * s.gap * 0.5
		if s.k < s.c and s.s > -46.0 - half + s.k * s.gap:     # bombs keep the plane's speed as they fall
			var a: Vector2 = s.p + s.d * (-half + s.k * s.gap) + Vector2(randf_range(-2, 2), randf_range(-2, 2)); s.k += 1
			_drop_shot(s.team, s.n.position, land.pos3(a), 1.15, 6.0, s.dmg, s.splash, false, 1.0)
		if s.s > 300.0: s.n.queue_free(); strikes.remove_at(i)
	for i in range(planes.size() - 1, -1, -1):
		var s: Dictionary = planes[i]; var age: float = time - s.t
		if s.c and age > 2.6 and age < 23.0: var a: float = time * 0.35; s.n.position = s.n.position.lerp(Vector3(s.p.x + cos(a) * 60.0, 48.0, s.p.y + sin(a) * 60.0), minf(1.0, dt * 2.0)); s.n.rotation = Vector3(0, -a + PI, 0.35); s.s = 0.0; continue
		s.s += dt * 95.0; s.n.position += Vector3(s.d.x, 0, s.d.y) * dt * 95.0
		if s.s > 300.0: s.n.queue_free(); planes.remove_at(i)

## A shot without a gun that we see: bombs, shells from far behind, missiles of superweapons.
func _drop_shot(t: int, a: Vector3, b: Vector3, d: float, arc: float, dmg: float, splash: float, trail: bool, big: float) -> void:
	var wp := {"type": "blast", "splash": splash, "arc": true, "speed": 40.0, "big": big}; if trail: wp["trail"] = true
	shots.append({"a": a, "b": b, "t": 0.0, "d": d, "w": wp, "by": null, "team": t if not trail else NOBODY if big > 1.0 else t, "tg": null, "ok": true, "arc": arc, "dmg": dmg, "p": a, "smoke": 0.0})
func shell(t: int, home: Vector2, p: Vector2, d: float, dmg: float, splash: float, trail := false, big := 1.0) -> void:
	var dir := (p - home).normalized(); var a := land.pos3(p - dir * 70.0) + Vector3(0, 95.0, 0); var b := land.pos3(p); ev(["sh", a, b, d, trail, big]); _drop_shot(t, a, b, d, 4.0, dmg, splash, trail, big)
func sky_shot(t: int, a: Vector3, b: Vector3, d: float, dmg: float, splash: float) -> void: ev(["sh", a, b, d, false, 0.5]); _drop_shot(t, a, b, d, 0.0, dmg, splash, false, 0.5 if splash < 3.0 else 0.8)
func _sky(a: Vector3, b: Vector3, d: float, trail: bool, big: float) -> void: _drop_shot(NOBODY, a, b, d, 4.0, 0.0, 3.0, trail, big)

func later(sec: float, f: Callable) -> void: plans.append({"t": time + sec, "f": f})
## A thrown grenade: flies in an arc, then something happens.
func lob(u: Unit, p: Vector2, sec: float, f: Callable) -> void:
	if eye(u.p2): fx.chunk(u.mid() + Vector3(0, 0.6, 0), (land.pos3(p) - u.mid()) / sec + Vector3(0, 4.9 * sec, 0), fx.grenade(), Color(0.1, 0.12, 0.08, 0.0), sec + 0.2)
	later(sec, f)

## Does smoke, dust or snow stand between two places?
func veiled(a: Vector2, b: Vector2) -> bool:
	for s in smokes: if Geometry2D.get_closest_point_to_segment(s.p, a, b).distance_to(s.p) < s.r * 0.85: return true
	return false

func _guard_for(s: Dictionary) -> Ent:
	for g in guards:
		if not is_instance_valid(g) or g.dead or g.guard_t2 > time or not foe(g.team, s.team) or g.mid().distance_to(s.p) > g.data.guard: continue
		g.guard_t2 = time + (2.2 if g.is_b else 3.2); return g
	return null
func zap(g: Ent, p: Vector3) -> void:
	if not eye(g.p2): return
	var a := g.mid() + Vector3(0, 1.6, 0); beams.append({"a": a, "b": p, "t": 0.18, "c": Color(0.55, 1.0, 0.75), "w": 0.09}); fx.explosion(p, 0.4); snd("laser", g.p2, -4.0)
var beams := []
var sun: MeshInstance3D
## The mirrors' light: one column of fire from the sky for eight seconds.
func sunbeam(from: Vector2, p: Vector2) -> void:
	if headless: return
	beams.append({"a": land.pos3(from) + Vector3(0, 11, 0), "b": land.pos3(p) + Vector3(0, 70, 0), "t": 8.0, "c": Color(1.0, 0.86, 0.5), "w": 1.2}); beams.append({"a": land.pos3(p) + Vector3(0, 70, 0), "b": land.pos3(p), "t": 8.0, "c": Color(1.0, 0.80, 0.42), "w": 5.0}); fx.light(land.pos3(p) + Vector3(0, 9, 0), 14.0, 60.0); shake(p, 0.8)

# --- wire, nets, tank pits: small lists that are asked very often --------------------------------------------------

var digs := {}                  # trenches: id -> holes in the ground
func works_changed() -> void:
	wires.clear(); nets.clear(); pits.clear(); Dig.refresh(self)
	for e in ents:
		if not (e is Building) or e.dead or not e.done or e.civ: continue
		if e.data.has("wire"): wires.append(e)
		elif e.data.has("net"): nets.append(e)
		elif e.data.has("pit"): pits.append(e)
var pits := []
func _within(l: Array, p: Vector2) -> bool:
	for e in l:
		if not is_instance_valid(e) or e.dead: continue
		var q: Vector2 = (p - e.p2).rotated(e.rotation.y).abs(); if q.x < e.data.size.x * 0.5 and q.y < e.data.size.y * 0.5: return true
	return false
func in_wire(p: Vector2) -> bool: return _within(wires, p)
func in_pit(p: Vector2) -> bool: return not pits.is_empty() and _within(pits, p)
func netted(p: Vector2) -> bool: return not nets.is_empty() and _within(nets, p)

## Field works along a line drawn on the ground: one piece after another.
func line(k: String, j: PackedVector2Array, e: Ent, t: int) -> bool:
	if not (e is Unit) or e.team != t or not e.data.has("builder") or not Data.BUILDINGS.has(k) or not Data.BUILDINGS[k].has("line"): return false
	var full: float = Data.BUILDINGS[k].size.x; var ok := false; if j.size() < 2 or j.size() > 18: return false
	for i in j.size() - 1:
		var d := j[i + 1] - j[i]; if not d.is_finite() or not j[i].is_finite() or d.length() < full * 0.55 or d.length() > full * 1.35: continue
		if place(k, land.clamp_in((j[i] + j[i + 1]) * 0.5), atan2(-d.y, d.x), e): ok = true
	if not ok: say(t, "Can't build there")
	return ok

# --- research, kits, taking buildings over ---------------------------------------------------------------------------

func _learn(b: Building, q: String) -> bool:
	var n := q.substr(1); var pl := players[b.team]; if not pl.d.ups.has(n) or pl.ups.has(n) or not b.done: return false
	var u: Dictionary = pl.d.ups[n]; if u.at != b.kind or b.queue.size() >= 8 or ents.any(func(e): return e is Building and e.team == b.team and e.queue.has(q)) or not pl.pay(u.cost): return false
	b.queue.append(q); ev(["q", b.id, b.queue, b.qt]); return true
func learned(b: Building, n: String) -> void: players[b.team].add_up(n, self); ev(["q", b.id, b.queue, 0.0]); say(b.team, "%s is ready" % Army.UPGRADES[n].name, b.p2); ring_bell(b.team, "ready")
func _kit(u: Unit, n: String) -> void:
	if u.addon != "" or not u.data.get("addons", []).has(n): return
	if not near(u.p2, 45.0).any(func(e): return e.is_b and e.team < 8 and e.done and side[e.team] == side[u.team] and not e.data.has("field")): say(u.team, "Kits are fitted near your buildings", u.p2); return
	if not players[u.team].pay(Army.ADDONS[n].cost): return
	u.addon = n; u.fit(); ev(["kt", u.id, n]); snd("build", u.p2)
func convert(b: Building, t: int) -> void:
	var old := b.team; Shelter.empty(self, b); b.queue.clear(); b.team = t; b.cap = 0.0; b.target = null; b.fit(); b.tint(0.0); ev(["own", b.id, t]); ev(["q", b.id, b.queue, 0.0])
	players[old].recount(self); players[t].recount(self); players[t].add_xp(b.data.cost * 0.4, self); say(t, "%s captured" % b.data.name, b.p2); say(old, "The enemy took your %s" % b.data.name, b.p2, true); ring_bell(old, "alarm")
func announce(b: Building) -> void: say(-1, ("%s: %s is ready" if b.team == me else "%s has built: %s") % [players[b.team].name, b.data.name], b.p2, foe(b.team, me))
func cry(u: Unit) -> void: snd("hurt", u.p2, -6.0)

## People jump out of a burning vehicle, some of them hurt.
func _bail(e: Unit, team: int, by: Ent) -> void:
	for u in Shelter.people(e):
		Shelter.leave(self, u); if u.down > 0.0 and e.layer != "air": continue
		if e.layer == "air" or randf() < 0.25: kill(u, team, by)
		else: hurt(u, u.maxhp * randf_range(0.2, 0.9), "blast", team, by)

# --- orders (used by the player and by the computer) ---------------------------------------------------

func can_place(k: String, p: Vector2, yaw: float, team: int) -> bool:
	var s: Vector2 = Data.BUILDINGS[k].size; var dig: bool = Data.BUILDINGS[k].has("dig"); var half := Vector2(s.x * 0.5, 0).rotated(-yaw); if Data.BUILDINGS[k].has("line"): s.x -= 2.6 if k != "wire" else 2.4
	var lo := 1e9; var hi := -1e9
	if maxf(absf(p.x), absf(p.y)) > Terrain.HALF - 10.0 or not land.visible_to(team, p): return false
	for j in range(-3, 4):
		for i in range(-3, 4):
			var q := p + Vector2(i / 6.0 * (s.x + 2.5), j / 6.0 * (s.y + 2.5)).rotated(-yaw)
			if land.nav.is_point_solid(land.cell(q)) or land.on_bridge(q.x, q.y): return false
			var h := land.ground(q.x, q.y); lo = minf(lo, h); hi = maxf(hi, h)
	if hi - lo > (2.0 if s.length() < 30.0 else 3.8) or lo < Terrain.WATER + 0.3: return false
	if k == "yard" and quay(p) == Vector2.INF: return false
	for e in near(p, s.length() * 0.5 + (5.0 if dig else 2.0)):            # trenches do not block the way, so look for them separately
		if not (e is Building) or not e.data.has("open") or (k == "net") != e.data.has("net"): continue      # nets hang above everything else
		if dig and Dig.is_line(e):
			if Dig.clash(p - half, p + half, e): return false
			continue
		for j in range(-3, 4):
			for i in range(-3, 4): var l: Vector2 = (p + Vector2(i / 6.0 * s.x, j / 6.0 * s.y).rotated(-yaw) - e.p2).rotated(e.rotation.y).abs(); if l.x < e.data.size.x * 0.5 and l.y < e.data.size.y * 0.5: return false
	for d in dumps: if d.left > 0 and d.p.distance_to(p) < 9.0 + s.length() * 0.5: return false
	for t in towns: if t.p.distance_to(p) < 5.0 + s.length() * 0.5: return false
	for e in near(p, s.length() * 0.5): if e.team != team and not e.is_b and e.armor != "air": return false
	return true

## Closest open water to a shipyard, or INF.
func quay(p: Vector2) -> Vector2:
	if not land.has_sea: return Vector2.INF
	var c := land.cell(p); var f := land.free_cell(c, land.sea); var q := land.cell_mid(f)
	return q if not land.sea.is_point_solid(f) and q.distance_to(p) < 30.0 else Vector2.INF

func has(team: int, k: String) -> bool:
	for e in ents: if e.is_b and e.team == team and e.kind == k and e.done: return true
	return false

func place(k: String, p: Vector2, yaw: float, digger: Unit) -> Building:
	var own := players[digger.team]; if not own.d.buildings.has(k): return null
	var d: Dictionary = own.eff(k)
	if d.has("needs") and not has(digger.team, d.needs): return null
	if d.has("super") and has(digger.team, k): return null
	if not can_place(k, p, yaw, digger.team) or not players[digger.team].pay(d.cost): return null
	var b := add_building(k, digger.team, p, yaw)
	for e in near(p, d.size.length() * 0.5 + 3.0):          # own units step aside
		if e is Unit and e.armor != "air" and land.nav.is_point_solid(land.cell(e.p2)): e.p2 = land.cell_mid(land.free_cell(land.cell(e.p2)))
	if digger.order == "build" and is_instance_valid(digger.job) and not digger.job.done: digger.todo.append(b)
	else: digger.give("build", b.edge(digger.p2), b)
	return b

func train(b: Building, k: String) -> bool:
	var pl := players[b.team]
	if k.begins_with("+"): return _learn(b, k)
	if not pl.d.units.has(k): return false
	var d: Dictionary = pl.eff(k)
	if d.has("hero") and ents.any(func(e): return e.team == b.team and (e.kind == k or (e is Building and e.queue.has(k)))): say(b.team, "%s is already with you" % d.name); return false
	if not b.done or d.from != b.kind or b.queue.size() >= 8 or (d.has("needs") and not has(b.team, d.needs)): return false
	if pl.units >= Data.MAX_UNITS: say(b.team, "Your army is full (%d units)" % Data.MAX_UNITS); return false
	if d.has("jet"):                                        # every jet needs a place to land
		var room := 0
		for e in ents:
			if e.team != b.team or e.dead: continue
			if e is Air and e.jet(): room -= 1
			elif e is Building and e.kind == "airfield" and e.done: room += Data.BAYS - e.queue.filter(func(q): return pl.d.units.get(q, {}).has("jet")).size()
		if room <= 0: say(b.team, "No free place on the airfield. Build another one"); return false
	if not pl.pay(d.cost): return false
	b.queue.append(k); pl.made_one(k); ev(["q", b.id, b.queue, b.qt]); return true

func untrain(b: Building, i: int) -> void:
	if i < 0 or i >= b.queue.size(): return
	players[b.team].money += players[b.team].item(b.queue[i]).cost; b.queue.remove_at(i)
	if i == 0: b.qt = 0.0
	ev(["q", b.id, b.queue, b.qt])

func sell(b: Building) -> void:
	players[b.team].money += int(b.data.cost * (0.5 if b.done else 1.0 - 0.5 * b.prog))
	for k in b.queue: players[b.team].money += players[b.team].item(k).cost
	Shelter.empty(self, b)
	kill(b, -1, null)

func deploy(b: Building, k: String) -> void:
	var d: Dictionary = Data.UNITS[k]; var n: int = d.get("count", 1); var layer: String = d.get("layer", ""); var out := b.p2 + Vector2(0, -b.data.size.y * 0.5 - 4.0).rotated(-b.rotation.y); squads += 1; var list: Array[Unit] = []
	ev(["q", b.id, b.queue, 0.0])
	if layer == "sea": out = quay(b.p2)
	for i in n:
		var p := out
		if layer == "air": p = b.p2 + Vector2(randf_range(-8, 8), randf_range(-4, 4)).rotated(-b.rotation.y)
		elif layer == "": p = land.cell_mid(land.free_cell(land.cell(out + Vector2(i * 1.3 - n * 0.6, 0)))) + Vector2(randf_range(-0.7, 0.7), randf_range(-0.7, 0.7))
		var u := add_unit(k, b.team, p, b.rotation.y); u.squad = squads; players[b.team].trained += 1; list.append(u)
	if d.has("haul"): send_truck(list[0])
	elif d.has("jet"): pass
	elif b.rally != Vector2.INF: order_move(list, b.rally, false)
	elif layer == "": order_move(list, out + Vector2(randf_range(-7, 7), -randf_range(3, 9)).rotated(-b.rotation.y), false)
	ring_bell(b.team, "ready")

## Spread a group around a point, keeping its rough shape so lines do not cross.
## back: vehicles drive there in reverse. face: everyone turns this way after arriving.
func order_move(all: Array, p: Vector2, attack: bool, back := false, face := INF) -> void:
	for layer in ["", "sea", "air"]:
		var list := all.filter(func(u): return u.layer == layer); if list.is_empty(): continue
		var g: AStarGrid2D = land.sea if layer == "sea" else land.nav; var c := Vector2.ZERO; var big := 0.0
		for u in list: c += u.p2; big = maxf(big, u.r)
		c /= list.size(); var gap := maxf(1.7, big * 2.0 + 1.0); var q0 := land.clamp_in(p)
		if layer == "sea": q0 = land.cell_mid(land.free_cell(land.cell(p), g))
		var spots: Array[Vector2] = [q0]; var ringn := 1; var dir := (q0 - c).normalized() if q0.distance_to(c) > 2.0 else Vector2.UP
		while spots.size() < list.size() * 2 and ringn < 16 and list.size() > 1:
			for i in range(-ringn, ringn + 1):
				for j in range(-ringn, ringn + 1):
					if maxi(absi(i), absi(j)) != ringn: continue
					var q := q0 + (dir.orthogonal() * i + dir * j) * gap
					if maxf(absf(q.x), absf(q.y)) < Terrain.HALF - 5.0 and (layer == "air" or not g.is_point_solid(land.cell(q))): spots.append(q)
			ringn += 1
		spots.sort_custom(func(a, b): return a.distance_squared_to(q0) < b.distance_squared_to(q0)); spots.resize(mini(spots.size(), list.size()))
		var used := {}; var left := list.duplicate(); left.sort_custom(func(a, b): return a.p2.distance_squared_to(q0) < b.p2.distance_squared_to(q0))
		for u in left:
			var bi := 0; var bd := 1e9
			for i in spots.size():
				var d := (spots[i] - q0).distance_squared_to(u.p2 - c); if d < bd: bd = d; bi = i
			var s := spots[bi]
			if spots.size() > 1: spots[bi] = spots[-1]; spots.pop_back()
			if u.inf and list.size() < 60: s = Shelter.better(self, s, dir, used)
			u.give("amove" if attack and not u.weap.is_empty() else "move", s, s); u.back = back and u.can_reverse(); u.face = face if not u.data.has("plane") else INF

## Every order from a person comes through here, also those from other PCs. t is the player who sent it.
## Nothing is trusted: ids must belong to the sender and values must make sense.
func cmd(n: String, a: Array) -> void:
	if puppet: Net.send_cmd(n, a)
	else: do_cmd(me, n, a)

const CMD_ARGS := {"move": [TYPE_ARRAY, TYPE_VECTOR2, TYPE_BOOL], "face": [TYPE_ARRAY, TYPE_VECTOR2, TYPE_BOOL, TYPE_BOOL, TYPE_FLOAT], "reverse": [TYPE_ARRAY, TYPE_VECTOR2], "attack": [TYPE_ARRAY, TYPE_INT], "work": [TYPE_ARRAY, TYPE_INT], "gather": [TYPE_ARRAY, TYPE_INT], "home": [TYPE_ARRAY], "salvage": [TYPE_ARRAY, TYPE_INT], "enter": [TYPE_ARRAY, TYPE_INT], "aid": [TYPE_ARRAY, TYPE_INT], "empty": [TYPE_INT], "stop": [TYPE_ARRAY], "auto": [TYPE_ARRAY, TYPE_BOOL], "train": [TYPE_INT, TYPE_STRING], "untrain": [TYPE_INT, TYPE_INT], "sell": [TYPE_INT], "skill": [TYPE_ARRAY, TYPE_STRING, TYPE_VECTOR2, TYPE_INT], "capture": [TYPE_ARRAY, TYPE_INT], "kit": [TYPE_ARRAY, TYPE_STRING], "super": [TYPE_INT, TYPE_VECTOR2], "scout": [TYPE_INT, TYPE_VECTOR2], "line": [TYPE_STRING, TYPE_PACKED_VECTOR2_ARRAY, TYPE_INT], "drop": [TYPE_ARRAY], "rally": [TYPE_INT, TYPE_VECTOR2], "place": [TYPE_STRING, TYPE_VECTOR2, TYPE_FLOAT, TYPE_INT], "power": [TYPE_STRING, TYPE_VECTOR2], "buy": [TYPE_STRING], "fly": [TYPE_INT, TYPE_FLOAT], "boom": [TYPE_INT], "unpilot": [TYPE_INT], "quit": []}

func do_cmd(t: int, n: String, a: Array) -> bool:
	if over or t < 0 or t > 7 or players[t].out or not CMD_ARGS.has(n) or a.size() != CMD_ARGS[n].size(): return false
	for i in a.size():
		if typeof(a[i]) != CMD_ARGS[n][i]: return false
		if a[i] is Vector2 and not a[i].is_finite(): return false
		if a[i] is float and not is_finite(a[i]): return false
	var u: Array[Unit] = []
	if not a.is_empty() and a[0] is Array:
		if a[0].size() > 400: return false
		for id in a[0]: if id is int: var e := get_ent(id); if e is Unit and e.team == t and not e.data.has("cross"): u.append(e)
		if u.is_empty(): return false
	var b: Building = null
	if n in ["train", "untrain", "sell", "rally", "super"]: var e := get_ent(a[0]); if e is Building and e.team == t: b = e
	match n:
		"move": order_move(u, a[1], a[2])
		"face": order_move(u, a[1], a[2] and not a[3], a[3], wrapf(a[4], -PI, PI))
		"reverse": order_move(u, a[1], false, true)
		"attack":
			var e := get_ent(a[1]); if e == null or not (foe(e.team, t) or (e.team == NOBODY and not (e.is_b and Shelter.owner(e) >= 0 and not foe(Shelter.owner(e), t)))) or not (land.visible_to(t, e.p2) or e.is_b): return false
			var f := u.filter(func(x): return x.can_hit(e)); for x in f: x.give("attack", Vector2.INF, e)
			for x in u: if x.kind == "droneop" and x.drone == null and x.drone_cd <= 0.0 and x.p2.distance_to(e.p2) < x.drone_range() and e.armor != "air": x.launch(e)
			var rest := u.filter(func(x): return not f.has(x) and x.kind != "droneop"); if not rest.is_empty(): order_move(rest, e.p2, false)
		"work":
			var e := get_ent(a[1]); if not (e is Building) or e.team > 7 or foe(e.team, t): return false
			for x in u: if x.data.has("builder"): x.give("build" if not e.done else "repair", e.edge(x.p2), e)
		"gather":
			if a[1] < 0 or a[1] >= dumps.size(): return false
			var d: Dictionary = dumps[a[1]]; for x in u: if x.data.has("haul"): x.give("gather", d.p + (x.p2 - d.p).normalized() * 7.0, d)
		"home": for x in u: if x.data.has("haul") and x.load_n > 0: x.order = "gather"; x.phase = "home"; x.job = dumps[0]; x._home()
		"salvage": for k in wrecks: if k.id == a[1] and k.value > 0: for x in u: if x.data.has("builder"): x.give("salvage", k.p, k)
		"enter":
			var e := get_ent(a[1]); if e == null or not (e is Building or e.data.has("carry")): return false
			return Shelter.send(self, u, e)
		"aid":
			var e := get_ent(a[1]); if not (e is Unit) or e.down <= 0.0 or e.inside or foe(e.team, t): return false
			var l := u.filter(func(x): return x.inf and x.down <= 0.0 and not x.data.has("robot")); if l.is_empty(): return false
			l.sort_custom(func(x, y): return x.p2.distance_to(e.p2) + (0.0 if x.data.has("medic") else 30.0) < y.p2.distance_to(e.p2) + (0.0 if y.data.has("medic") else 30.0)); Care.send(self, l[0], e)
			if l.size() > 1: order_move(l.slice(1), e.p2, false)
		"empty": var e := get_ent(a[0]); if e and not e.data.has("ward") and (e is Building or e.team == t): Shelter.empty(self, e, t)
		"stop": for x in u: x.give("idle"); x.target = null
		"auto": for x in u: x.auto_drone = a[1]
		"train": return b != null and (Data.UNITS.has(a[1]) or Army.UPGRADES.has(a[1].trim_prefix("+"))) and train(b, a[1])
		"untrain": if b: untrain(b, a[1])
		"sell": if b: sell(b)
		"rally": if b: b.rally = land.clamp_in(a[1])
		"place":
			var e := get_ent(a[3]); if not (e is Unit) or e.team != t or not e.data.has("builder") or not Data.BUILDINGS.has(a[0]) or place(a[0], a[1], a[2], e) == null: say(t, "Can't build there"); return false
		"power": return Data.POWERS.has(a[0]) and use_power(t, a[0], land.clamp_in(a[1]))
		"buy": return Data.POWERS.has(a[0]) and players[t].buy(a[0])
		"fly":
			var e := get_ent(a[0]); if not (e is Unit) or e.team != t or e.kind != "droneop" or e.drone or e.drone_cd > 0.0: return false
			e.halt(); e.order = "idle"; e.launch(null, true, a[1])
		"boom": var e := get_ent(a[0]); if e is Drone and e.team == t and e.pilot and e.age > 0.6: e.burst_now()
		"unpilot": var e := get_ent(a[0]); if e is Drone and e.team == t: e.pilot = false
		"skill":
			if not Army.ABIL.has(a[1]): return false
			var tg := get_ent(a[3]); var ab: Dictionary = Army.ABIL[a[1]]; if ab.at == "ent" and (tg == null or not land.visible_to(t, tg.p2) or tg.hidden_from(side[t])): return false
			for x in u: if Skills.order(self, x, a[1], land.clamp_in(a[2]), tg): return true
			return false
		"capture": var e := get_ent(a[1]); if e is Building and not e.civ and foe(e.team, t) and not e.data.has("field"): for x in u: if x.data.has("capture"): x.give("capture", e.edge(x.p2), e)
		"kit": for x in u: _kit(x, a[1])
		"super": return b != null and Skills.launch(self, b, land.clamp_in(a[1]))
		"scout": var e := get_ent(a[0]); if e is Unit and e.team == t and e.kind == "droneop" and e.down <= 0.0 and e.inside == null and e.abil_cd.get("scout", 0.0) <= time: e.scout(a[1])
		"line": return line(a[0], a[1], get_ent(a[2]), t)
		"drop": for x in u: Shelter.empty(self, x, t)
		"quit": knock_out(t)
	return true

# --- what the host reports (joined PCs only) --------------------------------------------------------------

func apply(a: Array) -> void:
	match a[0]:
		"u": if not by_id.has(a[3]): add_unit(a[1], a[2], a[4], a[5], a[3])
		"b": if not by_id.has(a[3]): add_building(a[1], a[2], a[4], a[5], a[6], a[3])
		"d":
			if by_id.has(a[2]): return
			var op := get_ent(a[4]) as Unit; var d := spawn_drone(a[1], a[3], null, op, a[5], a[2])
			if op: if op.drone == null: op.drone = d; op.drone_cd = Data.DRONE.reload
		"k":
			var e := get_ent(a[1])
			if e is Unit: e.boom = a[3]
			var by := get_ent(a[4]); if by: by.downs += 1
			if e: kill(e, -1, null, a[2])
		"g": var e := get_ent(a[1]); if e: gone(e)
		"in": var e := get_ent(a[1]); var b := get_ent(a[2]); if e is Unit and b: Shelter.leave(self, e); Shelter.enter(self, e, b, a[3])
		"out": var e := get_ent(a[1]); if e is Unit: Shelter.leave(self, e); e.p2 = a[2]; e.net_p = a[2]; e.position = land.pos3(a[2]); e.reset_physics_interpolation()
		"x": blast_fx(a[1], a[2], a[3])
		"t": if a[1] >= 0 and a[1] < land.trees.size(): fell(land.trees[a[1]], a[2])
		"c": add_crate(a[2], a[3], a[1])
		"cx": for i in crates.size(): if crates[i].id == a[1]: crates[i].node.queue_free(); crates.remove_at(i); break
		"q": var e := get_ent(a[1]); if e is Building: e.queue.assign(a[2]); e.qt = a[3]
		"done": var e := get_ent(a[1]); if e is Building and not e.done: e.finish()
		"st": strike(a[1], a[2], a[3], a[4], a[5], a[6], 0.0)
		"dump": dumps[a[1]].left = a[2]; show_dump(dumps[a[1]])
		"wr": for k in wrecks: if k.id == a[1]: k.t = 0.0
		"say": if a[1] == me or a[1] == -1: message.emit(a[2], a[3], a[4])
		"bell": if a[1] == me: snd(a[2], Vector2.INF)
		"vet": var e := get_ent(a[1]); if e: e.level = a[2]; e.maxhp = a[3]
		"gone": players[a[1]].out = true
		"cl": Skills.cloud(self, a[1], a[2], a[3], a[4])
		"bu": Skills.burn(self, a[1], a[2], a[3], a[4], 0.0, NOBODY, null)
		"pu": Skills.show_pulse(self, a[1], a[2])
		"sun": sunbeam(a[1], a[2])
		"zap": var e := get_ent(a[1]); if e: zap(e, a[2])
		"sh": _sky(a[1], a[2], a[3], a[4], a[5])
		"fly": flyby(a[1], a[2], a[3], a[4])
		"dn": var e := get_ent(a[1]); if e is Unit: e.fall()
		"up": var e := get_ent(a[1]); if e is Unit: e.rise()
		"tk": var e := get_ent(a[1]); if e is Unit: Care.hear(self, e, a[2])
		"mk": var e := get_ent(a[1]); if e: e.marked = time + 15.0
		"cd": var e := get_ent(a[1]); if e is Unit: e.abil_cd[a[2]] = time + Army.ABIL[a[2]].cool
		"su": var e := get_ent(a[1]); if e is Building: e.charge = 0.0
		"rec": var e := get_ent(a[1]); if e is Drone: e.recon = true
		"kt": var e := get_ent(a[1]); if e: e.addon = a[2]; e.fit()
		"own": var e := get_ent(a[1]); if e is Building: e.team = a[2]; e.fit(); e.tint(0.0)
		"ch": var e := get_ent(a[1]); if e is Unit: e.drop(a[2])
		"sum": for i in 8: players[i].tally = a[1][i]
		"end": over = true; winner = a[1]; ended.emit(a[1] == side[me])
