extends Node
## Rule tests: damage, costs, power, movement, supplies, towns, powers, winning.
var ok := 0
var bad := 0
var w: World
func t(name: String, c: bool, extra: Variant = "") -> void:
	if c: ok += 1
	else: bad += 1; print("FAIL ", name, " ", extra)
func run(sec: float) -> void: for i in int(sec * 30): w.step(1.0 / 30)
func fresh(season := "summer", tod := "day") -> void:
	if w: w.free()
	w = World.new(); add_child(w); w.set_physics_process(false); w.setup(World.duel("river", season, tod, 1, 0)); w.wounded = false
## A strip of open ground (from, to) of this length near p: no houses or trees on it.
func strip(p: Vector2, ln: float) -> Array:
	for rad in range(0, 100, 6):
		for a in 16:
			for d in 8:
				var f := p + Vector2.from_angle(a * TAU / 16) * rad; var e := f + Vector2.from_angle(d * TAU / 8) * ln; var good := true
				for i in 13:
					var q := f.lerp(e, i / 12.0)
					if maxf(absf(q.x), absf(q.y)) > Terrain.HALF - 15 or w.land.nav.is_point_solid(w.land.cell(q)) or w.wet(q) or w.near(q, 6.0).any(func(x): return x.is_b) or not w.land.trees_near(q, 4.0).is_empty(): good = false; break
				if good: return [f, e]
	print("no open strip"); return [p, p + Vector2(0, -ln)]
func clear_units() -> void:
	for e in w.ents.duplicate(): if e is Unit: w.gone(e)
func _ready() -> void:
	var t0 := Time.get_ticks_msec(); var part := 0
	for a in OS.get_cmdline_user_args(): if a.begins_with("part="): part = int(a.trim_prefix("part="))
	if part < 2: battle()
	if part == 0 or part == 2: seasons()
	if part == 0 or part == 3: shelter(); eight()
	if part >= 30 and part < 34: reach(Maps.DEFS.keys().filter(func(q): return q.begins_with("zh_")).filter(func(q): return absi(hash(q)) % 4 == part - 30))
	if part >= 40: armies(Army.COUNTRIES.keys()[part - 40])
	if part == 5: care()
	if part == 0 or part == 6: tactics()
	print("RULES part ", part, " ok=", ok, " bad=", bad, " ms=", Time.get_ticks_msec() - t0); get_tree().quit(bad)

