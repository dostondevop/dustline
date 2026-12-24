extends SceneTree
## Packs the downloaded photo textures into two texture arrays the graphics card can read directly.
func _initialize() -> void:
	var a: Array[Image] = []; var n: Array[Image] = []
	for l in Seasons.LAYERS:
		var d := Image.load_from_file("D:/zero-hour/assets/tex/%s_d.jpg" % l); var r := Image.load_from_file("D:/zero-hour/assets/tex/%s_r.jpg" % l); var m := Image.load_from_file("D:/zero-hour/assets/tex/%s_n.jpg" % l)
		for i in [d, r, m]: if i.get_width() != 1024: i.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
		d.convert(Image.FORMAT_RGBA8); r.convert(Image.FORMAT_L8); m.convert(Image.FORMAT_RGB8); var x := d.get_data(); var y := r.get_data()
		# even out brightness between photos so that seams and seasons match
		var s := d.duplicate(); s.resize(1, 1, Image.INTERPOLATE_TRILINEAR)
		for i in 1024 * 1024: x[i * 4 + 3] = y[i]
		d = Image.create_from_data(1024, 1024, false, Image.FORMAT_RGBA8, x); d.generate_mipmaps(); d.compress(Image.COMPRESS_BPTC, Image.COMPRESS_SOURCE_SRGB); a.append(d)
		m.resize(512, 512, Image.INTERPOLATE_LANCZOS); m.generate_mipmaps(); m.compress(Image.COMPRESS_BPTC, Image.COMPRESS_SOURCE_GENERIC); n.append(m); print(l, " average ", s.get_pixel(0, 0))
	_save("res://art/ground_a.tex", a); _save("res://art/ground_n.tex", n); quit()

func _save(path: String, l: Array[Image]) -> void:
	var o := {"w": l[0].get_width(), "f": l[0].get_format(), "d": l.map(func(i): return i.get_data())}
	var f := FileAccess.open_compressed(path, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); f.store_var(o); f.close()
	print(path, " format ", o.f, " layers ", o.d.size(), " bytes each ", o.d[0].size())
