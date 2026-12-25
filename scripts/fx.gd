class_name FX
extends Node3D
## Smoke, fire, dirt, sparks, debris and tracers.
const MAX := 4096
var mm := MultiMesh.new()
var mat := ShaderMaterial.new()
var at := 0
var now := 0.0
var scale_n := 1.0
var dust_n := 1.0
const R := 420.0
var dirt := Color(0.30, 0.255, 0.20)
var dust := Color(0.60, 0.54, 0.45)
var lights: Array[OmniLight3D] = []
var li := 0
var bodies: Array[RigidBody3D] = []
var bi := 0
var tmm := MultiMesh.new()
var ti := 0
var falls := []
var pressers: Array = []           # vehicles and helicopters that touch the grass near the camera
var waves := []                    # shock waves on their way: x, z, age, strength
var turf: ShaderMaterial

func setup(land: Terrain) -> void:
	scale_n = [0.55, 0.85, 1.2, 1.7][Cfg.v.quality]; dust_n = Seasons.RULES[land.season].dust
	if land.winter: dirt = Color(0.36, 0.31, 0.28); dust = Color(0.86, 0.89, 0.94)
	elif land.biome == "green": dirt = Color(0.27, 0.20, 0.14); dust = Color(0.52, 0.45, 0.35)
	var q := QuadMesh.new(); mat.shader = load("res://shaders/puff.gdshader"); mat.set_shader_parameter("puff", Art.puff); mat.set_shader_parameter("glow", Art.glow); mat.set_shader_parameter("grid_half", land.gh); mat.set_shader_parameter("fwd", float(Cfg.forward())); q.material = mat; mat.render_priority = 2
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = MAX
	for i in MAX: mm.set_instance_transform(i, Transform3D(Vector3.ZERO, Vector3.ZERO, Vector3(0, 0, -999), Vector3.ZERO)); mm.set_instance_custom_data(i, Color(0.1, 0, 0, 0))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.custom_aabb = AABB(Vector3(-R, -50, -R), Vector3(2 * R, 200, 2 * R)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(mi)
	var tq := QuadMesh.new(); tq.size = Vector2(1, 1); var tm := ShaderMaterial.new(); tm.shader = load("res://shaders/tracer.gdshader"); tq.material = tm
	tmm.transform_format = MultiMesh.TRANSFORM_3D; tmm.use_colors = true; tmm.mesh = tq; tmm.instance_count = 256; tmm.visible_instance_count = 0
	var t2 := MultiMeshInstance3D.new(); t2.multimesh = tmm; t2.custom_aabb = mi.custom_aabb; t2.cast_shadow = mi.cast_shadow; t2.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(t2)
	for i in 3:
		var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.72, 0.4); l.visible = false; l.shadow_enabled = false; l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(l); lights.append(l)
	for i in int(44 * scale_n):
		var b := RigidBody3D.new(); b.collision_layer = 0; b.collision_mask = 1; b.mass = 4.0; b.angular_damp = 0.6; b.linear_damp = 0.1; b.freeze = true; b.visible = false
		var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(0.5, 0.25, 0.4); cs.shape = bs; b.add_child(cs)
		var m := MeshInstance3D.new(); var k := MeshKit.new(1); k.paint(Color(0.2, 0.18, 0.16), 0.8).box(Vector3.ZERO, Vector3(0.5, 0.2, 0.4) * randf_range(0.6, 1.5), 0.0, Vector2(randf_range(0.4, 1.0), 0.7)); m.mesh = k.done(); b.add_child(m)
		add_child(b); bodies.append(b); b.set_meta("t", 0.0)

func _process(dt: float) -> void:
	now += dt; mat.set_shader_parameter("now", now); _wind(dt)
	for l in lights:
		if l.visible:
			l.light_energy *= exp(-dt * 9.0)
			if l.light_energy < 0.1: l.visible = false
	for i in range(falls.size() - 1, -1, -1):              # falling trees
		var f: Dictionary = falls[i]; f.v += dt * 1.6 * sin(minf(f.a + 0.15, 1.5)); f.a += f.v * dt
		if f.a > 1.45:
			f.a = 1.45; f.v = -f.v * 0.22
			if absf(f.v) < 0.1 or f.life < 0: pass
			if not f.hit: f.hit = true; for k in 6: puff(f.n.position + f.dir * k + Vector3(0, 0.3, 0), Vector3(randf_range(-1, 1), 1.0, randf_range(-1, 1)), 0.8, 3.0, 1.6, Color(dust, 0.35))
		f.n.basis = Basis(Vector3(f.dir.z, 0, -f.dir.x), f.a) * f.b
		f.life -= dt
		if f.life < 0: f.n.position.y -= dt * 0.4
		if f.life < -3: f.n.queue_free(); falls.remove_at(i)