func battle() -> void:
	t("bullet weak on tank", Data.damage(100, "bullet", "heavy") < 5); t("rocket strong on tank", Data.damage(100, "rocket", "heavy") == 100)
	t("power ok", Data.power_rate(6, 5) == 1.0); t("power short", Data.power_rate(2, 6) < 0.85 and Data.power_rate(2, 6) >= 0.4)
	t("ranks", Data.vet_for(0.9) == 0 and Data.vet_for(1) == 1 and Data.vet_for(6) == 3)
	fresh(); var hq: Building; var dig: Unit
	for e in w.ents: if e.team == 0 and e.kind == "hq": hq = e
	for e in w.ents: if e.team == 0 and e.kind == "digger": dig = e
	var pl := w.players[0]; t("start money", pl.money == 5000)
	run(1.0)
	# building costs money, takes time, adds power
	var spot := Vector2(-104, 104) + Vector2(-26, -6); t("factory needs depot", w.place("factory", spot, 0, dig) == null and pl.money == 5000)
	var g := w.place("generator", spot, 0.0, dig); t("placed", g != null); t("cost taken", pl.money == 4400, pl.money); t("no overlap", not w.can_place("generator", spot, 0, 0))
	t("not in water", not w.can_place("generator", Vector2(0, 0), 0, 0)); run(28); t("generator finished", g.done and pl.made == 8, [g.prog, pl.made, dig.order, dig.p2])
	t("train", w.train(hq, "digger")); t("train cost", pl.money == 3900); w.untrain(hq, 0); t("refund", pl.money == 4400)
	t("wrong building", not w.train(hq, "tank"))
	# supplies
	var dp := w.place("depot", Vector2(-113, 82), 0.0, dig); t("depot placed", dp != null); run(38); t("depot finished", dp != null and dp.done, dp.prog if dp else 0)
	var m0 := pl.money; run(60); t("truck brings supplies", pl.money > m0 + 150, pl.money - m0)
	# movement across the river
	clear_units(); var u := w.add_unit("tank", 0, Vector2(-80, 80)); u.give("move", Vector2(80, -80)); run(75); t("tank crosses the map", u.p2.distance_to(Vector2(80, -80)) < 6, u.p2)
	var gs := []
	for i in 12: gs.append(w.add_unit("tank" if i % 3 == 0 else "rifle", 0, Vector2(-70 + i * 3, 90)))
	w.refresh(); w.order_move(gs, Vector2(-20, 60), false); run(35); var far := 0
	for x in gs: if x.p2.distance_to(Vector2(-20, 60)) > 20: far += 1
	for x in gs: if x.p2.distance_to(Vector2(-20, 60)) > 20: print("late ", x.kind, x.p2, x.dest, x.order, x.arrived, x.path.size(), w.land.nav.is_point_solid(w.land.cell(x.p2)))
	t("group arrives", far == 0, far); var over := 0
	for a in gs: for b in gs: if a != b and a.p2.distance_to(b.p2) < (a.r + b.r) * 0.6: over += 1
	t("units keep apart", over == 0, over)
	# combat
	clear_units(); var a1 := w.add_unit("tank", 0, Vector2(-60, 90)); var b1 := w.add_unit("gun", 1, Vector2(-60, 60)); run(20); t("tank beats gun truck", b1.dead if is_instance_valid(b1) else true); t("tank survives", not a1.dead and a1.hp < a1.maxhp, a1.hp); t("wreck left", w.wrecks.size() == 1); t("kill counted", pl.killed >= 1)
	clear_units(); for i in 4: w.add_unit("rpg", 0, Vector2(-60 + i * 2, 90))
	var b2 := w.add_unit("tank", 1, Vector2(-58, 52)); run(25); t("four rockets beat a tank", not is_instance_valid(b2) or b2.dead)
	clear_units(); var h := w.add_unit("arty", 0, Vector2(-100, 60)); var sc := w.add_unit("rifle", 0, Vector2(-40, 40)); sc.weap = {}; var b3 := w.add_unit("truck", 1, Vector2(-20, 5)); b3.order = "move"; h.give("attack", Vector2.INF, b3); var hh := w.land.hgt.duplicate(); run(45)
	t("howitzer hits far target", b3.dead if is_instance_valid(b3) else true); t("craters change the ground", hh != w.land.hgt)
	# drone
	clear_units(); w.refresh(); var L := strip(Vector2(-100, 70), 64.0); var op := w.add_unit("droneop", 0, L[0]); var b4 := w.add_unit("arty", 1, L[1]); b4.weap = {}; var sp := w.add_unit("rifle", 0, L[0].lerp(L[1], 0.6)); sp.weap = {}; run(16); t("drone kills howitzer", not is_instance_valid(b4) or b4.dead, b4.hp if is_instance_valid(b4) else 0); t("drone reloads", op.drone_cd > 5)
	# a drone steered by hand
	clear_units(); op = w.add_unit("droneop", 0, L[0]); op.auto_drone = false; op.drone_cd = 0; var b5 := w.add_unit("tank", 1, L[1]); b5.weap = {}; b5.hp = 400; w.do_cmd(0, "fly", [op.id, 0.0]); var sh := op.drone; t("fly order gives a drone", sh != null and sh.pilot); sh.throttle = 0.6; sh.tilt = 0.3; run(1.0)
	for i in 200:
		if not is_instance_valid(sh) or sh.dead: break
		var q := b5.mid() - sh.position; sh.yaw = atan2(-q.x, -q.z); sh.tilt = atan2(q.y, Vector2(q.x, q.z).length()); w.step(1.0 / 30)
	t("hand-flown drone kills tank", not is_instance_valid(b5) or b5.dead, b5.hp if is_instance_valid(b5) else 0)
	# town
	clear_units(); var rf := w.add_unit("rifle", 0, w.towns[0].p + Vector2(3, 3)); run(10); t("town captured", w.towns[0].owner == 0); m0 = pl.earned; run(11); t("town pays", pl.earned > m0)
	# powers
	pl.set_army("usa"); pl.points = 5; pl.rank = 0; t("no power above the rank", not pl.buy("strike")); pl.rank = 1; t("buy power", pl.buy("strike") and pl.points == 4); t("a second level", pl.buy("strike") and not pl.buy("strike")); t("not from another country", not pl.buy("swarm"))
	var hs := w.near(Vector2(-60, 60), 0.0).size(); var v := []; for i in 5: v.append(w.add_unit("truck", 1, Vector2(-70 + i * 5, 70)))
	w.refresh(); t("strike used", w.use_power(0, "strike", Vector2(-60, 70))); t("cooldown", not w.use_power(0, "strike", Vector2(-60, 70))); run(8); var dead := 0
	for x in v: if not is_instance_valid(x) or x.dead: dead += 1
	t("strike kills", dead >= 2, dead)
	# trees and houses
	var td: Dictionary = w.land.trees[0]; w.blast(w.land.pos3(td.p), 5, 100, "blast", 0, null); t("tree falls", not td.alive)
	var hou: Building; for e in w.ents: if e is Building and e.civ: hou = e
	w.hurt(hou, 9999, "blast", 0, null); t("house collapses", hou.dead and w.ruins.size() > 0)
	# orders are checked by the host
	clear_units(); var c1 := w.add_unit("tank", 0, Vector2(-80, 90)); var c2 := w.add_unit("tank", 1, Vector2(-70, 95)); w.refresh()
	w.do_cmd(1, "move", [[c1.id], Vector2(0, 90), false]); t("cannot order another army", c1.order != "move", c1.order)
	w.do_cmd(0, "move", [[c1.id], Vector2(-60, 100), false]); t("own order works", c1.order == "move" or c1.dest.distance_to(Vector2(-60, 100)) < 8, [c1.order, c1.dest])
	for q in [["move", [1, 2]], ["move", ["x", Vector2.ZERO, false]], ["move", [[c1.id], Vector2(NAN, 0), false]], ["train", [99999, "tank"]], ["place", ["zzz", Vector2.ZERO, 0.0, c1.id]], ["power", ["zzz", Vector2.ZERO]], ["buy", ["zzz"]], ["bogus", []], ["sell", [c2.id]], ["fly", [c1.id, INF]]]: w.do_cmd(0, q[0], q[1])
	run(1); t("bad orders ignored", is_instance_valid(c1) and c1.p2.is_finite())
	# aircraft
	clear_units(); var he := w.add_unit("heli", 0, Vector2(-70, 80)); var bt := w.add_unit("truck", 1, Vector2(-40, 60)); w.refresh(); he.give("attack", Vector2.INF, bt); run(20); t("helicopter kills a truck", not is_instance_valid(bt) or bt.dead); t("helicopter flies", he.position.y > w.land.ground(he.p2.x, he.p2.y) + 5, he.position.y)
	var a5 := w.add_unit("aa", 1, he.p2 + Vector2(70, 0)); w.refresh(); run(22); t("air defence downs it", not is_instance_valid(he) or he.dead, [he.hp, he.level, he.p2, a5.hp if is_instance_valid(a5) else "aa dead", a5.p2 if is_instance_valid(a5) else 0] if is_instance_valid(he) else 0)
	clear_units(); var tk := w.add_unit("tank", 0, Vector2(-60, 90)); var h2 := w.add_unit("heli", 1, Vector2(-60, 70)); t("tank gun cannot hit aircraft", not tk.can_hit(h2))
	clear_units(); var af := w.add_building("airfield", 0, Vector2(-100, 60), 0.0, true); var jt := w.add_unit("jet", 0, Vector2(-100, 60)); var vt := w.add_unit("gun", 1, Vector2(-40, 90)); vt.weap = {}; w.refresh(); run(1); jt.give("attack", Vector2.INF, vt); run(30); t("jet destroys a gun truck", not is_instance_valid(vt) or vt.dead, vt.hp if is_instance_valid(vt) else 0); run(30); t("jet returns to the airfield", is_instance_valid(jt) and jt.p2.distance_to(af.p2) < 16, jt.p2 if is_instance_valid(jt) else 0)
	# win
	for e in w.ents.duplicate(): if e is Building and e.team == 1: w.hurt(e, 99999, "blast", 0, null)
	run(1); t("win", w.over and w.winner == 0)

func at(id: String, season := "summer", tod := "day", mask := 0) -> void:
	if w: w.free()
	w = World.new(); add_child(w); w.set_physics_process(false); w.setup(World.duel(id, season, tod, 1, mask)); w.wounded = false

