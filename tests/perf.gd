extends Node
## What each graphics feature costs on this PC (milliseconds per frame).
var main: Node
func ms() -> float:
	for i in 8: await get_tree().process_frame
	var t := Time.get_ticks_usec(); var k := 0
	while Time.get_ticks_usec() - t < 1200000: await get_tree().process_frame; k += 1
	return 1200.0 / k
func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(1920, 1080)); await main.start(false, 1); var P0: Play = main.play; P0.autotest = true; Engine.max_fps = 0; var vp := get_viewport(); vp.msaa_3d = Viewport.MSAA_2X; vp.scaling_3d_scale = 1.0
	P0.cam.at = Vector2(-60, 60); P0.cam.want = 110; await get_tree().create_timer(1.5).timeout
	print("all on %.1f" % await ms()); vp.msaa_3d = 0; print("no msaa %.1f" % await ms()); P0.w.look.env.glow_enabled = false; print("and no glow %.1f" % await ms()); P0.w.look.sun.shadow_enabled = false; print("and no shadow %.1f" % await ms()); P0.w.look.sun.shadow_enabled = true
	vp.scaling_3d_scale = 0.7; print("70%% scale, shadow %.1f" % await ms()); vp.scaling_3d_scale = 1.0; P0.hud.root.visible = false; print("no hud %.1f" % await ms()); P0.hud.root.visible = true
	for c in P0.w.land.get_children(): if c is MeshInstance3D: c.visible = false
	print("no ground %.1f" % await ms()); get_tree().quit()
