// Colour of a meadow: patches of green and dry yellow. The ground and the grass on it use the same, so tufts melt into the ground.
uniform vec3 mead_g = vec3(0.084, 0.110, 0.028);
uniform vec3 mead_y = vec3(0.178, 0.156, 0.050);
uniform float mead_mix = 0.5;                         // 0 all green, 1 all dry
vec3 meadow(vec2 p, vec4 big, vec4 mid, float veg) {
	float d = big.b * 0.55 + mid.g * 0.30 + big.r * 0.25 - 0.55 - (veg - 0.5) * 0.16 + (mead_mix - 0.5);
	return mix(mead_g, mead_y, smoothstep(-0.24, 0.28, d)) * (0.78 + 0.44 * mid.r);
}
