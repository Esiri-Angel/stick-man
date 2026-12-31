// Moonlight on a fighter: lighter at the top, in shadow towards the feet, with a faint
// bounce of colour from the floor.
shader_type canvas_item;

uniform float foot = 0.0;
uniform vec4 bounce : source_color = vec4(0.4, 0.5, 1.0, 1.0);
uniform float amount = 1.0;
varying float high;

void vertex() {
	// Where this corner really is, however it was drawn.
	high = (foot - (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y) / 62.0;
}

void fragment() {
	float h = clamp(high, 0.0, 1.0);
	vec3 c = COLOR.rgb;
	vec3 shaded = c * mix(0.74, 1.1, smoothstep(0.0, 0.85, h));
	shaded += bounce.rgb * 0.1 * (1.0 - smoothstep(0.0, 0.45, h)) * COLOR.a;
	COLOR.rgb = mix(c, shaded, amount);
}