## Grass bends under vehicles, in the wind of rotors and in front of a blast; crowns swing.
func _wind(dt: float) -> void:
	if turf:
		var l := PackedVector4Array()
		for u in pressers:
			if l.size() > 11: break
			if not is_instance_valid(u) or u.dead or not u.visible: continue
			var h: bool = u.layer == "air"; l.append(Vector4(u.position.x, u.position.z, 15.0 if h else u.r * 1.05, 2.0 if h else 1.0))
		turf.set_shader_parameter("press_n", l.size()); if l.size() > 0: l.resize(12); turf.set_shader_parameter("press", l)
	if waves.is_empty(): return
	var a := PackedVector4Array(); for i in 3: a.append(waves[i] if i < waves.size() and waves[i].z < 3.0 else Vector4.ZERO)
	for i in waves.size(): waves[i] = Vector4(waves[i].x, waves[i].y, waves[i].z + dt, waves[i].w)
	waves = waves.filter(func(v): return v.z < 3.0)
	if turf: turf.set_shader_parameter("shock", a)
	Art.foliage.set_shader_parameter("shock", a)

func _physics_process(dt: float) -> void:
	for b in bodies:
		var t: float = b.get_meta("t")
		if t <= 0.0: continue
		t -= dt; b.set_meta("t", t)
		if b.has_meta("smoke") and t > 5.0 and randf() < 0.5: puff(b.position, Vector3(0, 0.8, 0), 0.3, 1.2, 1.2, Color(0.1, 0.1, 0.1, 0.4))
		if t <= 0.0: b.visible = false; b.freeze = true

func puff(p: Vector3, v: Vector3, s0: float, s1: float, life: float, c: Color, em := 0.0, grav := 0.0, drag := 1.5, fr := -1.0, wait := 0.0) -> void:
	if fr < 0.0: fr = float(randi() % 4)
	at = (at + 1) % MAX
	mm.set_instance_transform(at, Transform3D(v, Vector3(s0, s1, drag), Vector3(grav, randf_range(-0.5, 0.5), now + wait), p))
	mm.set_instance_color(at, c); mm.set_instance_custom_data(at, Color(life, fr, em, randf() * TAU))

func rnd(r: float) -> Vector3: return Vector3(randf_range(-r, r), randf_range(-r, r), randf_range(-r, r))

func light(p: Vector3, e: float, r: float) -> void:
	li = (li + 1) % lights.size(); var l := lights[li]; l.position = p; l.light_energy = e; l.omni_range = r; l.visible = true

## Shell or bomb in water: a tall white column.
func splash(p: Vector3, s: float) -> void:
	for i in int(16 * scale_n): var a := randf() * TAU; var o := randf() * 0.35; puff(p, Vector3(cos(a) * o, randf_range(1.6, 3.4), sin(a) * o) * s * 3.6, s * 0.5, s * 2.0, randf_range(1.0, 1.9), Color(0.86, 0.91, 0.93, 0.8), 0, -9.0, 1.1)
	for i in int(12 * scale_n): var a := TAU * i / (12.0 * scale_n); puff(p + Vector3(0, 0.1, 0), Vector3(cos(a), 0.05, sin(a)) * s * 4.0, s * 0.6, s * 2.4, 1.8, Color(0.85, 0.9, 0.92, 0.5), 0, 0, 2.0)

