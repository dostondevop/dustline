shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// One material for every model: colour is per vertex, detail comes from shared noise.
// COLOR.a = 0 marks team colour. UV2 = roughness, metallic. CUSTOM0 = pivot.xyz + kind.
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec3 dust : source_color = vec3(0.62, 0.47, 0.30);
uniform float dust_amount = 0.55;
uniform float snow = 0.0;
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
global uniform float map_half;
global uniform float fog_on;
instance uniform vec4 tint = vec4(0.25, 0.5, 0.9, 0.0); // team rgb, burnt
instance uniform float roll = 0.0;   // wheels / stride
instance uniform vec4 pose = vec4(0.0); // run, crouch, prone, -
varying vec3 op;
varying vec3 on;
varying vec3 wp;
varying float mat_id;

mat3 rx(float a) { float s = sin(a), c = cos(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }

void vertex() {
	float k = floor(CUSTOM0.w + 0.5);
	mat_id = 0.0;
	op = VERTEX; on = NORMAL;
	if (k < 0.5) {
		mat_id = CUSTOM0.x;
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
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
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
	c *= 0.86 + 0.30 * n.r;                       // broad stains
	c *= 0.90 + 0.20 * f.g;                       // fine grain
	if (mat_id > 0.5 && mat_id < 1.5) {           // plaster: broken patches show the bricks
		float hole = smoothstep(0.80, 0.83, n.a * 0.75 + n.r * 0.25 + 0.06 * f.r);
		vec2 q = b.x > b.z ? op.zy : op.xy;
		q *= vec2(2.4, 6.5); q.x += step(1.0, mod(q.y, 2.0)) * 0.5;
		vec2 e = abs(fract(q) - 0.5);
		float mortar = step(0.44, max(e.x * 0.98, e.y * 0.9));
		vec3 brick = mix(vec3(0.42, 0.24, 0.16) * (0.7 + 0.6 * f.r), vec3(0.45, 0.40, 0.33), mortar);
		c = mix(c, brick, hole * (1.0 - b.y));
		float crack = smoothstep(0.035, 0.01, n.b) * (1.0 - b.y);
		c *= 1.0 - 0.40 * crack * smoothstep(0.58, 0.72, n.r);
		c *= 1.0 - 0.35 * smoothstep(0.55, 0.9, texture(noise_tex, vec2((op.x + op.z) * 0.35, op.y * 0.03)).r); // streaks
	} else if (me > 0.05) {                       // metal: scratches and chips
		float chip = smoothstep(0.71, 0.76, f.a) * smoothstep(0.45, 0.7, n.r);
		c = mix(c, vec3(0.16, 0.12, 0.10), chip * 0.6);
		ro = mix(ro, 0.45, chip);
	}
	float low = smoothstep(1.7, 0.0, op.y) * 0.7 + 0.3 * max(0.0, on.y);
	c = mix(c, dust * (0.75 + 0.5 * f.r), clamp(low * dust_amount * smoothstep(0.25, 0.75, n.r + 0.2 * low), 0.0, 0.8) * (1.0 - team * 0.6));
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	c = mix(c, vec3(0.62, 0.66, 0.73), snow * smoothstep(0.55, 0.8, wn.y + 0.35 * (n.r - 0.5)) * (1.0 - tint.a) * (1.0 - team * 0.85));
	c = mix(c, vec3(0.028, 0.024, 0.021) * (0.6 + 1.2 * n.r), tint.a * 0.93);
	float vis = mix(1.0, texture(fog_tex, wp.xz / (2.0 * map_half) + 0.5).r, fog_on);
	c *= mix(0.42, 1.0, vis);
	ALBEDO = c;
	ROUGHNESS = clamp(ro * (0.8 + 0.4 * f.g), 0.05, 1.0);
	METALLIC = me * (1.0 - tint.a);
	SPECULAR = 0.35;
	float dn = (f.r - 0.5) * 0.25;
	NORMAL = normalize(NORMAL + dn * vec3(dFdx(f.r), dFdy(f.r), 0.0) * 6.0);
}
