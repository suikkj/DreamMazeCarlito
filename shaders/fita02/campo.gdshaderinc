// Campo do final: o que o chão, o fio de grama e a flor têm em comum. Mesma altura, mesmo vento, mesma cor.
global uniform float f02_tempo;
global uniform vec4 f02_pisada;                                 // xyz de quem anda, w = raio
uniform sampler2D relevo : filter_linear, repeat_disable;       // altura em metros, quadrado centrado na Crisálida
uniform float relevo_lado = 220.0;
uniform float vento : hint_range(0.0, 1.5) = 1.0;
uniform vec4 buracos[5];                                        // x, z, raio, quanto sobra da grama ali

float h01(ivec2 p) {                                            // inteiro: o passe de profundidade e o de cor concordam
	uvec2 q = uvec2(p + 1048576) * uvec2(1597334677u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334677u;
	n ^= n >> 15u; n *= 2246822519u; n ^= n >> 13u;
	return float(n & 16777215u) / 16777215.0;
}
float rv(vec2 p) {
	ivec2 i = ivec2(floor(p)); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h01(i), h01(i + ivec2(1, 0)), f.x), mix(h01(i + ivec2(0, 1)), h01(i + ivec2(1, 1)), f.x), f.y);
}
float altura(vec2 q) { return textureLod(relevo, q / relevo_lado + 0.5, 0.0).r; }
float rajada(vec2 q) {                                          // faixas que correm pelo gramado
	vec2 w = vec2(0.86, 0.51), u = vec2(dot(q, w), dot(q, vec2(-w.y, w.x)));
	u.x -= f02_tempo * 4.6;
	return smoothstep(0.44, 0.78, rv(u * vec2(0.095, 0.034)) * 0.62 + rv(u * vec2(0.24, 0.09) + 9.0) * 0.38) * vento;
}
float sol_nuvem(vec2 q) { return mix(0.76, 1.0, smoothstep(0.20, 0.42, rv((q + vec2(f02_tempo * 2.4, f02_tempo * 1.2)) * 0.0115 + 3.0))); }
vec3 cor_do_gramado(vec2 q) {
	float a = rv(q * 0.050) * 0.55 + rv(q * 0.21 + 5.0) * 0.45, b = rv(q * 1.15 + 11.0);
	vec3 c = mix(vec3(0.105, 0.250, 0.014), vec3(0.205, 0.400, 0.028), smoothstep(0.25, 0.75, a));
	c = mix(c, vec3(0.30, 0.41, 0.05), smoothstep(0.60, 0.95, b) * 0.25);
	return c * (0.88 + 0.24 * b);
}
float sobra(vec2 q) {                                           // grama pisada ou cortada perto das coisas
	float s = 1.0;
	for (int i = 0; i < 5; i++) s = min(s, mix(buracos[i].w, 1.0, smoothstep(buracos[i].z * 0.86, buracos[i].z * 1.18, distance(q, buracos[i].xy))));
	return s;
}
