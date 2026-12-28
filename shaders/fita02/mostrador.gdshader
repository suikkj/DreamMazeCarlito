shader_type spatial;
render_mode unshaded, shadows_disabled;
// O vidro do relógio visto da rua: leitoso, com a lâmpada atrás e a sujeira de quarenta anos. Só tem a face de fora.
uniform vec3 cor : source_color = vec3(1.0, 0.80, 0.46);
uniform float forca = 1.55;
float h1(ivec2 p) { uint x = uint(p.x + 32768) * 1664525u ^ uint(p.y + 32768) * 1013904223u; x ^= x >> 13u; x *= 1274126177u; x ^= x >> 16u; return float(x & 65535u) / 65535.0; }
float rv(vec2 p) { ivec2 i = ivec2(floor(p)); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + ivec2(1, 0)), f.x), mix(h1(i + ivec2(0, 1)), h1(i + ivec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	if (d > 0.985) { discard; }
	float suj = rv(UV * 9.0) * 0.6 + rv(UV * 31.0) * 0.4;
	float lamp = exp(-dot(p - vec2(0.1, 0.25), p - vec2(0.1, 0.25)) * 1.4);
	float esc = smoothstep(0.35, 0.75, rv(vec2(UV.x * 38.0, UV.y * 3.0))) * smoothstep(0.1, 0.9, UV.y) * 0.22;
	ALBEDO = cor * forca * (0.42 + 0.75 * lamp) * (0.80 + 0.24 * suj) * (1.0 - esc) * (1.0 - 0.45 * smoothstep(0.7, 1.0, d));
}
