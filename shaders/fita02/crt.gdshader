shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_schlick_ggx;
// Tela de tubo dos gabinetes (scripts/fita02/gabinete.gd).
// O jogo é a imagem acesa (EMISSION); o vidro é o material de verdade: preto, liso, e por isso
// pega o brilho das luzes da sala sem nada a mais. `reflexo` é a sala refletida no vidro.
// Linha de varredura e máscara somem sozinhas quando a tela não tem pixel para elas: sem moiré.

uniform sampler2D tela : source_color, filter_linear, repeat_disable;
uniform sampler2D reflexo : source_color, filter_linear, repeat_disable, hint_default_transparent;
uniform vec2 uv_ini = vec2(0.0);          // pedaço do atlas que o modelo usa na tela
uniform vec2 uv_tam = vec2(1.0);
uniform vec2 resolucao = vec2(320.0, 240.0);
uniform float curva : hint_range(0.0, 0.3) = 0.035;
uniform float linhas : hint_range(0.0, 1.0) = 0.42;
uniform float mascara : hint_range(0.0, 1.0) = 0.25;
uniform float halo : hint_range(0.0, 1.0) = 0.30;
uniform float brilho : hint_range(0.0, 4.0) = 1.45;
uniform float vinheta : hint_range(0.0, 1.0) = 0.38;
uniform float faixa : hint_range(0.0, 0.3) = 0.05;       // a faixa que rola quando se filma um tubo
uniform float forca_reflexo : hint_range(0.0, 1.0) = 0.0;
uniform bool reflexo_espelhado = true;

// Vizinho mais próximo com a borda do pixel suavizada: nítido em qualquer tamanho.
vec3 ponto(vec2 uv, vec2 passo) {
	vec2 p = uv * resolucao;
	vec2 emenda = floor(p + 0.5);
	p = emenda + clamp((p - emenda) / max(passo, vec2(0.001)), -0.5, 0.5);
	return texture(tela, p / resolucao).rgb;
}

vec3 amostra(vec2 uv, vec2 passo) {
	if (max(passo.x, passo.y) < 1.0) {
		return ponto(uv, passo);
	}
	// de longe a imagem cabe em poucos pixels: média de quatro para não cintilar
	vec2 q = passo / resolucao * 0.25;
	return 0.25 * (texture(tela, uv + vec2(q.x, q.y)).rgb + texture(tela, uv + vec2(-q.x, q.y)).rgb
			+ texture(tela, uv + vec2(q.x, -q.y)).rgb + texture(tela, uv - q).rgb);
}

void fragment() {
	vec2 bruto = (UV - uv_ini) / uv_tam;
	vec2 c = bruto * 2.0 - 1.0;
	c *= 1.0 + curva * c.yx * c.yx;
	vec2 uv = c * 0.5 + 0.5;
	vec2 passo = fwidth(uv * resolucao);

	// feixes um tico fora do lugar perto da borda, como em todo tubo cansado
	vec2 fora = c * 0.30 / resolucao;
	vec3 cor = vec3(amostra(uv + fora, passo).r, 0.0, amostra(uv - fora, passo).b);
	cor.g = amostra(uv, passo).g;

	vec3 luz = vec3(0.0);
	vec2 px = 1.0 / resolucao;
	luz += texture(tela, uv + px * vec2(1.6, 0.6)).rgb + texture(tela, uv + px * vec2(-1.6, -0.6)).rgb;
	luz += texture(tela, uv + px * vec2(-0.6, 1.6)).rgb + texture(tela, uv + px * vec2(0.6, -1.6)).rgb;
	luz += texture(tela, uv + px * vec2(3.4, -2.6)).rgb + texture(tela, uv + px * vec2(-3.4, 2.6)).rgb;
	luz += texture(tela, uv + px * vec2(2.6, 3.4)).rgb + texture(tela, uv + px * vec2(-2.6, -3.4)).rgb;
	luz *= 0.125;
	cor = mix(cor, luz, halo * 0.35) + luz * luz * halo;

	// varredura: fina (uma por linha do jogo) de perto, de duas em duas quando falta pixel
	float y = uv.y * resolucao.y;
	float claro = max(cor.r, max(cor.g, cor.b));
	float fina = 1.0 - smoothstep(0.26, 0.40, passo.y);
	float dupla = smoothstep(0.26, 0.40, passo.y) * (1.0 - smoothstep(0.60, 0.95, passo.y));
	float escuro = fina * (0.5 + 0.5 * cos(TAU * y)) + dupla * 0.62 * (0.5 + 0.5 * cos(PI * y));
	cor *= 1.0 - linhas * escuro * (1.0 - 0.45 * claro);

	float x = uv.x * resolucao.x;
	float grade = mascara * (1.0 - smoothstep(0.16, 0.34, passo.x));
	vec3 tri = 0.5 + 0.5 * cos(TAU * (x - vec3(0.0, 1.0, 2.0) / 3.0));
	cor *= mix(vec3(1.0), 0.72 + 0.62 * tri, grade);

	float r2 = dot(c, c);
	cor *= 1.0 - vinheta * smoothstep(0.35, 2.1, r2);
	cor *= 1.0 - faixa * smoothstep(0.55, 1.0, sin((uv.y * 0.9 - TIME * 0.11) * TAU));

	// canto arredondado do tubo
	vec2 b = abs(c) - vec2(0.93);
	float d = length(max(b, vec2(0.0))) - 0.07;
	float dentro = 1.0 - smoothstep(-0.008, 0.006, d);
	cor *= dentro;

	vec3 ref = vec3(0.0);
	if (forca_reflexo > 0.0) {
		// o vidro é convexo: encolhe a sala e a entorta nas bordas
		vec2 e = c * (1.04 + 0.10 * r2);
		e.x *= reflexo_espelhado ? -1.0 : 1.0;
		vec2 ur = e * 0.5 + 0.5;
		vec2 m = step(vec2(0.0), ur) * step(ur, vec2(1.0));
		vec4 t = texture(reflexo, ur);
		// na borda o vidro reflete mais (Fresnel)
		ref = t.rgb * t.a * m.x * m.y * forca_reflexo * (0.8 + 0.5 * smoothstep(0.2, 1.8, r2));
	}

	ALBEDO = vec3(0.010, 0.011, 0.012);
	ROUGHNESS = 0.09;
	METALLIC = 0.0;
	SPECULAR = 0.12;
	EMISSION = cor * brilho + ref;
}
