shader_type spatial;
// Every particle in the game, one draw call. Motion is worked out here from the start values,
// so a particle costs the processor nothing after it is created.
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D puff : filter_linear_mipmap;
uniform sampler2D glow : filter_linear_mipmap;
uniform float now = 0.0;
uniform vec3 sun = vec3(1.0, 0.93, 0.82);
uniform vec3 shade = vec3(0.42, 0.45, 0.52);
varying vec4 vc;
varying float em;
varying float frame;
void vertex() {
	vec3 vel = MODEL_MATRIX[0].xyz; vec3 sz = MODEL_MATRIX[1].xyz; vec3 gr = MODEL_MATRIX[2].xyz; vec3 p = MODEL_MATRIX[3].xyz;
	float life = max(INSTANCE_CUSTOM.x, 0.01); float t = now - gr.z; float f = t / life;
	frame = INSTANCE_CUSTOM.y; em = INSTANCE_CUSTOM.z;
	if (f < 0.0 || f >= 1.0) { POSITION = vec4(0.0, 0.0, 9.0, 1.0); vc = vec4(0.0); }
	else {
		float dr = max(sz.z, 0.001); float k = (1.0 - exp(-dr * t)) / dr;
		p += vel * k; p.y += 0.5 * gr.x * t * t / (1.0 + dr * t * 0.5);
		float s = mix(sz.x, sz.y, 1.0 - pow(1.0 - f, 2.2));
		vec3 rt = INV_VIEW_MATRIX[0].xyz; vec3 up = INV_VIEW_MATRIX[1].xyz; vec2 q = VERTEX.xy * s;
		if (frame > 5.5) {                         // streak along its speed
			vec3 v2 = vel * exp(-dr * t) + vec3(0.0, gr.x * t, 0.0); vec3 vd = normalize(v2 + vec3(0.0001));
			vec3 sd = normalize(cross(vd, INV_VIEW_MATRIX[2].xyz) + vec3(0.00001));
			p += sd * q.x * 0.12 + vd * q.y * (0.5 + 0.03 * length(v2));
		} else if (frame > 4.5) {                  // ring flat on the ground
			p += vec3(q.x, 0.0, q.y);
		} else {
			float a = INSTANCE_CUSTOM.w + gr.y * t; float c = cos(a); float n = sin(a); q = vec2(c * q.x - n * q.y, n * q.x + c * q.y);
			p += rt * q.x + up * q.y;
		}
		vc = COLOR;
		float fade = smoothstep(0.0, 0.06, f) * (1.0 - smoothstep(0.35, 1.0, f));
		if (em > 0.5) fade = 1.0 - f * f;
		vc.a *= fade;
		em *= 1.0 - f;
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.0));
		UV = VERTEX.xy * vec2(1.0, -1.0) + 0.5;
	}
}
void fragment() {
	if (frame > 3.5) {
		float g = texture(glow, UV).a * vc.a;
		ALBEDO = vc.rgb * g * (1.0 + em); ALPHA = 0.0;
	} else {
		vec4 t = texture(puff, vec2((UV.x * 0.98 + 0.01 + frame) * 0.25, UV.y));
		vec3 lit = vc.rgb * mix(shade, sun, smoothstep(0.35, 0.85, t.r));
		float a = t.a * vc.a;
		ALBEDO = (lit + vc.rgb * em * t.a) * a; ALPHA = a;
	}
}
