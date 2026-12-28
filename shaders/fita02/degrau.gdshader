shader_type spatial;
render_mode cull_back;
// Degraus da escada rolante. Cada instância é um degrau; "desloca" (em degraus) faz a esteira andar.
// O espaço é o da escada: x para os lados, -z subindo, origem na borda de baixo.
uniform float comp = 10.0;
uniform float alt = 6.0;
uniform float curva = 1.1;          // trecho em que a rampa nasce e morre
uniform float n = 30.0;
uniform float passo = 0.405;
uniform float ini = -0.8;
uniform float desloca = 0.0;
uniform vec4 cor : source_color = vec4(0.42, 0.44, 0.46, 1.0);
uniform vec4 borda : source_color = vec4(0.86, 0.66, 0.12, 1.0);

float altura(float s) {
	float k = alt / (comp - curva);
	if (s <= 0.0) { return 0.0; }
	if (s < curva) { return k * s * s / (2.0 * curva); }
	if (s < comp - curva) { return k * (s - curva * 0.5); }
	if (s < comp) { float q = comp - s; return alt - k * q * q / (2.0 * curva); }
	return alt;
}

void vertex() {
	float s = ini + mod(INSTANCE_CUSTOM.x + desloca, n) * passo;
	VERTEX += vec3(0.0, altura(s), -s);
}

void fragment() {
	float r = abs(fract(UV.x * 34.0) - 0.5) * 2.0;           // ranhuras do piso e do espelho
	float larga = fwidth(UV.x * 34.0);
	float sulco = mix(smoothstep(0.25, 0.62, r), 0.55, clamp(larga * 1.6 - 0.35, 0.0, 1.0));
	float beira = step(0.5 - abs(UV.x - 0.5), 0.028) + step(UV.y, 0.055);
	ALBEDO = mix(cor.rgb * mix(0.26, 1.0, sulco), borda.rgb, clamp(beira, 0.0, 1.0));
	METALLIC = mix(0.65, 0.0, clamp(beira, 0.0, 1.0));
	ROUGHNESS = 0.42;
	AO = mix(0.55, 1.0, sulco);
}
