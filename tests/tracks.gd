extends Node
## Do wheels, belts and boots leave marks, and do the marks stay? args: q=, map=, season=, out= (picture of the marks)
func _ready() -> void:
	var a := {"q": "2", "map": "river", "season": "summer", "out": ""}
	for s in OS.get_cmdline_user_args(): var kv := s.split("="); if kv.size() == 2: a[kv[0]] = kv[1]
	Cfg.v.quality = int(a.q); await get_parent().start(World.duel(a.map, a.season, "day", 1, 254)); var P: Play = get_parent().play; P.autotest = true; var w := P.w; var bad := 0
	for i in 4: await get_tree().process_frame
	var h: Vector2 = w.players[0].home; var d := -h.normalized(); var s := d.orthogonal(); var at := w.land.cell_mid(w.land.free_cell(w.land.cell(h + d * 30.0)))
	var l := []; for k: Array in [["tank", -9.0], ["truck", 0.0], ["rifle", 9.0]]: l.append([k[0], w.add_unit(k[0], 0, w.land.cell_mid(w.land.free_cell(w.land.cell(at + s * k[1]))))])
	w.refresh(); await _wait(0.6); var before := _ink(w); var from := l.map(func(x): return x[1].p2)
	for x in l: w.order_move([x[1]] as Array[Unit], x[1].p2 + d * 26.0, false)
	await _wait(7.0); var mid := _ink(w); var im := w.land.tracks.get_texture().get_image()
	for i in 3:
		var u: Unit = l[i][1]; var best := 0.0; var m: Vector2 = (from[i] + u.p2) * 0.5; var o := Vector2(w.land.HALF, w.land.HALF)
		for q in 900: var c := Vector2i((m + Vector2(q % 30 - 15, q / 30 - 15) * 0.2 + o) / w.land.tracks.px); best = maxf(best, im.get_pixelv(c).r)
		print("TRACKS ", l[i][0], " went ", snappedf(u.p2.distance_to(from[i]), 0.1), " m, mark ", snappedf(best, 0.01)); if best < 0.25: bad += 1
	await _wait(2.0); var after := _ink(w); if mid <= before or after < mid: bad += 1
	print("TRACKS dots before ", before, ", after driving ", mid, ", later ", after, "  bad=", bad)
	if a.out != "": im.save_png(a.out)
	get_tree().quit()
func _wait(t: float) -> void: await get_tree().create_timer(t, false).timeout
func _ink(w: World) -> int:
	var b := w.land.tracks.get_texture().get_image(); b.resize(b.get_width() / 2, b.get_height() / 2, Image.INTERPOLATE_NEAREST); var by := b.get_data(); var n := 0
	for i in range(0, by.size(), 4): if by[i] > 20: n += 1
	return n
