class_name Ent
extends Node3D
## Anything with health: units, buildings, houses, drones. Holds the weapon code they share.
var w: World
var id := 0
var kind := ""
var team := 0
var is_b := false
var layer := ""                 # "" ground, "sea", "air"
var lit := false                # headlights or flashlight on
var net_p := Vector2.INF
var net_yaw := 0.0
var net_v := 0.0
var net_y := 0.0
var net_hidden := false
var net_fight := false
var hp := 100.0
var maxhp := 100.0
var armor := "light"
var r := 1.0
var sight := 40.0
var dead := false
var sel := false
var level := 0
var kills := 0.0
var downs := 0
var data := {}
var body: Node3D
var hull: MeshInstance3D
var turret: MeshInstance3D
var barrel: MeshInstance3D
var model := {}
var lod := -1
var ring: MeshInstance3D
# weapon
var weap := {}
var target: Ent
var forced := false
var cool := 0.0
var burst := 0
var bt := 0.0
var scan := randf() * 0.4
var recoil := 0.0
var last_hit := -99.0
var p2 := Vector2.ZERO
var hid := false                # out of sight inside a building or vehicle
var holds: Array = []           # soldiers inside
var mdl := ""                   # which model to draw
# multipliers from the army, upgrades and rank
var m_dmg := 1.0
var m_rof := 1.0
var m_rng := 1.0
var m_arm := 1.0
var addon := ""
var addon_n: Node3D
# states that last until a moment in time
var stun := -9.0
var frenzy := -9.0
var lock := -9.0
var wind := -9.0
var link := -9.0                 # near a scout, drone or hero of its country
var dug := false                 # stood still long enough to dig in
var shield := -9.0
var gur := -9.0
var marked := -9.0
var veil := -9.0                 # hidden by a GPS scrambler or a net
var down := 0.0                  # wounded: seconds until bled to death
var aid := 0.0
var shot_at := -9.0
var cloaked := false
var hit_team := -1
var guard_t2 := 0.0
var spotted := 0                 # sides that see through the disguise (bits)
var spin := 0.0
var extra := {}                  # second weapon with its own eyes
var abil_cd := {}

func init_ent(world: World, k: String, t: int, p: Vector2) -> void:
	w = world; kind = k; team = t; p2 = p; net_p = p; if mdl == "": mdl = k
	position = w.land.pos3(p); body = Node3D.new(); add_child(body); hull = MeshInstance3D.new(); body.add_child(hull)
	set_lod(1)
	if model.has("turret"):
		turret = MeshInstance3D.new(); turret.position = model.tp; body.add_child(turret)
		barrel = MeshInstance3D.new(); barrel.position = model.bp; turret.add_child(barrel)
		lod = -1; set_lod(1)
	tint(0.0); if team < 8 and k != "drone": fit(true)

## Strength from the army's rules, upgrades and rank. Called again whenever one of them changes.
func fit(first := false) -> void:
	var o: Dictionary = w.players[team].eff(kind); if o.is_empty(): return
	if addon != "": o = o.duplicate(); var a: Dictionary = Army.ADDONS[addon]; for x in a: if x not in ["name", "cost", "desc"]: o[x] = a[x] if x != "sight" else o.sight * a[x]
	data = o; var m: Dictionary = o.get("mul", {}); m_dmg = m.get("dmg", 1.0); m_rof = m.get("rof", 1.0); m_rng = m.get("range", 1.0); m_arm = m.get("arm", 1.0); sight = o.get("sight", 30.0)
	if first and o.has("level") and level < o.level: level = o.level; kills = Data.VET[level].need
	var f := hp / maxf(maxhp, 1.0); maxhp = o.hp * Data.VET[level].hp; hp = maxhp * f
	if o.has("weapon") and (not is_b or (self as Ent).get("done")): weap = Data.WEAPONS[o.weapon]
	if o.has("weapon2") and (extra.is_empty() or extra.wp != Data.WEAPONS[o.weapon2]): extra = {"wp": Data.WEAPONS[o.weapon2], "cool": 1.0, "burst": 0, "bt": 0.0, "scan": randf() * 0.5, "tg": null}

