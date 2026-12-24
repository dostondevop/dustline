class_name CameraRig
extends Camera3D
## Narrow-lens tilted camera: the whole front when far, one soldier when close.
var at := Vector2.ZERO
var dist := 95.0
var want := 95.0
var yaw := 0.0
var land: Terrain
var shake := 0.0
var locked := false
var hold := Vector2.ZERO
var hold_on := false
const NEAR := 9.0
const FAR := 200.0

func _ready() -> void:
	fov = 26.0; near = 0.5; far = 700.0; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; current = true

func pitch() -> float: return deg_to_rad(lerpf(24.0, 56.0, smoothstep(9.0, 110.0, dist)))

func zoom(steps: float, mouse: Vector2) -> void:
	want = clampf(want * pow(0.83, steps), NEAR, FAR)
	if steps > 0: hold = mouse; hold_on = true
	else: hold_on = false

func on_ground(m: Vector2) -> Vector3:
	var o := project_ray_origin(m); var d := project_ray_normal(m)
	if d.y > -0.01: return Vector3(at.x, 0, at.y)
	var t := -(o.y - 1.0) / d.y
	for i in 5:
		var p := o + d * t; t += (land.height(p.x, p.z) - p.y) / d.y
	return o + d * t

func place() -> void:
	var g := land.height(clampf(at.x, -159, 159), clampf(at.y, -159, 159)) + 1.0; var p := pitch()
	rotation = Vector3(-p, yaw, 0)
	position = Vector3(at.x, g, at.y) + basis.z * dist
	var low := land.ground(position.x, position.z) + 1.2
	if position.y < low: position.y = low
	if shake > 0.01: position += (basis.x * randf_range(-1, 1) + basis.y * randf_range(-1, 1)) * shake * dist * 0.0035

func _process(dt: float) -> void:
	if locked or land == null: return
	shake *= exp(-dt * 5.0)
	var before := on_ground(hold) if hold_on and absf(want - dist) > 0.05 else Vector3.INF
	dist = lerpf(dist, want, 1.0 - exp(-dt * 9.0)); place()
	if before != Vector3.INF:
		var now := on_ground(hold); at += Vector2(before.x - now.x, before.z - now.z)
	at = at.clamp(Vector2(-150, -150), Vector2(150, 150)); place()

func pan(v: Vector2) -> void:
	at += v.rotated(-yaw) * dist * 0.75; hold_on = false
