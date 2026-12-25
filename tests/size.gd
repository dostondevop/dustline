extends Node
## Size of models. args: names=jet,heli
func _ready() -> void:
	Art.setup(false, "green", "summer")
	for a in OS.get_cmdline_user_args(): if a.begins_with("names="):
		for n in a.trim_prefix("names=").split(","):
			var m: Dictionary = Models.build(n, 0); var b: AABB = m.hull.get_aabb(); print("%-12s wide %.1f long %.1f high %.1f" % [n, b.size.x, b.size.z, b.size.y])
	get_tree().quit()
