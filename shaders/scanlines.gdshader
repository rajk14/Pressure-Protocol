shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.12;

void fragment() {
	float scanline = sin(FRAGCOORD.y * 1.5) * 0.5 + 0.5;
	scanline = pow(scanline, 1.5);
	COLOR = vec4(0.0, 0.0, 0.0, scanline * intensity);
}