## One bang in layers, the lowest first: earth, dust, smoke, fire, sparks, and white trails behind flying pieces.
func explosion(p: Vector3, s: float, fire := true, high := false) -> void:
	var n := scale_n
	light(p + Vector3(0, s, 0), 9.0, s * 9.0)
	if s > 0.8: waves.push_front(Vector4(p.x, p.z, 0.0, minf(s * 0.55, 2.2))); if waves.size() > 3: waves.resize(3)
	puff(p + Vector3(0, 0.25, 0), Vector3.ZERO, s * 1.0, s * 11.0, 0.32, Color(1.0, 0.85, 0.6, 0.35), 0.5, 0, 1, 5)
	if not high:
		for i in int(12 * n):                              # dust rolling outwards
			var a := TAU * i / (12.0 * n) + randf() * 0.4
			puff(p + Vector3(cos(a), 0.12, sin(a)) * s * 0.7, Vector3(cos(a), 0.12, sin(a)) * s * randf_range(2.6, 4.6), s * 0.9, s * 3.4, randf_range(1.6, 3.4), Color(dust.lerp(Color(0.72, 0.71, 0.69), 0.35), 0.40), 0.0, 0.15, 2.2)
		if s > 0.95: for i in int(8 * n):                   # long spikes of dirt
			var a := randf() * TAU; var o := randf_range(0.25, 1.1); var v := Vector3(cos(a) * o, randf_range(1.3, 2.3), sin(a) * o) * s * randf_range(4.5, 7.5)
			for k in 4: puff(p + v * 0.03 * k, v * (1.0 - k * 0.2), s * (0.42 - k * 0.06), s * (1.0 - k * 0.1), randf_range(0.8, 1.5), Color(dirt.darkened(0.2), 0.92), 0.0, -12.0, 1.0)
		for i in int(15 * n):                              # thrown earth
			var a := randf() * TAU; var o := randf_range(0.15, 0.75)
			puff(p + Vector3(cos(a), 0.1, sin(a)) * s * 0.4, Vector3(cos(a) * o, randf_range(1.2, 3.0), sin(a) * o) * s * 2.9, s * 0.4, s * 2.0, randf_range(1.0, 2.1), Color(dirt.lerp(Color(0.2, 0.16, 0.13), randf() * 0.6), 0.88), 0.0, -7.0, 1.4)
		if s > 0.95: for i in int(9 * n):                   # the column that stays: brown at the foot, grey and light higher up
			var u := i / (9.0 * n); var a := randf() * TAU
			puff(p + Vector3(cos(a), 0, sin(a)) * s * randf_range(0.0, 0.7) + Vector3(0, s * (0.5 + u * 2.6), 0), Vector3(cos(a) * 0.5 + 0.5, randf_range(0.9, 2.2), sin(a) * 0.5) * sqrt(s), s * 0.9, s * lerpf(2.6, 4.4, u), randf_range(3.5, 7.5), Color(Color(0.27, 0.235, 0.205).lerp(Color(0.50, 0.485, 0.47), u * 0.7 + randf() * 0.3), 0.55), 0.0, 0.18, 0.7, -1.0, randf_range(0.12, 0.5))
	if fire:
		for i in int(9 * n):                               # sooty smoke boils out of the fire and pales as it climbs
			var a := randf() * TAU; var o := randf_range(0.3, 1.2)
			puff(p + Vector3(cos(a) * o, randf_range(0.4, 1.3), sin(a) * o) * s * 0.7, Vector3(cos(a) * o * 1.5, randf_range(1.4, 3.4), sin(a) * o * 1.5) * s, s * 0.8, s * randf_range(2.2, 3.6), randf_range(1.6, 3.6), Color(Color(0.16, 0.15, 0.142).lerp(Color(0.44, 0.43, 0.415), randf() * 0.8), 0.76), 0.0, 0.25, 1.3, -1.0, randf_range(0.05, 0.35))
		for i in int(16 * n):                              # clumps of fire thrown to all sides
			var a := TAU * i / (16.0 * n) + randf() * 0.5; var o := randf_range(0.35, 1.0); var up := randf_range(0.5, 2.7)
			puff(p + Vector3(cos(a) * o, up * 0.35, sin(a) * o) * s * 0.55, Vector3(cos(a) * o * 2.7, up, sin(a) * o * 2.7) * s, s * 0.55, s * randf_range(1.3, 2.2), randf_range(0.45, 1.15), Color(1.0, 0.42, 0.10, 0.95), randf_range(2.4, 3.8), 0, 2.3)
		for i in int(4 * n): puff(p + rnd(s * 0.3) + Vector3(0, s * 0.6, 0), rnd(s * 0.6) + Vector3(0, s * randf_range(2.2, 3.8), 0), s * 0.8, s * 2.2, randf_range(0.7, 1.4), Color(1.0, 0.42, 0.10, 0.9), 3.0, 0, 1.6)     # tongues that roll upwards
	puff(p + Vector3(0, s * 0.5, 0), Vector3.ZERO, s * 3.0, s * 5.5, 0.13, Color(1.0, 0.9, 0.7), 3.0, 0, 1, 4)
	for i in int(16 * n): puff(p + Vector3(0, 0.3, 0), (rnd(1.0) + Vector3(0, 0.9, 0)).normalized() * randf_range(8, 22) * sqrt(s), 0.7, 0.5, randf_range(0.4, 1.1), Color(1.0, 0.7, 0.3), 3.0, -14.0, 0.8, 6)
	if s > 1.15: for i in int(2 + 1.3 * n): trail(p + Vector3(0, s * 0.4, 0), (rnd(1.0) + Vector3(0, 1.0, 0)).normalized() * randf_range(9.0, 17.0) * sqrt(s), s)
	if high: return
	if s > 1.2: for i in int(1 + n): chunk(p + Vector3(0, 0.8, 0), Vector3(randf_range(-7, 7), randf_range(6, 12), randf_range(-7, 7)) * sqrt(s) * 0.7, null, Color(0, 0, 0, 0.3), 6.0, true)      # burning pieces that draw smoke behind them
	for i in int(clampf(s * 2.0, 1, 8)): chunk(p + Vector3(0, 0.6, 0), (rnd(1.0) + Vector3(0, 1.3, 0)) * randf_range(3.0, 6.5) * sqrt(s))

