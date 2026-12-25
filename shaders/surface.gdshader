shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// One material for every model: colour is per vertex, detail comes from shared noise.
// COLOR.a = 0 marks team colour. UV2 = roughness, metallic. CUSTOM0 = pivot.xyz + kind.
#include "lights.gdshaderinc"
uniform sampler2DArray tex_a : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2DArray tex_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec3 dust : source_color = vec3(0.62, 0.47, 0.30);
uniform float dust_amount = 0.55;
uniform float snow = 0.0;
uniform float moss = 0.0;             // 1 in green countries: moss on roofs and ledges
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
global uniform float map_half;
global uniform float fog_on;
global uniform float gfx;
instance uniform vec4 tint = vec4(0.25, 0.5, 0.9, 0.0); // team rgb, burnt
instance uniform float roll = 0.0;   // wheels / stride
instance uniform vec4 pose = vec4(0.0); // soldiers: picture now, picture before, how much of before, kick. machines: xy = aerials or flaps, z = landing gear in, w = lamps on
uniform sampler2D moves : filter_linear, repeat_disable;
uniform float moves_n = 1.0;
global uniform sampler2D height_tex : filter_nearest, repeat_disable;
uniform float grid_half = 0.0;
uniform float drape = 0.0;            // 1: heights are measured from the ground under every point
float land_y(vec2 p) {
	vec2 g = (p + grid_half) / 1.6; ivec2 i = ivec2(floor(g)); vec2 f = fract(g);
	float a = texelFetch(height_tex, i, 0).r; float b = texelFetch(height_tex, i + ivec2(1, 0), 0).r; float c = texelFetch(height_tex, i + ivec2(0, 1), 0).r; float d = texelFetch(height_tex, i + ivec2(1, 1), 0).r;
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
// How far a wheel has to move to stay on the ground while the body rocks above it. In the air and on bridges: nothing.
float spring(vec3 foot, mat4 mm) { if (grid_half < 1.0 || gfx < 0.5) return 0.0; vec3 q = (mm * vec4(foot, 1.0)).xyz; float d = land_y(q.xz) - q.y; return clamp(d, -0.20, 0.17) * (1.0 - smoothstep(0.35, 0.6, abs(d))); }

mat4 bone(float b, float r) {          // where a body part is in this moment of a recorded movement
	vec3 u = (vec3(0.5, 1.5, 2.5) + floor(b + 0.5) * 3.0) / 66.0; float v = (r + 0.5) / moves_n;
	vec4 x = textureLod(moves, vec2(u.x, v), 0.0), y = textureLod(moves, vec2(u.y, v), 0.0), z = textureLod(moves, vec2(u.z, v), 0.0);
	return mat4(vec4(x.x, y.x, z.x, 0.0), vec4(x.y, y.y, z.y, 0.0), vec4(x.z, y.z, z.z, 0.0), vec4(x.w, y.w, z.w, 1.0));
}
mat4 limb(vec4 c, float r) { mat4 m = bone(c.x, r); return c.z > 0.99 ? m : m * c.z + bone(c.y, r) * (1.0 - c.z); }
varying vec3 op;
varying vec3 on;
varying vec3 wp;
varying float mat_id;
varying float base_y;
varying flat float seed;
varying float win;
varying vec2 bk;
uniform vec4 camo_a : source_color = vec4(0.20, 0.15, 0.09, 1.0);
uniform vec4 camo_b : source_color = vec4(0.13, 0.14, 0.08, 1.0);

mat3 rx(float a) { float s = sin(a), c = cos(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }

void vertex() {
	float k = floor(CUSTOM0.w + 0.5);
	mat_id = 0.0;
	op = VERTEX; on = NORMAL; bk = UV;
	if (k < 0.5) {
		mat_id = CUSTOM0.x; win = CUSTOM0.y;
	} else if (k < 1.5) {
		mat3 m = rx(-roll);
		VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = m * NORMAL; VERTEX.y += spring(vec3(CUSTOM0.x, 0.0, CUSTOM0.z), MODEL_MATRIX) * (1.0 - smoothstep(0.62, 0.8, CUSTOM0.y));
	} else if (k < 2.5) {                      // aerial: bends more towards the tip; pose.xy = how the vehicle throws it about
		float h = max(0.0, VERTEX.y - CUSTOM0.y); vec3 wq = MODEL_MATRIX[3].xyz; float hh = h * h;
		vec2 d = (pose.xy + vec2(sin(TIME * 2.1 + wq.x + CUSTOM0.x * 3.0), cos(TIME * 1.7 + wq.z)) * 0.018) * hh * 0.42; VERTEX.xz += d; VERTEX.y -= dot(d, d) * 0.5 / max(h, 0.2);
	} else if (k < 3.5) {                      // flaps, elevators: both sides together, or against each other in a turn
		mat3 m = rx(-(pose.x + sign(CUSTOM0.x) * pose.y)); VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = m * NORMAL;
	} else if (k < 4.5) {                      // landing gear folds away backwards
		mat3 m = rx(-pose.z * 1.65); float g = 1.0 - smoothstep(0.92, 1.0, pose.z); VERTEX = m * (VERTEX - CUSTOM0.xyz) * g + CUSTOM0.xyz; NORMAL = m * NORMAL;
	} else if (k < 5.5) {                      // rudder
		float a = pose.y * 0.8; mat3 m = mat3(vec3(cos(a), 0.0, -sin(a)), vec3(0.0, 1.0, 0.0), vec3(sin(a), 0.0, cos(a))); VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = m * NORMAL;
	} else if (k > 13.5) {                     // wind turbine
		float a = -TIME * 1.1; mat3 m = mat3(vec3(cos(a), sin(a), 0.0), vec3(-sin(a), cos(a), 0.0), vec3(0.0, 0.0, 1.0)); VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = m * NORMAL;
	} else if (k > 12.5) {                     // legs of a robot dog trot in pairs
		float ph = roll + ((CUSTOM0.x * CUSTOM0.z > 0.0) ? 0.0 : PI); mat3 m = rx(sin(ph) * 0.52 * pose.x); float low = clamp((CUSTOM0.y - VERTEX.y) / 0.6, 0.0, 1.0);
		VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; VERTEX.y += max(0.0, cos(ph)) * 0.13 * low * pose.x; NORMAL = m * NORMAL;
	} else if (k > 11.5) {                     // search radar turns all the time
		float a = TIME * 2.2; mat3 m = mat3(vec3(cos(a), 0.0, -sin(a)), vec3(0.0, 1.0, 0.0), vec3(sin(a), 0.0, cos(a))); VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = m * NORMAL;
	} else if (k > 9.5) {                      // track links run along the belt
		VERTEX.yz += CUSTOM0.xy * CUSTOM0.z * fract(roll * 0.42 / CUSTOM0.z); VERTEX.y += spring(vec3(VERTEX.x, 0.0, VERTEX.z), MODEL_MATRIX) * (1.0 - smoothstep(0.15, 0.55, VERTEX.y));
	} else if (k > 8.5) {                      // soldiers
		mat4 m = limb(CUSTOM0, pose.x); if (pose.z > 0.01) m = m * (1.0 - pose.z) + limb(CUSTOM0, pose.y) * pose.z;
		VERTEX = (m * vec4(VERTEX, 1.0)).xyz; NORMAL = normalize(mat3(m) * NORMAL);
		if (CUSTOM0.x > 4.5 && (CUSTOM0.x < 12.5 || CUSTOM0.x > 20.5)) VERTEX.z += pose.w * 0.035;
		if (CUSTOM0.x > 20.5) op.y += 1.3;
	} else if (k > 7.5) {                      // rotor
		float a = roll; mat3 m = mat3(vec3(cos(a), 0.0, -sin(a)), vec3(0.0, 1.0, 0.0), vec3(sin(a), 0.0, cos(a)));
		VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = m * NORMAL;
	} else if (k < 6.5) {                      // propeller behind a drone
		float a = roll; mat3 m = mat3(vec3(cos(a), sin(a), 0.0), vec3(-sin(a), cos(a), 0.0), vec3(0.0, 0.0, 1.0)); VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = m * NORMAL;
	} else {
		// foliage sway
		float s = max(0.0, VERTEX.y - 1.5) * 0.02;
		VERTEX.xz += vec2(sin(TIME * 1.3 + VERTEX.z), cos(TIME * 1.1 + VERTEX.x)) * s;
	}
	if (drape > 0.5) { vec3 q = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; q.y = land_y(q.xz) + VERTEX.y * length(MODEL_MATRIX[1].xyz); VERTEX = (inverse(MODEL_MATRIX) * vec4(q, 1.0)).xyz; }
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; base_y = MODEL_MATRIX[3].y; seed = fract(MODEL_MATRIX[3].x * 0.137 + MODEL_MATRIX[3].z * 0.291);
}

void fragment() {
	vec3 b = abs(normalize(on)); b = pow(b, vec3(4.0)); b /= (b.x + b.y + b.z);
	float s = mat_id > 0.5 ? 0.16 : 0.42;
	vec4 n = texture(noise_tex, op.zy * s) * b.x + texture(noise_tex, op.xz * s) * b.y + texture(noise_tex, op.xy * s) * b.z;
	vec2 face = b.y > max(b.x, b.z) ? op.xz : (b.x > b.z ? op.zy : op.xy);      // the finest grain is read once, from the side the surface faces
	vec4 f = texture(noise_tex, face * s * 5.0);
	vec3 c = COLOR.rgb;
	float team = 1.0 - COLOR.a;
	c = mix(c, tint.rgb, team);
	float ro = UV2.x; float me = UV2.y;
	if (bk.y > 0.5) {                            // camouflage, soft-edged like sprayed paint
		vec3 cp = op * (bk.y > 1.5 ? 1.35 : 0.21); float ca = texture(noise_tex, cp.xz * 1.0).a * 0.5 + texture(noise_tex, cp.zy * 1.1 + 0.4).a * 0.5; float cb = texture(noise_tex, cp.xz * 1.2 + 0.61).a * 0.5 + texture(noise_tex, cp.yx * 1.1 + 0.13).a * 0.5;
		float cs = bk.y > 1.5 ? 0.62 : 0.20, ce = bk.y > 1.5 ? 0.02 : 0.05;      // men wear a pattern, machines are nearly plain
		vec3 c0 = c; float fb = bk.y > 1.5 ? 0.75 : 0.0;       // on cloth the colours stay close to the base, so men do not turn black in the shade
		c = mix(c, mix(camo_a.rgb, c0 * vec3(0.74, 0.66, 0.54), fb), smoothstep(0.515, 0.515 + ce, ca) * cs); c = mix(c, mix(camo_b.rgb, c0 * vec3(0.60, 0.62, 0.54), fb), smoothstep(0.545, 0.545 + ce, cb) * cs);
	}
	c *= 0.92 + 0.16 * n.r;                       // broad stains
	c *= 0.90 + 0.20 * f.g;                       // fine grain
	if (mat_id < 0.5 && gfx > 0.5) {              // grime from a photo of old concrete
		vec4 t = texture(tex_a, vec3(face * 0.33, 16.0));
		float g2 = dot(t.rgb, vec3(0.33)); c *= clamp(0.55 + g2 * 1.65, 0.6, 1.25); ro = clamp(ro + (t.a - 0.6) * 0.35, 0.05, 1.0);
	}
	vec3 bump = vec3(0.0); vec3 glow = vec3(0.0);
	float walls = step(0.5, mat_id) * (1.0 - step(1.5, mat_id)) + step(3.5, mat_id) * (1.0 - step(5.5, mat_id));
	vec2 q = b.y > 0.5 ? op.xz : (b.x > b.z ? op.zy : op.xy); q.y = -q.y;
	if (walls > 0.5) {                            // photo plaster, concrete or asphalt; broken patches show the bricks
		float ly = mat_id < 1.5 ? 15.0 : (mat_id < 4.5 ? 16.0 : 12.0); vec4 t = texture(tex_a, vec3(q * 0.30, ly));
		float lum = dot(t.rgb, vec3(0.33)); c *= mix(vec3(lum), t.rgb, 0.15) * (ly == 15.0 ? 2.5 : (ly == 16.0 ? 2.3 : 3.0)); ro = t.a;
		float hole = mat_id < 1.5 ? smoothstep(0.78, 0.81, n.a * 0.75 + n.r * 0.25 + 0.06 * f.r) * (1.0 - b.y) : 0.0;
		if (hole > 0.01) { vec4 br = texture(tex_a, vec3(q * 0.36, 17.0)); c = mix(c, br.rgb * vec3(0.95, 0.85, 0.72), hole); ro = mix(ro, br.a, hole); ly = hole > 0.5 ? 17.0 : ly; }
		float crack = smoothstep(0.035, 0.01, n.b) * (1.0 - b.y);
		c *= 1.0 - 0.40 * crack * smoothstep(0.58, 0.72, n.r);
		c *= 1.0 - 0.38 * smoothstep(0.55, 0.9, texture(noise_tex, vec2((op.x + op.z) * 0.35, op.y * 0.03)).r) * (1.0 - b.y); // rain streaks
		if (gfx > 0.5) { vec2 t2 = texture(tex_n, vec3(q * (ly == 17.0 ? 0.36 : 0.30), ly)).xy * 2.0 - 1.0; bump = (b.y > 0.5 ? vec3(t2.x, 0.0, -t2.y) : (b.x > b.z ? vec3(0.0, t2.y, t2.x) : vec3(t2.x, t2.y, 0.0))) * 0.8; }
	} else if (mat_id > 1.5 && mat_id < 2.5) {    // windows: some are lit at night
		float id = fract(sin(dot(floor(op * vec3(0.7, 0.45, 0.7) + vec3(0.137, 0.031, 0.119)) + seed * 40.0, vec3(12.98, 78.2, 37.7))) * 43758.5);
		if (win > 0.001) id = fract(win + seed);  // same number as in lamps.gd, which draws the light on the ground
		glow = mix(vec3(1.0, 0.62, 0.28), vec3(0.75, 0.85, 1.0), step(0.93, id)) * step(win > 0.001 ? 0.45 : 0.25, id) * smoothstep(0.35, 0.7, light_rect.w) * (0.45 + 0.6 * f.r) * 1.5;
	} else if (mat_id > 2.5 && mat_id < 3.5) {    // headlamps
		glow = vec3(1.0, 0.92, 0.75) * 4.0 * pose.w;
	} else if (mat_id > 6.5 && mat_id < 7.5) {    // painted boards, paint worn off to grey wood in places
		float r = op.y / 0.165; float fw = fwidth(r); float gap = smoothstep(0.42 - fw, 0.5, abs(fract(r) - 0.5)) * (1.0 - smoothstep(0.35, 1.0, fw)); float id = fract(sin(floor(r) * 12.98) * 437.5); c *= 0.90 + 0.18 * id;
		vec2 gr = vec2((op.x + op.z) * 0.12, op.y * 1.9); float peel = smoothstep(0.56, 0.66, texture(noise_tex, gr).r * 0.6 + n.a * 0.4 + 0.10 * smoothstep(1.6, 0.2, op.y)); c = mix(c, vec3(0.185, 0.165, 0.145) * (0.7 + 0.7 * f.r), peel * 0.80 * (1.0 - b.y)); c *= 1.0 - 0.55 * gap; c *= 1.0 - 0.30 * smoothstep(0.55, 0.85, texture(noise_tex, vec2((op.x + op.z) * 0.5, op.y * 0.05)).r); ro = 0.85;
		if (gfx > 0.5) bump = vec3(0.0, (fract(r) - 0.5) * 0.35, 0.0);
	} else if (mat_id > 12.5) {                  // tiled roof: rows of rounded tiles, some darker, some slipped
		float rw = op.z / 0.30; float r0 = floor(rw); float cl = op.x / 0.26 + 0.5 * mod(r0, 2.0); vec2 id2 = vec2(floor(cl), r0); float h1 = fract(sin(dot(id2, vec2(12.98, 78.2)) + seed * 7.0) * 437.5); float fr = op.z > 0.0 ? fract(rw) : 1.0 - fract(rw);
		float far = smoothstep(0.35, 1.1, max(fwidth(rw), fwidth(cl))); float u = fract(cl) - 0.5; float sh = mix(1.0, smoothstep(0.0, 0.22, fr) * 0.55 + 0.45, 1.0 - far) * mix(1.0, 1.0 - 1.5 * u * u, 1.0 - far);
		c *= sh * mix(1.0, 0.78 + 0.44 * h1, 1.0 - far * 0.6) * (0.56 + 0.52 * n.a); c = mix(c, c * 0.35 + vec3(0.02), step(0.975, h1) * (1.0 - far)); c *= 1.0 - 0.35 * smoothstep(0.52, 0.85, texture(noise_tex, vec2(op.x * 0.45, op.z * 0.03)).r); ro = 0.86;
		if (gfx > 0.5) bump = vec3(u * 0.9, 0.0, (op.z > 0.0 ? 1.0 : -1.0) * (0.5 - fr) * -0.35) * (1.0 - far);
	} else if (mat_id > 11.5) {                  // red brick, darker towards the ground, with a pale band at every floor
		vec4 t = texture(tex_a, vec3(q * 0.36, 17.0)); c *= mix(vec3(dot(t.rgb, vec3(0.33))), t.rgb, 0.25) * 2.7 * (0.82 + 0.36 * f.r); ro = t.a; float fl = abs(fract(op.y / 3.375 + 0.5) - 0.5) * 3.375; float band = smoothstep(0.17, 0.14, fl) * (1.0 - b.y) * step(1.0, op.y);
		c = mix(c, vec3(0.235, 0.215, 0.19) * (0.8 + 0.4 * n.r), band); float pat = smoothstep(0.66, 0.72, n.a * 0.6 + n.r * 0.35 + 0.12 * f.r) * (1.0 - b.y) * (1.0 - band); c = mix(c, vec3(0.20, 0.175, 0.145) * (0.75 + 0.5 * f.g), pat * 0.7);      // mended places
		c *= 1.0 - 0.45 * smoothstep(0.52, 0.86, texture(noise_tex, vec2((op.x + op.z) * 0.45, op.y * 0.028)).r) * (1.0 - b.y); c *= mix(0.68, 1.0, smoothstep(0.3, 3.5, op.y + n.r * 1.5));
		if (gfx > 0.5) { vec2 t2 = texture(tex_n, vec3(q * 0.36, 17.0)).xy * 2.0 - 1.0; bump = (b.y > 0.5 ? vec3(t2.x, 0.0, -t2.y) : (b.x > b.z ? vec3(0.0, t2.y, t2.x) : vec3(t2.x, t2.y, 0.0))) * 0.8 * (1.0 - band); }
	} else if (mat_id > 10.5) {                  // fresh earth: the photo that also lies on the ground around it
		vec2 e = wp.xz * 0.34; if (b.y < 0.5) e = (b.x > b.z ? op.zy : op.xy) * 0.34; vec4 t = texture(tex_a, vec3(e, 3.0)); c *= (0.40 + dot(t.rgb, vec3(0.33)) * 2.3) * (0.72 + 0.56 * n.a); ro = 0.97;
		if (gfx > 0.5) { vec2 t2 = texture(tex_n, vec3(e, 3.0)).xy * 2.0 - 1.0; bump = (b.y > 0.5 ? vec3(t2.x, 0.0, -t2.y) : (b.x > b.z ? vec3(0.0, t2.y, t2.x) : vec3(t2.x, t2.y, 0.0))) * 1.1; }
	} else if (mat_id > 9.5) {                   // inside of a jet engine
		glow = c * 9.0 * roll;
	} else if (mat_id > 8.5) {                   // flat roof: strips of tarred felt, patches, dried puddles
		vec4 t = texture(tex_a, vec3(q * 0.30, 12.0)); c *= dot(t.rgb, vec3(0.33)) * 3.4 * (0.82 + 0.36 * n.g); ro = t.a; float sw = op.z / 1.05; float fw = fwidth(sw) + 0.01; float seam = smoothstep(0.035 + fw, 0.02, 0.5 - abs(fract(sw) - 0.5)) * b.y;
		c *= 0.93 + 0.14 * fract(sin(floor(sw) * 41.7 + seed) * 437.5); c *= 1.0 - 0.45 * seam; c = mix(c, vec3(0.20, 0.185, 0.165), smoothstep(0.60, 0.72, n.b * 0.6 + n.r * 0.4) * 0.45 * b.y);
	} else if (mat_id > 7.5) {                   // concrete panels of a block of flats: seams filled with tar, stains, no two panels alike
		vec2 pq = b.x > b.z ? vec2((op.z + 5.5) / 5.5, op.y / 3.375) : vec2((op.x + 13.0) / 2.8889, op.y / 3.375); vec2 pf = abs(fract(pq) - 0.5) * (b.x > b.z ? vec2(5.5, 3.375) : vec2(2.8889, 3.375)); vec2 ed = (b.x > b.z ? vec2(2.75, 1.6875) : vec2(1.4445, 1.6875)) - pf;
		vec4 t = texture(tex_a, vec3(q * 0.30, 16.0)); float lum = dot(t.rgb, vec3(0.33)); c *= mix(vec3(lum), t.rgb, 0.2) * 2.35; ro = t.a; float id = fract(sin(dot(floor(pq), vec2(12.98, 78.2)) + seed * 9.0) * 437.5); c *= mix(1.0, 0.84 + 0.30 * id, 1.0 - b.y);
		float e = min(ed.x, ed.y); float fw = fwidth(e) + 0.004; float seam = smoothstep(0.045 + fw, 0.03, e) * (1.0 - b.y); c = mix(c, vec3(0.075, 0.072, 0.070), seam * 0.72); c *= 1.0 - 0.22 * smoothstep(0.32, 0.0, e) * (0.4 + 0.9 * n.r) * (1.0 - b.y);
		c *= 1.0 - 0.45 * smoothstep(0.52, 0.86, texture(noise_tex, vec2((op.x + op.z) * 0.45, op.y * 0.028)).r) * (1.0 - b.y); float crack = smoothstep(0.03, 0.008, n.b) * (1.0 - b.y); c *= 1.0 - 0.45 * crack * smoothstep(0.62, 0.74, n.r);
	} else if (mat_id > 5.5) {                   // street lamps
		glow = c * 5.0 * smoothstep(0.3, 0.6, light_rect.w);
	} else if (me > 0.05) {                       // metal: scratches and chips
		float chip = smoothstep(0.71, 0.76, f.a) * smoothstep(0.45, 0.7, n.r);
		c = mix(c, vec3(0.16, 0.12, 0.10), chip * 0.6);
		ro = mix(ro, 0.45, chip);
	}
	if (moss > 0.01 && (mat_id > 7.5 && mat_id < 9.5 || mat_id > 11.5 || walls > 0.5)) {      // moss creeps over flat places and down from the edges
		float mo = texture(noise_tex, op.xz * 0.055 + seed * 3.0).r * 0.62 + n.r * 0.26 + f.a * 0.16; float flat_ = b.y * step(0.0, on.y);
		float am = smoothstep(0.50, 0.60, mo) * flat_ + 0.45 * smoothstep(0.60, 0.74, texture(noise_tex, vec2((op.x + op.z) * 0.21, op.y * 0.09) + seed).a * 0.7 + n.r * 0.3) * (1.0 - b.y) * smoothstep(2.6, 0.2, op.y);
		c = mix(c, mix(vec3(0.052, 0.068, 0.018), vec3(0.135, 0.145, 0.040), f.g) * (0.65 + 0.7 * n.a), am * moss * 0.88); ro = mix(ro, 0.98, am * moss);
	}
	if (bk.y > 0.5 && bk.y < 1.5) {              // machines: rain streaks, worn edges and splashed mud
		c *= 1.0 - 0.22 * smoothstep(0.50, 0.85, texture(noise_tex, vec2((op.x + op.z) * 0.9, op.y * 0.10)).r) * (1.0 - b.y); c = mix(c, c * 1.35 + 0.02, smoothstep(0.62, 0.78, f.a) * 0.35 * b.y);
		c = mix(c, dust * 0.55, smoothstep(0.52, 0.66, f.r * 0.55 + n.a * 0.45) * smoothstep(1.5, 0.35, op.y) * dust_amount * 0.9);
	}
	float oy = op.y + drape * 1.6;
	float low = smoothstep(1.7, 0.0, oy) * 0.7 + 0.3 * max(0.0, on.y);
	c = mix(c, dust * (0.75 + 0.5 * f.r), clamp(low * dust_amount * smoothstep(0.25, 0.75, n.r + 0.2 * low), 0.0, 0.8) * (1.0 - team * 0.6));
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	c = mix(c, vec3(0.62, 0.66, 0.73), snow * (mat_id > 10.5 && mat_id < 11.5 ? 0.75 * smoothstep(0.40, 0.62, n.a * 0.6 + f.r * 0.4) : 1.0) * smoothstep(0.55, 0.85, wn.y + 0.42 * (n.r - 0.5)) * mix(0.30, 0.92, smoothstep(0.35, 1.0, oy)) * (1.0 - tint.a) * (1.0 - team * 0.85));
	c = mix(c, vec3(0.028, 0.024, 0.021) * (0.6 + 1.2 * n.r), tint.a * 0.93);
	c *= mix(0.62, 1.0, max(smoothstep(-0.1, 1.1, oy), step(0.5, on.y)));   // darker where walls and hulls meet the ground
	c *= mix(1.0, mix(0.32, 1.0, bk.x), 0.85); AO = bk.x; AO_LIGHT_AFFECT = 0.35;
	float vis = mix(1.0, texture(fog_tex, wp.xz / (2.0 * map_half) + 0.5).r, fog_on);
	c = mix(mix(vec3(dot(c, vec3(0.33))), c, 0.6) * 0.62, c, vis);
	ALBEDO = c;
	if (light_rect.w > 0.01) EMISSION = (c * lamp_light(wp, wp.y - base_y, wn) + glow) * (1.0 - 0.8 * tint.a) * mix(0.3, 1.0, vis);
	ROUGHNESS = clamp(ro * (0.8 + 0.4 * f.g), 0.05, 1.0);
	METALLIC = me * (1.0 - tint.a);
	SPECULAR = 0.35;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4(bump, 0.0)).xyz);
}
