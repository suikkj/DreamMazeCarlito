shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Céu e horizonte pintados na parede curva (UV.x = azimute, UV.y = altura). De longe vale a pintura; de perto cada pincelada é
// refeita aqui, em metros: uma cor por pincelada, risco de cerda e tinta acumulada na borda. Quando o facho do farol passa, a
// tinta acende e as emendas aparecem. apaga = 1: onde não tem teto nem céu.
uniform sampler2D tinta : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D massa : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float forca = 1.0;
uniform float apaga : hint_range(0.0, 1.0) = 0.0;
uniform mat4 farol_inv = mat4(1.0);      // mundo -> lanterna (o facho sai em -Z)
uniform float farol = 0.0;
varying vec3 pm;
uint em(ivec2 p, int s) { uint x = uint(p.x + 70000) * 1664525u ^ uint(p.y + 70000) * 1013904223u ^ uint(s) * 374761393u; x ^= x >> 13u; x *= 1274126177u; return x ^ (x >> 16u); }
float ac(ivec2 p, int s) { return float(em(p, s) & 65535u) / 65535.0; }
float rv(vec2 p, int s) { ivec2 i = ivec2(floor(p)); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(ac(i, s), ac(i + ivec2(1, 0), s), f.x), mix(ac(i + ivec2(0, 1), s), ac(i + ivec2(1, 1), s), f.x), f.y); }
// uma camada de pinceladas de tam metros; devolve cor e, em a, quanto a camada cobre
vec4 pincel(vec2 m, vec2 tam, int s, vec2 uv) {
	m.y += tam.y * 0.9 * (rv(m * vec2(0.55, 0.9) / tam.x, s + 9) - 0.5) * 2.0;
	int lin = int(floor(m.y / tam.y));
	float des = ac(ivec2(lin, 7), s) * 5.0;
	float x = m.x / tam.x + des;
	int col = int(floor(x));
	ivec2 id = ivec2(col, lin);
	float a = ac(id, s + 1);
	vec2 c = vec2((float(col) + 0.35 + 0.3 * a - des) * tam.x, (float(lin) + 0.5) * tam.y);
	vec2 d = c - m;
	vec3 k = textureLod(tinta, uv + vec2(d.x * 0.001474, -d.y * 0.0057), 0.0).rgb;
	float fx = fract(x);
	float fy = fract(m.y / tam.y);
	float cerda = rv(vec2(m.x / tam.x * 1.6 + a * 31.0, m.y / tam.y * 13.0), s + 2);
	k *= (0.86 + 0.28 * ac(id, s + 3)) * (0.80 + 0.40 * cerda);
	k *= 1.0 + 0.22 * smoothstep(0.80, 0.97, fy) - 0.20 * smoothstep(0.16, 0.0, fy);         // beira grossa em cima, sombra embaixo
	float cobre = step(0.30, ac(id, s + 4)) * smoothstep(0.0, 0.05, fx) * (1.0 - smoothstep(0.72 + 0.25 * cerda, 1.0, fx + 0.12 * cerda));
	return vec4(k, cobre);
}
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = texture(tinta, UV).rgb;
	float d = distance(pm, CAMERA_POSITION_WORLD);
	float perto = 1.0 - smoothstep(10.0, 46.0, d);
	if (perto > 0.0) {
		vec2 m = vec2(atan(pm.z - 22.0, pm.x) * 108.0, pm.y);
		vec4 g = pincel(m, vec2(1.70, 0.30), 11, UV);
		vec4 h = pincel(m + 3.3, vec2(0.95, 0.17), 23, UV);
		vec4 f = pincel(m + 7.7, vec2(0.46, 0.085), 41, UV);
		vec3 p = g.rgb;
		p = mix(p, h.rgb, h.a);
		p = mix(p, f.rgb, f.a * (1.0 - smoothstep(4.0, 16.0, d)));
		p *= 0.90 + 0.20 * dot(texture(massa, m * 0.6).rgb, vec3(0.333)) * 1.6;
		// chapa de compensado por baixo: emenda a cada 2,44 m, prego
		float ex = abs(fract(m.x / 2.44) - 0.5) * 2.44;
		p *= 1.0 - 0.55 * smoothstep(0.012, 0.003, 1.22 - ex);
		vec2 pr = vec2(1.22 - ex - 0.045, (fract(m.y / 0.40) - 0.5) * 0.40);
		p = mix(p, p * 0.45, smoothstep(0.011, 0.006, length(pr)));
		c = mix(c, p, perto);
	}
	vec3 l = (farol_inv * vec4(pm, 1.0)).xyz;
	float z = max(-l.z, 0.01);
	float lam = farol * step(l.z, 0.0) * smoothstep(0.115, 0.05, abs(l.x) / z) * smoothstep(0.86, 0.60, abs(l.y) / z);
	ALBEDO = (c * forca + (c * 3.2 + vec3(0.035, 0.033, 0.026)) * lam) * (1.0 - apaga);
}
