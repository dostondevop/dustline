class_name Look
extends Node3D
## Sun, sky, air and colour grading.
var sun := DirectionalLight3D.new()
var env := Environment.new()

func setup(winter: bool) -> void:
	var q: int = Cfg.v.quality
	sun.rotation = Vector3(deg_to_rad(-36.0), deg_to_rad(-62.0), 0)
	sun.light_color = Color(1.0, 0.90, 0.76) if not winter else Color(1.0, 0.92, 0.84); sun.light_energy = 1.5 if not winter else 1.35
	sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if q < 2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias = 0.04; sun.shadow_normal_bias = 1.2; sun.shadow_blur = 0.7; sun.directional_shadow_fade_start = 0.95
	sun.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(sun)
	RenderingServer.directional_shadow_atlas_set_size([2048, 3072, 4096][q], true)
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(0.36, 0.52, 0.72); sky.sky_horizon_color = Color(0.80, 0.74, 0.64) if not winter else Color(0.78, 0.82, 0.88)
	sky.ground_bottom_color = Color(0.36, 0.28, 0.20) if not winter else Color(0.6, 0.63, 0.7); sky.ground_horizon_color = sky.sky_horizon_color; sky.sun_angle_max = 20.0
	var s := Sky.new(); s.sky_material = sky; s.radiance_size = Sky.RADIANCE_SIZE_64
	env.background_mode = Environment.BG_SKY; env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.56, 0.62, 0.74); env.ambient_light_energy = 0.55 if not winter else 0.6
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = 0.84; env.tonemap_white = 5.0
	env.adjustment_enabled = true; env.adjustment_contrast = 1.06; env.adjustment_saturation = 1.05
	if q > 0: env.glow_enabled = true; env.glow_intensity = 0.5; env.glow_strength = 0.9; env.glow_bloom = 0.0; env.glow_hdr_threshold = 1.05
	env.fog_enabled = true; env.fog_light_color = sky.sky_horizon_color; env.fog_density = 0.0006; env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)

## Shadows follow the zoom, so they are sharp when you are close.
func follow(dist: float, fpv := false) -> void:
	sun.directional_shadow_max_distance = 140.0 if fpv else dist * 1.6 + 20.0
	env.fog_density = 0.006 if fpv else 0.0006
