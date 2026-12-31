// The cheap version for Medium: only darker corners, without reading the screen.
shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec2 v = (UV - 0.5) * vec2(1.0, 0.9);
	COLOR = vec4(0.02, 0.02, 0.08, clamp(dot(v, v) * 0.85, 0.0, 0.55));
}
