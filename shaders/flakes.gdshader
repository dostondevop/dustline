shader_type canvas_item;
// Falling snow for the menu: seven sheets of flakes, near ones large, soft and quick.
uniform vec2 size = vec2(1920.0, 1080.0);
vec2 h2(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.xx + p.yx) * p.xy * vec2(1.7, 2.3) * 41.7); }
void fragment() {
	float a = 0.0; vec2 uv = UV * size / size.y;
	for (int i = 0; i < 7; i++) {
		float d = float(i) / 6.0; float n = mix(5.0, 34.0, d); float v = mix(0.16, 0.035, d);
		vec2 q = uv + vec2(sin(TIME * 0.35 + float(i) * 1.7) * 0.015 - TIME * v * 0.35, -TIME * v); q *= n;
		vec2 c = floor(q); vec2 r = h2(c + float(i) * 37.0);
		vec2 p = 0.5 + (r - 0.5) * 0.6 + vec2(sin(TIME * (0.6 + r.x) + r.y * 6.28) * 0.12, 0.0);
		float s = mix(0.035, 0.11, r.y); float soft = mix(0.9, 0.35, d);
		a += smoothstep(s, s * (1.0 - soft), length(q - c - p)) * mix(0.42, 0.75, d) * step(0.35, r.x);
	}
	COLOR = vec4(0.95, 0.97, 1.0, clamp(a, 0.0, 0.85));
}
