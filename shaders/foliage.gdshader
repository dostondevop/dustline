shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Trees and bushes: cards with painted leaves. COLOR.a = 0 marks bark. Normals are those of the whole crown, so it looks soft and round.
#include "lights.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform float snow = 0.0;
uniform vec4 shock[3];                                 // shock waves: x, z, age, strength
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
global uniform float map_half;
global uniform float fog_on;
varying vec3 wp;
varying vec3 vn;
varying float base_y;
void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz; float hgt = max(0.0, VERTEX.y - 0.8); float g = sin(TIME * 0.9 + at.x * 0.07 + at.z * 0.05) * 0.5 + 0.5;
	VERTEX.xz += vec2(sin(TIME * 1.1 + at.x), cos(TIME * 0.9 + at.z)) * hgt * hgt * 0.0011 * (0.5 + g);
	if (COLOR.a > 0.5) VERTEX += vec3(sin(TIME * 2.3 + VERTEX.y * 1.7 + at.z), sin(TIME * 2.9 + VERTEX.x * 2.1), cos(TIME * 2.1 + VERTEX.z * 1.9 + at.x)) * 0.028 * (0.4 + g);
	for (int i = 0; i < 3; i++) { vec4 b = shock[i]; if (b.w <= 0.0) continue; vec2 d = at.xz - b.xy; float l = length(d) + 0.5; float late = max(b.z - l / 46.0, 0.0); VERTEX.xz += (d / l * b.w * hgt * 0.16 * exp(-l * 0.045) * exp(-late * 2.4) * sin(late * 9.0)) * mat2(normalize(MODEL_MATRIX[0].xz), normalize(MODEL_MATRIX[2].xz)); }      // a blast makes the crown swing
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vn = normalize(mat3(MODEL_MATRIX) * NORMAL); base_y = at.y;
}
void fragment() {
	vec3 c = COLOR.rgb; float al = 1.0; float up = vn.y;
	if (COLOR.a > 0.5) {
		vec4 t = texture(tex, UV); vec2 px = fwidth(UV) * vec2(2048.0, 1024.0); al = t.a * (1.0 + 0.28 * max(0.0, log2(max(px.x, px.y))));      // far away the leaves must not thin out
		c *= 0.30 + t.r * 1.75;
	} else { vec4 n = texture(noise_tex, vec2(atan(vn.x, vn.z) * 0.5, wp.y * 0.18)); c *= 0.55 + 0.9 * n.g * (0.6 + 0.8 * n.b); }
	c = mix(c, vec3(0.66, 0.70, 0.77), snow * smoothstep(0.25, 0.75, up) * (COLOR.a > 0.5 ? 0.62 : 0.5));
	float vis = mix(1.0, texture(fog_tex, wp.xz / (2.0 * map_half) + 0.5).r, fog_on); c = mix(mix(vec3(dot(c, vec3(0.33))), c, 0.6) * 0.62, c, vis);
	ALBEDO = c; ROUGHNESS = 0.82; SPECULAR = 0.22; ALPHA = al; ALPHA_SCISSOR_THRESHOLD = 0.42;
	BACKLIGHT = c * 0.8 * step(0.5, COLOR.a); if (!FRONT_FACING) c *= 1.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(vn, 0.0)).xyz);
	if (vn.y < 0.0) NORMAL = normalize((VIEW_MATRIX * vec4(vn.x, vn.y * 0.25, vn.z, 0.0)).xyz);      // under the crown light comes through the leaves
	if (light_rect.w > 0.01) EMISSION = c * lamp_light(wp, wp.y - base_y, vn) * mix(0.3, 1.0, vis);
}
