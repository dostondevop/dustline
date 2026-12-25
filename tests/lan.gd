extends Node
## A real network battle between separate copies of the game on this PC.
## args: role=host|join, id=N, people=N, secs=N, map=, n=units each, port=, quit=N (this one leaves after so many seconds)
var a := {"role": "host", "id": "0", "people": "3", "secs": "35", "map": "cross", "n": "20", "port": "47801", "quit": "0", "drop": "0"}
var w: World
var t := 0.0
var steps := []
var rng := RandomNumberGenerator.new()
var act := 0.0
var dug := false
var done := false
var seen := {}
var ticks := 0
var last := {}                  # when the host last had it alive
func _ready() -> void:
	for x in OS.get_cmdline_user_args(): if x.contains("="): a[x.get_slice("=", 0)] = x.get_slice("=", 1)
	rng.seed = int(a.id) + 7; Cfg.v.name = "P" + a.id; Net.starting.connect(_start); Net.closed.connect(func(why): print(a.id, " closed: ", why); if not done: get_tree().quit(2)); Net.go.connect(func(): print(a.id, " go"))
	if a.role == "host":
		if not Net.open(a.map, "summer", "night", int(a.port)): print("cannot open"); get_tree().quit(1)
		Net.lobby_changed.connect(_host_look, CONNECT_DEFERRED)
	else: await get_tree().create_timer(2.0 + int(a.id) * 0.15).timeout; Net.join("127.0.0.1", int(a.port)); Net.lobby_changed.connect(func(): if not Net.lobby.is_empty() and not Net.lobby.slots[Net.slot].ready: Net.edit("ready", true))
func _host_look() -> void:
	if Net.playing or Net.lobby.is_empty(): return
	var h: int = Net.lobby.slots.filter(func(s): return s.kind == "human").size()
	if h == int(a.people) and Net.can_start() == "": Net.begin()
func _start(c: Dictionary) -> void:
	w = World.new(); add_child(w); w.setup(c)
	if Net.host:
		for p in w.players: if p.on: p.money = 30000; for i in int(a.n): w.add_unit(["rifle", "tank", "gun", "rpg", "droneop", "heli"][i % 6], p.id, w.land.cell_mid(w.land.free_cell(w.land.cell(w.land.clamp_in(p.home + Vector2.from_angle(i * 2.4) * (14 + sqrt(i) * 3.2), 8)))))
	Net.loaded(w)
func _physics_process(dt: float) -> void:
	if w == null or not is_instance_valid(w) or not w.is_physics_processing() or done: return
	t += dt; act -= dt
	if act <= 0.0:                             # everyone gives orders like a busy player
		act = 1.5; var my := w.ents.filter(func(e): return e.team == w.me and e is Unit and not (e is Drone)); var ids := my.map(func(e): return e.id)
		var dg: Array = my.filter(func(e): return e.kind == "digger"); my = my.filter(func(e): return e.kind != "digger"); ids = my.map(func(e): return e.id)
		if not dug and not dg.is_empty():                    # one trench for each player, drawn from their own PC
			dug = true; var hm: Vector2 = dg[0].p2; for i in 24:
				var q := hm + Vector2.from_angle(i * 2.4) * (12.0 + i); var j := Dig.lay("trench", q, q + Vector2(16, 0), 0)
				if range(j.size() - 1).all(func(n): var d := j[n + 1] - j[n]; return w.can_place("trench", (j[n] + j[n + 1]) * 0.5, atan2(-d.y, d.x), w.me)): w.cmd("line", ["trench", j, dg[0].id]); break
		var men := my.filter(func(e): return e.kind == "rifle").slice(0, 3); for e in w.ents: if e.team == w.me and Dig.is_line(e) and e.done and not men.is_empty(): w.cmd("enter", [men.map(func(x): return x.id), e.id]); for x in men: ids.erase(x.id); break
		if t < float(a.secs) - 8.0: w.cmd("move", [ids, Vector2(rng.randf_range(-60, 60), rng.randf_range(-60, 60)), true])
		else: w.cmd("stop", [ids])
		if not my.is_empty() and t < float(a.secs) - 8.0: w.cmd("reverse", [ids.slice(0, 4), Vector2(rng.randf_range(-60, 60), rng.randf_range(-60, 60))]); w.cmd("face", [ids.slice(4, 8), Vector2(rng.randf_range(-60, 60), rng.randf_range(-60, 60)), true, false, rng.randf_range(-3, 3)])
		for b in w.ents: if b.team == w.me and b.kind == "hq": w.cmd("train", [b.id, "digger"])
	if int(a.quit) > 0 and t > int(a.quit): print(a.id, " leaves"); done = true; Net.close(); get_tree().quit(); return
	if Net.host and t > float(a.secs) - 1.0: for e in w.ents: seen[e.id] = seen.get(e.id, 0) + 1
	if Net.host and t > float(a.secs) - 1.0: ticks += 1
	if Net.host: for e in w.ents: if not e.dead: last[e.id] = t
	if t > float(a.secs) + (1.0 if Net.host else 0.0): _finish()
