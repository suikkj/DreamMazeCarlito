shader_type canvas_item;
// Chuvisco que come a imagem de baixo para cima, como quem grava por cima. forca 0..1.
uniform float forca : hint_range(0.0, 1.0) = 0.1;

float h(vec2 p) {
	uvec2 q = uvec2(ivec2(p) + 4096) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	return float(n & 0xffffffu) / 16777215.0;
}

void fragment() {
	float q = floor(TIME * 18.0);
	float g = h(floor(UV * vec2(260.0, 195.0)) + vec2(q * 5.0, q * 11.0));
	float linha = h(vec2(floor(UV.y * 195.0), q));
	float come = smoothstep(1.02 - forca * 1.12, 1.10 - forca * 1.12, UV.y + (linha - 0.5) * 0.10);
	float fio = step(0.988, linha) * 0.35;
	float a = clamp(come + fio + forca * 0.12 * g, 0.0, 1.0);
	COLOR = vec4(vec3(g * g * 0.85) * vec3(0.92, 0.96, 1.0), a);
}
