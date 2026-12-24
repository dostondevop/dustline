extends Node
## Rule tests: damage, costs, power, movement, supplies, towns, powers, winning.
var ok := 0
var bad := 0
var w: World
func t(name: String, c: bool, extra: Variant = "") -> void:
	if c: ok += 1
	else: bad += 1; print("FAIL ", name, " ", extra)
func run(sec: float) -> void: for i in int(sec * 30): w.step(1.0 / 30)
func fresh() -> void:
	if w: w.free()
	w = World.new(); add_child(w); w.set_physics_process(false); w.setup(false, 0)
func clear_units() -> void:
	for e in w.ents.duplicate(): if e is Unit: w.gone(e)
func _ready() -> void:
	var t0 := Time.get_ticks_msec()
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
	clear_units(); w.fog_t = 0; var a1 := w.add_unit("tank", 0, Vector2(-60, 90)); var b1 := w.add_unit("gun", 1, Vector2(-60, 60)); run(20); t("tank beats gun truck", b1.dead if is_instance_valid(b1) else true); t("tank survives", not a1.dead and a1.hp < a1.maxhp, a1.hp); t("wreck left", w.wrecks.size() == 1); t("kill counted", pl.killed >= 1)
	clear_units(); for i in 4: w.add_unit("rpg", 0, Vector2(-60 + i * 2, 90))
	var b2 := w.add_unit("tank", 1, Vector2(-58, 52)); run(25); t("four rockets beat a tank", not is_instance_valid(b2) or b2.dead)
	clear_units(); var h := w.add_unit("arty", 0, Vector2(-100, 60)); var sc := w.add_unit("rifle", 0, Vector2(-40, 40)); sc.weap = {}; var b3 := w.add_unit("truck", 1, Vector2(-20, 5)); b3.order = "move"; h.give("attack", Vector2.INF, b3); var hh := w.land.hgt.duplicate(); run(45)
	t("howitzer hits far target", b3.dead if is_instance_valid(b3) else true); t("craters change the ground", hh != w.land.hgt)
	# drone
	clear_units(); var op := w.add_unit("droneop", 0, Vector2(-60, 90)); w.add_unit("rifle", 0, Vector2(-112, 50)); var b4 := w.add_unit("arty", 1, Vector2(-112, 14)); b4.weap = {}; run(16); t("drone kills howitzer", not is_instance_valid(b4) or b4.dead, b4.hp if is_instance_valid(b4) else 0); t("drone reloads", op.drone_cd > 5)
	# a drone steered by hand
	clear_units(); op = w.add_unit("droneop", 0, Vector2(-112, 50)); op.drone_cd = 0; var b5 := w.add_unit("tank", 1, Vector2(-112, 10)); b5.weap = {}; b5.hp = 400; var sh := op.launch(null); sh.pilot = true; sh.throttle = 0.6; sh.tilt = 0.3; run(1.0)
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
	# win
	for e in w.ents.duplicate(): if e is Building and e.team == 1: w.hurt(e, 99999, "blast", 0, null)
	run(1); t("win", w.over and w.winner == 0)
	print("RULES ok=", ok, " bad=", bad, " ms=", Time.get_ticks_msec() - t0); get_tree().quit(bad)
