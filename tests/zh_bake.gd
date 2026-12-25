extends Node
## Writes the converted Zero Hour maps (tools/zh_maps.py) as map files, and their list as scripts/map_zero.gd. args: from=FOLDER part=i/n list=1
func _ready() -> void:
	var from := ""; var part := 0; var parts := 1; var list := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("from="): from = a.trim_prefix("from=")
		if a.begins_with("part="): part = int(a.get_slice("=", 1).get_slice("/", 0)); parts = int(a.get_slice("/", 1))
		if a == "list=1": list = true
	var names := Array(DirAccess.get_files_at(from)).filter(func(n): return n.ends_with(".json")); names.sort(); var rows := []
	for i in names.size():
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from + "/" + names[i]))
		if list: rows.append(j); continue
		if i % parts != part: continue
		var raw := FileAccess.get_file_as_bytes(from + "/" + names[i].replace(".json", ".raw")); var gn := int(j.gn); var sn := int(j.sn); var a := gn * gn * 4; var b := sn * sn * 4
		var vv := func(l: Array) -> Array: return l.map(func(p): return Vector2(p[0], p[1]))
		var d := {"id": j.id, "half": j.half, "gn": gn, "sn": sn, "hgt": raw.slice(0, a).to_float32_array(), "s1": raw.slice(a, a + b), "s2": raw.slice(a + b, a + 2 * b), "starts": vv.call(j.starts), "dumps": vv.call(j.dumps), "towns": vv.call(j.towns), "props": j.props, "biome": j.biome, "water": j.water, "sea": j.sea,
			"houses": j.houses.map(func(h): return {"p": Vector2(h.p[0], h.p[1]), "kind": h.kind, "rot": h.rot, "r": h.r}), "bridges": j.bridges.map(func(h): return {"p": Vector2(h.p[0], h.p[1]), "along": Vector2(h.along[0], h.along[1]), "len": h.len, "wide": h.wide, "y": h.y})}
		var f := FileAccess.open_compressed("res://maps/%s.map" % j.id, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); f.store_var(d); f.close()
		var pf := FileAccess.open("res://maps/%s.pre" % j.id, FileAccess.WRITE); pf.store_buffer(Maps.picture(d).save_webp_to_buffer(true, 0.85)); pf.close()
	if list:
		var o := "class_name MapZero\n## The battlefields of C&C Generals Zero Hour, converted from the map files that Electronic Arts published under the GPL v3 (maps/ZERO-HOUR-LICENSE.md).\n## Made by tests/zh_bake.gd from tools/zh_maps.py: do not edit by hand.\nconst DEFS := {\n"
		for j in rows: o += "\t\"%s\": {\"name\": \"%s\", \"players\": %d, \"half\": %.1f, \"sym\": 1, \"biome\": \"%s\", \"ready\": true, \"about\": \"%s\", \"starts\": [%s]},\n" % [j.id, j.name, j.starts.size(), j.half, j.biome, j.about, ", ".join(j.starts.map(func(p): return "Vector2(%.2f, %.2f)" % [p[0], p[1]]))]
		var f := FileAccess.open("res://scripts/map_zero.gd", FileAccess.WRITE); f.store_string(o + "}\n"); f.close(); print("list ", rows.size())
	print("ZH part ", part, " done"); get_tree().quit()
