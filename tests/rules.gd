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
	w = World.new(); add_child(w); w.set_physics_process(false); w.setup(World.duel("river", season, tod, 1, 0))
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
	if part != 1 and part != 3: seasons()
	if part != 1 and part != 2: eight()
	if part == 0 or part == 4: tactics()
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
	pl.points = 5; t("buy power", pl.buy("strike") and pl.points == 4); t("not twice", not pl.buy("strike")); pl.buy("drop"); pl.buy("swarm")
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
	w = World.new(); add_child(w); w.set_physics_process(false); w.setup(World.duel(id, season, tod, 1, mask))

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
	fresh("summer", "day"); var u0 := w.add_unit("rifle", 0, w.players[0].home + Vector2(8, 0)); run(1); t("no lamps by day", not u0.lit); var sd := w.sight_of(u0)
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

func eight() -> void:
	for id in Maps.DEFS:
		at(id); var pl: Array = w.players.filter(func(p): return p.on); var bad_path := 0
		for q in Maps.DEFS[id].players:
			var c := w.land.path(w.players[0].home + Vector2(12, 12), Maps.all(Maps.DEFS[id], "starts")[q] + Vector2(12, 12)) if q > 0 else PackedVector2Array([Vector2.ZERO]); if c.is_empty(): bad_path += 1
		t("all bases reachable on " + id, bad_path == 0 and pl.size() == 2, [bad_path, pl.size()])
	# eight players, two teams: allies do not shoot, one team wins together
	w.free(); w = World.new(); add_child(w); w.set_physics_process(false); var c := World.duel("ring", "summer", "day", 1, 0)
	for i in c.players.size(): c.players[i].on = true; c.players[i].ai = false; c.players[i].side = i % 2
	w.setup(c); t("eight bases", w.ents.filter(func(e): return e.kind == "hq").size() == 8); t("allies are not foes", not w.foe(0, 2) and w.foe(0, 1))
	for e in w.ents.duplicate(): if e is Building and e.team in [1, 3, 5]: w.hurt(e, 99999, "blast", 0, null)
	run(1); t("not over while one enemy is left", not w.over)
	for e in w.ents.duplicate(): if e is Building and e.team == 7: w.hurt(e, 99999, "blast", 0, null)
	run(1); t("team wins", w.over and w.winner == 0, [w.over, w.winner])

