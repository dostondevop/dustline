class_name Look
extends Node3D
## Sun, moon, sky, air and colour grading for every season and hour.
var sun := DirectionalLight3D.new()
var env := Environment.new()
var sky := ProceduralSkyMaterial.new()
var season := "summer"
var biome := "desert"
var dark := -1.0
var am_now := 0.0
var fogd := 0.0006
const DAY := {"spring": [Color(1.0, 0.95, 0.86), 1.38, Color(0.50, 0.61, 0.76), 1.34, Color(0.70, 0.78, 0.84), 0.0008, -44.0],
	"summer": [Color(1.0, 0.91, 0.76), 1.56, Color(0.52, 0.60, 0.74), 1.34, Color(0.80, 0.76, 0.68), 0.0005, -40.0],
	"autumn": [Color(1.0, 0.86, 0.66), 1.42, Color(0.52, 0.58, 0.72), 1.34, Color(0.72, 0.71, 0.70), 0.0006, -30.0],
	"winter": [Color(1.0, 0.94, 0.88), 1.28, Color(0.52, 0.62, 0.80), 1.10, Color(0.78, 0.83, 0.90), 0.0010, -28.0]}

func setup(bio: String, sea_son: String) -> void:
	var q: int = Cfg.v.quality; season = sea_son; biome = bio; var fwd := Cfg.forward()
	sun.shadow_enabled = true; sun.directional_shadow_mode = [DirectionalLight3D.SHADOW_ORTHOGONAL, DirectionalLight3D.SHADOW_ORTHOGONAL, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS][q]
	sun.shadow_bias = 0.04; sun.shadow_normal_bias = 1.2; sun.shadow_blur = 0.7; sun.directional_shadow_fade_start = 0.95; sun.light_angular_distance = 0.6 if fwd else 0.0
	sun.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(sun)
	RenderingServer.directional_shadow_atlas_set_size([2048, 3072, 4096, 8192][q], true); RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_ULTRA][q])
	sky.sun_angle_max = 20.0; var s := Sky.new(); s.sky_material = sky; s.radiance_size = Sky.RADIANCE_SIZE_64 if q < 2 else Sky.RADIANCE_SIZE_256; s.process_mode = Sky.PROCESS_MODE_QUALITY
	env.background_mode = Environment.BG_SKY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.adjustment_enabled = true; env.adjustment_contrast = 1.16 if fwd else 1.05; env.adjustment_saturation = 1.18 if fwd else 1.06
	if q > 0: env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_strength = 0.9; env.glow_bloom = 0.0; env.glow_hdr_threshold = 1.05
	env.fog_enabled = true; env.fog_sky_affect = 0.0
	if fwd:                                                  # gaming graphics cards only
		env.ssao_enabled = true; env.ssao_radius = 1.6; env.ssao_intensity = 2.6; env.ssao_power = 1.6; env.ssao_light_affect = 0.15
		env.ssr_enabled = true; env.ssr_max_steps = 48 if q < 3 else 96
		env.ssil_enabled = q > 2; env.ssil_intensity = 0.8
		if q > 2: env.volumetric_fog_enabled = true; env.volumetric_fog_density = 0.0015; env.volumetric_fog_length = 260.0; env.volumetric_fog_ambient_inject = 0.0
	var we := WorldEnvironment.new(); we.environment = env; add_child(we); set_dark(0.0)

## 0 = full day, 0.5 = sunset, 1 = night with a moon.
func set_dark(d: float, am := 0.0) -> void:
	if absf(d - dark) < 0.002 and absf(am - am_now) < 0.01: return
	dark = d; am_now = am; am *= 1.0 - smoothstep(0.45, 0.6, d); var k: Array = DAY[season]; var dusk := smoothstep(0.05, 0.45, d) * (1.0 - smoothstep(0.55, 0.8, d)); var n := smoothstep(0.5, 0.85, d)
	var up: float = lerpf(k[6], -9.0, smoothstep(0.0, 0.5, d)) if d < 0.52 else lerpf(-9.0, -46.0, n)
	sun.rotation = Vector3(deg_to_rad(up), deg_to_rad(lerpf(-62.0, 118.0, am_now) if d < 0.52 else 28.0), 0)
	sun.light_color = k[0].lerp(Color(1.0, 0.66, 0.42) if biome != "desert" else Color(1.0, 0.74, 0.56), dusk).lerp(Color(0.62, 0.72, 0.95), n); sun.light_energy = lerpf(lerpf(k[1], 1.0, dusk), 0.46 if season != "winter" else 0.36, smoothstep(0.40, 0.62, d))
	env.ambient_light_color = k[2].lerp(Color(0.60, 0.52, 0.56), dusk).lerp(Color(0.33, 0.40, 0.55), n); env.ambient_light_energy = lerpf(lerpf(k[3], 0.85, dusk), 0.95 if season != "winter" else 0.62, n)
	var hor: Color = k[4].lerp(Color(0.95, 0.62, 0.42) if biome != "desert" else Color(0.92, 0.70, 0.56), dusk).lerp(Color(0.05, 0.075, 0.13), n)
	sky.sky_top_color = Color(0.34, 0.50, 0.72).lerp(Color(0.25, 0.26, 0.42), dusk).lerp(Color(0.012, 0.02, 0.05), n); sky.sky_horizon_color = hor; var low := hor.lerp(sky.sky_top_color, 0.65); sky.ground_horizon_color = low; sky.ground_bottom_color = low.darkened(0.3)
	var blue := smoothstep(0.50, 0.58, d) * (1.0 - smoothstep(0.66, 0.85, d))      # after sunset the whole sky still gives soft blue light
	env.ambient_light_color = env.ambient_light_color.lerp(Color(0.50, 0.55, 0.74), blue * 0.85); env.ambient_light_energy += 0.55 * blue; sun.light_color = sun.light_color.lerp(Color(0.80, 0.74, 0.82), blue * 0.7)
	if am > 0.0:                                          # morning: pale pink light, cool shade and mist near the ground
		sun.light_color = sun.light_color.lerp(Color(1.0, 0.80, 0.62), am * 0.8); env.ambient_light_color = env.ambient_light_color.lerp(Color(0.56, 0.62, 0.76), am * 0.8)
		hor = hor.lerp(Color(0.88, 0.76, 0.72), am * 0.8); sky.sky_horizon_color = hor; sky.sky_top_color = sky.sky_top_color.lerp(Color(0.42, 0.56, 0.76), am * 0.7)
	env.fog_light_color = hor; fogd = k[5] * (1.0 + (0.5 if season == "winter" else 1.6) * am) * (0.6 if season == "winter" and Cfg.forward() else 1.0); env.tonemap_exposure = lerpf(1.12, 1.25, n) * (1.16 if Cfg.forward() else 1.0); env.volumetric_fog_density = lerpf(0.00025, 0.0016, clampf(am + dusk * 0.7 + n, 0.0, 1.0));      # beams in the dark and in the morning, clear air by day
	if Cfg.forward(): env.ambient_light_energy *= 0.86
	RenderingServer.global_shader_parameter_set("gfx", float(Cfg.v.quality))

## Shadows follow the zoom, so they are sharp when you are close.
func follow(dist: float, fpv := false) -> void:
	sun.directional_shadow_max_distance = 150.0 if fpv else dist * 1.6 + 20.0; env.fog_density = maxf(fogd, 0.0045) if fpv else fogd