func trait_on(n: String) -> bool: return data.has(n)
func rof_now() -> float:
	var q: float = m_rof * vet().rof; var now := w.time
	if link > now: q *= 1.2
	if frenzy > now: q *= 1.45
	if lock > now: q *= 2.0
	if wind > now: q *= 1.35 if w.players[team].flag("wind") else 1.26
	return q * (1.0 + spin * 1.3)
## Share of a hit that gets through.
func guard_now() -> float:
	var q := m_arm; var now := w.time
	if shield > now: q *= 0.78
	if gur > now: q *= 0.5
	if wind > now: q *= 0.84
	if marked > now: q *= 1.4
	if dug: q *= 0.75
	return q
func civ_house() -> bool: return is_b and team > 7
func hidden_from(sd: int) -> bool: return cloaked and not (spotted >> sd) & 1

## How many steps may pass between two updates. Idle things need fewer.
var glide := Vector3.ZERO       # movement shared out over the steps between two thoughts
var beat := 1
func every() -> int: return 1
func puppet_tick(_dt: float) -> void: pass

func set_lod(l: int) -> void:
	if l == lod: return
	lod = l; model = Art.get_model(mdl, l); hull.mesh = model.hull
	if turret: turret.mesh = model.turret; barrel.mesh = model.barrel

func parts() -> Array: return [hull, turret, barrel] if turret else [hull]

func tint(burnt: float) -> void:
	var c: Color = w.colors[team]
	for x in parts(): x.set_instance_shader_parameter("tint", Color(c.r, c.g, c.b, burnt))
	if addon_n: for x in addon_n.get_children(): if x is MeshInstance3D: x.set_instance_shader_parameter("tint", Color(c.r, c.g, c.b, burnt))

func height() -> float: return 1.3 if armor == "infantry" else (0.0 if armor == "drone" or armor == "air" else (minf(maxhp * 0.002, 3.0) if is_b else 1.5))
func mid() -> Vector3: return position + Vector3(0, height(), 0)

func select(on: bool) -> void:
	sel = on
	if on and ring == null and not is_b:
		ring = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2.ONE * (r * 2.6 + 0.5); ring.mesh = q
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = Art.ring; m.albedo_color = Color(0.75, 0.95, 1.0, 0.8); m.no_depth_test = false; m.render_priority = 1
		ring.material_override = m; ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ring.position.y = 0.22; add_child(ring)
	if ring: ring.visible = on

func civ_like() -> bool: return team > 7
func vet() -> Dictionary: return Data.VET[level]

func gain(cost: float) -> void:
	kills += cost * (2.0 if team < 8 and w.players[team].flag("learn") else 1.0); downs += 1
	var l := Data.vet_for(kills)
	if l > level:
		var f := hp / maxhp; maxhp *= Data.VET[l].hp / Data.VET[level].hp; hp = maxhp * f; level = l
		w.ev(["vet", id, l, maxhp]); w.say(team, "%s is now %s" % [data.name, Data.VET[l].name], p2)

func can_hit(e: Ent) -> bool:
	if e == null or e.dead or weap.is_empty() or e.team == team or (e.team < 8 and not w.foe(team, e.team)): return false
	if e.hid or e.down > 0.0: return false
	if e.cloaked and team < 8 and e.hidden_from(w.side[team]): return false
	var up := e.armor == "drone" or e.armor == "air"
	if (up and not weap.has("aa")) or (not up and weap.has("only_air")): return false
	if e.armor == "drone" and weap.type == "rocket": return false
	if weap.type == "sniper" and e.armor != "infantry": return false
	if weap.type == "micro": return (e.armor == "infantry" and weap.has("stun_b")) or (e.is_b and weap.has("stun_b") and not e.civ) or (weap.has("stun_v") and e.armor in ["light", "heavy"])
	return true

