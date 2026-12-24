shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec3 shallow : source_color = vec3(0.13, 0.36, 0.33);
uniform vec3 deep : source_color = vec3(0.02, 0.13, 0.16);
uniform float ice = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz;
	float t = TIME * (1.0 - ice);
	float a = texture(noise_tex, p * 0.05 + vec2(t * 0.012, t * 0.007)).r;
	float b = texture(noise_tex, p * 0.13 - vec2(t * 0.02, 0.0)).g;
	float a2 = texture(noise_tex, p * 0.05 + vec2(t * 0.012 + 0.012, t * 0.007)).r;
	float a3 = texture(noise_tex, p * 0.05 + vec2(t * 0.012, t * 0.007 + 0.012)).r;
	float edge = clamp(1.0 - abs(UV.x * 2.0 - 1.0), 0.0, 1.0);
	vec3 c = mix(shallow, deep, smoothstep(0.1, 0.75, edge) * 0.85);
	c = mix(c, vec3(0.75, 0.83, 0.90) * (0.8 + 0.3 * a), ice);
	float foam = smoothstep(0.62, 0.8, b + (1.0 - edge) * 0.35) * (1.0 - smoothstep(0.0, 0.35, edge));
	ALBEDO = mix(c, vec3(0.85), foam * 0.5) * (0.85 + 0.3 * a);
	ALPHA = mix(0.70 + 0.22 * edge, 0.96, ice);
	ROUGHNESS = mix(0.08, 0.3, ice); SPECULAR = 0.6;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3((a - a2) * 4.0 + (b - 0.5) * 0.25, 1.0, (a - a3) * 4.0)), 0.0)).xyz);
}
