extends Node
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("test="):
			var n: Node = load("res://tests/%s.gd" % a.trim_prefix("test=")).new(); add_child(n); return