func gap_to(e: Ent) -> float: return maxf(0.0, p2.distance_to(e.p2) - e.r * (0.8 if e.is_b else 1.0))

func in_range(e: Ent) -> bool:
	var d := gap_to(e); return d <= reach() and d >= weap.get("min", 0.0)

## Firing from inside a building the barrel stands at a window, not in the middle.
func reach() -> float: return weap.range * m_rng + (6.0 if hid else 0.0)

## Can a shot fly straight to it? Shells of howitzers and missiles go over everything.
func clear_to(e: Ent) -> bool:
	if weap.is_empty() or weap.has("arc") or weap.has("only_air"): return true
	return w.stopped(muzzle(), e.mid(), (self as Ent).get("inside").id if get("inside") else id, e.id).is_empty()
var see_t := 0.0
var sees := true

## Pick the best enemy in range: things this weapon is good against, close ones first.
func find_target(rng: float) -> Ent:
	var best: Ent = null; var bs := -1.0; var top := []
	for e in w.foes_near(team, p2, rng + 6.0):
		if not can_hit(e) or (w.smoky and w.veiled(p2, e.p2)): continue
		var d := gap_to(e)
		if d > rng or d < weap.get("min", 0.0): continue
		if (e is Air and e.parked) or e.data.has("cross"): continue      # nobody aims at a stretcher
		var s: float = Data.ARMOR[weap.type][e.armor] * (1.6 if not e.weap.is_empty() or e.kind == "droneop" else 1.0) * (1.6 - d / rng) + 0.05
		if weap.has("stun_v") and e.stun > w.time + 0.5: s *= 0.2
		if weap.has("bust") and e.is_b: s *= 1.5
		if e.is_b and e.civ: s = (1.6 - d / rng) * 0.45           # soldiers firing from a house
		if e.armor == "drone": s = 3.0 - d / rng
		if s > bs: bs = s; best = e; top.append(e)
	if best == null or clear_to(best): return best
	top.reverse()                                          # the best one is behind a wall: take the next best that is not
	for i in range(1, mini(top.size(), 4)): if clear_to(top[i]): return top[i]
	return null

## Turn the gun and fire. Returns true while the target can be shot at.
func fight(dt: float) -> bool:
	cool -= dt; recoil = move_toward(recoil, 0.0, dt * 1.3); if stun > w.time: return false
	if not extra.is_empty(): _second(dt)
	if spin > 0.0: spin = maxf(0.0, spin - dt * (0.5 if target == null else 0.0))
	if barrel: barrel.position.z = model.bp.z + recoil * 0.55
	if weap.is_empty(): return false
	if not can_hit(target): target = null; forced = false; burst = 0
	if target and not in_range(target):
		if not forced: target = null
		burst = 0; return false
	if target == null:
		if turret: turret.rotation.y = rotate_toward(turret.rotation.y, 0.0, dt * 0.8)
		return false
	var ok := aim_gun(dt); see_t -= dt
	if see_t <= 0.0:
		see_t = 0.4; sees = clear_to(target)
		if not sees and not forced: target = null; burst = 0; return false
	if not sees: burst = 0; return false
	if burst > 0:
		bt -= dt
		if bt <= 0.0: burst -= 1; bt = weap.bgap; _shot()
	elif ok and cool <= 0.0:
		cool = weap.gap / rof_now() * randf_range(0.92, 1.1); if weap.has("spin"): spin = minf(1.0, spin + 0.09)
		burst = weap.get("burst", 1) - 1; bt = weap.get("bgap", 0.0); _shot()
	return true

