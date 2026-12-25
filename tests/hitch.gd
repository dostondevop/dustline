extends Node
## Which models does a battle still fetch after the loading screen? Loads a match, then asks for every model of both sides.
func _ready() -> void:
	var c := World.duel("river", "summer", "day", 1, 2); var m := get_parent(); var t := Time.get_ticks_msec(); await m.start(c); print("start of a battle ms ", Time.get_ticks_msec() - t)
	var had := Art.cache.keys(); var late := 0; for i in 60: await get_tree().process_frame; if i % 10 == 0: for e in m.play.w.ents: if e is Unit: e.set_lod(1 - e.lod)
	for k in Art.cache: if not had.has(k): late += 1; print("late ", k)
	print("HITCH models ready ", had.size(), " fetched later ", late); get_tree().quit()
