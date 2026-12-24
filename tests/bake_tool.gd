extends SceneTree
func _initialize() -> void: root.add_child(load("res://tests/bake.gd").new())
