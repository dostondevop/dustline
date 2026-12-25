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
var said := 20.0                   # next line in the log
var sum := 0.0
var cnt := 0
var worst := 0.0
# scale, shadow filter, shadow size, edges (0 none, 1 smooth, 2 finest), bounce light, reflections, beams in fog, contact shade, grass, detailed models, shadow steps
# Contact shade and reflections make the card draw the whole scene once more (measured), so only the top steps, for strong cards, have them.
const ULTRA := [
	[1.00, 5, 8192, 2, true, 64, true, true, 1.0, 1.0, 4],
	[1.00, 3, 6144, 2, false, 0, true, true, 0.9, 0.9, 4],
	[1.00, 3, 4096, 1, false, 0, true, false, 0.8, 0.8, 4],
	[1.00, 2, 4096, 1, false, 0, false, false, 0.65, 0.65, 2],
	[0.85, 2, 4096, 1, false, 0, false, false, 0.55, 0.5, 2],
	[0.77, 1, 3072, 1, false, 0, false, false, 0.4, 0.35, 2],
	[0.67, 1, 2048, 0, false, 0, false, false, 0.3, 0.25, 2],
	[0.55, 0, 2048, 0, false, 0, false, false, 0.2, 0.15, 1]]
const HIGH := [
	[1.00, 3, 4096, 2, false, 0, false, true, 1.0, 1.0, 2],
	[1.00, 2, 4096, 1, false, 0, false, false, 0.8, 0.8, 2],
	[1.00, 2, 3072, 1, false, 0, false, false, 0.6, 0.6, 2],
	[0.85, 1, 3072, 1, false, 0, false, false, 0.5, 0.45, 2],
	[0.77, 1, 2048, 1, false, 0, false, false, 0.4, 0.3, 2],
	[0.67, 0, 2048, 0, false, 0, false, false, 0.3, 0.2, 1],
	[0.55, 0, 2048, 0, false, 0, false, false, 0.2, 0.12, 1]]
const LIGHT := [
	[1.00, 2, 3072, 2, false, 0, false, false, 1.0, 1.0, 1],
	[1.00, 1, 2048, 0, false, 0, false, false, 0.7, 0.7, 1],
	[0.85, 1, 2048, 0, false, 0, false, false, 0.5, 0.45, 1],
	[0.75, 0, 2048, 0, false, 0, false, false, 0.35, 0.3, 1],
	[0.62, 0, 1024, 0, false, 0, false, false, 0.2, 0.15, 1],
	[0.50, 0, 1024, 0, false, 0, false, false, 0.1, 0.08, 1]]

static func steps() -> Array: return ULTRA if Cfg.v.quality == 3 else (HIGH if Cfg.v.quality == 2 else LIGHT)

## First guess for a graphics card that has not been measured yet.
static func guess() -> int:
	var g := RenderingServer.get_video_adapter_name().to_lower(); var o := 0
	if Cfg.v.quality < 2: o = 2 if g.contains("intel") or g.contains("vega") else 0
	else:
		for n in ["1060", "1070", "1660", "2050", "2060", "3050", "rx 570", "rx 580", "rx 5500", "rx 6500", "arc"]: if g.contains(n): o = 2 if Cfg.v.quality == 3 else 1
		for n in ["1050", "1630", "1650", "rx 550", "rx 560", "rx 6400", "mx", "intel", "vega"]: if g.contains(n): o = 4 if Cfg.v.quality == 3 else 2
	var px := DisplayServer.window_get_size(); return o + (1 if px.x * px.y > 2.6e6 else 0) + (1 if px.x * px.y > 5e6 else 0)      # larger screens cost more

func _ready() -> void:
	now = self; part = 1.0
	if Cfg.headless or Cfg.quiet: set_process(false); return
	vp = get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true)
	Cfg.changed.connect(again); again()

func again() -> void:
	if Cfg.quiet or Cfg.headless: return
	set_process(Cfg.v.steady)
	if not Cfg.v.steady: part = 1.0; use(0); return
	use(clampi(Cfg.v.saver if Cfg.v.saver >= 0 else guess(), 0, steps().size() - 1))

func _process(dt: float) -> void:
	var g := RenderingServer.viewport_get_measured_render_time_gpu(vp); gpu = g if gpu <= 0.0 else lerpf(gpu, g, 1.0 - exp(-dt * 2.0))
	t += dt; bad_t -= dt; _log(dt)
	if t < 2.5 or gpu <= 0.05: return
	var want: float = 1000.0 / (Cfg.v.fps_cap if Cfg.v.fps_cap > 0 else 75)
	if gpu > want * 0.92 and level < steps().size() - 1: bad_at = level; bad_t = 90.0; use(level + (2 if gpu > want * 1.7 and level < steps().size() - 2 else 1)); return
	calm = calm + dt if gpu < want * 0.58 else 0.0
	if calm > 8.0 and level > 0 and (level - 1 > bad_at or bad_t < 0.0): use(level - 1)

## One line a minute in %APPDATA%/Dustline/logs, so a slow computer can be understood from afar.
func _log(dt: float) -> void:
	sum += dt; cnt += 1; worst = maxf(worst, dt); said -= dt; if said > 0.0: return
	said = 60.0; var s := get_window().size
	print("SPEED %s, %s, %dx%d at %d Hz, quality %d step %d: %.0f fps, slowest frame %.0f ms, card %.1f ms, drawing code %.1f ms, battle step %.1f ms, draws %d, ktris %d" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_method(), s.x, s.y, DisplayServer.screen_get_refresh_rate(), Cfg.v.quality, level, cnt / sum, worst * 1000.0, gpu, RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(), (look.get_parent() as World).load_ms, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000]); sum = 0.0; cnt = 0; worst = 0.0

func use(l: int) -> void:
	level = l; t = 0.0; calm = 0.0; gpu = 0.0; var s: Array = steps()[l]; var v := get_viewport(); var env := look.env
	if Cfg.v.steady and Cfg.v.saver != l and not Cfg.quiet: Cfg.v.saver = l; Cfg.save()
	v.scaling_3d_scale = minf(s[0], Cfg.v.scale); v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if Cfg.forward() and v.scaling_3d_scale < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	v.msaa_3d = (Viewport.MSAA_4X if Cfg.v.quality == 3 and l == 0 else Viewport.MSAA_2X) if s[3] == 2 and Cfg.v.quality > 0 else Viewport.MSAA_DISABLED
	v.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if s[3] == 1 and Cfg.forward() else Viewport.SCREEN_SPACE_AA_DISABLED
	look.sun.light_angular_distance = 0.6 if Cfg.forward() and s[1] > 3 else 0.0                    # shadows that blur with distance cost many reads for each dot
	look.sun.directional_shadow_mode = {1: DirectionalLight3D.SHADOW_ORTHOGONAL, 2: DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, 4: DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS}[s[10]]
	RenderingServer.directional_soft_shadow_filter_set_quality(s[1]); RenderingServer.directional_shadow_atlas_set_size(mini(s[2], [2048, 3072, 6144, 8192][Cfg.v.quality]), true)
	if Cfg.forward(): env.ssil_enabled = s[4]; env.ssr_enabled = s[5] > 0; env.ssr_max_steps = maxi(s[5], 8); env.volumetric_fog_enabled = s[6]; env.ssao_enabled = s[7]
	part = s[9]
	for g: MultiMeshInstance3D in [land.grass, land.stones]: if g: g.multimesh.visible_instance_count = int(g.multimesh.instance_count * s[8])
