shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float aberration : hint_range(0.0, 10.0) = 1.5;
uniform float scan_intensity : hint_range(0.0, 0.5) = 0.12;
uniform float flicker : hint_range(0.0, 0.1) = 0.015;
uniform float curvature : hint_range(1.0, 20.0) = 6.0;
uniform float vignette_str : hint_range(0.0, 2.0) = 0.6;
uniform float noise_amount : hint_range(0.0, 0.5) = 0.02;

vec2 curve_uv(vec2 uv, float c) {
	uv = uv * 2.0 - 1.0;
	vec2 off = abs(uv.yx) / c;
	uv += uv * off * off;
	return uv * 0.5 + 0.5;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = curve_uv(SCREEN_UV, curvature);

	// Out-of-bounds = black border (no return, use else branch)
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		float ab = aberration * 0.001;
		float r = texture(screen_texture, vec2(uv.x + ab, uv.y)).r;
		float g = texture(screen_texture, uv).g;
		float b = texture(screen_texture, vec2(uv.x - ab, uv.y)).b;
		vec3 col = vec3(r, g, b);

		// Scanlines
		col -= sin(uv.y * 800.0) * scan_intensity;
		// Flicker
		col += flicker * sin(TIME * 12.0 + uv.y * 5.0);
		// Vignette
		col *= 1.0 - length(uv - 0.5) * vignette_str;
		// Noise
		col += (hash(uv + TIME * 0.01) - 0.5) * noise_amount;

		COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
	}
}
