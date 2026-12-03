shader_type canvas_item;
// Fundo do menu: fita virgem, ruído, scanlines e uma faixa vermelha à deriva.

uniform float time_offset = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float t = TIME + time_offset;
	vec2 c = uv - 0.5;

	float n = noise(uv * vec2(420.0, 260.0) + vec2(t * 12.0, t * 3.0));
	n += noise(uv * vec2(90.0, 60.0) - vec2(t * 2.0, 0.0)) * 0.7;

	vec3 base = vec3(0.018, 0.022, 0.016);
	vec3 col = base + vec3(0.035, 0.042, 0.030) * n;

	// scanlines
	float sl = 0.88 + 0.12 * sin(uv.y * 880.0);
	col *= sl;

	// banda vertical à deriva, levemente vermelha
	float band = smoothstep(0.10, 0.0, abs(uv.y - fract(t * 0.035 + 0.2)));
	col += vec3(0.16, 0.02, 0.015) * band * 0.35;

	// chiado fino
	col += (hash(uv * vec2(1280.0, 720.0) + t * 47.0) - 0.5) * 0.035;

	// vinheta
	float v = smoothstep(0.95, 0.30, length(c));
	col *= mix(1.0, v, 0.75);

	// borda superior/inferior mais escura (letterbox de fita)
	col *= smoothstep(0.0, 0.06, uv.y) * smoothstep(1.0, 0.94, uv.y);

	COLOR = vec4(col, 0.22);
}
