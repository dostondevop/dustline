extends Node
## Where does the time of one frame go? args: q=
var main: Node
func fps(n: String) -> void:
	for i in 2: await get_tree().process_frame
	var t := Time.get_ticks_usec(); for i in 3: await get_tree().process_frame
	print("%s %d ms, script %d ms, physics %d ms, draws %d, ktris %d" % [n, (Time.get_ticks_usec() - t) / 3000, Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
func _ready() -> void:
	Cfg.v.quality = 0; Cfg.v.scale = 0.4; Cfg.apply_view(); DisplayServer.window_set_size(Vector2i(960, 540)); await main.start(World.duel("river", "winter", "night")); var g: Play = main.play; g.autotest = true; await fps("battle")
	g.hud.root.hide(); await fps("no hud"); g.hud.root.show(); g.hud.set_process(false); await fps("hud still"); g.hud.set_process(true)
	g.w.look.hide(); await fps("no look"); g.w.look.show(); g.w.hide(); await fps("no world"); g.w.show(); get_tree().paused = true; await fps("paused"); get_tree().quit()
