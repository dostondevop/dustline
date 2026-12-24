extends SceneTree
func _init():
	var A = load("res://scripts/army.gd"); var D = load("res://scripts/data.gd"); var o := "# The armies of Dustline\nMade by tools/guide.gd from the numbers in the game.\n"
	for c in A.COUNTRIES:
		var d: Dictionary = D.for_army(c)
		o += "\n### %s\n%s.\n\n" % [A.COUNTRIES[c].name, A.COUNTRIES[c].about]
		o += "| Unit | Price | What it does |\n|---|---|---|\n"
		for u in d.units: o += "| %s | $%d | %s |\n" % [d.units[u].name, d.units[u].cost, d.units[u].desc]
		o += "\n**Special buildings:** " + ", ".join(d.buildings.keys().filter(func(b): return not D.BUILDINGS0.has(b) and not A.FIELD.has(b)).map(func(b): return "%s (%s)" % [d.buildings[b].name, d.buildings[b].desc.to_lower()])) + "\n"
		o += "\n**Commander powers:** " + ", ".join(d.powers.keys().map(func(b): return d.powers[b].name)) + "\n"
		o += "\n**Research:** " + ", ".join(d.ups.keys().map(func(b): return d.ups[b].name)) + "\n"
		o += "\n**Sub-armies:** " + "; ".join(A.ARMIES.keys().filter(func(b): return A.ARMIES[b].of == c and b != c).map(func(b): return "%s: %s" % [A.ARMIES[b].name.get_slice("  ", 1), A.ARMIES[b].about.to_lower()])) + "\n"
	var f := FileAccess.open("res://docs/ARMIES.md", FileAccess.WRITE); f.store_string(o); f.close(); quit()
