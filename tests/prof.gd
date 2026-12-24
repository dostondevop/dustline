extends Node
## Where the time of a step goes with eight full armies. args: at=seconds to simulate first
func _ready() -> void:
	var at := 12.0
	for a in OS.get_cmdline_user_args(): if a.begins_with("at="): at = float(a.trim_prefix("at="))
	seed(5); var w := World.new(); add_child(w); w.set_physics_process(false); var c := World.duel("ring", "summer", "day", 2, 0)
	for p in c.players: p.on = true
	w.setup(c); var kinds := ["rifle", "rifle", "rpg", "tank", "gun", "tank", "aa", "arty", "droneop", "heli"]
	for p in w.players:
		var l := []
		for i in 150: l.append(w.add_unit(kinds[i % 10], p.id, w.land.cell_mid(w.land.free_cell(w.land.cell(w.land.clamp_in(p.home * 0.45 + Vector2.from_angle(i * 2.4) * (4 + sqrt(i) * 3.2), 8))))))
		w.refresh(); w.order_move(l, Vector2.ZERO, true)
	for i in int(at * 30): w.step(1.0 / 30)
	var us := w.ents.filter(func(e): return e is Unit); print("units ", us.size(), " moving ", us.filter(func(u): return not u.arrived).size(), " with target ", us.filter(func(u): return is_instance_valid(u.target)).size())
	var n := 0; for u in us: n += w.near(u.p2, u.r + 3.6).size()
	print("neighbours each ", float(n) / us.size())
	var time := func(name: String, f: Callable) -> void: var a := Time.get_ticks_usec(); f.call(); print("%-22s %6.2f ms" % [name, (Time.get_ticks_usec() - a) / 1000.0])
	time.call("near small", func(): for u in us: w.near(u.p2, u.r + 3.6))
	time.call("find_target", func(): for u in us: if not u.weap.is_empty(): u.find_target(u.weap.range))
	time.call("_move", func(): for u in us: if is_instance_valid(u) and not u.dead: u._move(1.0 / 30))
	us = us.filter(func(u): return is_instance_valid(u) and not u.dead)
	for u in us: if not is_instance_valid(u.target): u.target = null
	time.call("fight", func(): for u in us: u.fight(1.0 / 30))
	us = us.filter(func(u): return is_instance_valid(u) and not u.dead)
	time.call("_pose", func(): for u in us: u._pose(1.0 / 30, true, false))
	time.call("refresh", w.refresh); time.call("fog one side", w._fog_side.bind(0)); time.call("shots", w._shots.bind(1.0 / 30)); time.call("zones", w._zones); time.call("seen", w._seen); time.call("path x10", func(): for i in 10: w.land.path(us[i].p2, Vector2(100, 100)))
	time.call("whole step", w.step.bind(1.0 / 30)); get_tree().quit()
