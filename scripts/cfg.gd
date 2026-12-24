extends Node
## Saved settings. Everything under "mod_" is an optional extra in Settings > Mods.
signal changed
const PATH := "user://settings.cfg"
var v := {
	"quality": 1, "fullscreen": true, "volume": 0.7, "difficulty": 1, "theme": "desert",
	"scale": 1.0, "fps_cap": 60,
	"mod_compact": false, "mod_hotkeys": true, "mod_ranges": true, "mod_insignia": false,
	"mod_edge": true, "mod_info": true, "mod_winter": true,
}
const MODS := [
	["mod_compact", "Compact control bar", "Smaller command bar, more battlefield"],
	["mod_hotkeys", "Hotkey letters", "Shows the key on every command button"],
	["mod_ranges", "Range indicators", "Weapon range rings on selected units"],
	["mod_insignia", "Ground insignia", "Star markings under selected units"],
	["mod_edge", "Edge scrolling", "Move the camera at the screen edge"],
	["mod_info", "Match info panel", "FPS, army size and income per minute"],
	["mod_winter", "Winter theatre", "Adds the snow map to the start menu"],
]
var headless := false

func _ready() -> void:
	headless = DisplayServer.get_name() == "headless"
	var gpu := RenderingServer.get_video_adapter_name().to_lower()   # first start: match the graphics chip
	if gpu.contains("intel") and not gpu.contains("arc"): v.scale = 0.85
	elif gpu.contains("geforce") or gpu.contains("radeon rx") or gpu.contains("arc"): v.quality = 2
	var c := ConfigFile.new()
	if c.load(PATH) == OK:
		for k in v:
			var x: Variant = c.get_value("s", k, v[k])
			if typeof(x) == typeof(v[k]): v[k] = x

func put(k: String, x: Variant) -> void:
	v[k] = x
	var c := ConfigFile.new()
	for n in v: c.set_value("s", n, v[n])
	c.save(PATH)
	changed.emit()

func on(k: String) -> bool: return v[k]

func apply_window() -> void:
	if headless: return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	Engine.max_fps = v.fps_cap
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v.volume, 0.001)))
	var vp := get_viewport()
	vp.scaling_3d_scale = v.scale
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][v.quality]
