shader_type spatial;
render_mode cull_back, diffuse_burley, specular_disabled;
// Verso de papel do visor de documentos (a18): o verso é a própria folha — sem
// texto legível, com a tinta da frente atravessando espelhada (como no papel
// de verdade visto de trás), grão, manchas (foxing), marcas de dobra em três e
// borda gasta. A cor do papel acompanha o design: amostra da frente em mip alto
// + `paper_tint` (vindo do GDScript, média da borda), então funciona em papel
// branco, em nota adesiva amarela e em mural escuro.
//
// O QuadMesh do verso é `flip_faces = true`: o UV dele é o mesmo da frente (o
// que espelha a imagem na tela é a própria face invertida), então amostrar
// `front_tex` no MESMO UV = ver a tinta através do papel, no lugar físico
// certo. A tinta atravessa fraca (`bleed`) e nunca legível.

uniform sampler2D front_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 paper_tint : source_color = vec4(0.80, 0.76, 0.66, 1.0);
uniform float bleed : hint_range(0.0, 0.5) = 0.20;
uniform float seed = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21) + seed * 7.13);
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.52;
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = p * 2.07 + vec2(3.1, 1.7);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec3 fm = texture(front_tex, UV).rgb;
	// cor local do papel = frente em mip 8 (quase a média da folha: a tinta some) puxada
	// para a cor da borda; comparar o pixel com ELA dá a forma nítida da tinta
	vec3 local = textureLod(front_tex, UV, 8.0).rgb;
	vec3 base = mix(local, paper_tint.rgb, 0.40);
	base = clamp(base * 1.04, vec3(0.0), vec3(1.0));

	// tinta da frente atravessando: quanto a frente foge do papel naquele ponto
	float dev = clamp(length(fm - local) * 1.6, 0.0, 1.0);
	vec3 ink = mix(base, min(base, vec3(0.24, 0.22, 0.20)), 0.62);
	vec3 col = mix(base, ink, dev * bleed);

	// grão do papel + fibras horizontais (papel é mais áspero no sentido da fibra)
	float g = fbm(UV * vec2(160.0, 200.0) + 11.0) - 0.5;
	float fib = vnoise(UV * vec2(430.0, 74.0) + 5.0) - 0.5;
	float fib2 = vnoise(UV * vec2(90.0, 26.0) + 17.0) - 0.5;
	col *= 1.0 + g * 0.085 + fib * 0.045 + fib2 * 0.035;

	// manchas / foxing (baixa frequência)
	float st = smoothstep(0.52, 0.86, fbm(UV * vec2(3.4, 4.8) + 23.0));
	col = mix(col, col * vec3(0.88, 0.80, 0.64), st * 0.42);

	// marcas de dobra: carta dobrada em três + ao meio, com realce ao lado; a
	// linha treme um pouco (vincos e fibras) e esmaece ao longo do comprimento
	float w = 0.0016;
	float wob1 = (vnoise(vec2(UV.x * 11.0, 1.3 + seed)) - 0.5) * 0.005;
	float wob2 = (vnoise(vec2(UV.x * 9.0, 4.1 + seed)) - 0.5) * 0.005;
	float wob3 = (vnoise(vec2(UV.y * 10.0, 7.7 + seed)) - 0.5) * 0.005;
	float d1 = (UV.y - (0.3333 + wob1)) / w;
	float d2 = (UV.y - (0.6667 + wob2)) / w;
	float d3 = (UV.x - (0.5 + wob3)) / w;
	float fade1 = 0.55 + 0.45 * vnoise(vec2(UV.x * 6.0, 2.2));
	float fade2 = 0.55 + 0.45 * vnoise(vec2(UV.x * 5.0, 8.4));
	float fade3 = 0.55 + 0.45 * vnoise(vec2(UV.y * 5.0, 3.9));
	float crease = exp(-d1 * d1) * fade1 + exp(-d2 * d2) * fade2 + exp(-d3 * d3) * 0.6 * fade3;
	col = mix(col, col * 0.84, clamp(crease, 0.0, 1.0) * 0.62);
	float h1 = (UV.y - (0.3333 + wob1 + w * 2.2)) / (w * 1.3);
	float h2 = (UV.y - (0.6667 + wob2 + w * 2.2)) / (w * 1.3);
	float hi = exp(-h1 * h1) * fade1 + exp(-h2 * h2) * fade2;
	col = mix(col, min(col * 1.07 + 0.015, vec3(1.0)), clamp(hi, 0.0, 1.0) * 0.35);

	// borda gasta
	float e = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	col *= mix(0.84, 1.0, smoothstep(0.0, 0.030, e));

	ALBEDO = col;
	ROUGHNESS = 1.0;
}
