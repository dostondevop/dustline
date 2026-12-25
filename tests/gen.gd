extends Node
## Builds invented maps and checks that a fair battle is possible on each. args: part=i/n count=.. sheet=PATH
func _ready() -> void:
	var part := 0; var parts := 1; var count := 48; var sheet := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("part="): part = int(a.get_slice("=", 1).get_slice("/", 0)); parts = int(a.get_slice("/", 1))
		if a.begins_with("count="): count = int(a.get_slice("=", 1))
		if a.begins_with("sheet="): sheet = a.trim_prefix("sheet=")
	var given := []; for a in OS.get_cmdline_user_args(): if a.begins_with("maps="): given = Array(a.trim_prefix("maps=").split(",")); if given == ["all"]: given = Maps.DEFS.keys()
	if not given.is_empty(): count = given.size()
	var bad := 0; var ok := 0; var im := Image.create_empty(330 * 4, 330 * 3, false, Image.FORMAT_RGB8); var worst := 0; var shown := 0
	for i in count:
		if i % parts != part: continue
		var rng := RandomNumberGenerator.new(); rng.seed = i + 1; var o := [[0, 0, 1, 0, 1, 2][i % 6], i % 2, (i / 2) % 4, (i / 3 + i) % 4, (i / 5) % 3, (i / 7) % 3, rng.randi() % 100000]; var id: String = given[i] if not given.is_empty() else MapGen.name_of(o)
		var t0 := Time.get_ticks_msec(); var d := Maps.bake(id); worst = maxi(worst, Time.get_ticks_msec() - t0); var why := []; var def := Maps.def(id); var n: int = def.players
		if d.starts.size() != n: why.append("starts %d" % d.starts.size())
		var land := Terrain.new(); add_child(land); land.setup(id, "summer"); var home: Vector2 = d.starts[0] + Vector2(12, 12)
		for q in range(1, n):
			if d.starts[q].distance_to(d.starts[0]) < 90.0: why.append("bases close")
			var way := land.path(home, d.starts[q] + Vector2(12, 12)); if way.is_empty() or way[-1].distance_to(d.starts[q]) > 24.0: why.append("no way to base %d" % q)
		for q in d.dumps: var way := land.path(home, q); if way.is_empty() or way[-1].distance_to(q) > 12.0: why.append("goods cut off")
		for q in d.towns: var way := land.path(home, q); if way.is_empty() or way[-1].distance_to(q) > 12.0: why.append("town cut off")
		for s in d.starts: if d.dumps.filter(func(q): return q.distance_to(s) < 62.0).is_empty(): why.append("no goods near a base")
		if d.towns.size() < 2 and def.sym > 1 and not (d.towns.size() == 1 and d.towns[0] == Vector2.ZERO): why.append("towns %d" % d.towns.size())
		if d.houses.size() < 6: why.append("houses %d" % d.houses.size())
		land.free(); if why.is_empty(): ok += 1
		else: bad += 1; print("FAIL ", id, " ", why)
		if sheet != "" and shown < 6: im.blit_rect(Maps.picture(d), Rect2i(0, 0, 320, 320), Vector2i((shown % 4) * 330, (shown / 4) * 330)); var sk := MapGen.sketch(id); sk.resize(320, 320); im.blit_rect(sk, Rect2i(0, 0, 320, 320), Vector2i(((shown + 6) % 4) * 330, ((shown + 6) / 4) * 330)); shown += 1
	if sheet != "": im.save_jpg(sheet, 0.9)
	print("GEN part ", part, " ok=", ok, " bad=", bad, " slowest ", worst, " ms"); get_tree().quit()
