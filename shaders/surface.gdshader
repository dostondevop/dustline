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
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
global uniform float map_half;
global uniform float fog_on;
global uniform float gfx;
instance uniform vec4 tint = vec4(0.25, 0.5, 0.9, 0.0); // team rgb, burnt
instance uniform float roll = 0.0;   // wheels / stride
instance uniform vec4 pose = vec4(0.0); // run, crouch, prone, -
varying vec3 op;
varying vec3 on;
varying vec3 wp;
varying float mat_id;
varying float base_y;
varying float seed;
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
		VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = m * NORMAL;
	} else if (k < 5.5) {
		float right = (k == 3.0 || k == 5.0) ? 1.0 : 0.0;
		float ph = roll + right * PI;
		float thigh = sin(ph) * 0.75 * pose.x + pose.y * 1.25;
		float shin = -(0.35 + 0.65 * max(0.0, cos(ph))) * 1.3 * pose.x - pose.y * 2.0;
		vec3 hip = vec3(right > 0.5 ? 0.10 : -0.10, 0.92, 0.0);
		if (k > 3.5) { mat3 s = rx(shin); VERTEX = s * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = s * NORMAL; }
		mat3 t = rx(thigh);
		VERTEX = t * (VERTEX - hip) + hip; NORMAL = t * NORMAL;
		VERTEX.y += abs(cos(roll)) * 0.05 * pose.x - 0.42 * pose.y;
	} else if (k > 7.5) {                      // rotor
		float a = roll; mat3 m = mat3(vec3(cos(a), 0.0, -sin(a)), vec3(0.0, 1.0, 0.0), vec3(sin(a), 0.0, cos(a)));
		VERTEX = m * (VERTEX - CUSTOM0.xyz) + CUSTOM0.xyz; NORMAL = m * NORMAL;
	} else if (k < 6.5) {
		mat3 t = rx(-0.22 * pose.x - 0.15 * pose.y);
		vec3 hip = vec3(0.0, 0.95, 0.0);
		VERTEX = t * (VERTEX - hip) + hip; NORMAL = t * NORMAL;
		VERTEX.y += abs(cos(roll)) * 0.05 * pose.x - 0.42 * pose.y;
	} else {
		// foliage sway
		float s = max(0.0, VERTEX.y - 1.5) * 0.02;
		VERTEX.xz += vec2(sin(TIME * 1.3 + VERTEX.z), cos(TIME * 1.1 + VERTEX.x)) * s;
	}
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; base_y = MODEL_MATRIX[3].y; seed = fract(MODEL_MATRIX[3].x * 0.137 + MODEL_MATRIX[3].z * 0.291);
}

void fragment() {
	vec3 b = abs(normalize(on)); b = pow(b, vec3(4.0)); b /= (b.x + b.y + b.z);
	float s = mat_id > 0.5 ? 0.16 : 0.42;
	vec4 n = texture(noise_tex, op.zy * s) * b.x + texture(noise_tex, op.xz * s) * b.y + texture(noise_tex, op.xy * s) * b.z;
	vec4 f = texture(noise_tex, op.zy * s * 5.0) * b.x + texture(noise_tex, op.xz * s * 5.0) * b.y + texture(noise_tex, op.xy * s * 5.0) * b.z;
	vec3 c = COLOR.rgb;
	float team = 1.0 - COLOR.a;
	c = mix(c, tint.rgb, team);
	float ro = UV2.x; float me = UV2.y;
	if (bk.y > 0.5) {                            // camouflage, soft-edged like sprayed paint
		vec3 cp = op * 0.21 + vec3(seed * 3.0, 0.0, seed); float ca = texture(noise_tex, cp.xz * 1.0).a * 0.5 + texture(noise_tex, cp.zy * 1.1 + 0.4).a * 0.5; float cb = texture(noise_tex, cp.xz * 1.2 + 0.61).a * 0.5 + texture(noise_tex, cp.yx * 1.1 + 0.13).a * 0.5;
		c = mix(c, camo_a.rgb, smoothstep(0.515, 0.535, ca) * 0.85); c = mix(c, camo_b.rgb, smoothstep(0.545, 0.565, cb) * 0.85);
	}
	c *= 0.92 + 0.16 * n.r;                       // broad stains
	c *= 0.90 + 0.20 * f.g;                       // fine grain
	if (mat_id < 0.5 && gfx > 0.5) {              // grime from a photo of old concrete
		vec4 t = texture(tex_a, vec3(op.zy * 0.33, 16.0)) * b.x + texture(tex_a, vec3(op.xz * 0.33, 16.0)) * b.y + texture(tex_a, vec3(op.xy * 0.33, 16.0)) * b.z;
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
		float id = fract(sin(dot(floor(op * vec3(0.7, 0.45, 0.7)) + seed * 40.0, vec3(12.98, 78.2, 37.7))) * 43758.5);
		if (win > 0.001) id = fract(win + seed);  // same number as in lamps.gd, which draws the light on the ground
		glow = mix(vec3(1.0, 0.62, 0.28), vec3(0.75, 0.85, 1.0), step(0.93, id)) * step(win > 0.001 ? 0.45 : 0.25, id) * smoothstep(0.35, 0.7, light_rect.w) * (0.45 + 0.6 * f.r) * 1.5;
	} else if (mat_id > 2.5 && mat_id < 3.5) {    // headlamps
		glow = vec3(1.0, 0.92, 0.75) * 4.0 * pose.w;
	} else if (mat_id > 5.5) {                   // street lamps
		glow = c * 5.0 * smoothstep(0.3, 0.6, light_rect.w);
	} else if (me > 0.05) {                       // metal: scratches and chips
		float chip = smoothstep(0.71, 0.76, f.a) * smoothstep(0.45, 0.7, n.r);
		c = mix(c, vec3(0.16, 0.12, 0.10), chip * 0.6);
		ro = mix(ro, 0.45, chip);
	}
	float low = smoothstep(1.7, 0.0, op.y) * 0.7 + 0.3 * max(0.0, on.y);
	c = mix(c, dust * (0.75 + 0.5 * f.r), clamp(low * dust_amount * smoothstep(0.25, 0.75, n.r + 0.2 * low), 0.0, 0.8) * (1.0 - team * 0.6));
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	c = mix(c, vec3(0.62, 0.66, 0.73), snow * smoothstep(0.55, 0.85, wn.y + 0.42 * (n.r - 0.5)) * mix(0.30, 0.92, smoothstep(0.35, 1.0, op.y)) * (1.0 - tint.a) * (1.0 - team * 0.85));
	c = mix(c, vec3(0.028, 0.024, 0.021) * (0.6 + 1.2 * n.r), tint.a * 0.93);
	c *= mix(0.62, 1.0, max(smoothstep(-0.1, 1.1, op.y), step(0.5, on.y)));   // darker where walls and hulls meet the ground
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