func seasons() -> void:
	# ways across the river, by season
	var wet := {}
	for s in ["spring", "summer", "autumn", "winter"]:
		fresh(s); var n := 0; for x in range(-150, 151, 2): if w.land.path(Vector2(x, 0) + Vector2(-20, 20), Vector2(x, 0) + Vector2(20, -20)).size() > 0: n += 1
		var open := 0; for c in w.land.ncell: for d in w.land.ncell: if not w.land.nav.is_point_solid(Vector2i(c, d)): open += 1
		wet[s] = open; clear_units(); var u := w.add_unit("tank", 0, Vector2(-80, 80)); u.give("move", Vector2(80, -80)); run(80); t("crossing works in " + s, u.p2.distance_to(Vector2(80, -80)) < 7, u.p2)
	t("ice opens the river", wet.winter > wet.summer, wet); t("spring flood closes fords", wet.spring < wet.summer, wet)
	# mud
	var far := {}
	for s in ["spring", "summer"]: fresh(s); clear_units(); var u := w.add_unit("tank", 0, Vector2(-120, 60)); u.give("move", Vector2(-120, -20)); run(6); far[s] = u.p2.distance_to(Vector2(-120, 60))
	t("mud slows vehicles", far.spring < far.summer, far)
	# night: lamps on at home, off near the enemy, shorter sight
	fresh("summer", "day"); var u0 := w.add_unit("rifle", 0, w.players[0].home + Vector2(8, 0)); run(1); t("no lamps by day", not u0.lit); t("house windows are known", Models.panes("house0").size() == 19 and Models.panes("block1").size() == 87, [Models.panes("house0").size(), Models.panes("block1").size()]); var sd := w.sight_of(u0)
	fresh("summer", "night"); u0 = w.add_unit("rifle", 0, w.players[0].home + Vector2(8, 0)); var u1 := w.add_unit("rifle", 0, w.players[1].home + Vector2(20, 0)); u1.weap = {}; run(1.2); t("lamps on at home", u0.lit); t("lamps off in enemy land", not u1.lit); t("night shortens sight", w.sight_of(u0) < sd and w.sight_of(u1) < w.sight_of(u0))
	fresh("summer", "cycle"); var lo := 9.0; var hi := -9.0
	for i in 60: w.time = i * 10.0; w._hour(0.0); lo = minf(lo, w.dark); hi = maxf(hi, w.dark)
	t("day turns into night", lo < 0.05 and hi > 0.95, [lo, hi])
	# ships on the coast map
	at("coast"); t("coast has sea", w.land.has_sea); var sp := Vector2.INF
	w.add_unit("digger", 0, Vector2(-100, 56)); run(0.6)
	for r in range(20, 110, 4):
		for a in 24:
			var p := w.players[0].home + Vector2.from_angle(a * TAU / 24) * r
			if sp == Vector2.INF and w.can_place("yard", p, 0.0, 0): sp = p
	t("a shipyard fits near the base", sp != Vector2.INF)
	if sp != Vector2.INF:
		var y := w.add_building("yard", 0, sp, 0.0, true); w.players[0].money = 9000; t("train a boat", w.train(y, "boat")); run(45); var b := w.ents.filter(func(e): return e.kind == "boat"); t("boat is launched on water", b.size() == 1 and not w.land.sea.is_point_solid(w.land.cell(b[0].p2)), b.size())
		if b.size() == 1: var p0: Vector2 = b[0].p2; b[0].give("move", p0 + (p0 - w.players[0].home).normalized() * 60.0); run(12); t("boat sails", b[0].p2.distance_to(p0) > 15 and not w.land.sea.is_point_solid(w.land.cell(b[0].p2)), b[0].p2.distance_to(p0))

func finish_field(k: String, t: int, p: Vector2, yaw := 0.0) -> Building: return w.add_building(k, t, p, yaw, true)