func _finish() -> void:
	done = true; var o := {}
	for e in w.ents: if not e.is_b or not e.civ: o[e.id] = [e.kind, e.team, e.p2, e.hp, e.net_hidden]
	var f := FileAccess.open("user://lan_%s.var" % a.id, FileAccess.WRITE); f.store_var([w.me, o, w.players[w.me].money, w.towns.map(func(x): return x.owner), w.land.fog[w.side[w.me]] if not Net.host else PackedByteArray()]); f.close()
	var tl := w.ents.filter(func(e): return Dig.is_line(e)); print(a.id, " trench pieces ", tl.size(), " finished ", tl.filter(func(e): return e.done).size(), " joints ", tl.reduce(func(s, e): return s + e.links.size(), 0), " men in them ", tl.reduce(func(s, e): return s + Shelter.people(e).size(), 0))
	print(a.id, " done, things ", o.size(), " KB in ", Net.bytes_in / 1024, " out ", Net.bytes_out / 1024, " fps ", Engine.get_frames_per_second())
	if Net.host: print("run by the computer: ", w.players.filter(func(p): return p.on and p.ai != null).map(func(p): return p.id))
	if Net.host: await get_tree().create_timer(2.5).timeout; _compare()
	else: await get_tree().create_timer(5.0).timeout
	get_tree().quit()
func _compare() -> void:
	var h: Array = FileAccess.open("user://lan_0.var", FileAccess.READ).get_var()
	for i in range(1, int(a.people)):
		var f := FileAccess.open("user://lan_%d.var" % i, FileAccess.READ); if f == null: print("no result from ", i); continue
		var c: Array = f.get_var(); var miss := 0; var extra := 0; var off := 0.0; var worst := 0.0; var who := ""; var n := 0; var hp := 0
		for id in h[1]:
			if not c[1].has(id): miss += int(seen.get(id, 0) >= ticks); continue   # only things that lived through the whole last two seconds count
			if h[1][id][1] == c[0]: var d: float = h[1][id][2].distance_to(c[1][id][2]); off += d; n += 1; who = h[1][id][0] if d > worst else who; worst = maxf(worst, d); if absf(h[1][id][3] - c[1][id][3]) > 12: hp += 1
		for id in c[1]: if not h[1].has(id) and t - last.get(id, -99.0) > 4.0: extra += 1; print("extra: %s, the host had it until %.1f s of %.1f, it was heading out for player %d" % [c[1][id], last.get(id, -1.0), t, i])
		print("player %d: missing %d, extra %d, own things %d, average offset %.2f m, worst %.2f m (%s), health differs %d, towns same %s" % [i, miss, extra, n, off / maxi(n, 1), worst, who, hp, c[3] == h[3]])
