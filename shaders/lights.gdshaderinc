// Every lamp in the game is drawn into one picture seen from above. Reading it costs one sample,
// so hundreds of headlights run even without a gaming graphics card.
global uniform sampler2D light_tex : filter_linear, repeat_disable;
global uniform vec4 light_rect;   // centre x, centre z, half size, darkness 0..1
vec3 lamp_light(vec3 wp, float above, vec3 wn) {
	vec2 uv = (wp.xz - light_rect.xy) / (2.0 * light_rect.z) + 0.5;
	vec2 e = smoothstep(vec2(0.0), vec2(0.03), uv) * smoothstep(vec2(1.0), vec2(0.97), uv);
	vec3 l = texture(light_tex, uv).rgb;
	float px = 0.004;
	float lx = dot(texture(light_tex, uv + vec2(px, 0.0)).rgb - texture(light_tex, uv - vec2(px, 0.0)).rgb, vec3(0.33));
	float lz = dot(texture(light_tex, uv + vec2(0.0, px)).rgb - texture(light_tex, uv - vec2(0.0, px)).rgb, vec3(0.33));
	float side = clamp(0.75 + dot(wn.xz, vec2(lx, lz)) * 6.0, 0.35, 1.8);   // surfaces turned to the lamp are brighter
	vec3 q = l * l * 2.6; q /= 1.0 + max(q.r, max(q.g, q.b)) * 0.95;      // many lamps together never burn out
	return q * e.x * e.y * mix(side, 1.0, wn.y * wn.y) * exp(-max(above - 1.6, 0.0) * 0.42);
}
