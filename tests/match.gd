extends Node
## Computer against computer, as fast as this PC can go. args: seed=N mins=N
func _ready() -> void:
	var sd := 1; var mins := 25; var mp := "river"; var se := "summer"; var tm := "cycle"; var aa := "uz"; var ab := "uz"; var df := -1; var every := 9000; var hz := 30
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seed="): sd = int(a.trim_prefix("seed="))
		if a.begins_with("hz="): hz = int(a.trim_prefix("hz="))
		if a.begins_with("every="): every = int(a.trim_prefix("every=")) * 30
		if a.begins_with("mins="): mins = int(a.trim_prefix("mins="))
		if a.begins_with("a="): aa = a.trim_prefix("a=")
		if a.begins_with("b="): ab = a.trim_prefix("b=")
		if a.begins_with("diff="): df = int(a.trim_prefix("diff="))
		if a.begins_with("map="): mp = a.trim_prefix("map=")
		if a.begins_with("season="): se = a.trim_prefix("season=")
	seed(sd); var w := World.new(); add_child(w); w.set_physics_process(false); var c0 := World.duel(mp, se, tm, 1 + sd % 2 if df < 0 else df, 3); c0.players[0].army = aa; c0.players[1].army = ab; w.setup(c0); var t0 := Time.get_ticks_msec(); var worst := 0
	every = every * hz / 30
	for i in mins * 60 * hz:
		var a := Time.get_ticks_usec(); w.step(1.0 / hz); worst = maxi(worst, Time.get_ticks_usec() - a)
		if i % every == every - 1 or w.over:
			var c := {}; for e in w.ents: if e.team < 2: var k := "%d%s" % [e.team, e.kind]; c[k] = c.get(k, 0) + 1
			print("s%d %dmin money %d/%d earned %d/%d killed %d/%d waves %d/%d towns %s rank %d/%d ms/step %.2f worst %.0f %s" % [sd, w.time / 60, w.players[0].money, w.players[1].money, w.players[0].earned, w.players[1].earned, w.players[0].killed, w.players[1].killed, w.players[0].ai.waves, w.players[1].ai.waves, w.towns.map(func(x): return x.owner), w.players[0].rank, w.players[1].rank, (Time.get_ticks_msec() - t0) / float(i + 1), worst / 1000.0, c])
			if Time.get_ticks_msec() - t0 > 150000: print("time limit"); break
		if w.over: print("%s v %s " % [aa, ab], "s%d WINNER %d after %.1f min, shots %d" % [sd, w.winner, w.time / 60, w.shot_count]); break
	await get_tree().process_frame
	get_tree().quit()
