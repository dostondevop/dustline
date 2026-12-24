extends Node
## Computer against computer, as fast as this PC can go. args: seed=N mins=N
func _ready() -> void:
	var sd := 1; var mins := 25; var mp := "river"; var se := "summer"; var tm := "cycle"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seed="): sd = int(a.trim_prefix("seed="))
		if a.begins_with("mins="): mins = int(a.trim_prefix("mins="))
		if a.begins_with("map="): mp = a.trim_prefix("map=")
		if a.begins_with("season="): se = a.trim_prefix("season=")
	seed(sd); var w := World.new(); add_child(w); w.set_physics_process(false); w.setup(World.duel(mp, se, tm, 1 + sd % 2, 3)); var t0 := Time.get_ticks_msec(); var worst := 0
	for i in mins * 60 * 30:
		var a := Time.get_ticks_usec(); w.step(1.0 / 30); worst = maxi(worst, Time.get_ticks_usec() - a)
		if i % 9000 == 8999 or w.over:
			var c := {}; for e in w.ents: if e.team < 2: var k := "%d%s" % [e.team, e.kind]; c[k] = c.get(k, 0) + 1
			print("s%d %dmin money %d/%d earned %d/%d killed %d/%d waves %d/%d towns %s rank %d/%d ms/step %.2f worst %.0f %s" % [sd, w.time / 60, w.players[0].money, w.players[1].money, w.players[0].earned, w.players[1].earned, w.players[0].killed, w.players[1].killed, w.players[0].ai.waves, w.players[1].ai.waves, w.towns.map(func(x): return x.owner), w.players[0].rank, w.players[1].rank, (Time.get_ticks_msec() - t0) / float(i + 1), worst / 1000.0, c])
			if Time.get_ticks_msec() - t0 > 75000: print("time limit"); break
		if w.over: print("s%d WINNER %d after %.1f min, shots %d" % [sd, w.winner, w.time / 60, w.shot_count]); break
	await get_tree().process_frame
	get_tree().quit()