func shelter() -> void:
	fresh(); clear_units(); var L := strip(Vector2(-100, 70), 40.0); var hou: Building; var bd := 1e9
	for e in w.ents: if e is Building and e.civ and e.p2.distance_to(w.players[0].home) < bd: bd = e.p2.distance_to(w.players[0].home); hou = e
	# into a house and out again
	var men := []; for i in 8: men.append(w.add_unit("rifle", 0, w.land.cell_mid(w.land.free_cell(w.land.cell(hou.p2 + Vector2(12, i * 1.5))))))
	var tk := w.add_unit("tank", 0, w.land.cell_mid(w.land.free_cell(w.land.cell(hou.p2 + Vector2(16, 0))))); w.refresh(); var ids: Array = men.map(func(u): return u.id); ids.append(tk.id)
	t("enter order", w.do_cmd(0, "enter", [ids, hou.id])); run(14); t("a house is full with its number", Shelter.people(hou).size() == Shelter.room(hou), Shelter.people(hou).size()); t("tanks stay outside", tk.inside == null)
	t("people inside are hidden", men.filter(func(u): return u.hid).size() == Shelter.room(hou) and w.near(hou.p2, 1.0).filter(func(e): return e is Unit and e.inf).is_empty())
	var foe1 := w.add_unit("rifle", 1, w.land.cell_mid(w.land.free_cell(w.land.cell(hou.p2 + Vector2(-24, 0))))); foe1.weap = {}; run(8); t("they shoot from the windows", not is_instance_valid(foe1) or foe1.dead, foe1.hp if is_instance_valid(foe1) else 0)
	t("the enemy may not enter", not Shelter.may_enter(w, hou, 1)); w.do_cmd(0, "empty", [hou.id]); run(1); t("everyone out", Shelter.people(hou).is_empty() and men.all(func(u): return not u.hid and u.p2.distance_to(hou.p2) < 16.0))
	w.do_cmd(0, "enter", [ids, hou.id]); run(12); var n := Shelter.people(hou).size(); w.do_cmd(0, "move", [[Shelter.people(hou)[0].id], hou.p2 + Vector2(20, 0), false]); run(1); t("a move order brings one out", Shelter.people(hou).size() == n - 1, [n, Shelter.people(hou).size()])
	var hp0 := 0.0; for u in Shelter.people(hou): hp0 += u.hp
	w.hurt(hou, 300.0, "shell", 1, null); var hp1 := 0.0; for u in Shelter.people(hou): hp1 += u.hp
	t("shells reach the people inside", hp1 < hp0, [hp0, hp1]); w.hurt(hou, 99999.0, "blast", 1, null); run(0.5); t("collapse throws them out", men.all(func(u): return not is_instance_valid(u) or u.dead or not u.hid)); var hurt_n := men.filter(func(u): return not is_instance_valid(u) or u.dead or u.hp < u.maxhp * 0.8).size(); t("and hurts them", hurt_n >= 5, hurt_n)
	# an occupied house is a target
	clear_units(); hou = null; for e in w.ents: if e is Building and e.civ and e.kind.begins_with("house"): hou = e
	var m2 := w.add_unit("rifle", 1, hou.p2 + Vector2(12, 0)); w.refresh(); Shelter.enter(w, m2, hou); m2.weap = {}; var t2 := w.add_unit("tank", 0, w.land.cell_mid(w.land.free_cell(w.land.cell(hou.p2 + Vector2(28, 0))))); run(12); t("tanks fire at occupied houses", t2.target == hou or hou.dead or hou.hp < hou.maxhp, hou.hp)
	# trench
	clear_units(); var g0 := w.land.ground(L[0].x, L[0].y); var tr := finish_field("trench", 0, L[0]); t("a trench is dug", w.land.foot(L[0].x, L[0].y) < g0 - 1.0 and w.land.foot(L[0].x, L[0].y + 2.0) > g0 - 0.5, [g0, w.land.foot(L[0].x, L[0].y)]); t("vehicles can cross it", not w.land.nav.is_point_solid(w.land.cell(L[0])) and absf(w.land.drive(L[0].x, L[0].y) - g0) < 0.05); w.refresh(); t("no building on a trench", not w.can_place("generator", L[0], 0.0, 0))
	men = []; for i in 8: men.append(w.add_unit("rifle", 0, L[0] + Vector2(i - 4, 5)))
	var ln := Dig.lay("trench", L[0] + Vector2(3, 0), L[0] + Vector2(20, 0), 0); for i in ln.size() - 1: var dd := ln[i + 1] - ln[i]; finish_field("trench", 0, (ln[i] + ln[i + 1]) * 0.5, atan2(-dd.y, dd.x))
	t("the pieces join up", tr.links.size() == 1 and w.ents.filter(func(e): return Dig.is_line(e) and e.links.size() == 2).size() == ln.size() - 2, [tr.links.size(), ln.size()])
	w.refresh(); w.do_cmd(0, "enter", [men.map(func(u): return u.id), tr.id]); run(12); t("three hold one piece, the others the next", Shelter.people(tr).size() == 3 and men.all(func(u): return u.inside != null), Shelter.people(tr).size()); t("they stand at the bottom", men.all(func(u): return u.position.y < w.land.height(u.p2.x, u.p2.y) - 0.8), men.map(func(u): return u.position.y - g0))
	var last: Building; for e in w.ents: if Dig.is_line(e) and e.links.size() == 1 and e != tr: last = e
	var wk: Unit = Shelter.people(tr)[0]; Shelter.empty(w, last); w.do_cmd(0, "enter", [[wk.id], last.id]); var deep := true; for i in 200: run(0.1); deep = deep and w.land.in_dig(wk.p2); if wk.inside == last: break
	t("walks along the bottom to the other end", deep and wk.inside == last, [deep, wk.order, wk.p2, last.p2]);  var out_w := w.add_unit("rifle", 0, L[1]); out_w.hp = 60; var in_t: Unit = Shelter.people(tr)[0]; w.hurt(out_w, 20, "bullet", 1, null, Vector2(10, 0)); w.hurt(in_t, 20, "bullet", 1, null, Vector2(10, 0)); t("a trench protects", in_t.maxhp - in_t.hp < 7.0 and out_w.maxhp - out_w.hp > 18.0, [in_t.hp, out_w.hp])
	var h3 := in_t.hp; w.hurt(in_t, 20, "blast", 1, null, Vector2.ZERO); t("but not from right above", h3 - in_t.hp > 20.0, h3 - in_t.hp)
	var held := Shelter.people(tr); w.sell(tr); run(0.2); t("selling lets them out", held.size() > 0 and held.all(func(u): return is_instance_valid(u) and u.inside == null and not u.dead)); w.works_changed(); t("and the hole is filled", not w.land.in_dig(L[0]))
	var many := 0; for i in 60: var mp := w.players[0].home + Vector2(-60 + (i % 10) * 7.0, -60 + (i / 10) * 9.0); if maxf(absf(mp.x), absf(mp.y)) < Terrain.HALF - 12.0: finish_field("trench", 0, mp); many += 1
	var us := Time.get_ticks_usec(); finish_field("trench", 0, L[0] + Vector2(-30, 14)); us = Time.get_ticks_usec() - us; print("one more trench beside %d: %.1f ms" % [many, us / 1000.0]); t("digging does not stop the picture", us < 12000, us)
	# natural cover: something solid between the soldier and the shot
	clear_units(); var wl: Dictionary; for x in w.land.trees: if x.k == "wall" and x.alive and not w.land.nav.is_point_solid(w.land.cell(x.p + Vector2(1, 0))): wl = x; break
	var cu := w.add_unit("rifle", 0, wl.p + Vector2(1.0, 0)); Shelter.look_round(w, cu); w.hurt(cu, 20, "bullet", 1, null, Vector2(5, 0)); var c1 := 60.0 - cu.hp; cu.hp = 60; w.hurt(cu, 20, "bullet", 1, null, (cu.p2 - wl.p).normalized() * -5.0); t("a wall protects from one side only", c1 < 11.0 and 60.0 - cu.hp > 19.0, [c1, 60.0 - cu.hp])
	# trenches alone do not keep a beaten player alive
	fresh(); finish_field("trench", 1, L[0]); for e in w.ents.duplicate(): if e is Building and e.team == 1 and not e.data.has("field"): w.hurt(e, 99999, "blast", 0, null)
	run(1); t("a trench is not a base", w.over and w.winner == 0)
	for x in [["enter", [[1], 1]], ["enter", ["x", 1]], ["empty", [999999]]]: w.do_cmd(0, x[0], x[1])
	# walls stop shots
	clear_units(); var hw: Building; for e in w.ents: if e is Building and e.civ and e.kind.begins_with("b") and w.ents.all(func(o): return o == e or not o.is_b or o.p2.distance_to(e.p2) > 24.0): hw = e; break
	if hw == null: for e in w.ents: if e is Building and e.civ: hw = e; break
	var hx := Vector2(hw.data.size.length() * 0.5 + 5.0, 0); var wa := w.add_unit("tank", 0, hw.p2 - hx); var wb := w.add_unit("tank", 1, hw.p2 + hx); wb.weap = {}; w.refresh()
	t("a house blocks the shot", not wa.clear_to(wb) and w.stopped(wa.mid(), wb.mid(), wa.id, wb.id)[1] is Building); t("no target behind a wall", wa.find_target(60.0) == null)
	var hh := hw.hp; w.shoot(wa, wb, wa.weap, wa.mid()); run(1.5); t("the wall takes the shell", wb.hp == wb.maxhp and hw.hp < hh, [wb.hp, hw.hp, hh])
	wa.give("attack", Vector2.INF, wb); run(30); t("drives round to get a clear shot", not is_instance_valid(wb) or wb.dead or wb.hp < wb.maxhp, [wa.p2, wb.p2, hw.p2] if is_instance_valid(wb) else 0)
	clear_units()

