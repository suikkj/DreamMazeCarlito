shader_type spatial;
render_mode diffuse_burley;
// Areia das dunas e da beira. Cor do vértice: R = pisado, G = capim, B = molhado. Ondinhas de vento, brilho de grão e, na clareira
// do marco, o funil por onde ela escorre (escoa 0..1).
uniform sampler2D areia : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relevo : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D umida : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tinta : source_color = vec3(1.0);
uniform vec4 funil = vec4(0.0);          // x, z, meia largura, meio comprimento da boca (retângulo)
uniform vec2 ladeira = vec2(1.7, 0.5);   // alcance da ladeira em volta da boca e queda na beira
uniform float escoa : hint_range(0.0, 1.0) = 0.0;
uniform bool cor_vertice = true;
varying vec3 pm;
varying vec3 nm;
uint em(ivec2 p) { uint x = uint(p.x + 70000) * 1664525u ^ uint(p.y + 70000) * 1013904223u; x ^= x >> 13u; x *= 1274126177u; return x ^ (x >> 16u); }
float rv(vec2 p) {
	ivec2 i = ivec2(floor(p)); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	vec4 v = vec4(float(em(i) & 65535u), float(em(i + ivec2(1, 0)) & 65535u), float(em(i + ivec2(0, 1)) & 65535u), float(em(i + ivec2(1, 1)) & 65535u)) / 65535.0;
	return mix(mix(v.x, v.y, f.x), mix(v.z, v.w, f.x), f.y);
}
void vertex() {
	pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nm = normalize(mat3(MODEL_MATRIX) * NORMAL);
	if (funil.z > 0.0 && escoa > 0.0) {
		vec2 q = pm.xz - funil.xy;
		vec2 f = max(abs(q) - funil.zw, 0.0) * sign(q);
		float d = length(f) / ladeira.x;
		if (d < 1.0) {
			float s = 1.0 - d;
			VERTEX.y -= ladeira.y * escoa * s * s * (3.0 - 2.0 * s);
			nm = normalize(nm - vec3(f.x, 0.0, f.y) / max(length(f), 0.01) * ladeira.y / ladeira.x * escoa * 6.0 * s * d);
		}
	}
}
void fragment() {
	vec4 v = cor_vertice ? COLOR : vec4(0.5, 0.0, 0.0, 1.0);
	vec2 p = pm.xz;
	float some = 0.0;
	if (funil.z > 0.0 && escoa > 0.0) {      // a boca abre do meio para as beiras, com a areia escorrendo na borda
		vec2 q = abs(p - funil.xy) / funil.zw;
		float a = max(q.x, q.y);
		float ab = smoothstep(0.25, 0.98, escoa) * 1.02;
		if (a < ab - 0.10 * (1.0 - escoa) * rv(p * 9.0)) discard;
		some = smoothstep(0.35, 0.0, a - ab) * step(0.001, ab);
	}
	float dist = length(VERTEX);
	vec3 a = texture(areia, p / 2.3).rgb;
	vec3 b = texture(areia, p.yx / 7.9 + 0.31).rgb;
	float macro = rv(p * 0.085) * 0.6 + rv(p * 0.31 + 9.0) * 0.4;
	vec3 c = mix(a, b, 0.45) * tinta * mix(0.80, 1.16, macro);
	// ondinhas de vento: linhas tortas, atravessadas à brisa; somem onde se pisa, na ladeira e de longe
	vec2 dir = normalize(vec2(0.30, 1.0));
	float w = dot(p, dir) + 0.22 * rv(p * 0.7) + 0.55 * rv(p * 0.23 + 4.0) + 0.05 * rv(p * 3.1);
	float fr = 38.0;
	float amp = (1.0 - v.r * 0.85) * (1.0 - v.b) * smoothstep(0.80, 0.97, nm.y) * smoothstep(0.30, 0.55, rv(p * 0.16 + 21.0)) * (1.0 - smoothstep(9.0, 30.0, dist));
	float on = sin(w * fr);
	vec3 n = normalize(nm + vec3(dir.x, 0.0, dir.y) * -cos(w * fr) * 0.30 * amp);
	c *= 1.0 + 0.12 * on * amp;
	vec3 tn = texture(relevo, p / 2.3).rgb * 2.0 - 1.0;
	n = normalize(n + vec3(tn.x, 0.0, -tn.y) * 0.55 * (1.0 - smoothstep(14.0, 45.0, dist)));
	// pisoteado: covinhas
	float cov = rv(p * 5.3) * rv(p * 4.1 + 7.0);
	c *= 1.0 - v.r * 0.30 * smoothstep(0.25, 0.60, cov) * (1.0 - smoothstep(12.0, 30.0, dist));
	c = mix(c, c * vec3(0.62, 0.70, 0.52), v.g * 0.45);
	vec3 mo = texture(umida, p / 3.1).rgb * vec3(0.52, 0.50, 0.47);
	float lamina = v.b * smoothstep(0.35, 0.75, rv(p * vec2(0.18, 0.55)));
	c *= 1.0 - 0.25 * some;
	ALBEDO = mix(c, mo, v.b * 0.9);
	NORMAL = normalize((VIEW_MATRIX * vec4(mix(n, vec3(0.0, 1.0, 0.0), lamina * 0.85), 0.0)).xyz);
	ROUGHNESS = mix(0.93, mix(0.55, 0.16, lamina), v.b);
	SPECULAR = mix(0.25, 0.55, v.b);
	// grão que pisca quando a luz bate
	uint g = em(ivec2(floor(p * 260.0)));
	EMISSION = vec3(0.9, 0.95, 1.0) * float(g > 4287000000u) * (1.0 - v.b) * 0.22 * (1.0 - smoothstep(2.0, 7.0, dist)) * step(0.6, fract(dot(VIEW, vec3(23.1, 41.7, 11.3)) * 3.0));
}