## A glowing piece on its way through the air. The whole white line behind it is laid down at once, every puff waits for its moment.
func trail(p: Vector3, v: Vector3, s: float) -> void:
	var last := p; var n := int(9 + 5 * scale_n); var life := randf_range(0.7, 1.15); var w := 0.055 + 0.028 * s
	puff(p, v, 0.9, 0.4, life, Color(1.0, 0.72, 0.35), 3.0, -9.0, 0.35, 6)
	for i in n + 1:
		var t := life * i / n; var k := (1.0 - exp(-0.35 * t)) / 0.35; var q := p + v * k + Vector3(0, -4.5 * t * t / (1.0 + 0.175 * t), 0)
		if i > 1: puff(last, q - last, w * (1.7 - 0.7 * i / n), w * 11.0 * (1.2 - 0.5 * i / n), 1.7, Color(0.90, 0.89, 0.87, 0.66 * minf(1.0, i * 0.2)), 0.0, life / n, 1.0, 7, t)
		last = q

## Something burns for a long time: flames from two openings and a black column that leans with the wind. Call it four or five times a second.
func burn(p: Vector3, s: float, hot: float, along := Vector3.RIGHT) -> void:
	var k := randf(); puff(p + rnd(0.35 * s) + Vector3(0, 0.3 * s, 0), Vector3(0.9 + k * 0.5, randf_range(3.6, 5.0), 0.25) * sqrt(s), 0.75 * s, randf_range(3.2, 4.8) * s, randf_range(3.6, 4.8), Color(Color(0.105, 0.099, 0.094).lerp(Color(0.33, 0.32, 0.31), k * k), 0.74), 0, 0.10, 0.5)
	if hot < 0.5: return
	for d in [-0.8, 0.75]: puff(p + along * d * s + rnd(0.18 * s), Vector3(0.35, randf_range(2.2, 3.4), 0.1) * sqrt(s), randf_range(1.0, 1.5) * s, 0.45 * s, randf_range(0.55, 0.9), Color(1.0, 0.45, 0.12, 0.95), 2.8, 0.4, 0.8)
	if randf() < 0.3: puff(p, rnd(1.2) + Vector3(0.6, randf_range(4.0, 7.0), 0), 0.3, 0.2, randf_range(0.8, 1.5), Color(1.0, 0.62, 0.25), 2.5, -1.5, 0.6, 6)

var nade: ArrayMesh
func grenade() -> Mesh:
	if nade == null: var m := MeshKit.new(0); m.paint(Color(0.20, 0.23, 0.13), 0.6, 0.3).cyl(Vector3(0, -0.08, 0), Vector3(0, 0.07, 0), 0.042, 0.042, 10); m.paint(Color(0.55, 0.54, 0.50), 0.5, 0.4).cyl(Vector3(0, 0.0, 0), Vector3(0, 0.03, 0), 0.044, 0.044, 10); m.paint(Color(0.10, 0.10, 0.09), 0.5, 0.5).cyl(Vector3(0, 0.07, 0), Vector3(0, 0.12, 0), 0.018, 0.015, 8); m.box(Vector3(0.035, 0.05, 0), Vector3(0.012, 0.13, 0.02)); nade = m.done()
	return nade