func reach(ids: Array) -> void:                            # parts 30 to 33: the original maps
	for id in ids:
		at(id); var pl: Array = w.players.filter(func(p): return p.on); var bad_path := 0
		for q in Maps.DEFS[id].players:
			var c := w.land.path(w.players[0].home + Vector2(12, 12), Maps.all(Maps.DEFS[id], "starts")[q] + Vector2(12, 12)) if q > 0 else PackedVector2Array([Vector2.ZERO]); if c.is_empty(): bad_path += 1
		t("all bases reachable on " + id, bad_path == 0 and pl.size() == 2, [bad_path, pl.size()])
func eight() -> void:
	reach(Maps.DEFS.keys().filter(func(q): return not q.begins_with("zh_")))
	# eight players, two teams: allies do not shoot, one team wins together
	w.free(); w = World.new(); add_child(w); w.set_physics_process(false); var c := World.duel("ring", "summer", "day", 1, 0)
	for i in c.players.size(): c.players[i].on = true; c.players[i].ai = false; c.players[i].side = i % 2
	w.setup(c); t("eight bases", w.ents.filter(func(e): return e.kind == "hq").size() == 8); t("allies are not foes", not w.foe(0, 2) and w.foe(0, 1))
	for e in w.ents.duplicate(): if e is Building and e.team in [1, 3, 5]: w.hurt(e, 99999, "blast", 0, null)
	run(1); t("not over while one enemy is left", not w.over)
	for e in w.ents.duplicate(): if e is Building and e.team == 7: w.hurt(e, 99999, "blast", 0, null)
	run(1); t("team wins", w.over and w.winner == 0, [w.over, w.winner])

## Two empty armies of the wanted kind, rich and with every rank, on open ground.
func rich(a: String, b := "uz") -> void:
	if w: w.free()
	w = World.new(); add_child(w); w.set_physics_process(false); var c := World.duel("river", "summer", "day", 1, 0); c.players[0].army = a; c.players[1].army = b; w.setup(c); w.players[0].money = 200000; w.players[0].rank = 4; w.players[0].points = 60

## Every army can really build, train, learn, launch and call everything it is promised.
func armies(land: String) -> void:
	for a in Army.list():
		if Army.country(a) != land: continue
		rich(a); var pl := w.players[0]; var home := pl.home; var blds := {}; var i := 0
		for k in pl.d.buildings:
			var d: Dictionary = pl.eff(k); if d.has("needs"): t(a + " " + k + " needs something it can build", pl.d.buildings.has(d.needs), d.needs)
			t(a + " " + k + " has a place", d.has("size") and d.cost > 0 and d.has("desc"))
			if k == "yard": continue
			blds[k] = w.add_building(k, 0, home + Vector2.from_angle(i * 2.4) * (24.0 + i * 1.5) if k != "hq" else home + Vector2(0, 30), 0.0, true); i += 1
		run(0.3)
		for k in pl.d.units:
			var d: Dictionary = pl.eff(k); if d.from == "yard": continue
			t(a + " " + k + " comes from a building it has", blds.has(d.from), d.from); if not blds.has(d.from): continue
			t(a + " trains " + k, w.train(blds[d.from], k), [d.get("needs", ""), blds[d.from].queue.size()]); blds[d.from].queue.clear(); w.deploy(blds[d.from], k)
		for n in pl.d.ups: var at2: String = pl.d.ups[n].at; t(a + " learns " + n, blds.has(at2) and w.train(blds[at2], "+" + n), at2); if blds.has(at2): blds[at2].queue.clear(); w.learned(blds[at2], n)
		run(1.0); var kinds := {}; for e in w.ents: if e.team == 0 and e is Unit: kinds[e.kind] = true
		for k in pl.d.units: if pl.d.units[k].from != "yard": t(a + " " + k + " is there", kinds.has(k))
		var foes := []; for q in 6: foes.append(w.add_unit(["tank", "gun", "rifle"][q % 3], 1, home + Vector2(34 + q * 3, 0)))
		w.refresh()
		for n in pl.d.powers: t(a + " buys " + n, pl.buy(n)); if pl.powers.has(n) and Army.POWERS[n].has("cool"): t(a + " uses " + n, w.use_power(0, n, home + Vector2(40, 0)))
		for e in w.ents.duplicate():
			if not (e is Unit) or e.team != 0: continue
			for n in e.data.get("abil", []): if Skills.ready(w, e, n): Skills.order(w, e, n, home + Vector2(36, 0), foes[0] if is_instance_valid(foes[0]) and not foes[0].dead else null)
			for n in e.data.get("addons", []): if e.addon == "": w._kit(e, n)
		var sup: Building; for k in blds: if Data.BUILDINGS[k].has("super"): sup = blds[k]
		t(a + " has a superweapon", sup != null); run(1.0)
		if sup and not sup.dead: sup.charge = 999.0; t(a + " fires it", Skills.launch(w, sup, home + Vector2(44, 0)))
		run(12.0); t(a + " hits the enemy", foes.any(func(e): return not is_instance_valid(e) or e.dead or e.hp < e.maxhp))
		print(a, ": ", pl.d.units.size(), " units, ", pl.d.buildings.size(), " buildings, ", pl.d.ups.size(), " upgrades, ", pl.d.powers.size(), " powers")

