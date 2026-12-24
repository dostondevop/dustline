extends Node
## Writes the map files. args: maps=a,b
func _ready() -> void:
	var l: Array = Maps.DEFS.keys()
	for a in OS.get_cmdline_user_args(): if a.begins_with("maps="): l = Array(a.trim_prefix("maps=").split(","))
	for id in l:
		var t := Time.get_ticks_msec(); var d := Maps.bake(id); var f := FileAccess.open_compressed("res://maps/%s.map" % id, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); f.store_var(d); f.close()
		var p: Dictionary = d.props; print(id, " houses ", d.houses.size(), " trees ", p.tree.size(), "+", p.pine.size(), " walls ", p.wall.size(), " cars ", p.car.size(), " starts ", d.starts.size(), " ", Time.get_ticks_msec() - t, " ms")
		var im := Image.create_empty(d.sn / 2, d.sn / 2, false, Image.FORMAT_RGB8); var gh: float = d.half + 40.0       # preview to look at
		for j in d.sn / 2: for i in d.sn / 2:
			var x: float = (i + 0.5) * 1.25 - d.half; var z: float = (j + 0.5) * 1.25 - d.half; var k := int((z + gh) / 1.6) * int(d.gn) + int((x + gh) / 1.6); var y: float = d.hgt[k]; var s: float = y - d.hgt[k + 2]
			var c := Color(0.5, 0.45, 0.32) * (1.0 + s * 0.25 + y * 0.03); var q: int = (j * 2 * d.sn + i * 2) * 4
			c = c.lerp(Color(0.3, 0.38, 0.2), d.s1[q + 2] / 400.0).lerp(Color(0.35, 0.27, 0.2), d.s1[q] / 300.0).lerp(Color(0.25, 0.25, 0.26), d.s2[q] / 255.0)
			if y < -0.8: c = Color(0.1, 0.27, 0.35) if y > -2.2 else Color(0.05, 0.15, 0.28)
			im.set_pixel(i, j, c)
		for h in d.houses: im.fill_rect(Rect2i(Vector2i((h.p + Vector2(d.half, d.half)) / 1.25) - Vector2i(3, 3), Vector2i(6, 6)), Color(0.75, 0.6, 0.45))
		if false: for h in d.starts: im.fill_rect(Rect2i(Vector2i((h + Vector2(d.half, d.half)) / 1.25) - Vector2i(5, 5), Vector2i(10, 10)), Color.RED)
		if false: for h in d.dumps: im.fill_rect(Rect2i(Vector2i((h + Vector2(d.half, d.half)) / 1.25) - Vector2i(3, 3), Vector2i(6, 6)), Color.YELLOW)
		for b in d.bridges: for q in range(-20, 21): im.fill_rect(Rect2i(Vector2i((b.p + b.along * q / 40.0 * b.len + Vector2(d.half, d.half)) / 1.25) - Vector2i(3, 3), Vector2i(6, 6)), Color.WHITE)
		im.resize(320, 320, Image.INTERPOLATE_LANCZOS); var pf := FileAccess.open("res://maps/%s.pre" % id, FileAccess.WRITE); pf.store_buffer(im.save_webp_to_buffer(true, 0.85)); pf.close()
		im.resize(480, 480); im.save_jpg("D:/zero-hour/shots/map_%s.jpg" % id)
	get_tree().quit()
