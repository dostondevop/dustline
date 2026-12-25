// Colour of a meadow: patches of green and dry yellow. The ground and the grass on it use the same, so tufts melt into the ground.
uniform vec3 mead_g = vec3(0.084, 0.110, 0.028);
uniform vec3 mead_y = vec3(0.178, 0.156, 0.050);
uniform float mead_mix = 0.5;                         // 0 all green, 1 all dry
uniform vec3 crop = vec3(0.27, 0.20, 0.085);          // what grows on the fields
const float ROWS = 4.2;                               // rows of the fields: phase = (0.35 x + z) * ROWS, one row every 1.41 m
const vec2 ROW_X = vec2(0.33035, 0.94386);            // across the rows
float row_phase(vec2 p) { return (p.x * 0.35 + p.y) * ROWS; }
// Winter: 1 where the snow has blown away and the ground shows through in flakes.
float thaw(vec4 big, vec4 mid, float fine, float soft) { return smoothstep(0.530 - soft, 0.600 + soft, big.g * 0.50 + mid.r * 0.24 + fine * 0.26); }
vec3 meadow(vec2 p, vec4 big, vec4 mid, float veg) {
	float d = big.b * 0.55 + mid.g * 0.30 + big.r * 0.25 - 0.55 - (veg - 0.5) * 0.16 + (mead_mix - 0.5);
	return mix(mead_g, mead_y, smoothstep(-0.24, 0.28, d)) * (0.78 + 0.44 * mid.r);
}