func aim_gun(dt: float) -> bool:
	var to := target.mid() - (position + Vector3(0, 1.4, 0)); var ok := true
	if turret:
		var l := body.global_basis.inverse() * to; var yaw := atan2(-l.x, -l.z); var tr: float = 1.6 if armor == "heavy" else (0.9 if weap.has("min") else 4.0)
		turret.rotation.y = rotate_toward(turret.rotation.y, yaw, dt * tr)
		var el := atan2(l.y, Vector2(l.x, l.z).length())
		if weap.has("arc"): el = 0.9 - gap_to(target) / weap.range * 0.35
		barrel.rotation.x = rotate_toward(barrel.rotation.x, clampf(el, -0.4, 1.3), dt * 1.6)
		ok = absf(angle_difference(turret.rotation.y, yaw)) < 0.07
	else:
		if data.has("plane"): return true
		var yaw := atan2(-to.x, -to.z); rotation.y = rotate_toward(rotation.y, yaw, dt * 9.0); ok = absf(angle_difference(rotation.y, yaw)) < 0.2
	return ok

func muzzle() -> Vector3:
	if barrel: return barrel.global_position - barrel.global_basis.z * model.muzzle
	if hid and target:                                        # out of a window on the side of the enemy
		var u := self as Unit
		if u.inside is Unit: var dr := (target.p2 - p2).normalized() * u.inside.r * 0.7; return Vector3(p2.x + dr.x, u.inside.mid().y + 0.9, p2.y + dr.y)
		var h: Vector2 = u.inside.data.size * 0.5; var l := (target.p2 - p2).rotated(u.inside.rotation.y); l = l / maxf(maxf(absf(l.x) / h.x, absf(l.y) / h.y), 0.01); var off := (l.orthogonal().normalized() * (float(u.spot_n % 4) - 1.5) * 1.6).clamp(-h, h); var q := (l + off).clamp(-h * 1.03, h * 1.03).rotated(-u.inside.rotation.y)
		return Vector3(p2.x + q.x, u.inside.position.y + 1.9 + (3.3 * (u.spot_n % 3) if u.inside.height_top() > 9.0 else 0.0), p2.y + q.y)
	var b := Basis(Vector3.UP, rotation.y)
	if armor == "air": return position + b * Vector3(1.6 if randf() < 0.5 else -1.6, -0.5, -1.2) if weap.has("trail") else position + b * Vector3(0, -1.0, -r * 1.2)
	return position + b * Vector3(0.12, 1.25 if not weap.has("trail") else 1.5, -1.0)

## The second weapon looks for its own targets: a coaxial gun, a missile box, a drone overhead.
func _second(dt: float) -> void:
	var x := extra; x.cool -= dt; x.scan -= dt
	if not is_instance_valid(x.tg) or x.tg.dead: x.tg = null
	var o := weap; weap = x.wp
	if x.scan <= 0.0: x.scan = 0.6; x.tg = target if target and can_hit(target) and in_range(target) and Data.ARMOR[weap.type][target.armor] > 0.3 else find_target(reach())
	if x.tg and not (can_hit(x.tg) and in_range(x.tg)): x.tg = null
	if x.burst > 0:
		x.bt -= dt
		if x.bt <= 0.0: x.burst -= 1; x.bt = x.wp.bgap; if x.tg: w.shoot(self, x.tg, x.wp, _second_from())
	elif x.tg and x.cool <= 0.0 and clear_to(x.tg): x.cool = x.wp.gap / rof_now(); x.burst = x.wp.get("burst", 1) - 1; x.bt = x.wp.get("bgap", 0.0); w.shoot(self, x.tg, x.wp, _second_from())
	weap = o
func _second_from() -> Vector3:
	return position + Vector3(0, 3.4 if r > 3.5 else (2.4 if armor != "air" else -0.8), 0) - global_basis.z * 0.9

func _shot() -> void:
	shot_at = w.time; cloaked = false
	recoil = weap.get("recoil", 0.0); w.shoot(self, target, weap, muzzle())
