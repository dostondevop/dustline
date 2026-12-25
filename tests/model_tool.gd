extends Node
## Builds and stores the models. args: look=desert_summer,... part=i/n
const PLAIN := ["rifle", "rpg", "droneop", "tank", "gun", "truck", "digger", "arty", "drone", "aa", "heli", "jet", "boat", "ship", "plane", "bomb", "supply", "flag", "pine", "pole", "lamp", "car0", "car1", "car2", "rock0", "rock1", "palm0", "palm1", "wall", "hedgehog", "junk0", "junk1", "junk2", "junk3", "junk4", "junk5", "junk6", "junk7", "junk8", "litter", "crate_box"]
func _ready() -> void:
	var look := "desert_summer"; var part := 0; var parts := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("look="): look = a.trim_prefix("look=")
		if a.begins_with("part="): part = int(a.get_slice("=", 1).get_slice("/", 0)); parts = int(a.get_slice("/", 1))
	var bio := look.get_slice("_", 0); var sea := look.get_slice("_", 1); Art.setup(sea == "winter", bio, sea); MeshKit.baking = true; var l := []
	if (sea == "summer") or (sea == "winter" and bio == "green"):
		l.append_array(PLAIN); for k in Data.UNITS: if not l.has(k): l.append(k)
		l.append_array(Data.BUILDINGS.keys()); l.append_array(Models.OWN)
		for i in 8: l.append("house%d" % i); l.append("ruin_house%d" % i)
		for i in 4: l.append("block%d" % i); l.append("ruin_block%d" % i); l.append("works%d" % i); l.append("ruin_works%d" % i)
		for k in Data.BUILDINGS: l.append("ruin_" + k)
	l.append_array(["leaf0", "leaf1", "leaf2", "bush", "reed"])
	for a in OS.get_cmdline_user_args(): if a.begins_with("only="): l = Array(a.trim_prefix("only=").split(","))
	var t0 := Time.get_ticks_msec(); var n := 0
	for i in l.size():
		if i % parts != part or l[i] == "crate_box": continue
		var a := Art.store(l[i], 0); Art.store(l[i], 1); n += 1; if a > 26000: print(l[i], " ", a, " triangles")
	print(look, " part ", part, ": ", n, " models, ms ", Time.get_ticks_msec() - t0); get_tree().quit()
