// Vision view: blue ground is seen, green ground can also be shot at, the rest goes grey.
global uniform sampler2D view_tex : filter_linear, repeat_disable;
global uniform float view_on;
vec3 view_tint(vec3 c, vec2 uv) {
	vec2 v = smoothstep(vec2(0.35), vec2(0.65), texture(view_tex, uv).rg); float g = dot(c, vec3(0.3, 0.59, 0.11));
	vec3 seen = mix(vec3(0.10, 0.34, 0.75), vec3(0.16, 0.62, 0.20), v.g) * (0.30 + g * 0.95);
	return mix(vec3(g) * 0.42, mix(c, seen, 0.62), v.r);
}
