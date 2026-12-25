shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
#include "lights.gdshaderinc"
#include "view.gdshaderinc"
global uniform sampler2D height_tex : filter_nearest, repeat_disable;
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
global uniform float map_half;
global uniform float fog_on;
global uniform vec4 cam_at;                            // x, z on the ground, distance
uniform sampler2D splat : filter_linear, repeat_disable;
#include "meadow.gdshaderinc"
global uniform sampler2D dig_tex : filter_linear, repeat_disable;
uniform sampler2D track_tex : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D splat2 : filter_linear, repeat_disable;
uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float size = 60.0;
uniform float grid_half = 200.0;
uniform vec4 c1 : source_color;
uniform vec4 c2 : source_color;
uniform float amount = 1.0;
uniform float amount_f = 1.0;                          // the same for fields
uniform float green = 0.0;
uniform float stone = 0.0;
uniform vec4 press[12];                                // what lies or blows on the grass: x, z, radius, 1 = weight, 2 = wind of a rotor
uniform int press_n = 0;
uniform vec4 shock[3];                                 // shock waves: x, z, age, strength
uniform vec3 ground_a; uniform vec3 ground_b; uniform float snow = 0.0;      // average colours of the two ground photos of this map
varying float up;
varying vec3 col;
varying vec3 wpos;
varying vec3 nn;
float hh(vec2 p) {
	vec2 g = (p + grid_half) / 1.6; ivec2 i = ivec2(floor(g)); vec2 f = fract(g);
	float a = texelFetch(height_tex, i, 0).r; float b = texelFetch(height_tex, i + ivec2(1, 0), 0).r; float c = texelFetch(height_tex, i + ivec2(0, 1), 0).r; float d = texelFetch(height_tex, i + ivec2(1, 1), 0).r;
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
void vertex() {
	vec2 o = MODEL_MATRIX[3].xz; vec2 at = cam_at.xy;
	vec2 p = at + mod(o - at + size, 2.0 * size) - size;    // the field wraps round, so it follows the camera without moving
	vec4 r = INSTANCE_CUSTOM; vec2 uv = p / (2.0 * map_half) + 0.5;
	vec4 m = textureLod(splat, uv, 0.0); vec4 m2 = textureLod(splat2, uv, 0.0); vec4 mid = textureLod(noise_tex, p * 0.047, 0.0); vec4 big = textureLod(noise_tex, p * 0.006, 0.0); float n = mid.r;
	float sown = stone < 0.5 && m.a > 0.34 && m.a < 0.70 ? 1.0 : 0.0;       // crops stand in rows, ploughed earth is bare
	if (sown > 0.5) { float ph = row_phase(p) - 1.5708; p += ROW_X * (round(ph / 6.28318) * 6.28318 - ph) / (ROWS * 1.0595) + (r.xy - 0.5) * 0.16; }
	float brush = 0.0; float bare = 0.0; if (snow > 0.5 && stone < 0.5) { brush = smoothstep(0.575, 0.64, textureLod(noise_tex, p * 0.017 + 0.13, 0.0).a * 0.75 + mid.g * 0.25); bare = thaw(big, mid, textureLod(noise_tex, p * 0.19, 0.0).g, 0.0); }
	float y = hh(p); float dens = clamp(m.b * 1.3 + (n - 0.5) * 0.8, 0.0, 1.0) * amount * (1.0 - m.r * 1.3) * (1.0 - m.g * 1.6) * (1.0 - m2.r * 1.6) * (1.0 - m2.g);
	if (green > 0.5) dens = max(dens, clamp(0.74 + (n - 0.5) * 0.9, 0.0, 1.0) * amount * (1.0 - smoothstep(0.10, 0.5, m.r)) * (1.0 - m.g * 1.6) * (1.0 - smoothstep(0.02, 0.3, m2.r)) * (1.0 - m2.g));      // a meadow is grass nearly everywhere
	if (snow > 0.5 && stone < 0.5) dens = max(dens, max(brush * 0.80, bare * 0.20) * (1.0 - smoothstep(0.10, 0.5, m.r)) * (1.0 - m.g * 1.6) * (1.0 - smoothstep(0.02, 0.3, m2.r)) * (1.0 - m2.g));       // reeds and brush in thick clumps, a little grass where the snow is thin
	if (m.a > 0.2 && stone < 0.5) dens = mix(0.02, mix(0.92, 0.45, snow), sown) * (1.0 - m.r) * (1.0 - m.g * 1.6) * amount_f;
	dens *= 1.0 - smoothstep(0.3, 0.6, m2.a) * smoothstep(3.2, 3.4, m2.b * 8.0) * smoothstep(5.3, 5.0, m2.b * 8.0); dens = max(dens, 0.0);
	if (stone < 0.5) dens *= 1.0 - 0.95 * smoothstep(0.12, 0.45, textureLod(track_tex, uv, 0.0).r);       // wheels press it down for good
	if (stone > 0.5) dens = amount * (0.25 + 1.3 * smoothstep(0.42, 0.7, n)) * (1.0 - 0.55 * m.r) * (1.0 - m2.r * 0.8);
	float wall = textureLod(dig_tex, uv, 0.0).r * 4.0 - 1.0; dens *= mix(smoothstep(1.1, 2.3, wall), smoothstep(0.6, 1.3, wall), stone);        // bare earth beside a trench
	float edge = 1.0 - smoothstep(size * 0.72, size * 0.98, length(p - at));
	float s = step(r.x, dens) * edge * mix(0.65 + 0.7 * r.y, 0.25 + 1.5 * r.y * r.y * r.y, stone) * mix(0.72, 0.82, green) * mix(1.0, smoothstep(190.0, 95.0, cam_at.z), 1.0 - stone * 0.5);
	if (y < -0.5 || max(abs(p.x), abs(p.y)) > map_half + 20.0) s = 0.0;
	if (s > 0.0) {                                        // most tufts are not there: nothing more is worked out for them
	vec2 UV0 = UV; float VERTEX_UP = VERTEX.y / 0.5; float an = r.z * 6.283; float c = cos(an); float q = sin(an); vec3 v = VERTEX * s;
	v.xz = vec2(c * v.x - q * v.z, q * v.x + c * v.z);
	float sway = VERTEX.y * VERTEX.y * 0.16 * s * (1.0 - stone); v.x += sin(TIME * 1.7 + p.x * 0.35 + p.y * 0.2) * sway; v.z += cos(TIME * 1.3 + p.y * 0.3) * sway;
	NORMAL = normalize(vec3(0.0, 1.0, 0.0) + vec3(c, 0.0, q) * 0.18);
	if (stone < 0.5) {
		vec2 lean = vec2(0.0); float flat_ = 1.0; float up2 = VERTEX_UP * 1.7;
		for (int i = 0; i < press_n; i++) {
			vec4 b = press[i]; vec2 d = p - b.xy; float l = length(d) + 0.01; if (l > b.z) continue; float k = 1.0 - l / b.z;
			if (b.w < 1.5) { flat_ = min(flat_, 1.0 - 0.72 * smoothstep(0.0, 0.35, k)); lean += d / l * smoothstep(0.0, 0.4, k) * 0.35; }
			else { float wv = 0.65 + 0.35 * sin(l * 1.7 - TIME * 19.0 + n * 9.0); lean += d / l * sqrt(k) * wv * 0.55; flat_ = min(flat_, 1.0 - 0.45 * k); }
		}
		for (int i = 0; i < 3; i++) { vec4 b = shock[i]; if (b.w <= 0.0) continue; vec2 d = p - b.xy; float l = length(d) + 0.01; float ring = b.z * 46.0; lean += d / l * b.w * exp(-abs(l - ring) * 0.16) * exp(-b.z * 2.6) * 0.9; }
		v.y *= flat_; v.xz += lean * up2 * s;
	}
	if (stone < 0.5) { float tall = smoothstep(0.50, 0.68, textureLod(noise_tex, p * 0.012 + 0.31, 0.0).r); if (sown > 0.5) tall = 0.35; if (snow > 0.5) tall = brush * (1.0 - sown); v.y *= 0.72 + 0.75 * tall; UV = vec2((step(r.w, 0.25 + 0.6 * tall) * 0.25) + 0.003 + UV.x * 0.244, 0.503 + UV.y * 0.494); if (snow > 0.5 && r.y > 0.62 && sown < 0.5) UV = vec2(UV0.x * 0.244 + 0.753, 0.003 + UV0.y * 0.494); }       // some of the winter brush is bare twigs
	col = mix(c1.rgb, c2.rgb, clamp(r.w * 0.7 + (n - 0.5) * 1.4 + 0.15, 0.0, 1.0)) * mix(0.85, 0.8 + 0.4 * r.w, stone); nn = mix(vec3(0.0, 1.0, 0.0), vec3(c * NORMAL.x - q * NORMAL.z, NORMAL.y, q * NORMAL.x + c * NORMAL.z), stone);
	up = 1.0;
	if (stone < 0.5) {                          // take the colour of the ground below, so a tuft grows out of it and does not lie on it
		float veg = clamp(m.b * 1.25 + (mid.r - 0.5) * 0.7, 0.0, 1.0);
		float k = smoothstep(0.15, 0.85, mix(smoothstep(0.30, 0.66, big.r * 0.55 + mid.r * 0.45), smoothstep(0.25, 0.60, veg), green));
		vec3 g = mix(ground_b, ground_a, k) * (0.80 + 0.64 * big.g * mid.r); float lu = dot(g, vec3(0.3, 0.59, 0.11)); vec3 dry = mix(vec3(1.13, 0.985, 0.79), vec3(1.07, 1.0, 0.86), big.g); g = mix(lu * dry, g, mix(0.30, 0.85, max(green, snow)));
		col = mix(g * mix(0.92, 1.18, r.w), col * (0.35 + 0.65 * lu / max(dot(col, vec3(0.3, 0.59, 0.11)), 0.02)), mix(0.24, 0.38, green)) * mix(1.22, 1.0, max(green, snow));
		if (green < 0.5) { float st = smoothstep(0.55, 0.9, m.b); col = snow > 0.5 ? mix(vec3(0.17, 0.135, 0.085), vec3(0.30, 0.25, 0.17), r.w) : mix(mix(vec3(0.30, 0.205, 0.075), vec3(0.42, 0.31, 0.13), r.w), col, st); if (snow > 0.5) col = mix(col * 0.9, mix(vec3(0.150, 0.118, 0.080), vec3(0.330, 0.268, 0.178), r.w), brush); v.xz *= mix(mix(0.55, 1.0, st), 0.62 + 0.62 * brush, snow); v.y *= mix(1.0, 0.62 + 0.46 * brush, snow); }      // thin dry stalks in sand and snow
		if (green > 0.5) col = mix(meadow(p, big, mid, m.b), col, 0.10) * mix(1.0, 1.42, r.w);
		if (sown > 0.5) col = crop * mix(0.80, 1.45, r.w) * (0.75 + 0.5 * n);
		up = clamp(VERTEX_UP, 0.0, 1.0);
	}
	wpos = vec3(p.x, y, p.y) + v; VERTEX = wpos - MODEL_MATRIX[3].xyz;       // the tufts are only moved, never turned: no need for the inverse
	} else VERTEX = vec3(0.0, -400.0, 0.0);
}
void fragment() {
	vec3 c = col;
	if (stone < 0.5) { vec4 t = texture(tex, UV, -1.0); vec2 px = fwidth(UV) * vec2(1024.0, 512.0);       // sharper than usual, or a tuft seen from above melts into a flat disc
	 ALPHA = t.a * (1.0 + 0.16 * max(0.0, log2(max(px.x, px.y)))); ALPHA_SCISSOR_THRESHOLD = 0.40; c *= (0.72 + 1.0 * t.r) * mix(mix(0.74, 0.42, snow), 1.12, up); BACKLIGHT = c * 0.35; }
	c *= mix(0.62, 1.0, mix(1.0, texture(fog_tex, wpos.xz / (2.0 * map_half) + 0.5).r, fog_on));
	if (view_on > 0.5) c = view_tint(c, wpos.xz / (2.0 * map_half) + 0.5);
	ALBEDO = c; ROUGHNESS = 0.95; NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
	if (light_rect.w > 0.01) EMISSION = c * (lamp_light(wpos, 0.0, vec3(0.0, 1.0, 0.0)) + view_on * light_rect.w * 0.16);
}