## Side armour, reverse, final direction and smoke.
func tactics() -> void:
	var S := Data.SMOKE; var N := Vector2(0, -1)
	t("shot sides", Data.hit_side(N, Vector2(0, 1)) == 0 and Data.hit_side(N, Vector2(1, 0)) == 1 and Data.hit_side(N, Vector2(0, -1)) == 2)
	t("bombs ignore facing", Data.facing("heavy", "blast", N, Vector2(0, -1)) == 1.0 and Data.facing("infantry", "bullet", N, Vector2(0, -1)) == 1.0)
	fresh(); clear_units(); var L := strip(Vector2(-10, 95), 60.0); var A: Vector2 = L[0]; var B: Vector2 = L[1]; var d := (B - A).normalized(); var yaw := atan2(-d.x, -d.y); var lost := []
	for i in 3:
		var x := w.add_unit("tank", 0, A, yaw); w.hurt(x, 100, "shell", 1, null, [-d, d.orthogonal(), d][i]); lost.append(x.maxhp - x.hp); w.gone(x)
	t("front holds, back is weak", lost[0] < lost[1] and lost[1] < lost[2] and absf(lost[0] - 80) < 0.1, lost)
	# reverse: the hull keeps pointing at B while the tank goes away from it
	var u := w.add_unit("tank", 0, A.lerp(B, 0.7), yaw); w.refresh(); w.do_cmd(0, "reverse", [[u.id], A.lerp(B, 0.1)]); var worst := 0.0; var low := 0.0
	for i in 30 * 14: w.step(1.0 / 30); worst = maxf(worst, absf(angle_difference(u.rotation.y, yaw))); low = minf(low, u.speed)
	t("reverse arrives", u.p2.distance_to(A.lerp(B, 0.1)) < 3.0, u.p2.distance_to(A.lerp(B, 0.1))); t("front stays to the enemy", worst < 0.5, worst); t("drives backwards, slower", low < -1.0 and low > -u.data.speed * 0.6, low)
	w.do_cmd(0, "move", [[u.id], A.lerp(B, 0.5), false]); run(3); t("then forwards again", u.speed > 1.0 and not u.back, u.speed)
	# final direction, for one and for a mixed group
	var want := wrapf(yaw + 2.0, -PI, PI); w.do_cmd(0, "face", [[u.id], A.lerp(B, 0.6), false, false, want]); run(14); t("turns to the chosen side", absf(angle_difference(u.rotation.y, want)) < 0.05 and u.face == INF, [u.rotation.y, want, u.order, u.arrived])
	clear_units(); var g := []; for i in 5: g.append(w.add_unit(["tank", "gun", "rifle", "arty", "rpg"][i], 0, A + d.orthogonal() * (i * 4 - 8)))
	w.refresh(); w.do_cmd(0, "face", [g.map(func(q): return q.id), A.lerp(B, 0.4), true, false, want]); run(22); t("a group faces the same way", g.all(func(q): return absf(angle_difference(q.rotation.y, want)) < 0.1), g.map(func(q): return angle_difference(q.rotation.y, want)))
	# smoke hides, and guns lose their target
	clear_units(); u = w.add_unit("rifle", 0, A, yaw); u.weap = {}; var tk := w.add_unit("tank", 0, A + d.orthogonal() * 4.0, yaw); var e := w.add_unit("gun", 1, A.lerp(B, 0.75), yaw); e.weap = {}; e.maxhp = 99999; e.hp = 99999; run(1.0); t("sees and aims in clear air", w.land.visible_to(0, e.p2) and tk.target == e, [w.land.visible_to(0, e.p2), tk.target])
	t("vision view green on the enemy", _at(w.view_of([tk])[1], e.p2) > 0)
	w.add_smoke(A.lerp(B, 0.4), S.r); run(2.0); t("smoke hides the enemy", not w.land.visible_to(0, e.p2)); t("gun loses its target", tk.target == null); var v := w.view_of([tk]); t("vision view shows the gap", _at(v[0], e.p2) == 0 and _at(v[1], e.p2) == 0 and _at(v[0], A + d * 6.0) > 0)
	var h0 := e.hp; run(6.0); t("no hits through smoke", e.hp == h0, h0 - e.hp); var he := w.add_unit("heli", 0, A - d * 5.0); he.weap = {}; run(1.0); t("aircraft see over smoke", w.land.visible_to(0, e.p2)); w.gone(he); run(S.life - 8.0); t("smoke clears", w.smokes.is_empty() and w.land.visible_to(0, e.p2) and tk.target == e, [w.smokes.size(), tk.target])
	# a rocket in flight misses when smoke comes up in between
	var hits := [0, 0]
	for k in 2:
		for i in 6:
			clear_units(); w.smokes.clear(); w.veils.clear(); w.shots.clear(); var rp := w.add_unit("rpg", 0, A, yaw); var x := w.add_unit("tank", 1, A.lerp(B, 0.75), yaw); x.weap = {}; run(0.4); w.shots.clear(); rp.cool = 99.0; var hp := x.hp; w.shoot(rp, x, Data.WEAPONS.rpg, rp.muzzle())
			if k == 1: w.smokes.append({"p": A.lerp(B, 0.5), "r": S.r, "t": 1.2, "life": S.life, "s": 0.0})
			run(1.6); hits[k] += int(hp - x.hp > 60.0)
	t("rockets hit in clear air, miss in smoke", hits[0] >= 5 and hits[1] == 0, hits)
	# throwing: range, one per rifle team, reload, no smoke for diggers and aircraft, nothing for others
	clear_units(); w.smokes.clear(); w.squads += 1; var team := []; for i in 4: var q := w.add_unit("rifle", 0, A + d.orthogonal() * i); q.squad = w.squads; team.append(q)
	w.refresh(); t("smoke order", w.do_cmd(0, "smoke", [team.map(func(q): return q.id), A + d * 100.0, false])); t("one cloud per team, in reach", w.smokes.size() == 1 and w.smokes[0].p.distance_to(A) <= S.range + 5.0, w.smokes.size()); t("whole team reloads", team.all(func(q): return q.smoke_cd > 40.0)); t("not again at once", not w.do_cmd(0, "smoke", [team.map(func(q): return q.id), A, true]))
	run(1.0); t("reload runs down", team[0].smoke_cd < S.reload - 0.8, team[0].smoke_cd); w.smokes.clear(); var tanks := []; for i in 6: tanks.append(w.add_unit("tank", 0, A + d.orthogonal() * i * 9.0))
	w.refresh(); w.do_cmd(0, "smoke", [tanks.map(func(q): return q.id), A + d * 25.0, false]); t("a wall of three", w.smokes.size() == S.most and tanks.filter(func(q): return q.smoke_cd > 0.0).size() == S.most, w.smokes.size()); w.smokes.clear(); w.do_cmd(0, "smoke", [tanks.map(func(q): return q.id), Vector2.ZERO, true]); t("the rest cover themselves", w.smokes.size() == 3, w.smokes.size())
	var dg := w.add_unit("digger", 0, A); he = w.add_unit("heli", 0, A); t("no smoke for diggers and aircraft", not w.do_cmd(0, "smoke", [[dg.id, he.id], A, true])); var n := w.smokes.size()
	for q in [["smoke", [[tanks[0].id], Vector2(NAN, 0), false]], ["smoke", [[tanks[0].id], 5, false]], ["reverse", [["x"], A]], ["face", [[tanks[0].id], A, false, false, INF]], ["face", [[tanks[0].id], A]]]: t("bad order refused " + str(q[0]), not w.do_cmd(0, q[0], q[1]))
	t("nothing came of them", w.smokes.size() == n); t("cannot use another army's smoke", not w.do_cmd(1, "smoke", [[tanks[3].id], A, true]))
	# the computer saves a badly hit tank
	fresh(); clear_units(); w.give_ai(1, 1); var hurt := w.add_unit("tank", 1, A, yaw); hurt.hp = 200; hurt.last_hit = w.time; w.refresh(); w.players[1].ai._save(); t("computer hides and backs away", w.smokes.size() == 1 and hurt.back, [w.smokes.size(), hurt.back, hurt.order])
	# cost of smoke for a big army
	clear_units(); for i in 120: w.add_unit("rifle", 0, w.land.cell_mid(w.land.free_cell(w.land.cell(A + Vector2(i % 12, i / 12) * 5.0))))
	for i in 10: w.add_smoke(A + Vector2(i % 5, i / 5) * 14.0, S.r)
	run(1.5); var t0 := Time.get_ticks_usec(); for i in 10: w._fog_side(0)
	var ms := (Time.get_ticks_usec() - t0) / 10000.0; print("sight with 120 units and 10 clouds %.1f ms" % ms); t("sight in smoke is quick enough", ms < 25.0, ms)
func _at(f: PackedByteArray, p: Vector2) -> int: return f[int((p.y + Terrain.HALF) * 0.25) * w.land.fn + int((p.x + Terrain.HALF) * 0.25)]
