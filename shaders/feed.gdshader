shader_type canvas_item;
// Analogue drone picture: washed out, noisy, tears and rolls as the signal fades.
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform float signal = 1.0;
uniform float dead = 0.0;
float r(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = SCREEN_UV;
	float bad = 1.0 - signal;
	float line = floor(uv.y * 360.0);
	float t = floor(TIME * 30.0);
	vec2 d = uv - 0.5;
	uv = 0.5 + d * (0.88 + 0.28 * dot(d, d));
	uv.x += (r(vec2(line, t)) - 0.5) * (0.003 + 0.09 * bad * bad * step(0.75 - 0.4 * bad, r(vec2(floor(line / 7.0), t))));
	vec3 c = texture(screen, clamp(uv, 0.001, 0.999)).rgb;
	float g = dot(c, vec3(0.3, 0.6, 0.1));
	c = mix(vec3(g), c, 0.12) * vec3(0.90, 1.0, 0.92);
	c = pow(c, vec3(0.8)) * 0.95 + 0.07;
	float nz = r(vec2(floor(UV.x * 480.0), line) + t * 0.37);
	c = mix(c, vec3(nz), 0.07 + 0.45 * bad * bad);
	c *= 0.90 + 0.10 * sin(UV.y * 1080.0 * 1.57);
	float roll = step(UV.y, dead * 1.15);
	vec3 st = vec3(r(vec2(floor(UV.x * 300.0), line) + t), r(vec2(floor(UV.x * 300.0), line) + t + 9.0), r(vec2(floor(UV.x * 300.0), line) + t + 5.0));
	c = mix(c, mix(vec3(st.x), st, 0.35), max(roll, 0.0) * step(0.001, dead));
	c *= 1.0 - smoothstep(0.35, 0.85, length(d * vec2(1.1, 1.0)));
	COLOR = vec4(c, 1.0);
}
