extends Node
## Where the supply trucks are and what they do: seed= a= b= side=
func _ready() -> void:
	var o := {"seed": "2", "a": "usa", "b": "usa", "side": "0", "map": "river"}
	for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: o[x.left(i)] = x.substr(i + 1)
	seed(int(o.seed)); var w := World.new(); add_child(w); w.set_physics_process(false); var c := World.duel(o.map, "summer", "cycle", 2, 3); c.players[0].army = o.a; c.players[1].army = o.b; w.setup(c); var sd := int(o.side)
	for i in 180 * 30:
		w.step(1.0 / 30)
		if i % 450 != 449: continue
		var l := []
		for e in w.ents:
			if e.team != sd or e.dead: continue
			if e.is_b and e.data.has("drop") or e.kind == "depot": l.append("DEPOT %s done=%s" % [e.p2.round(), e.done])
			elif not e.is_b and e.data.has("haul"): l.append("%s %s%s n%d v%.0f job %s arr=%s" % [e.p2.round(), e.order, ":" + e.phase, e.load_n, e.speed, e.job.p.round() if e.job is Object and "left" in e.job else "-", e.arrived])
		print("%d s money %d earned %d | " % [w.time, w.players[sd].money, w.players[sd].earned], " | ".join(l))
	get_tree().quit()
