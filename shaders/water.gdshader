shader_type spatial;
render_mode specular_schlick_ggx;
#include "lights.gdshaderinc"
#include "view.gdshaderinc"
global uniform sampler2D height_tex : filter_nearest, repeat_disable;
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
global uniform float map_half;
global uniform float fog_on;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec4 shallow : source_color = vec4(0.17, 0.38, 0.35, 1.0);
uniform vec4 deep : source_color = vec4(0.035, 0.155, 0.19, 1.0);
uniform float ice = 0.0;
uniform float grid_half = 200.0;
varying vec3 wp;
float hh(vec2 p) {
	vec2 g = (p + grid_half) / 1.6; ivec2 i = ivec2(floor(g)); vec2 f = fract(g);
	return mix(mix(texelFetch(height_tex, i, 0).r, texelFetch(height_tex, i + ivec2(1, 0), 0).r, f.x), mix(texelFetch(height_tex, i + ivec2(0, 1), 0).r, texelFetch(height_tex, i + ivec2(1, 1), 0).r, f.x), f.y);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz; float t = TIME * (1.0 - ice);
	float depth = wp.y - hh(p);
	if (depth < -0.05) discard;
	vec2 u1 = p * 0.045 + vec2(t * 0.012, t * 0.008); vec2 u2 = p * 0.13 - vec2(t * 0.022, t * 0.006); float e = 0.012;
	float a = texture(noise_tex, u1).r; float b = texture(noise_tex, u2).g;
	vec2 g = vec2(texture(noise_tex, u1 + vec2(e, 0.0)).r - a, texture(noise_tex, u1 + vec2(0.0, e)).r - a) * 5.0 + vec2(texture(noise_tex, u2 + vec2(e, 0.0)).g - b, texture(noise_tex, u2 + vec2(0.0, e)).g - b) * 0.9;
	g /= 1.0 + length(g) * 2.6;                              // no wave leans so far that it mirrors the land
	float d = clamp(depth / 2.6, 0.0, 1.0);
	vec3 c = mix(shallow.rgb, deep.rgb, sqrt(d));
	float foam = smoothstep(0.55, 0.75, b + (1.0 - smoothstep(0.0, 0.45, depth + sin(t * 0.9 + a * 9.0) * 0.12)) * 0.55) * (1.0 - smoothstep(0.1, 0.6, depth));
	foam = max(foam, smoothstep(0.74, 0.86, b) * smoothstep(0.60, 0.74, a) * d * 0.3);      // small white crests on open water
	float crack = smoothstep(0.045, 0.012, texture(noise_tex, p * 0.028).b) + 0.6 * smoothstep(0.03, 0.01, texture(noise_tex, p * 0.09).b);
	vec3 icec = mix(vec3(0.42, 0.55, 0.63), vec3(0.78, 0.84, 0.90), smoothstep(0.42, 0.62, a)) * (0.92 + 0.2 * b) + crack * 0.16;
	c = mix(mix(c, vec3(0.80, 0.84, 0.84), foam * 0.75), icec, ice);
	c *= mix(0.62, 1.0, mix(1.0, texture(fog_tex, p / (2.0 * map_half) + 0.5).r, fog_on));
	vec3 n = normalize(vec3(-g.x * (1.0 - ice * 0.8), 1.0, -g.y * (1.0 - ice * 0.8)));
	if (view_on > 0.5) c = view_tint(c, p / (2.0 * map_half) + 0.5);
	ALBEDO = c; ALPHA = mix(clamp(0.35 + d * 1.6 + foam * 0.6, 0.0, 0.96) * smoothstep(-0.05, 0.1, depth), 0.97, ice);
	ROUGHNESS = mix(0.07, 0.22 + 0.4 * smoothstep(0.45, 0.6, a), ice); SPECULAR = 0.65;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	if (light_rect.w > 0.01) {                               // lamps shimmer on the surface
		vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); vec3 off = reflect(-v, n);
		EMISSION = lamp_light(wp + vec3(off.x, 0.0, off.z) * 5.0, 0.0, vec3(0.0, 1.0, 0.0)) * (0.10 + 0.55 * pow(1.0 - max(dot(n, v), 0.0), 3.0) + 0.25 * smoothstep(0.55, 0.7, b)) + c * lamp_light(wp, 0.0, vec3(0.0, 1.0, 0.0)) * 0.6;
	}
}
