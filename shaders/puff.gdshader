shader_type spatial;
// Every particle in the game, one draw call. Motion is worked out here from the start values,
// so a particle costs the processor nothing after it is created.
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D puff : filter_linear_mipmap;
uniform sampler2D glow : filter_linear_mipmap;
uniform float now = 0.0;
uniform float fwd = 0.0;             // 1 on High and Ultra: that renderer mixes smoke in linear light, so the same colour comes out paler
uniform vec3 sun = vec3(1.0, 0.93, 0.82);
uniform vec3 shade = vec3(0.42, 0.45, 0.52);
global uniform sampler2D height_tex : filter_nearest, repeat_disable;
uniform float grid_half = 0.0;
varying float over;                 // height above the ground, in parts of the fading band
varying vec4 vc;
varying float em;
varying float frame;
varying float age;
varying vec3 lp;
void vertex() {
	vec3 vel = MODEL_MATRIX[0].xyz; vec3 sz = MODEL_MATRIX[1].xyz; vec3 gr = MODEL_MATRIX[2].xyz; vec3 p = MODEL_MATRIX[3].xyz;
	float life = max(INSTANCE_CUSTOM.x, 0.01); float t = now - gr.z; float f = t / life;
	age = clamp(f, 0.0, 1.0); frame = INSTANCE_CUSTOM.y; em = INSTANCE_CUSTOM.z;
	if (f < 0.0 || f >= 1.0) { POSITION = vec4(0.0, 0.0, 9.0, 1.0); vc = vec4(0.0); }
	else {
		float dr = max(sz.z, 0.001); float k = (1.0 - exp(-dr * t)) / dr;
		p += vel * k; p.y += 0.5 * gr.x * t * t / (1.0 + dr * t * 0.5);
		float s = mix(sz.x, sz.y, 1.0 - pow(1.0 - f, 2.2));
		vec3 rt = INV_VIEW_MATRIX[0].xyz; vec3 up = INV_VIEW_MATRIX[1].xyz; vec2 q = VERTEX.xy * s;
		if (frame > 6.5) {                         // a piece of a smoke line from p to p + vel, joined to the next one: both ends drift by the same rule
			vec3 e0 = MODEL_MATRIX[3].xyz; vec3 e = e0 + vel * step(0.0, VERTEX.y); t = max(t - gr.x * step(0.0, VERTEX.y), 0.0); f = t / life; age = f; float w0 = mix(sz.x, sz.y, sqrt(f)); lp = e;      // the far end is a moment younger, exactly as old as the start of the next piece
			e += vec3(sin(e.y * 0.9 + e.z * 0.7) + 0.7, 0.35, cos(e.y * 0.8 + e.x * 0.6)) * 0.22 * t;
			vec3 sd = normalize(cross(normalize(vel + vec3(0.0001)), INV_VIEW_MATRIX[2].xyz) + vec3(0.00001)); p = e + sd * VERTEX.x * w0;
		} else if (frame > 5.5) {                  // streak along its speed
			vec3 v2 = vel * exp(-dr * t) + vec3(0.0, gr.x * t, 0.0); vec3 vd = normalize(v2 + vec3(0.0001));
			vec3 sd = normalize(cross(vd, INV_VIEW_MATRIX[2].xyz) + vec3(0.00001));
			p += sd * q.x * 0.12 + vd * q.y * (0.5 + 0.03 * length(v2));
		} else if (frame > 4.5) {                  // ring flat on the ground
			p += vec3(q.x, 0.0, q.y);
		} else {
			float a = INSTANCE_CUSTOM.w + gr.y * t; float c = cos(a); float n = sin(a); q = vec2(c * q.x - n * q.y, n * q.x + c * q.y);
			p += rt * q.x + up * q.y;
		}
		vc = COLOR; over = 9.0;
		if (frame < 4.5 && grid_half > 1.0) {      // smoke fades where it touches the ground, no cut edge
			vec2 g = (p.xz + grid_half) / 1.6; ivec2 i = ivec2(floor(g)); vec2 w = fract(g);
			float y = mix(mix(texelFetch(height_tex, i, 0).r, texelFetch(height_tex, i + ivec2(1, 0), 0).r, w.x), mix(texelFetch(height_tex, i + ivec2(0, 1), 0).r, texelFetch(height_tex, i + ivec2(1, 1), 0).r, w.x), w.y);
			over = (p.y - y - 0.04) / (0.10 + s * 0.22);
		}
		float fade = smoothstep(0.0, 0.06, f) * (1.0 - smoothstep(0.35, 1.0, f));
		if (em > 0.5) fade = 1.0 - f * f;
		vc.a *= fade;
		em *= 1.0 - f;
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.0));
		UV = VERTEX.xy * vec2(1.0, -1.0) + 0.5;
	}
}
void fragment() {
	if (frame > 6.5) {
		vec2 k = vec2(0.03 + fract((lp.x + lp.z) * 0.31) * 0.05 + UV.x * 0.14, 0.25 + 0.5 * abs(fract((lp.y + lp.x * 0.7) * 0.21) * 2.0 - 1.0)); vec4 t = texture(puff, k); float e = 0.5 - abs(UV.x - 0.5); float gap = texture(puff, vec2(0.30 + 0.15 * fract((lp.x - lp.z) * 0.05), 0.2 + 0.6 * abs(fract((lp.y + lp.x + lp.z) * 0.055) * 2.0 - 1.0))).r; float a = smoothstep(0.0, 0.40, e - (1.0 - t.r) * (0.15 + 0.45 * age)) * vc.a * mix(1.0, smoothstep(0.25, 0.75, gap), min(1.0, 0.35 + age)); vec3 lit = vc.rgb * mix(shade, sun, smoothstep(0.1, 0.75, UV.x)); ALBEDO = lit * a; ALPHA = a;
	} else if (frame > 3.5) {
		float g = texture(glow, UV).a * vc.a * smoothstep(0.0, 0.4, over);
		ALBEDO = vc.rgb * g * (1.0 + em); ALPHA = 0.0;
	} else {
		vec4 t = texture(puff, vec2((UV.x * 0.98 + 0.01 + frame) * 0.25, UV.y));
		vec3 lit = vc.rgb * mix(shade, sun, smoothstep(0.35, 0.85, t.r));
		lit = mix(lit, lit * lit * 1.05, fwd * 0.75);
		float a = t.a * vc.a * smoothstep(0.0, 1.0, over);
		if (em > 0.01) {                           // fire: white-yellow heart, orange, then dark red edges that turn to soot
			float heat = clamp(t.r * 1.25 * (1.0 - age * 1.15) + t.a * 0.25, 0.0, 1.0);
			vec3 flame = mix(vec3(0.55, 0.05, 0.01), vec3(1.0, 0.36, 0.06), smoothstep(0.10, 0.45, heat));
			flame = mix(flame, vec3(1.0, 0.74, 0.34), smoothstep(0.50, 1.0, heat)); flame = mix(flame, flame * flame * vec3(1.0, 0.95, 0.8), fwd * 0.7); float lick = smoothstep(0.30, 0.55, t.r + 0.25 * (1.0 - age));
			lit = mix(vec3(0.055, 0.045, 0.04), flame * (0.45 + em * 0.42) * mix(0.30, 1.0, lick), smoothstep(0.03, 0.30, heat));
			ALBEDO = lit * a; ALPHA = a * mix(1.0, 0.75, heat);
		} else { ALBEDO = lit * a; ALPHA = a; }
	}
}
