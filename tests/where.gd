extends Node
## Where a step goes in a normal large battle. args: n= units each, map=, warm= seconds first
func _ready() -> void:
	var n := 60; var mp := "ring"; var warm := 14.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("n="): n = int(a.trim_prefix("n="))
		if a.begins_with("map="): mp = a.trim_prefix("map=")
		if a.begins_with("warm="): warm = float(a.trim_prefix("warm="))
	seed(5); var w := World.new(); add_child(w); w.set_physics_process(false); var c := World.duel(mp, "summer", "day", 2, 255)
	for p in c.players: p.on = true; p.ai = true
	w.setup(c); var kinds := ["rifle", "rifle", "rpg", "tank", "gun", "tank", "aa", "arty", "droneop", "heli"]
	for p in w.players:
		if not p.on: continue
		var l := []
		for i in n: l.append(w.add_unit(kinds[i % 10], p.id, w.land.cell_mid(w.land.free_cell(w.land.cell(w.land.clamp_in(p.home * 0.6 + Vector2.from_angle(i * 2.4) * (4 + sqrt(i) * 3.2), 8))))))
		w.refresh(); w.order_move(l, Vector2(randf_range(-30, 30), randf_range(-30, 30)), true)
	for i in int(warm * 30): w.step(1.0 / 30)
	print("things ", w.ents.size(), " pace ", w.pace)
	var T := {}; var steps := 150
	var whole := 0; var hist := []
	for s in steps:
		var a := Time.get_ticks_usec(); w.step(1.0 / 30); var d := Time.get_ticks_usec() - a; whole += d; hist.append(d)
	hist.sort(); print("whole step %.2f ms, 95%% under %.1f, worst %.1f" % [whole / 1000.0 / steps, hist[int(steps * 0.95)] / 1000.0, hist[-1] / 1000.0])
	for s in steps:                                        # the same step once more, by hand, with a watch on every part
		var a := Time.get_ticks_usec(); w.time += 1.0 / 30; w.ticks += 1; w.refresh(); T["refresh"] = T.get("refresh", 0) + Time.get_ticks_usec() - a
		for e in w.ents.duplicate():
			if e.dead: continue
			var k: int = e.every(); if k > 1 and (w.ticks + e.id) % k != 0: continue
			if not is_instance_valid(e.target): e.target = null
			a = Time.get_ticks_usec(); e.beat = k; e.tick(k / 30.0); var key: String = ("building" if e.is_b else ("soldier" if e.inf else e.kind)); T[key] = T.get(key, 0) + Time.get_ticks_usec() - a; T[key + " n"] = T.get(key + " n", 0) + 1
		a = Time.get_ticks_usec(); w._shots(1.0 / 30); w._air(1.0 / 30); w._crates(1.0 / 30); T["shots"] = T.get("shots", 0) + Time.get_ticks_usec() - a
		a = Time.get_ticks_usec(); if w.ticks % 8 < w.sides.size(): w._fog_side(w.sides[w.ticks % 8])
		T["fog"] = T.get("fog", 0) + Time.get_ticks_usec() - a
		a = Time.get_ticks_usec(); if s % 15 == 0: w._zones(); w._towns(0.5); w._check(); Skills.auras(w)
		T["zones auras"] = T.get("zones auras", 0) + Time.get_ticks_usec() - a
		a = Time.get_ticks_usec(); for p in w.players: if p.on and p.ai and not p.out: p.ai.tick(1.0 / 30)
		T["ai"] = T.get("ai", 0) + Time.get_ticks_usec() - a
	for k in T: if not k.ends_with(" n"): print("  %-12s %6.2f ms a step" % [k, T[k] / 1000.0 / steps], "   %.0f us each, %d a step" % [float(T[k]) / T[k + " n"], T[k + " n"] / steps] if T.has(k + " n") else "")
	get_tree().quit()
