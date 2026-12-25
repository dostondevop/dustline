extends Node
## Writes the map files. args: maps=a,b
func _ready() -> void:
	var l: Array = Maps.DEFS.keys()
	for a in OS.get_cmdline_user_args(): if a.begins_with("maps="): l = Array(a.trim_prefix("maps=").split(","))
	for id in l:
		if Maps.def(id).get("ready", false): continue
		var t := Time.get_ticks_msec(); var d := Maps.bake(id); var f := FileAccess.open_compressed("res://maps/%s.map" % id, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); f.store_var(d); f.close()
		var p: Dictionary = d.props; print(id, " houses ", d.houses.size(), " trees ", p.tree.size(), "+", p.pine.size(), " walls ", p.wall.size(), " cars ", p.car.size(), " starts ", d.starts.size(), " ", Time.get_ticks_msec() - t, " ms")
		var im := Maps.picture(d); var pf := FileAccess.open("res://maps/%s.pre" % id, FileAccess.WRITE); pf.store_buffer(im.save_webp_to_buffer(true, 0.85)); pf.close()
	get_tree().quit()