## Side armour, reverse, final direction and the vision view.
func tactics() -> void:
	var N := Vector2(0, -1)
	t("shot sides", Data.hit_side(N, Vector2(0, 1)) == 0 and Data.hit_side(N, Vector2(1, 0)) == 1 and Data.hit_side(N, Vector2(0, -1)) == 2)
	t("bombs and soldiers ignore facing", Data.facing("heavy", "blast", N, Vector2(0, -1)) == 1.0 and Data.facing("infantry", "bullet", N, Vector2(0, -1)) == 1.0)
	fresh(); clear_units(); var L := strip(Vector2(-10, 95), 60.0); var A: Vector2 = L[0]; var B: Vector2 = L[1]; var d := (B - A).normalized(); var yaw := atan2(-d.x, -d.y); var lost := []
	for i in 4:
		var x := w.add_unit("tank", 0, A, yaw); w.hurt(x, 100, "shell", 1, null, [-d, d.orthogonal(), d, d][i] * 30.0, i == 3); lost.append(x.maxhp - x.hp); w.gone(x)
	t("front holds, back is weak, from above it does not matter", lost[0] < lost[3] and lost[3] < lost[1] and lost[1] < lost[2] and absf(lost[2] / lost[0] - 1.8 / 0.8) < 0.01, lost)
	# reverse: the hull keeps pointing at B while the tank goes away from it
	var u := w.add_unit("tank", 0, A.lerp(B, 0.7), yaw); w.refresh(); t("reverse taken", w.do_cmd(0, "reverse", [[u.id], A.lerp(B, 0.1)])); var worst := 0.0; var low := 0.0
	for i in 30 * 14: w.step(1.0 / 30); worst = maxf(worst, absf(angle_difference(u.rotation.y, yaw))); low = minf(low, u.speed)
	t("reverse arrives", u.p2.distance_to(A.lerp(B, 0.1)) < 3.0, u.p2.distance_to(A.lerp(B, 0.1))); t("front stays to the enemy", worst < 0.5, worst); t("drives backwards, slower", low < -1.0 and low > -u.data.speed * 0.6, low)
	w.do_cmd(0, "move", [[u.id], A.lerp(B, 0.5), false]); run(3); t("then forwards again", u.speed > 1.0 and not u.back, u.speed)
	var man := w.add_unit("rifle", 0, A); w.refresh(); w.do_cmd(0, "reverse", [[man.id], B]); t("soldiers just walk", man.order == "move" and not man.back)
	# final direction, for one and for a mixed group
	var want := wrapf(yaw + 2.0, -PI, PI); w.do_cmd(0, "face", [[u.id], A.lerp(B, 0.6), false, false, want]); run(14); t("turns to the chosen side", absf(angle_difference(u.rotation.y, want)) < 0.05 and u.face == INF, [u.rotation.y, want, u.order, u.arrived])
	w.do_cmd(0, "face", [[u.id], A.lerp(B, 0.2), false, true, yaw]); run(1.5); t("both together", u.back and u.speed < 0.0 or absf(angle_difference(u.rotation.y, atan2(d.x, d.y))) > 0.1, u.speed)
	clear_units(); var g := []; for i in 5: g.append(w.add_unit(["tank", "gun", "rifle", "arty", "rpg"][i], 0, A + d.orthogonal() * (i * 4 - 8)))
	var he := w.add_unit("heli", 0, A); g.append(he); w.refresh(); w.do_cmd(0, "face", [g.map(func(q): return q.id), A.lerp(B, 0.4), true, false, want]); run(22); t("a group faces the same way", g.all(func(q): return absf(angle_difference(q.rotation.y, want)) < 0.1), g.map(func(q): return angle_difference(q.rotation.y, want)))
	for q in [["reverse", [["x"], A]], ["reverse", [[u.id if is_instance_valid(u) else 0], Vector2(NAN, 0)]], ["face", [[g[0].id], A, false, false, INF]], ["face", [[g[0].id], A]]]: t("bad order refused " + str(q[0]), not w.do_cmd(0, q[0], q[1]))
	t("nobody turns another army", not w.do_cmd(1, "face", [[g[0].id], B, false, false, 0.0]))
	# the vision view agrees with the battle: open ground, smoke, a house
	clear_units(); u = w.add_unit("tank", 0, A, yaw); var e := w.add_unit("gun", 1, A.lerp(B, 0.7), yaw); e.weap = {}; e.maxhp = 99999; e.hp = 99999; run(1.0); var v := w.view_of([u])
	t("view is green on the enemy", _cell(v[1], e.p2) > 0 and _cell(v[0], e.p2) > 0 and u.target == e, [_cell(v[1], e.p2), u.target])
	Skills.cloud(w, "smoke", A.lerp(B, 0.4), 9.0, 12.0); run(1.0); v = w.view_of([u]); t("smoke takes the green away", _cell(v[1], e.p2) == 0 and _cell(v[0], e.p2) > 0 and w.veiled(u.p2, e.p2), [_cell(v[1], e.p2), w.smoky]); run(14)
	clear_units(); var hw: Building; for b in w.ents: if b is Building and b.civ and b.kind.begins_with("b") and w.ents.all(func(o): return o == b or not o.is_b or o.p2.distance_to(b.p2) > 24.0): hw = b; break
	if hw:
		var hx := Vector2(hw.data.size.length() * 0.5 + 7.0, 0); u = w.add_unit("tank", 0, hw.p2 - hx); e = w.add_unit("tank", 1, hw.p2 + hx); e.weap = {}; w.add_unit("rifle", 0, hw.p2 + hx + Vector2(0, 9)).weap = {}; w.refresh(); for i in 2: w._fog_side(0)
		v = w.view_of([u]); t("no green behind a house", _cell(v[1], e.p2) == 0 and not u.clear_to(e), [_cell(v[1], e.p2), u.clear_to(e)])
	# the computer backs a badly hit tank away
	fresh(); clear_units(); w.give_ai(1, 1); var hm: Vector2 = w.players[1].home; var close := A if A.distance_to(hm) < B.distance_to(hm) else B; var hurt := w.add_unit("tank", 1, close, yaw); e = w.add_unit("tank", 0, close + (close - hm).normalized() * 30.0); hurt.hp = 200; hurt.last_hit = w.time; hurt.target = e; w.refresh(); w.players[1].ai.own = {"tank": [hurt]}; w.players[1].ai._arm_t = -1; w.players[1].ai._back_off(); t("computer backs away", hurt.back and hurt.order == "move", [hurt.back, hurt.order, hurt.p2, w.players[1].ai.home])
	hurt.give("idle"); hurt.target = e; w.players[1].ai._back_off(); t("but not again at once", not hurt.back)
	# cost of the vision view for a big army
	clear_units(); var l := []; for i in 60: l.append(w.add_unit(["tank", "gun", "rifle"][i % 3], 0, w.land.cell_mid(w.land.free_cell(w.land.cell(A + Vector2(i % 10, i / 10) * 8.0)))))
	run(1.5); var t0 := Time.get_ticks_usec(); w.view_of([l[0]]); var one := (Time.get_ticks_usec() - t0) / 1000.0; t0 = Time.get_ticks_usec(); w.view_of(l); var all := (Time.get_ticks_usec() - t0) / 1000.0
	var whole := w.view_of(l); var pv := w.view_new(l); var parts := 0; var top := 0
	while true:
		t0 = Time.get_ticks_usec(); var ready := w.view_go(pv, 3000); top = maxi(top, Time.get_ticks_usec() - t0); parts += 1
		if ready: break
	print("vision view: one tank %.1f ms, 60 units %.1f ms, in %d parts of at most %.1f ms" % [one, all, parts, top / 1000.0]); t("vision view in parts is the same picture", pv.hits == whole[1] and pv.sees == whole[0]); t("each part is short", top < 8000, top)
