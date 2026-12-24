shader_type canvas_item;
// Cheap analogue camera on a drone: wide lens, smeared colour, blown sky, grain; tears and rolls as the signal fades.
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform float signal = 1.0;
uniform float dead = 0.0;
float r(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = SCREEN_UV;
	float bad = 1.0 - signal;
	float line = floor(uv.y * 480.0);
	float t = floor(TIME * 30.0);
	vec2 d = uv - 0.5;
	uv = 0.5 + d * (0.84 + 0.42 * dot(d, d));
	float tear = step(0.86 - 0.5 * bad, r(vec2(floor(line / 9.0), t)));
	uv.x += (r(vec2(line, t)) - 0.5) * (0.0012 + 0.10 * bad * bad * tear);
	uv.x += 0.02 * bad * sin(uv.y * 9.0 + TIME * 7.0) * bad;
	uv = clamp(uv, 0.001, 0.999);
	float px = 1.0 / 900.0;
	vec3 c = texture(screen, uv).rgb;
	vec3 l1 = texture(screen, uv + vec2(px * 2.0, 0.0)).rgb; vec3 l2 = texture(screen, uv - vec2(px * 2.0, 0.0)).rgb;
	vec3 w = vec3(0.3, 0.59, 0.11);
	float y = dot(c, w); y += (y - 0.5 * dot(l1 + l2, w)) * 0.9;                         // over-sharpened edges
	vec3 far = (texture(screen, uv + vec2(px * 7.0, 0.0)).rgb + texture(screen, uv + vec2(px * 3.0, 0.0)).rgb + c + l2) * 0.25;
	vec3 chroma = far - dot(far, w);                                                      // colour lags behind brightness
	float keep = mix(0.72, 0.12, smoothstep(0.15, 0.75, bad));
	y = clamp((y - 0.02) * 1.12, 0.0, 1.2); y = y / (1.0 + max(0.0, y - 0.72) * 0.8) + 0.035;
	c = vec3(y) * vec3(0.97, 1.0, 1.02) + chroma * keep;
	float nz = r(vec2(floor(UV.x * 720.0), line) + t * 0.37) - 0.5;
	c += nz * (0.055 + 0.7 * bad * bad);
	c += vec3(0.05, -0.02, 0.06) * bad * sin(line * 0.35 + t);                            // colour banding
	c *= 0.955 + 0.045 * sin(UV.y * 1080.0 * 1.57);
	float bar = fract(UV.y - TIME * 0.11); c *= 1.0 + 0.05 * smoothstep(0.0, 0.06, bar) * smoothstep(0.16, 0.06, bar);
	float roll = step(UV.y, dead * 1.15);
	vec3 st = vec3(r(vec2(floor(UV.x * 300.0), line) + t), r(vec2(floor(UV.x * 300.0), line) + t + 9.0), r(vec2(floor(UV.x * 300.0), line) + t + 5.0));
	c = mix(c, mix(vec3(st.x), st, 0.35), roll * step(0.001, dead));
	c *= 1.0 - 0.75 * smoothstep(0.42, 0.88, length(d * vec2(1.1, 1.0)));
	COLOR = vec4(c, 1.0);
}
