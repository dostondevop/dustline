extends Node
## How many places for a big building are there around every start? args: k=airfield
func _ready() -> void:
	var k := "airfield"
	for a in OS.get_cmdline_user_args(): if a.begins_with("k="): k = a.trim_prefix("k=")
	for mp in ["river", "valley", "cross", "pass", "coast", "front", "ring"]:
		var w := World.new(); add_child(w); w.set_physics_process(false); var c := World.duel(mp, "summer", "day", 1, 0); for p in c.players: p.on = true
		w.setup(c); for i in 40: w.step(1.0 / 30)
		var o := []
		for p in w.players:
			if p.home == Vector2.ZERO: continue
			var n := 0; var all := 0
			for r in range(34, 100, 6): for a in 24:
				for y in [0.0, PI * 0.5]:
					all += 1; var q: Vector2 = p.home + Vector2.from_angle(a * TAU / 24) * r
					if not w.near(q, Data.BUILDINGS[k].size.length() * 0.5 + 4.5).any(func(e): return e.is_b) and w.can_place(k, q, y, p.id): n += 1
			o.append(n)
		print("ROOM ", mp, " ", o); w.queue_free()
	get_tree().quit()