func _cell(f: PackedByteArray, p: Vector2) -> int: return f[int((p.y + Terrain.HALF) * 0.25) * w.land.fn + int((p.x + Terrain.HALF) * 0.25)]

func rescue() -> void:
	# crawling, dragging, smoke, the stretcher team, a direct hit
	fresh(); w.wounded = true; clear_units(); var P := strip(Vector2(-100, 70), 46.0); var fw: Vector2 = (P[1] - P[0]).normalized(); var bk := w.add_building("bunker", 0, P[0] + fw * 14.0, atan2(-fw.x, -fw.y), true); w.refresh(); var foe := w.add_unit("rifle", 1, P[1]); foe.weap = {}; foe.hp = 9e5; foe.maxhp = 9e5
	var m1 := w.add_unit("rifle", 0, P[0] + fw * 14.0 + fw.orthogonal() * 6.5); w._seen(); w.refresh(); w._foe_side(w.side[0]); m1.foe_at = fw; m1.last_hit = w.time; m1.fall(); var p0 := m1.p2; run(9)
	t("a wounded man crawls into cover", m1.down > 0.0 and m1.p2.distance_to(p0) > 2.0 and (m1.p2 - bk.p2).dot(fw) < (p0 - bk.p2).dot(fw), [p0, m1.p2, bk.p2, m1.crawl_to]); w.gone(m1)
	var m2 := w.add_unit("rifle", 0, P[0] + fw * 14.0 + fw.orthogonal() * 7.5); var h2 := w.add_unit("rifle", 0, P[0] + fw * 4.0 + fw.orthogonal() * 8.0); m2.foe_at = fw; m2.last_hit = w.time; m2.fall(); var sm := false; var dg := false
	for i in 30 * 22: w.step(1.0 / 30); sm = sm or not w.smokes.is_empty(); dg = dg or h2.load_n == 2
	t("a comrade throws smoke, drags him into cover and saves him", sm and dg and m2.down <= 0.0 and not m2.dead, [sm, dg, m2.down, m2.aid, h2.order, h2.phase]); w.gone(foe)
	clear_units(); var tn := w.add_building("medtent", 0, P[0], 0.0, true); w.refresh(); run(0.5); t("the tent sends out a stretcher team", tn.crew.size() == 1, tn.crew.size()); var m3 := w.add_unit("rpg", 0, P[0] + fw * 34.0); w.wounded = true; m3.fall(); var rode := false; var bed := false
	for i in 30 * 40: w.step(1.0 / 30); rode = rode or (m3.inside is Unit); bed = bed or m3.inside == tn
	t("it carries him to the tent and he is healed there", rode and bed and m3.down <= 0.0 and not m3.dead and m3.inside == null and m3.hp > m3.maxhp * 0.7, [rode, bed, m3.down, m3.hp, tn.crew.size()]); t("two teams, nobody can order them", tn.crew.size() == 2 and not w.do_cmd(0, "move", [[tn.crew[0].id], P[1], false]))
	var hits := 0; for i in 12: var u := w.add_unit("rifle", 0, P[1]); u.hp = 4.0; w.hurt(u, 70.0, "shell", 1, null, Vector2(0, 30)); if not u.dead: hits += 1
	t("nobody survives a direct hit by a shell", hits == 0, hits); w.kill(tn, 1, null); run(1.0); t("without their tent they work on as medics", w.ents.filter(func(e): return e is Unit and e.kind == "bearer").is_empty() and w.ents.filter(func(e): return e is Unit and e.kind == "medic").size() >= 2)
	w.gone(bk)

func ambulance() -> void:
	# one per tent; waits where it is told, lays smoke, takes four men, brings them to bed; works on without its tent
	fresh(); w.wounded = true; clear_units(); var P := strip(Vector2(-100, 70), 60.0); var fw: Vector2 = (P[1] - P[0]).normalized(); var sd := fw.orthogonal()
	var tn := w.add_building("medtent", 0, P[0], 0.0, true); tn.crew_t = 1e9; w.refresh(); run(4.0); var v: Unit = tn.van
	t("the tent has an ambulance", v != null and v.kind == "ambulance" and v.team == 0); if v == null: return
	run(14.0); t("it waits beside the tent", v.p2.distance_to(Care.stand(w, tn)) < 5.0, [v.p2, Care.stand(w, tn), v.arrived]); t("nobody else gives it orders", not w.do_cmd(0, "move", [[v.id], P[1], false]))
	var foe := w.add_unit("rifle", 1, P[1] + fw * 12.0); foe.weap = {}; foe.hp = 9e5; foe.maxhp = 9e5; var men := []
	for i in 5: men.append(w.add_unit("rifle", 0, P[0] + fw * (44.0 + i * 2.2) + sd * (i % 2) * 3.0))
	w._seen(); w.refresh(); w._foe_side(w.side[0]); for m in men: m.foe_at = fw; m.last_hit = w.time; m.fall(); m.crawl_to = Vector2.INF
	var most := 0; var smoke := 0; var beds := 0; for i in 30 * 75: w.step(1.0 / 30); most = maxi(most, v.holds.size()); smoke = maxi(smoke, w.smokes.size()); beds = maxi(beds, tn.holds.size())
	t("it lays two clouds of smoke", smoke >= 2, smoke); t("it takes up to four men on board", most == 4, [most, v.phase, v.p2, men.map(func(m): return [m.down, m.inside != null] if is_instance_valid(m) else 0)]); t("they are healed in the tent", beds > 0 and men.filter(func(m): return is_instance_valid(m) and not m.dead and m.down <= 0.0).size() >= 4, [beds, v.phase, v.holds.size(), men.map(func(m): return [m.down, m.aid] if is_instance_valid(m) else 0)])
	w.do_cmd(0, "rally", [tn.id, P[0] + fw * 30.0]); run(12.0); t("it waits where the player says", v.p2.distance_to(P[0] + fw * 30.0) < 6.0, [v.p2, P[0] + fw * 30.0])
	var m2 := w.add_unit("rifle", 0, P[0] + fw * 46.0); m2.fall(); for i in 30 * 30: w.step(1.0 / 30); if m2.inside == v: break
	t("it fetches a man from there", m2.inside == v, [v.phase, v.p2, m2.p2]); w.kill(tn, 1, null); run(26.0); t("without a tent it treats him on board", not m2.dead and m2.down <= 0.0 and m2.inside == null, [m2.down, m2.aid, v.phase])
	var t2 := w.add_building("medtent", 0, P[0] + sd * 4.0, 0.0, true); w.refresh(); run(4.0); t("the next tent takes it over", t2.van == v); w.kill(v, 1, null); run(3.0); t("a lost one is not back at once", t2.van == null); run(52.0); t("but later", t2.van != null and not t2.van.dead); w.gone(foe)

