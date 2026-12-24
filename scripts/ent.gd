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
var hid := false                # out of sight inside a building

func init_ent(world: World, k: String, t: int, p: Vector2) -> void:
	w = world; kind = k; team = t; p2 = p; net_p = p
	position = w.land.pos3(p); body = Node3D.new(); add_child(body); hull = MeshInstance3D.new(); body.add_child(hull)
	set_lod(1)
	if model.has("turret"):
		turret = MeshInstance3D.new(); turret.position = model.tp; body.add_child(turret)
		barrel = MeshInstance3D.new(); barrel.position = model.bp; turret.add_child(barrel)
		lod = -1; set_lod(1)
	tint(0.0)

## How many steps may pass between two updates. Idle things need fewer.
var glide := Vector3.ZERO       # movement shared out over the steps between two thoughts
var beat := 1
func every() -> int: return 1
func puppet_tick(_dt: float) -> void: pass

func set_lod(l: int) -> void:
	if l == lod: return
	lod = l; model = Art.get_model(kind, l); hull.mesh = model.hull
	if turret: turret.mesh = model.turret; barrel.mesh = model.barrel

func parts() -> Array: return [hull, turret, barrel] if turret else [hull]

func tint(burnt: float) -> void:
	var c: Color = w.colors[team]
	for x in parts(): x.set_instance_shader_parameter("tint", Color(c.r, c.g, c.b, burnt))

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
	kills += cost; downs += 1
	var l := Data.vet_for(kills)
	if l > level:
		var f := hp / maxhp; maxhp *= Data.VET[l].hp / Data.VET[level].hp; hp = maxhp * f; level = l
		w.ev(["vet", id, l, maxhp]); w.say(team, "%s is now %s" % [data.name, Data.VET[l].name], p2)

func can_hit(e: Ent) -> bool:
	if e == null or e.dead or weap.is_empty() or e.team == team or (e.team < 8 and not w.foe(team, e.team)): return false
	if e.hid: return false
	var up := e.armor == "drone" or e.armor == "air"
	if (up and not weap.has("aa")) or (not up and weap.has("only_air")): return false
	if e.armor == "drone" and weap.type == "rocket": return false
	return true

func gap_to(e: Ent) -> float: return maxf(0.0, p2.distance_to(e.p2) - e.r * (0.8 if e.is_b else 1.0))

func in_range(e: Ent) -> bool:
	var d := gap_to(e); return d <= reach() and d >= weap.get("min", 0.0)

## Firing from inside a building the barrel stands at a window, not in the middle.
func reach() -> float: return weap.range + (6.0 if hid else 0.0)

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
		if not can_hit(e): continue
		var d := gap_to(e)
		if d > rng or d < weap.get("min", 0.0): continue
		if e is Air and e.parked: continue
		var s: float = Data.ARMOR[weap.type][e.armor] * (1.6 if not e.weap.is_empty() or e.kind == "droneop" else 1.0) * (1.6 - d / rng) + 0.05
		if e.is_b and e.civ: s = (1.6 - d / rng) * 0.45           # soldiers firing from a house
		if e.armor == "drone": s = 3.0 - d / rng
		if s > bs: bs = s; best = e; top.append(e)
	if best == null or clear_to(best): return best
	top.reverse()                                          # the best one is behind a wall: take the next best that is not
	for i in range(1, mini(top.size(), 4)): if clear_to(top[i]): return top[i]
	return null

## Turn the gun and fire. Returns true while the target can be shot at.
func fight(dt: float) -> bool:
	cool -= dt; recoil = move_toward(recoil, 0.0, dt * 1.3)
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
		cool = weap.gap / vet().rof * randf_range(0.92, 1.1); burst = weap.get("burst", 1) - 1; bt = weap.get("bgap", 0.0); _shot()
	return true

func aim_gun(dt: float) -> bool:
	var to := target.mid() - (position + Vector3(0, 1.4, 0)); var ok := true
	if turret:
		var l := body.global_basis.inverse() * to; var yaw := atan2(-l.x, -l.z); var tr: float = 1.6 if armor == "heavy" else (0.9 if kind == "arty" else 4.0)
		turret.rotation.y = rotate_toward(turret.rotation.y, yaw, dt * tr)
		var el := atan2(l.y, Vector2(l.x, l.z).length())
		if weap.has("arc"): el = 0.9 - gap_to(target) / weap.range * 0.35
		barrel.rotation.x = rotate_toward(barrel.rotation.x, clampf(el, -0.4, 1.3), dt * 1.6)
		ok = absf(angle_difference(turret.rotation.y, yaw)) < 0.07
	else:
		var yaw := atan2(-to.x, -to.z); rotation.y = rotate_toward(rotation.y, yaw, dt * 9.0); ok = absf(angle_difference(rotation.y, yaw)) < 0.2
	return ok

func muzzle() -> Vector3:
	if barrel: return barrel.global_position - barrel.global_basis.z * model.muzzle
	if hid and target:                                        # out of a window on the side of the enemy
		var u := self as Unit; var h: Vector2 = u.inside.data.size * 0.5; var l := (target.p2 - p2).rotated(u.inside.rotation.y); l = l / maxf(maxf(absf(l.x) / h.x, absf(l.y) / h.y), 0.01); var off := (l.orthogonal().normalized() * (float(u.spot_n % 4) - 1.5) * 1.6).clamp(-h, h); var q := (l + off).clamp(-h * 1.03, h * 1.03).rotated(-u.inside.rotation.y)
		return Vector3(p2.x + q.x, u.inside.position.y + 1.9 + (3.3 * (u.spot_n % 3) if u.inside.height_top() > 9.0 else 0.0), p2.y + q.y)
	var b := Basis(Vector3.UP, rotation.y)
	if armor == "air": return position + b * Vector3(1.6 if randf() < 0.5 else -1.6, -0.5, -1.2)
	return position + b * Vector3(0.12, 1.25 if kind != "rpg" else 1.5, -1.0)

func _shot() -> void:
	recoil = weap.get("recoil", 0.0); w.shoot(self, target, weap, muzzle())
