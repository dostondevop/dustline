extends Node
## How long the parts of a match start take, and one start of a match from the menu. nat= map=
var main: Node
func _ready() -> void:
	var nat := "usa"; var map := "cross"
	for x in OS.get_cmdline_user_args():
		if x.begins_with("nat="): nat = x.trim_prefix("nat=")
		if x.begins_with("map="): map = x.trim_prefix("map=")
	Art.setup(false, Maps.def(map).biome, "summer"); var t := Time.get_ticks_msec(); var k: Dictionary = Army.KIT[nat]; var slow := [0, ""]
	for n in k.units: for l in 2: var q := Time.get_ticks_usec(); Art.get_model(n, l); q = Time.get_ticks_usec() - q; if q > slow[0]: slow = [q, n]
	print("models of units ms ", Time.get_ticks_msec() - t, " slowest ", slow); t = Time.get_ticks_msec()
	for n in k.buildings: for l in 2: Art.get_model(Models.look_of(n, nat), l)
	print("models of buildings ms ", Time.get_ticks_msec() - t); t = Time.get_ticks_msec()
	var c := World.duel(map, "summer", "day", 1, 0); c.players[0]["army"] = nat; var p := Play.new(); add_child(p); p.setup(c); print("world ms ", Time.get_ticks_msec() - t); t = Time.get_ticks_msec()
	for i in 3: await get_tree().process_frame; print("frame ms ", Time.get_ticks_msec() - t); t = Time.get_ticks_msec()
	get_tree().quit()