func care() -> void:
	# a soldier falls, a medic brings him back
	fresh(); w.wounded = true; clear_units(); var L := strip(Vector2(-100, 70), 40.0); seed(4); var men := []
	for i in 12: men.append(w.add_unit("rifle", 0, L[0] + Vector2(i % 4, i / 4) * 2.0))
	var md := w.add_unit("medic", 0, L[0] + Vector2(8, 0)); for u in men: w.hurt(u, u.maxhp + 1.0, "bullet", 1, null)
	var lie: Array = men.filter(func(u): return is_instance_valid(u) and not u.dead and u.down > 0.0); t("some soldiers are wounded, not dead", lie.size() >= 3, lie.size()); t("the wounded do not count as fighters", lie.all(func(u): return u.find_target(50.0) == null))
	run(38); var up: int = lie.filter(func(u): return is_instance_valid(u) and not u.dead and u.down <= 0.0).size(); t("the medic brings men back", up >= 2, [up, md.order, md.p2])
	clear_units(); men = []; for i in 12: men.append(w.add_unit("rifle", 0, L[0] + Vector2(i % 4, i / 4) * 2.0))
	for u in men: w.hurt(u, u.maxhp + 1.0, "bullet", 1, null)
	run(60); t("without help they die", men.all(func(u): return not is_instance_valid(u) or u.dead or u.down <= 0.0), men.filter(func(u): return is_instance_valid(u) and u.down > 0.0).size())
	rescue(); ambulance()
	# riding in vehicles
	rich("usa"); clear_units(); var st := w.add_unit("us_stryker", 0, L[0]); men = []; for i in 4: men.append(w.add_unit("us_rifles", 0, L[0] + Vector2(6, i * 1.5)))
	w.refresh(); w.do_cmd(0, "enter", [men.map(func(u): return u.id), st.id]); run(8); t("soldiers get into the carrier", Shelter.people(st).size() == 4, Shelter.people(st).size()); st.give("move", L[1]); run(9); t("they travel with it", men.all(func(u): return is_instance_valid(u) and u.p2.distance_to(st.p2) < 5.0) and st.p2.distance_to(L[0]) > 15.0, [st.p2, L])
	w.do_cmd(0, "empty", [st.id]); run(1); t("and get out again", men.all(func(u): return is_instance_valid(u) and u.inside == null)); var he := w.add_unit("us_medevac", 0, L[1] + Vector2(6, 0)); run(1); w.do_cmd(0, "enter", [men.map(func(u): return u.id), he.id]); run(12); t("the helicopter lands and takes them", Shelter.people(he).size() == 4, [Shelter.people(he).size(), he.position.y])
	# capture
	var b := w.add_building("generator", 1, L[0] + Vector2(-12, 0), 0.0, true); men = []; for i in 4: men.append(w.add_unit("us_rifles", 0, L[0] + Vector2(-2, i * 1.5)))
	w.refresh(); w.do_cmd(0, "capture", [men.map(func(u): return u.id), b.id]); run(35); t("riflemen capture a building", is_instance_valid(b) and b.team == 0, [b.team, b.cap] if is_instance_valid(b) else 0)
	# hidden units and what finds them
	rich("usa", "nordic"); clear_units(); var sn := w.add_unit("nu_marksman", 1, L[1]); sn.weap = {}; run(3); var rf := w.add_unit("us_rifles", 0, L[0].lerp(L[1], 0.55)); run(1); t("a marksman is hidden", sn.hidden_from(w.side[0]) and rf.find_target(60.0) != sn); var rc := w.add_unit("us_recon", 0, rf.p2 + Vector2(2, 0)); run(2.5); t("recon finds him", not sn.hidden_from(w.side[0]) or sn.dead, rc.p2.distance_to(sn.p2))
	# smoke blocks the view
	rich("usa"); clear_units(); var a1 := w.add_unit("us_abrams", 0, L[0]); var b1 := w.add_unit("tank", 1, L[1]); w.refresh(); t("sees it", not w.veiled(a1.p2, b1.p2)); Skills.cloud(w, "smoke", L[0].lerp(L[1], 0.5), 9.0, 12.0); t("smoke hides it", w.veiled(a1.p2, b1.p2)); run(13); t("smoke goes away", not w.veiled(L[0], L[1]))
	# wire slows men, tanks flatten nothing but pass; mines go off
	clear_units(); w.add_building("mines", 1, L[0].lerp(L[1], 0.5), 0.0, true); var car := w.add_unit("us_ltv", 0, L[0]); car.give("move", L[1]); run(9); t("mines stop a car", not is_instance_valid(car) or car.dead or car.hp < car.maxhp * 0.7, car.hp if is_instance_valid(car) else 0)
	# drones: nets and jammers
	rich("usa"); clear_units(); var op := w.add_unit("droneop", 0, L[0]); op.auto_drone = false; var tk := w.add_unit("tank", 1, L[1]); tk.weap = {}; var jm := w.add_unit("aa", 1, L[1] + Vector2(4, 0)); jm.weap = {}; w.refresh(); var dr := op.launch(tk); run(1.0); t("a drone flies", dr != null and is_instance_valid(dr)); run(9); print("jammed drone: tank ", tk.hp / tk.maxhp)
	w.gone(jm); op.drone_cd = 0.0; op.abil_cd.clear(); w.do_cmd(0, "scout", [op.id, L[1]]); run(6); t("the scout drone watches", w.ents.any(func(e): return e is Drone and e.recon and e.team == 0) and w.land.visible_to(0, L[1]))
	# superweapon and pulse
	Skills.pulse(w, 0, L[1], 20.0, 5.0); t("electronics stop", tk.stun > w.time if is_instance_valid(tk) else true)
	# assembly lines get cheaper, field works in a line
	rich("china"); var pl := w.players[0]; var c0: int = pl.eff("cn_light").cost; for i in 3: pl.made_one("cn_light")
	t("a series gets cheaper", pl.eff("cn_light").cost < c0, [c0, pl.eff("cn_light").cost]); var dg: Unit; for e in w.ents: if e.team == 0 and e.data.has("builder"): dg = e
	w.land.vis[0].fill(255) if w.land.get("vis") is Array else null; dg.p2 = L[0]; run(0.5); t("wire along a line", w.line("wire", Dig.lay("wire", L[0] + Vector2(3, 0), L[0].lerp(L[1], 0.5), 1), dg, 0)); run(60); var n: int = w.ents.filter(func(e): return e.kind == "wire" and e.done).size(); t("the whole line gets built", n >= 2 and w.ents.all(func(e): return e.kind != "wire" or e.done), n)
