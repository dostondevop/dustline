shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D height_tex : filter_nearest, repeat_disable;
uniform sampler2D splat : filter_linear, repeat_disable; // r track/road, g scorch, b vegetation, a field rows
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float cell = 1.6;
uniform float grid_half = 200.0;
uniform vec3 col_a : source_color = vec3(0.66, 0.53, 0.37);
uniform vec3 col_b : source_color = vec3(0.50, 0.375, 0.245);
uniform vec3 col_road : source_color = vec3(0.40, 0.30, 0.205);
uniform vec3 col_veg : source_color = vec3(0.36, 0.36, 0.17);
uniform vec3 col_deep : source_color = vec3(0.30, 0.20, 0.13);
uniform float snow = 0.0;
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
global uniform float map_half;
global uniform float fog_on;
varying vec3 wp;
varying vec3 wn;

float h(ivec2 g) { return texelFetch(height_tex, clamp(g, ivec2(0), textureSize(height_tex, 0) - 1), 0).r; }

void vertex() {
	ivec2 g = ivec2(round((VERTEX.xz + grid_half) / cell));
	VERTEX.y = h(g);
	NORMAL = normalize(vec3(h(g - ivec2(1, 0)) - h(g + ivec2(1, 0)), 2.0 * cell, h(g - ivec2(0, 1)) - h(g + ivec2(0, 1))));
	wp = VERTEX; wn = NORMAL;
}

float dh(vec2 p, vec4 m, float near, float rip) {
	float r = sin((p.x * 0.55 + p.y * 1.25) * 2.1 + rip * 13.0) * 0.5 + 0.5;
	float d = r * mix(0.10, 0.03, snow) * (1.0 - m.r) * (1.0 - m.g) * smoothstep(0.35, 0.6, rip);
	d += texture(noise_tex, p * 0.09).r * 0.55;
	if (near > 0.0) d += texture(noise_tex, p * 0.55).g * 0.07 * near;
	d += sin((p.x * 0.35 + p.y) * 4.2) * 0.07 * m.a;
	return d;
}

void fragment() {
	vec2 p = wp.xz;
	vec4 m = texture(splat, p / (2.0 * map_half) + 0.5);
	float inside = step(max(abs(p.x), abs(p.y)), map_half);
	m *= inside;
	float dist = length(VERTEX);
	float near = 1.0 - smoothstep(45.0, 150.0, dist);
	vec4 big = texture(noise_tex, p * 0.006);
	vec4 mid = texture(noise_tex, p * 0.045);
	vec4 fine = texture(noise_tex, p * 0.42);
	float e = 0.22;
	float rip = texture(noise_tex, p * vec2(0.012, 0.03)).r;
	float d0 = dh(p, m, near, rip);
	vec3 dn = vec3(d0 - dh(p + vec2(e, 0), m, near, rip), 0.0, d0 - dh(p + vec2(0, e), m, near, rip)) / e;
	vec3 n = normalize(normalize(wn) + dn * 0.85);
	vec3 c = mix(col_b, col_a, smoothstep(0.25, 0.75, big.r * 0.6 + mid.r * 0.4));
	c *= 0.86 + 0.28 * fine.g;
	c = mix(c, c * 0.80, smoothstep(0.62, 0.8, mid.a) * 0.6);
	float pebble = near > 0.0 ? smoothstep(0.70, 0.76, texture(noise_tex, p * 0.8).a) * near : 0.0;
	c = mix(c, col_b * (0.7 + 0.8 * fine.r), pebble * 0.55 * (1.0 - snow * 0.6));
	c = mix(c, col_veg * (0.7 + 0.6 * fine.r), m.b * smoothstep(0.30, 0.62, fine.r * 0.5 + mid.r * 0.5));
	c = mix(c, col_road * (0.8 + 0.4 * fine.r), clamp(m.r, 0.0, 1.0) * 0.85);
	c = mix(c, col_deep * (0.7 + 0.6 * fine.g), smoothstep(0.03, 0.35, 1.0 - normalize(wn).y) * 0.65);
	c = mix(c, vec3(0.050, 0.040, 0.032) * (0.7 + 0.8 * fine.r), clamp(m.g * 1.15 - 0.2 * mid.r, 0.0, 0.94));
	float wet = smoothstep(-0.55, -1.0, wp.y);
	c *= mix(1.0, 0.55, wet);
	float vis = mix(1.0, texture(fog_tex, p / (2.0 * map_half) + 0.5).r, fog_on);
	c *= mix(0.42, 1.0, vis);
	c *= mix(0.55, 1.0, smoothstep(26.0, 0.0, max(abs(p.x), abs(p.y)) - map_half));
	ALBEDO = c;
	ROUGHNESS = mix(0.95, 0.4, wet) - snow * 0.25 * (1.0 - m.r) * (1.0 - m.g);
	SPECULAR = 0.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