func chunk(p: Vector3, v: Vector3, mesh: Mesh = null, tint := Color(0, 0, 0, 0.3), life := 7.0, smoke := false) -> RigidBody3D:
	if bodies.is_empty(): return null
	bi = (bi + 1) % bodies.size(); var b := bodies[bi]; b.freeze = false; b.visible = true; b.position = p; b.linear_velocity = v; b.angular_velocity = rnd(9.0)
	b.set_meta("t", life + randf() * 3.0); b.reset_physics_interpolation()
	if smoke: b.set_meta("smoke", true)
	elif b.has_meta("smoke"): b.remove_meta("smoke")
	var m: MeshInstance3D = b.get_child(1)
	if mesh:
		if not b.has_meta("own"): b.set_meta("own", m.mesh)
		m.mesh = mesh; b.angular_velocity = rnd(3.5)
	elif b.has_meta("own"): m.mesh = b.get_meta("own")
	m.set_instance_shader_parameter("tint", tint)
	return b

func muzzle(p: Vector3, d: Vector3, s: float) -> void:
	puff(p + d * s * 0.5, d * 3.0, s * 1.2, s * 2.4, 0.07, Color(1.0, 0.8, 0.45), 2.5, 0, 1, 4)
	if s < 0.8:
		if randf() < 0.4: puff(p, d * 2.0, 0.15, 0.7, 0.5, Color(0.7, 0.66, 0.6, 0.3))
		return
	light(p, 5.0, s * 9.0)
	for i in 5: puff(p, d * randf_range(3, 16) + rnd(1.0), s * 0.35, s * 1.3, randf_range(0.10, 0.2), Color(1.0, 0.55, 0.18, 0.9), 3.0, 0, 4.0)
	for i in int(9 * scale_n): puff(p + d * i * 0.3, d * randf_range(2, 13) + rnd(1.4), s * 0.5, s * 2.6, randf_range(0.8, 1.8), Color(0.62, 0.58, 0.52, 0.5), 0, 0.3, 2.8)
	for i in int(12 * scale_n):
		var a := randf() * TAU; puff(Vector3(p.x, p.y - 1.5, p.z) - d * 1.5 + Vector3(cos(a), 0, sin(a)) * 1.6, Vector3(cos(a) * 5, 0.5, sin(a) * 5) + d * 2.0, 0.8, 3.0, randf_range(1.0, 2.0), Color(dust, 0.38), 0, 0, 2.6)

func hit(p: Vector3, metal: bool) -> void:
	if metal:
		for i in 3: puff(p, rnd(6.0) + Vector3(0, 3, 0), 0.35, 0.3, 0.25, Color(1.0, 0.75, 0.35), 2.0, -9, 1, 6)
	else:
		puff(p, Vector3(0, 2.6, 0) + rnd(0.5), 0.15, 0.9, 0.7, Color(dust, 0.6), 0, -3.0, 1.5); puff(p, Vector3(0, 1.0, 0) + rnd(0.6), 0.2, 1.1, 0.9, Color(dirt, 0.4))

func fell(t: Dictionary, dir: Vector3) -> void:
	dir.y = 0; dir = dir.normalized() if dir.length() > 0.01 else Vector3.RIGHT
	var n := MeshInstance3D.new(); n.mesh = Art.get_model(t.kind, 0).hull; n.transform = t.tr; n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(n)
	falls.append({"n": n, "dir": dir, "a": 0.05, "v": 0.5, "b": t.tr.basis, "life": 25.0, "hit": false})
	if falls.size() > 24: falls[0].n.queue_free(); falls.remove_at(0)

## Draws moving bullets. list = [[position, direction, length, width, colour]...]
func tracers(list: Array, cam: Vector3) -> void:
	var n := mini(list.size(), 256); tmm.visible_instance_count = n
	for i in n:
		var e: Array = list[i]; var d: Vector3 = e[1]; var sd: Vector3 = d.cross(cam - e[0]).normalized() * e[3]
		tmm.set_instance_transform(i, Transform3D(sd, d * e[2], sd.cross(d), e[0] - d * e[2] * 0.5)); tmm.set_instance_color(i, e[4])
