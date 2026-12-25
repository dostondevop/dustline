extends Node
## Saved settings. Everything under "mod_" is an optional extra in Settings > Mods.
signal changed
const PATH := "user://settings.cfg"
var v := {
	"quality": 1, "fullscreen": true, "volume": 0.7, "difficulty": 1, "map": "river", "season": "summer", "time": "day",
	"scale": 1.0, "fps_cap": 60, "name": "", "ip": "", "lang": "en", "army": "uz", "foe": "any", "voices": true, "steady": true, "saver": -1,
	"mod_compact": false, "mod_hotkeys": true, "mod_ranges": true, "mod_insignia": false,
	"mod_edge": true, "mod_info": true,
}
const LEVELS := ["Low", "Medium", "High", "Ultra"]
const MODS := [
	["mod_compact", "Compact control bar", "Smaller command bar, more battlefield"],
	["mod_hotkeys", "Hotkey letters", "Shows the key on every command button"],
	["mod_ranges", "Range indicators", "Weapon range rings on selected units"],
	["mod_insignia", "Ground insignia", "Star markings under selected units"],
	["mod_edge", "Edge scrolling", "Move the camera at the screen edge"],
	["mod_info", "Match info panel", "FPS, army size and income per minute"],
]
var headless := false
var quiet := false               # tests: never touch the window, sound or saved settings

func _ready() -> void:
	headless = DisplayServer.get_name() == "headless"; quiet = OS.get_cmdline_user_args().size() > 0
	var gpu := RenderingServer.get_video_adapter_name().to_lower()   # first start: match the graphics chip
	if gpu.contains("rtx") or gpu.contains("radeon rx"): v.quality = 3 if gpu.contains("rtx 4") or gpu.contains("rtx 5") or gpu.contains("rx 7") or gpu.contains("rx 9") else 2
	elif gpu.contains("geforce") or gpu.contains("arc"): v.quality = 2
	else: v.quality = 0 if gpu.contains("hd graphics") else 1; v.scale = 0.85
	if quiet: return
	var c := ConfigFile.new()
	if c.load(PATH) == OK:
		for k in v:
			var x: Variant = c.get_value("s", k, v[k])
			if typeof(x) == typeof(v[k]): v[k] = x
	v.difficulty = clampi(v.difficulty, 0, 3); v.quality = clampi(v.quality, 0, 3); if not Maps.valid(v.map): v.map = "river"
	v.lang = "en"                                           # this version is English; the other languages come later
	if not Army.ARMIES.has(v.army): v.army = "uz"
	if v.foe != "any" and not Army.ARMIES.has(v.foe): v.foe = "any"
	if not Seasons.RULES.has(v.season): v.season = "summer"

func put(k: String, x: Variant) -> void:
	v[k] = x; if k == "quality": v.saver = -1
	if not quiet: save()
	changed.emit()
func save() -> void:
	var c := ConfigFile.new()
	for n in v: c.set_value("s", n, v[n])
	c.save(PATH)

func on(k: String) -> bool: return v[k]

## High and Ultra use the modern renderer; Low and Medium the light one. Changing between them needs a restart.
func forward() -> bool: return RenderingServer.get_current_rendering_method() == "forward_plus"
func wants_forward() -> bool: return v.quality > 1
func needs_restart() -> bool: return not headless and forward() != wants_forward()
func restart() -> void:
	OS.set_environment("DUSTLINE_AGAIN", "1")                # the next copy inherits this, so it never restarts by itself in a circle
	save(); var a := PackedStringArray(["--rendering-method", "forward_plus" if wants_forward() else "gl_compatibility"]); OS.set_restart_on_exit(true, a); get_tree().quit()

func apply_window() -> void:
	if headless or quiet: return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	var hz := DisplayServer.screen_get_refresh_rate(); Engine.max_fps = 0 if hz > 0 and absf(hz - v.fps_cap) < 3.0 else v.fps_cap      # the screen already paces it; two brakes at the same speed make it stutter
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ADAPTIVE)                                                                  # a late frame is shown at once, it does not wait for the next beat
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v.volume, 0.001))); apply_view()

func apply_view() -> void:
	var vp := get_viewport(); vp.scaling_3d_scale = v.scale
	if forward() and v.scale < 1.0: vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X, Viewport.MSAA_4X][v.quality]
	if is_instance_valid(Steady.now): Steady.now.again()
