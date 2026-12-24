extends Node
## Eight full armies on the biggest map, without pictures: how long does one step take? args: n=units each, mins=, map=
func _ready() -> void:
	var n := 150; var mins := 3.0; var mp := "ring"; var season := "summer"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("n="): n = int(a.trim_prefix("n="))
		if a.begins_with("mins="): mins = float(a.trim_prefix("mins="))
		if a.begins_with("map="): mp = a.trim_prefix("map=")
		if a.begins_with("season="): season = a.trim_prefix("season=")
	seed(5); var w := World.new(); add_child(w); w.set_physics_process(false); var c := World.duel(mp, season, "cycle", 2, 255)
	for p in c.players: p.on = true; p.ai = true
	var t0 := Time.get_ticks_msec(); w.setup(c); print("setup ms ", Time.get_ticks_msec() - t0); w.net_on = true
	var kinds := ["rifle", "rifle", "rpg", "tank", "gun", "tank", "aa", "arty", "droneop", "heli"]
	for p in w.players:
		if not p.on: continue
		var l := []; p.money = 20000
		for i in n: var q := w.land.cell_mid(w.land.free_cell(w.land.cell(w.land.clamp_in(p.home + Vector2.from_angle(i * 2.4) * (14 + sqrt(i) * 3.2), 8)))); l.append(w.add_unit(kinds[i % 10], p.id, q))
		w.refresh(); w.order_move(l, Vector2(randf_range(-30, 30), randf_range(-30, 30)), true)
	var worst := 0; var sum := 0; var cnt := 0; var over33 := 0; t0 = Time.get_ticks_msec(); var hist := []
	for i in int(mins * 1800):
		if i % 8 == 0: for e in w.ents: if e is Unit: e.lod = 0 if e.p2.length() < 60.0 else 1      # as if the camera stood over the middle, where the fight is
		var a := Time.get_ticks_usec(); w.step(1.0 / 30); var d := Time.get_ticks_usec() - a; w.events.clear(); w.shot_log.clear(); worst = maxi(worst, d); sum += d; cnt += 1; hist.append(d); if d > 33000: over33 += 1
		if d > 60000: print("  spike %.0f ms at %.1fs, route finding %.0f ms, shots flying %d" % [d / 1000.0, w.time, w.path_us / 1000.0, w.shots.size()])
		if i % 900 == 899: print("%ds  things %d  avg %.1f ms  worst %.0f  over 33 ms: %d%%  shots %d" % [int(w.time), w.ents.size(), sum / 1000.0 / cnt, worst / 1000.0, over33 * 100 / cnt, w.shot_count]); worst = 0; sum = 0; cnt = 0; over33 = 0
		if i % 30 == 0: await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > 100000: print("time limit at ", i); break
	print("STRESS done, sides alive ", w.players.filter(func(p): return p.on and not p.out).size()); get_tree().quit()
