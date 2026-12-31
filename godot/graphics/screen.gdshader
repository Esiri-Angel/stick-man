// The last touch over the whole game: glow, colour grade, shock waves and the
// jolt of a heavy hit.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float glow = 0.5;
uniform float grade = 1.0;
uniform float aberration = 0.0;
uniform float blur = 0.0;
// Where the last hit landed, in screen UV.
uniform vec2 hit_at = vec2(0.5);
// x, y: middle in UV. z: radius. w: strength.
uniform vec4 wave_a = vec4(0.0);
uniform vec4 wave_b = vec4(0.0);
// Shimmering hot air. x, y: middle in UV. z: radius. w: strength.
uniform vec4 heat = vec4(0.0);
// The colour of the last big blow, washed over the shadows.
uniform vec4 wash : source_color = vec4(0.0);
uniform float aspect = 1.777;

vec2 push(vec2 uv, vec4 wave) {
	if (wave.w <= 0.0) {
		return vec2(0.0);
	}
	vec2 from = (uv - wave.xy) * vec2(aspect, 1.0);
	float d = length(from);
	float band = 1.0 - smoothstep(0.0, 0.055, abs(d - wave.z));
	return normalize(from + vec2(0.0001)) * band * wave.w * vec2(1.0 / aspect, 1.0);
}

vec3 bright(vec2 uv, float lod) {
	vec3 c = textureLod(screen, uv, lod).rgb;
	float light = max(c.r, max(c.g, c.b));
	return c * smoothstep(0.68, 1.0, light);
}

void fragment() {
	vec2 uv = SCREEN_UV - push(SCREEN_UV, wave_a) - push(SCREEN_UV, wave_b);
	if (heat.w > 0.0) {
		float near = 1.0 - smoothstep(0.0, heat.z, length((uv - heat.xy) * vec2(aspect, 1.0)));
		uv += vec2(sin(uv.y * 95.0 - TIME * 13.0), cos(uv.x * 70.0 + TIME * 9.0) * 0.5) * near * heat.w;
	}
	vec2 out_from = uv - hit_at;
	vec3 c;
	c.r = textureLod(screen, uv + out_from * aberration, 0.0).r;
	c.g = textureLod(screen, uv, 0.0).g;
	c.b = textureLod(screen, uv - out_from * aberration, 0.0).b;
	if (blur > 0.0) {
		vec3 sum = c;
		for (int i = 1; i < 6; i++) {
			sum += textureLod(screen, uv - out_from * blur * float(i), 0.0).rgb;
		}
		c = sum / 6.0;
	}
	if (glow > 0.0) {
		vec2 px = SCREEN_PIXEL_SIZE;
		vec3 g = vec3(0.0);
		for (int i = 0; i < 4; i++) {
			vec2 o = vec2(i < 2 ? -1.0 : 1.0, (i == 0 || i == 2) ? -1.0 : 1.0);
			g += bright(uv + o * px * 3.0, 2.0) * 0.5;
			g += bright(uv + o * px * 9.0, 3.5) * 0.35;
			g += bright(uv + o * px * 24.0, 5.0) * 0.25;
		}
		// Screen blend: halos spread into the dark without burning out what is already bright.
		c += clamp(g * 0.25 * glow, 0.0, 1.0) * (1.0 - c);
	}
	// Cool shadows, warm lights, a little more contrast.
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 tinted = c * mix(vec3(0.90, 0.96, 1.14), vec3(1.02, 1.0, 0.985), smoothstep(0.1, 0.8, l));
	tinted = (tinted - 0.5) * 1.07 + 0.5;
	tinted = mix(vec3(dot(tinted, vec3(0.299, 0.587, 0.114))), tinted, 1.12);
	c = mix(c, tinted, grade);
	c += wash.rgb * wash.a * (1.0 - l) * 0.35;
	vec2 v = (SCREEN_UV - 0.5) * vec2(1.0, 0.9);
	c *= 1.0 - dot(v, v) * 0.55 * grade;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
