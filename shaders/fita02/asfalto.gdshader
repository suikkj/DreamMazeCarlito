shader_type spatial;
// Rua molhada: asfalto (ou calçada) com poças paradas e a garoa abrindo anéis nelas. Mede no mundo, em metros.
uniform sampler2D cor_tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rel_tex : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rug_tex : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tinta : source_color = vec3(1.0);
uniform float metros = 3.0;
uniform float molhado = 0.55;      // quanto da rua é poça
uniform float garoa = 1.0;
uniform float aneis = 1.0;          // 0 = poça parada, sem chuva abrindo anel (Vila, terraço do Hotel)
uniform float ganho = 1.0;          // clareia a textura (as fotos de asfalto são muito escuras)
varying vec3 pm;
varying vec3 nm;

float h1(ivec2 p) {
	uint x = uint(p.x + 32768) * 1664525u ^ uint(p.y + 32768) * 1013904223u;
	x ^= x >> 13u; x *= 1274126177u; x ^= x >> 16u;
	return float(x & 65535u) / 65535.0;
}
float rv(vec2 p) {
	ivec2 i = ivec2(floor(p)); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + ivec2(1, 0)), f.x), mix(h1(i + ivec2(0, 1)), h1(i + ivec2(1, 1)), f.x), f.y);
}
vec2 anel(vec2 p, float t) {
	ivec2 c = ivec2(floor(p)); vec2 s = vec2(0.0);
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		ivec2 q = c + ivec2(i, j); float k = h1(q); float f = fract(t * (0.7 + 0.5 * k) + k * 7.0);
		vec2 o = vec2(q) + vec2(h1(q + ivec2(17, 3)), h1(q + ivec2(5, 29))) - p; float d = length(o);
		float w = smoothstep(0.05, 0.0, abs(d - f * 0.75)) * (1.0 - f);
		s += (d > 0.001 ? o / d : vec2(0.0)) * w * sin((d - f * 0.75) * 60.0);
	}
	return s;
}
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nm = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec2 uv = pm.xz / metros;
	float n = rv(pm.xz * 0.13) * 0.55 + rv(pm.xz * 0.41 + 7.0) * 0.30 + rv(pm.xz * 1.7) * 0.15;
	float borda = 1.0 - molhado * 0.72;
	float poca = smoothstep(borda, borda + 0.05, n) * step(0.7, nm.y);
	float umido = smoothstep(borda - 0.22, borda, n);
	vec3 a = min(texture(cor_tex, uv).rgb * tinta * ganho, vec3(0.9));
	ALBEDO = a * mix(mix(0.80, 0.52, umido), 0.30, poca);
	ROUGHNESS = mix(texture(rug_tex, uv).g * mix(0.72, 0.42, umido), 0.075, poca);
	SPECULAR = 0.5;
	vec2 r = (texture(rel_tex, uv).xy * 2.0 - 1.0) * 0.9 * (1.0 - poca);
	float perto = 1.0 - smoothstep(6.0, 16.0, length(pm - CAMERA_POSITION_WORLD));
	if (poca * aneis > 0.01 && perto > 0.01) { r += (anel(pm.xz * 3.1, TIME * garoa) + anel(pm.xz * 4.7 + 11.0, TIME * garoa * 1.13)) * 0.16 * poca * perto * aneis; }
	r += vec2(rv(pm.xz * 2.3 + TIME * 0.3) - 0.5, rv(pm.xz * 2.3 + 19.0 - TIME * 0.27) - 0.5) * 0.010 * poca;
	vec3 nw = nm.y > 0.7 ? normalize(vec3(r.x, 1.0, r.y)) : nm;
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
}
