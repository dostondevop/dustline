extends Node
## Takes the button pictures of every unit and building and stores them: look=green_summer
var main: Node
func _ready() -> void:
	var look := "green_summer"
	for x in OS.get_cmdline_user_args(): if x.begins_with("look="): look = x.trim_prefix("look=")
	Art.setup(look.ends_with("winter"), look.get_slice("_", 0), look.get_slice("_", 1)); var need: Array = Data.UNITS.keys() + Army.FIELD + ["drone"]
	for c in Army.KIT: for b in Army.KIT[c].buildings: var k: String = b + "@" + Models.look_of(b, c); if not need.has(k): need.append(k)
	var ic := Icons.new(); add_child(ic); MeshKit.baking = true; Icons.tex.clear()
	for i in range(0, need.size(), 12): await ic.make(need.slice(i, i + 12))
	var o := {}; for k in need: o[k] = Icons.tex[k].get_image().save_png_to_buffer()
	var h := FileAccess.open(Icons.file(), FileAccess.WRITE); h.store_var(o); h.close(); print("icons ", need.size(), " ", Icons.file()); get_tree().quit()
