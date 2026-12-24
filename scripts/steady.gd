class_name Steady
extends Node
## Keeps the picture smooth. Measures how long the graphics card really needs for a frame and, if that is too long,
## saves in small steps, the least visible things first. It remembers the step that worked for the next battle.
static var now: Steady
static var part := 1.0             # share of the detailed models that may be drawn
var look: Look
var land: Terrain
var level := 0
var gpu := 0.0                     # milliseconds a frame, smoothed
var t := 0.0
var calm := 0.0
var bad_at := 99                   # this level was too heavy a short time ago
var bad_t := 0.0
var vp: RID
# scale, shadow filter, shadow size, antialiasing, bounce light, reflections, beams in fog, contact shade, grass, detailed models
const ULTRA := [
	[1.00, 5, 8192, 2, true, 96, true, true, 1.0, 1.0],
	[1.00, 3, 6144, 1, true, 48, true, true, 0.85, 0.85],
	[0.85, 3, 4096, 0, false, 40, true, true, 0.75, 0.75],
	[0.77, 2, 4096, 0, false, 32, true, true, 0.65, 0.65],
	[0.67, 2, 4096, 0, false, 0, false, true, 0.55, 0.55],
	[0.59, 2, 3072, 0, false, 0, false, false, 0.45, 0.4],
	[0.50, 1, 2048, 0, false, 0, false, false, 0.35, 0.3]]
const HIGH := [
	[1.00, 3, 4096, 1, false, 48, false, true, 1.0, 1.0],
	[0.85, 2, 4096, 0, false, 32, false, true, 0.85, 0.85],
	[0.77, 2, 4096, 0, false, 0, false, true, 0.7, 0.7],
	[0.67, 2, 3072, 0, false, 0, false, true, 0.6, 0.55],
	[0.59, 1, 2048, 0, false, 0, false, false, 0.5, 0.4],
	[0.50, 1, 2048, 0, false, 0, false, false, 0.35, 0.3]]
const LIGHT := [
	[1.00, 2, 3072, 1, false, 0, false, false, 1.0, 1.0],
	[1.00, 1, 2048, 0, false, 0, false, false, 0.8, 0.75],
	[0.85, 1, 2048, 0, false, 0, false, false, 0.6, 0.5],
	[0.75, 0, 2048, 0, false, 0, false, false, 0.45, 0.35],
	[0.62, 0, 1024, 0, false, 0, false, false, 0.3, 0.2]]

static func steps() -> Array: return ULTRA if Cfg.v.quality == 3 else (HIGH if Cfg.v.quality == 2 else LIGHT)

## First guess for a graphics card that has not been measured yet.
static func guess() -> int:
	var g := RenderingServer.get_video_adapter_name().to_lower()
	if Cfg.v.quality < 2: return 1 if g.contains("intel") or g.contains("vega") else 0
	for n in ["1050", "1630", "1650", "rx 550", "rx 560", "rx 6400", "mx"]: if g.contains(n): return 3 if Cfg.v.quality == 3 else 2
	for n in ["1060", "1660", "2050", "3050", "rx 570", "rx 580", "rx 5500", "rx 6500", "arc"]: if g.contains(n): return 2 if Cfg.v.quality == 3 else 1
	return 0

func _ready() -> void:
	now = self; part = 1.0
	if Cfg.headless or Cfg.quiet: set_process(false); return
	vp = get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true)
	Cfg.changed.connect(again); again()

func again() -> void:
	if Cfg.quiet or Cfg.headless: return
	set_process(Cfg.v.steady)
	if not Cfg.v.steady: part = 1.0; use(0); return
	use(clampi(Cfg.v.thrift if Cfg.v.thrift >= 0 else guess(), 0, steps().size() - 1))

func _process(dt: float) -> void:
	var g := RenderingServer.viewport_get_measured_render_time_gpu(vp); gpu = g if gpu <= 0.0 else lerpf(gpu, g, 1.0 - exp(-dt * 2.0))
	t += dt; bad_t -= dt
	if t < 2.5 or gpu <= 0.05: return
	var want: float = 1000.0 / (Cfg.v.fps_cap if Cfg.v.fps_cap > 0 else 75)
	if gpu > want * 0.92 and level < steps().size() - 1: bad_at = level; bad_t = 90.0; use(level + (2 if gpu > want * 1.7 and level < steps().size() - 2 else 1)); return
	calm = calm + dt if gpu < want * 0.58 else 0.0
	if calm > 8.0 and level > 0 and (level - 1 > bad_at or bad_t < 0.0): use(level - 1)

func use(l: int) -> void:
	level = l; t = 0.0; calm = 0.0; gpu = 0.0; var s: Array = steps()[l]; var v := get_viewport(); var env := look.env
	if Cfg.v.steady and Cfg.v.thrift != l and not Cfg.quiet: Cfg.v.thrift = l; Cfg.save()
	v.scaling_3d_scale = minf(s[0], Cfg.v.scale); v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if Cfg.forward() and v.scaling_3d_scale < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	v.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][s[3]] if Cfg.v.quality > 0 else Viewport.MSAA_DISABLED
	RenderingServer.directional_soft_shadow_filter_set_quality(s[1]); RenderingServer.directional_shadow_atlas_set_size(mini(s[2], [2048, 3072, 6144, 8192][Cfg.v.quality]), true)
	if Cfg.forward(): env.ssil_enabled = s[4]; env.ssr_enabled = s[5] > 0; env.ssr_max_steps = maxi(s[5], 8); env.volumetric_fog_enabled = s[6]; env.ssao_enabled = s[7]
	part = s[9]
	for g: MultiMeshInstance3D in [land.grass, land.stones]: if g: g.multimesh.visible_instance_count = int(g.multimesh.instance_count * s[8])
