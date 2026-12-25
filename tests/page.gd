extends Node
## Picture of one menu page. args: page= map= out=
func _ready() -> void:
	var a := {"page": "solo", "map": "oasis", "out": "/tmp/"}
	for s in OS.get_cmdline_user_args(): var kv := s.split("="); if kv.size() == 2: a[kv[0]] = kv[1]
	Cfg.v.map = a.map; Cfg.v.quality = 0; var m := get_parent(); await m.open_menu(); m.menu.show_page(a.page); for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%spage_%s.png" % [a.out, a.map]); get_tree().quit()
