extends Node
func _ready() -> void:
	var w := World.new(); add_child(w); w.set_physics_process(false); w.setup(World.duel("river", "summer", "day", 1, 0))
	for e in w.ents.duplicate(): if e is Unit: w.gone(e)
	var l := []; for i in 4: l.append(w.add_unit("rpg", 0, Vector2(-60 + i * 2, 90)))
	var b := w.add_unit("tank", 1, Vector2(-58, 52)); var op := w.add_unit("droneop", 0, Vector2(-60, 20)); w.add_unit("rifle", 0, Vector2(-112, 50)); var b4 := w.add_unit("arty", 1, Vector2(-112, 14)); b4.weap = {}
	for i in 600:
		w.step(1.0 / 30)
		if i % 100 == 0:
			if i == 0: print(w.sides, w.side, l[0].sight, " ", w.sight_of(l[0]), " cnt ", w.land.fog[0].count(255), " eyes ", w.ents.filter(func(e): return e.team == 0).size(), " at ", w.land.visible_to(0, l[0].p2))
			print(i, " vis ", w.land.visible_to(0, b.p2) if is_instance_valid(b) else "dead", " tank ", b.hp if is_instance_valid(b) else 0, " t ", l.map(func(u): return is_instance_valid(u) and is_instance_valid(u.target)), " shots ", w.shot_count, " flying ", w.shots.size(), " op ", op.drone_cd, " ", op.order, " arty seen ", w.land.visible_to(0, b4.p2) if is_instance_valid(b4) else "dead", " drones ", w.ents.filter(func(e): return e is Drone).map(func(d): return [d.position, d.life]))
	get_tree().quit()
