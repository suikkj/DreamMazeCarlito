shader_type canvas_item;
// Tela desligada: o vidro escuro do tubo devolve quem está na frente dele, e guarda a marca de uma mão que encostou por dentro.
uniform sampler2D sala : source_color, filter_linear, repeat_disable;
uniform float forca : hint_range(0.0, 1.0) = 0.0;
uniform float resto : hint_range(0.0, 1.0) = 0.0;                 // fósforo ainda aceso
uniform float marca : hint_range(0.0, 1.0) = 0.0;                 // embaçado em volta da mão
uniform vec2 onde_mao = vec2(0.29, 0.40);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float cap(vec2 p, vec2 a, vec2 b, float r) { vec2 q = p - a, d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
// mão direita aberta, vista por quem está de fora; y para cima, 1 = altura da mão
float mao(vec2 p) {
	float d = cap(p, vec2(-0.02, -0.24), vec2(0.0, -0.05), 0.155);
	d = min(d, cap(p, vec2(-0.135, 0.02), vec2(-0.20, 0.31), 0.036));
	d = min(d, cap(p, vec2(-0.05, 0.08), vec2(-0.075, 0.42), 0.040));
	d = min(d, cap(p, vec2(0.04, 0.08), vec2(0.045, 0.45), 0.041));
	d = min(d, cap(p, vec2(0.12, 0.04), vec2(0.155, 0.40), 0.040));
	return min(d, cap(p, vec2(0.10, -0.24), vec2(0.30, 0.02), 0.043));
}
void fragment() {
	vec2 c = UV * 2.0 - 1.0, k = c * (1.0 + 0.075 * dot(c.yx, c.yx) * vec2(0.55, 0.9));
	vec2 uv = vec2(0.5 - k.x * 0.5, 0.5 + k.y * 0.5);
	vec3 s = vec3(0.0);
	for (int i = 0; i < 9; i++) { vec2 o = vec2(float(i % 3) - 1.0, float(i / 3) - 1.0); s += texture(sala, uv + o * vec2(0.0016, 0.0028)).rgb + texture(sala, uv + vec2(0.007, 0.004) + o * 0.002).rgb * 0.22; }
	s /= 9.0;
	float r = length(max(abs(k) - vec2(0.90, 0.86), 0.0)) / 0.10, borda = 1.0 - smoothstep(0.85, 1.05, r);
	vec3 vidro = vec3(0.013, 0.016, 0.017) * (1.2 - 0.5 * length(c)) + vec3(0.05, 0.06, 0.06) * smoothstep(0.9, 0.0, distance(c, vec2(-0.62, -0.78))) * 0.35;
	float po = step(0.9965, h(floor(UV * vec2(620.0, 350.0)))) * 0.05;
	vec3 f = vidro + s * forca + po * (0.3 + s) + vec3(0.10, 0.13, 0.16) * resto * (0.6 + 0.4 * sin(UV.y * 900.0)) * exp(-dot(c, c) * 1.6);
	vec2 q = (UV - onde_mao) * vec2(16.0 / 9.0, -1.0) / 0.40;
	float g = n(q * 9.0) * 0.5 + n(q * 34.0) * 0.5;
	float nevoa = smoothstep(0.78, 0.30, length(q * vec2(1.15, 0.92)) + (g - 0.5) * 0.30);
	float m = mao(q) + (g - 0.5) * 0.018;
	float seca = smoothstep(-0.004, 0.020, m) * 0.92 + 0.08 * g;                      // onde a pele encostou não há bafo
	f += vec3(0.115, 0.125, 0.135) * nevoa * seca * marca * smoothstep(1.0 - marca, 1.0 - marca + 0.35, g * 0.8 + 0.35);
	COLOR = vec4(f * borda, 1.0);
}
