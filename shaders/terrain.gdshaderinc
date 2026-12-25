render_mode diffuse_burley, specular_schlick_ggx;
#include "lights.gdshaderinc"
#include "view.gdshaderinc"
global uniform sampler2D height_tex : filter_nearest, repeat_disable;
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
global uniform float map_half;
global uniform float fog_on;
global uniform float gfx;                              // 0 low .. 3 ultra
global uniform sampler2D dig_tex : filter_linear, repeat_disable;   // distance to the nearest trench wall
uniform sampler2D splat : filter_linear, repeat_disable;          // r track/dirt, g scorch, b vegetation, a field rows
uniform sampler2D splat2 : filter_linear_mipmap, repeat_disable;  // r asphalt, g beach, b distance to the middle of the road / 8 m, a paved town
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform sampler2DArray tex_a : source_color, repeat_enable, filter_linear_mipmap_anisotropic;   // photo colour + roughness
uniform sampler2DArray tex_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform float grid_half = 200.0;
uniform vec4 lay = vec4(0.0, 2.0, 5.0, 3.0);
uniform vec4 col_a = vec4(1.0);
uniform vec4 col_b = vec4(1.0);
uniform vec4 col_v = vec4(1.0);
uniform float green = 0.0;
uniform float snow = 0.0;
#include "meadow.gdshaderinc"
uniform float wet = 0.0;
uniform sampler2D track_tex : filter_linear, repeat_disable, hint_default_black;   // ruts and footprints: r pressed down, g pushed up
uniform float track_px = 0.00025;
uniform vec4 earth : source_color = vec4(0.23, 0.18, 0.12, 1.0);
varying vec3 wp;
varying vec3 wn;
float h(ivec2 g) { return texelFetch(height_tex, clamp(g, ivec2(0), textureSize(height_tex, 0) - 1), 0).r; }
void vertex() {
	ivec2 g = ivec2(round((VERTEX.xz + grid_half) / 1.6));
	VERTEX.y = h(g);
	NORMAL = normalize(vec3(h(g - ivec2(1, 0)) - h(g + ivec2(1, 0)), 3.2, h(g - ivec2(0, 1)) - h(g + ivec2(0, 1))));
	wp = VERTEX; wn = NORMAL;
}
void fragment() {
	vec2 p = wp.xz; vec3 gn = normalize(wn);
	float inside = step(max(abs(p.x), abs(p.y)), map_half);
#ifdef DUG
	float wall = inside > 0.5 ? texture(dig_tex, p / (2.0 * map_half) + 0.5).r * 4.0 - 1.0 : 3.0;
	if (wall < 0.32) discard;
#endif
	vec4 m = texture(splat, p / (2.0 * map_half) + 0.5) * inside;
	vec4 m2 = texture(splat2, p / (2.0 * map_half) + 0.5) * inside;
	float near = 1.0 - smoothstep(60.0, 190.0, length(VERTEX));
	vec4 big = texture(noise_tex, p * 0.006); vec4 mid = texture(noise_tex, p * 0.047);
	vec2 dx = dFdx(p); vec2 dy = dFdy(p);
	float s = 0.17;                                      // one photo covers about 6 m
	float veg = clamp(m.b * 1.25 + (mid.r - 0.5) * 0.7, 0.0, 1.0);
	float k = green > 0.5 ? 1.0 : smoothstep(0.30, 0.66, big.r * 0.55 + mid.r * 0.45);       // a meadow needs only one photo, its colour comes from meadow()
	vec4 a = vec4(0.0); vec4 b = vec4(0.0); bool ra = k > 0.06; bool rb = k < 0.94;      // where only one photo shows, only one is read
	float cr = mix(1.0, 0.55, green);                    // a meadow keeps its blades from high above
	if (ra) { a = textureGrad(tex_a, vec3(p * s, lay.x), dx * s * cr, dy * s * cr); a.rgb *= col_a.rgb; }
	if (rb) { b = textureGrad(tex_a, vec3(p.yx * s * 0.83 + 0.37, lay.y), dx.yx * s * 0.83, dy.yx * s * 0.83); b.rgb *= col_b.rgb; }
	k = !ra ? 0.0 : (!rb ? 1.0 : smoothstep(0.15, 0.85, k + (dot(a.rgb, vec3(0.33)) - dot(b.rgb, vec3(0.33))) * 0.6));
	vec4 c = mix(b, a, k); float layer = k > 0.5 ? lay.x : lay.y;
	if (green > 0.5) { float l0 = dot(c.rgb, vec3(0.33)); c.rgb = mix(c.rgb, meadow(p, big, mid, m.b) * clamp(0.22 + l0 * 3.3, 0.35, 1.7), 0.92); }
	if (near > 0.01) { vec4 det = textureGrad(tex_a, vec3(p.yx * s * 3.3, 10.0), dx.yx * s * 3.3, dy.yx * s * 3.3); float l3 = dot(det.rgb, vec3(0.33)); c.rgb *= mix(1.0, clamp(0.62 + l3 * 1.5, 0.6, 1.35), 0.75 * near * (1.0 - snow * 0.6)); }   // gravel close up
	c.rgb *= 0.80 + 0.40 * big.g * mid.r * 1.6;            // large light and dark patches hide the repeat
	float w = m.b * (1.0 - green) * smoothstep(0.32, 0.6, mid.r * 0.6 + big.a * 0.4) * (1.0 - snow * 0.6);
	if (w > 0.02) { vec4 v = textureGrad(tex_a, vec3(p * s, lay.z), dx * s, dy * s); v.rgb *= col_v.rgb; c = mix(c, v, w); if (w > 0.5) layer = lay.z; }
	vec3 turf = c.rgb;
	w = smoothstep(0.12, 0.62, m.r + (mid.g - 0.5) * 0.25);
	if (w > 0.02) { vec4 v = textureGrad(tex_a, vec3(p * s, lay.w), dx * s, dy * s); v.rgb *= green > 0.5 ? vec3(0.60, 0.53, 0.45) : mix(vec3(0.98, 0.92, 0.84), vec3(0.80, 0.82, 0.86), snow); c = mix(c, v, w * 0.88); if (w > 0.5) layer = lay.w; }
	float rd = m2.b * 8.0 + (mid.g - 0.5) * 0.30; float dirt = (1.0 - smoothstep(3.0, 4.2, rd)) * (1.0 - m2.r) * inside;
	if (dirt > 0.02) {                                    // earth track: two ruts, a strip of weeds between them, a crumbly edge
		float rut = smoothstep(0.42, 0.10, abs(rd - 0.95 + (mid.r - 0.5) * 0.35)) + 0.5 * smoothstep(0.30, 0.05, abs(rd - 1.9 + (big.a - 0.5) * 0.8)); c.rgb *= 1.0 - 0.30 * dirt * rut * (1.0 - 0.4 * snow); c.rgb *= 1.0 + 0.10 * dirt * smoothstep(0.5, 0.0, abs(rd - 2.7));
		float weeds = max(smoothstep(0.58, 0.30, rd) * smoothstep(0.24, 0.50, mid.r), smoothstep(1.9, 3.1, rd + (big.a - 0.5) * 1.6) * smoothstep(0.30, 0.55, mid.a)); c.rgb = mix(c.rgb, turf * 0.95, 0.88 * dirt * weeds); c.a = mix(c.a, 0.62, dirt * rut * 0.5 * (1.0 - weeds));
	}
	if (m2.g > 0.02) { vec4 v = textureGrad(tex_a, vec3(p * s, snow > 0.5 ? 7.0 : 18.0), dx * s, dy * s); c = mix(c, v, smoothstep(0.1, 0.8, m2.g + (mid.g - 0.5) * 0.4)); }
	w = smoothstep(0.35, 0.65, m2.r + (mid.a - 0.5) * 0.22);
	if (w > 0.02) { vec4 v = textureGrad(tex_a, vec3(p * 0.12, 12.0), dx * 0.12, dy * 0.12); v.rgb *= 0.66; float rl = m2.b * 8.0; v.rgb *= 1.0 - 0.16 * smoothstep(0.55, 0.10, abs(rl - 1.25)) + 0.10 * (big.g - 0.5);       // darker where wheels run
		v.rgb *= 1.0 - 0.38 * smoothstep(0.66, 0.68, big.a * 0.35 + mid.b * 0.65);      // patched places
		v = mix(v, c, smoothstep(0.66, 0.78, mid.r) * 0.45 + snow * 0.35 * mid.g + 0.35 * smoothstep(2.2, 3.2, rl) * mid.g);
		float worn = smoothstep(0.38, 0.58, mid.g * 0.6 + mid.b * 0.5); float line = smoothstep(0.13, 0.07, rl) + smoothstep(0.09, 0.04, abs(rl - 2.75)) * (1.0 - step(0.5, m2.a)); v.rgb = mix(v.rgb, vec3(0.50, 0.49, 0.45) * (0.7 + 0.5 * mid.a), line * worn * 0.62 * near * (1.0 - 0.6 * snow));
		c = mix(c, v, w); if (w > 0.5) layer = 12.0; }
	if (m2.a > 0.3) {                                     // towns: kerb and pavement of concrete slabs
		float rl = m2.b * 8.0; float walk = smoothstep(3.42, 3.50, rl) * smoothstep(5.15, 5.0, rl + (mid.r - 0.5) * 0.7) * smoothstep(0.3, 0.7, m2.a);
		if (walk > 0.01) { vec4 v = textureGrad(tex_a, vec3(p * 0.24, 16.0), dx * 0.24, dy * 0.24); vec2 sl = abs(fract(p / 1.25) - 0.5); float fw = max(length(dx), length(dy)); float jo = smoothstep(0.468 - fw, 0.492, max(sl.x, sl.y)) * near; float kerb = smoothstep(3.72, 3.66, rl); v.rgb *= mix(0.86, 1.30, kerb) * (1.0 - 0.45 * jo * (1.0 - kerb)) * (0.86 + 0.28 * mid.g); v.rgb = mix(v.rgb, c.rgb, 0.55 * smoothstep(0.55, 0.72, mid.r * 0.7 + mid.g * 0.3) + 0.5 * snow * mid.g); c = mix(c, v, walk); if (walk > 0.5) layer = 16.0; }
		c.rgb *= 1.0 - 0.35 * smoothstep(3.25, 3.42, rl) * smoothstep(3.52, 3.42, rl);
	}
	float steep = 1.0 - gn.y;
	w = smoothstep(0.11, 0.30, steep + (mid.g - 0.5) * 0.10);
	if (w > 0.02) {                                       // cliffs: project the rock photo from the side
		vec2 q = abs(gn.x) > abs(gn.z) ? wp.zy : wp.xy; vec4 v = texture(tex_a, vec3(q * 0.11, 9.0)); v.rgb *= mix(vec3(1.10, 1.0, 0.86), vec3(0.95, 0.94, 0.90), max(green, snow)); v.rgb *= 0.75 + 0.5 * big.r;
		c = mix(c, v, w * (1.0 - snow * smoothstep(0.8, 0.95, gn.y) * 0.8)); if (w > 0.5) layer = 9.0;
	}
	float sown = 0.0; float crest = 0.0; float comb = 0.0;
	if (m.a > 0.02) {                                     // fields: ploughed earth in ridges, or rows of a crop on bare soil
		float ph = row_phase(p) + (mid.r - 0.5) * 0.5; float am = 1.0 - smoothstep(1.3, 3.4, fwidth(ph)); float r1 = sin(ph); sown = smoothstep(0.22, 0.40, m.a + (mid.g - 0.5) * 0.25); float pl = smoothstep(0.66, 0.84, m.a + (mid.g - 0.5) * 0.12);
		vec4 v = textureGrad(tex_a, vec3(p * 0.30, 13.0), dx * 0.30, dy * 0.30); float vl = dot(v.rgb, vec3(0.33));
		vec3 soil = mix(vec3(0.118, 0.076, 0.045), vec3(0.165, 0.112, 0.068), big.b) * (0.42 + vl * 4.2) * (1.0 + am * (0.46 * r1 + 0.16 * near * sin(ph * 3.0 + mid.g * 2.5)));
		vec3 rows = mix(soil * 0.95, crop * (0.62 + 0.76 * mid.r) * (0.6 + vl * 3.0), mix(0.62, smoothstep(-0.55, 0.35, r1), am));
		c.rgb = mix(c.rgb, mix(rows, soil, pl) * mix(vec3(1.0), vec3(0.72, 0.80, 0.92), snow), sown); c.a = mix(c.a, 0.95, sown); crest = sown * mix(0.55, smoothstep(-0.35, 0.55, r1), am); comb = cos(ph) * -0.42 * am * sown;
	}
	float open = (1.0 - smoothstep(0.1, 0.5, max(m2.r, m2.a))) * (1.0 - smoothstep(0.02, 0.12, steep)) * (1.0 - m.b * 0.6 * (1.0 - snow));      // open ground: no road, no town, no cliff
	float lu = dot(c.rgb, vec3(0.3, 0.59, 0.11)); vec2 wave = vec2(0.0);
	if (green < 0.5 && snow < 0.5) {                      // golden sand with ripples of the wind
		c.rgb = mix(lu * mix(vec3(1.24, 0.965, 0.66), vec3(1.15, 0.985, 0.76), big.g), c.rgb, 0.22);
		float calm = open * (1.0 - 0.8 * smoothstep(0.1, 0.5, m.r)); c.rgb = mix(c.rgb, mix(vec3(0.42, 0.305, 0.180), vec3(0.50, 0.385, 0.245), smoothstep(0.3, 0.7, big.b * 0.6 + mid.g * 0.4)) * (0.82 + 0.9 * lu), 0.72 * calm);
		float ph = dot(p, vec2(5.1, 2.6)) + big.r * 46.0 + mid.b * 4.5; float am = calm * near * smoothstep(0.34, 0.58, big.a * 0.6 + mid.a * 0.4); float sn = sin(ph);
		c.rgb *= 1.0 + 0.055 * sn * am; wave = normalize(vec2(5.1, 2.6)) * cos(ph) * 0.17 * am + (vec2(big.g, big.b) - 0.5) * 0.55 * calm;
	} else if (snow > 0.5) {                              // snow with soft drifts, blown thin in places so that the ground shows through in flakes
		float fine = texture(noise_tex, p * 0.19).g; float bare = thaw(big, mid, fine, clamp(length(dx) * 0.35, 0.0, 0.09)) * open; float calm = open * (1.0 - smoothstep(0.15, 0.55, m.r)) * (1.0 - (0.30 + 0.62 * smoothstep(0.30, 0.62, mid.a * 0.6 + fine * 0.4)) * crest);
		vec3 soil = mix(vec3(0.150, 0.120, 0.086), vec3(0.245, 0.208, 0.160), fine) * (0.55 + 0.9 * mid.a); calm *= 1.0 - 0.86 * bare; c.rgb = mix(c.rgb, soil, bare * 0.85 * (1.0 - sown));
		c.rgb = mix(c.rgb, mix(vec3(0.66, 0.655, 0.655), vec3(0.76, 0.74, 0.71), smoothstep(0.3, 0.7, big.b * 0.7 + mid.g * 0.3)) * (0.86 + 0.13 * fine + 0.16 * lu), 0.95 * calm);
		wave = (vec2(big.g, big.b) - 0.5) * 0.5 * calm; c.a = mix(c.a, 0.78, calm);
	} else c.rgb = mix(lu * vec3(1.10, 0.99, 0.82), c.rgb, 0.85);
	vec2 tuv = p / (2.0 * map_half) + 0.5; vec3 tv = texture(track_tex, tuv).rgb * inside; vec2 tk = tv.rg * (1.0 - 0.85 * smoothstep(0.2, 0.6, m2.r)); vec2 dent = vec2(0.0);
	if (tk.r + tk.g > 0.01) {                             // ruts and footprints
		vec3 press = snow > 0.5 ? vec3(0.66, 0.71, 0.80) : (green > 0.5 ? vec3(0.62, 0.53, 0.42) : vec3(0.76, 0.66, 0.54));
		c.rgb *= mix(vec3(1.0), press, min(tk.r, 1.0)); c.rgb *= 1.0 + tk.g * (snow > 0.5 ? 0.16 : 0.10); if (green > 0.5) c.rgb = mix(c.rgb, vec3(0.115, 0.088, 0.055) * (0.6 + lu * 3.0), tk.r * 0.6);
		if (gfx > 0.5 && near > 0.0) { vec2 e = texture(track_tex, tuv + vec2(track_px, 0.0)).rg; vec2 f = texture(track_tex, tuv + vec2(0.0, track_px)).rg; float h0 = tk.g - tk.r; dent = vec2((e.g - e.r) - h0, (f.g - f.r) - h0) * -0.75 * near; }
	}
	if (tv.b > 0.02) { float bl = smoothstep(0.10, 0.62, tv.b * (0.45 + 1.1 * texture(noise_tex, p * 0.43).g)); c.rgb = mix(c.rgb, (snow > 0.5 ? vec3(0.20, 0.018, 0.016) : vec3(0.075, 0.011, 0.008)) * (0.75 + lu), bl * 0.74); c.a = mix(c.a, 0.45, bl * 0.7); }
	w = clamp(m.g * 1.25 - 0.25 * mid.r, 0.0, 0.96);
	if (m.g > 0.02) {                                     // shell holes: clods thrown out round a burnt middle
		vec3 v = textureGrad(tex_a, vec3(p * 0.21, 19.0), dx * 0.21, dy * 0.21).rgb; float clod = texture(noise_tex, p * 0.23).g;
		float rim = smoothstep(0.04, 0.16, m.g + (clod - 0.5) * 0.30) * (1.0 - smoothstep(0.42, 0.72, m.g)) * (1.0 - smoothstep(0.2, 0.6, m2.r)); c.rgb = mix(c.rgb, earth.rgb * (0.70 + 2.6 * clod), rim * 0.75);
		c.rgb = mix(c.rgb, v * 0.27, w); c.a = mix(c.a, 0.95, max(w, rim)); }
#ifdef DUG
	w = smoothstep(2.3, 0.9, wall + (mid.r - 0.5) * 1.6 + (texture(noise_tex, p * 0.31).g - 0.5) * 1.3);                                // crumbs of the thrown-up earth
	if (w > 0.02) { vec4 v = textureGrad(tex_a, vec3(p * s * 1.7, lay.w), dx * s * 1.7, dy * s * 1.7); float vl = dot(v.rgb, vec3(0.33)); c.rgb = mix(c.rgb, earth.rgb * (0.45 + vl * 2.1), w * 0.92 * (1.0 - snow * 0.35)); c.a = mix(c.a, 0.95, w); }
#endif
	vec3 n = gn;
	if (gfx > 0.5 && near > 0.0) {
		vec3 t = textureGrad(tex_n, vec3((layer == 9.0) ? (abs(gn.x) > abs(gn.z) ? wp.zy : wp.xy) * 0.11 : p * s, layer), dx * s, dy * s).xyz * 2.0 - 1.0;
		n = normalize(gn + vec3(t.x, 0.0, -t.y) * (0.9 + 0.5 * gfx * 0.33) * near * (1.0 - open * (1.0 - green) * 0.55) + vec3(wave.x + dent.x, 0.0, wave.y + dent.y) + vec3(ROW_X.x, 0.0, ROW_X.y) * comb);
	}
	float shore = smoothstep(-0.35, -0.95, wp.y);
	float puddle = wet * smoothstep(0.60, 0.74, mid.r * 0.6 + big.r * 0.4) * smoothstep(0.03, 0.0, steep) * (1.0 - m2.g);
	c.rgb *= mix(1.0, 0.55, max(shore, puddle));
	n = normalize(mix(n, vec3(0.0, 1.0, 0.0), puddle * 0.85));
	c.rgb *= mix(0.62, 1.0, mix(1.0, texture(fog_tex, p / (2.0 * map_half) + 0.5).r, fog_on));
	c.rgb *= mix(0.55, 1.0, smoothstep(26.0, 0.0, max(abs(p.x), abs(p.y)) - map_half));
	if (view_on > 0.5) c.rgb = view_tint(c.rgb, p / (2.0 * map_half) + 0.5);
	ALBEDO = c.rgb;
	ROUGHNESS = clamp(mix(c.a, 0.12, max(shore * 0.6, puddle)), 0.05, 1.0);
	SPECULAR = 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	if (light_rect.w > 0.01) EMISSION = c.rgb * (lamp_light(wp, 0.0, n) + view_on * light_rect.w * 0.16);
}
