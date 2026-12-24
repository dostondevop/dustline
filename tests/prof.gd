extends Node
func _ready() -> void:
	var w := World.new(); add_child(w); w.set_physics_process(false); w.setup(false, 3)
	for i in 3000: w.step(1.0 / 30)
	var T := {}; var N := 600
	var m := func(k: String, f: Callable) -> void: var a := Time.get_ticks_usec(); f.call(); T[k] = T.get(k, 0) + Time.get_ticks_usec() - a
	for i in N:
		m.call("refresh", w.refresh); w.paths_left = 8; w.time += 1.0 / 30
		for e in w.ents.duplicate(): if not e.dead: m.call(e.kind if e is Unit else "bld", e.tick.bind(1.0 / 30))
		m.call("shots", w._shots.bind(1.0 / 30)); m.call("remains", w._remains.bind(1.0 / 30)); m.call("crates", w._crates.bind(1.0 / 30))
		if i % 8 == 0: m.call("sight", w._sight)
		for p in w.players: m.call("ai", p.ai.tick.bind(1.0 / 30))
	for k in T: print("%s %.3f ms/step" % [k, T[k] / 1000.0 / N])
	print("ents ", w.ents.size()); get_tree().quit()
