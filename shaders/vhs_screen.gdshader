shader_type canvas_item;
// U1 (18/12/2026) — camada de vídeo VHS "found footage v3"
// (doc DIRECAO-ARTE-UI-FOUND-FOOTAGE §3.3): grão ≤8%, scanlines de 2 px ≤15%,
// chroma bleed 1–2 px, vinheta leve, poeira/riscos ocasionais, head-switch no
// rodapé (16–20 px) e time-base wobble 0–1 px. NÃO é estática 24/7 e não
// escurece a cena; os efeitos de tensão (tracking band, roll, dropout branco)
// só aparecem quando o jogo chama pulse() — uniforms tracking_y, roll_px, burst.
// O visor noturno (NV) continua no mesmo shader (mesma curva da v2).

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// Intensidades base (doc §3.3).
uniform float grain : hint_range(0.0, 0.1) = 0.06;            // ≤ 8%
uniform float scanlines : hint_range(0.0, 0.15) = 0.12;       // ≤ 15%
uniform float chroma_px : hint_range(0.0, 4.0) = 1.5;         // 1–2 px
uniform float vignette : hint_range(0.0, 1.0) = 0.20;         // leve
uniform float head_switch_h : hint_range(0.0, 40.0) = 18.0;   // 16–20 px
uniform float wobble_px : hint_range(0.0, 2.0) = 0.8;         // 0–1 px
// 0 = sem ruído/jitter animado (reduzir_vhs); grão vira padrão fixo.
uniform float motion : hint_range(0.0, 1.0) = 1.0;

// Efeitos de tensão (só via pulse()).
uniform float tracking_y : hint_range(-1.0, 1.0) = -1.0;      // banda 0..1; <0 = desligada
uniform float tracking_strength : hint_range(0.0, 1.0) = 1.0;
uniform float roll_px : hint_range(-2160.0, 2160.0) = 0.0;    // deslocamento vertical em px
uniform float burst : hint_range(0.0, 1.0) = 0.0;             // dropout branco

uniform float nv : hint_range(0.0, 1.0) = 0.0;                // visor noturno
uniform float sujeira : hint_range(0.0, 1.0) = 1.0;           // poeira, risco e head-switch acompanham a intensidade das Opções

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	float t = floor(TIME * 30.0) / 30.0 * motion;  // passos de 30 fps; 0 se reduzir_vhs
	vec2 centered = uv - 0.5;

	// roll vertical (pulse "roll"): só algumas linhas/quadros.
	uv.y = fract(uv.y + roll_px * px.y);

	// time-base wobble horizontal de 0–1 px + jitter de linha.
	float wob = sin(uv.y * 140.0 + t * 5.0) * 0.6;
	wob += (hash(vec2(floor(uv.y * 240.0), t * 31.0)) - 0.5) * 0.8;
	uv.x += wob * wobble_px * px.x * motion;

	// tracking band (pulse "tracking"): faixa que atravessa a tela puxando o
	// sinal de lado e clareando com ruído.
	if (tracking_y >= 0.0) {
		float dy = abs(uv.y - tracking_y);
		float band = 1.0 - smoothstep(0.0, 0.062, dy);
		float jitter = (hash(vec2(floor(uv.y * 90.0), t * 57.0)) - 0.5);
		uv.x += band * jitter * 0.028 * tracking_strength;
		uv.y += band * (hash(vec2(uv.x * 60.0, t * 23.0)) - 0.5) * 0.004 * tracking_strength;
	}

	// chroma bleed: 1–2 px de separação R/B.
	float ca = chroma_px * px.x;
	vec3 col;
	col.r = texture(screen_texture, uv + vec2(ca, 0.0)).r;
	col.g = texture(screen_texture, uv).g;
	col.b = texture(screen_texture, uv - vec2(ca, 0.0)).b;

	// tracking band clareia e dessatura o que passa por ela.
	if (tracking_y >= 0.0) {
		float band2 = 1.0 - smoothstep(0.0, 0.062, abs(uv.y - tracking_y));
		float n = hash(vec2(floor(uv.x * 320.0), floor(t * 30.0)));
		col = mix(col, vec3(0.72, 0.74, 0.70) + (n - 0.5) * 0.25, band2 * 0.42 * tracking_strength);
	}

	// scanlines de 2 px (linhas alternadas; nunca um padrão de 1 px).
	float ypx = uv.y / px.y;
	float sl = 0.5 + 0.5 * cos(ypx * 3.14159265);
	col *= 1.0 - scanlines * sl;

	// grão: hash por pixel em passos de 30 fps (≤ 8%), fixo se motion=0.
	float n = hash(floor(uv / vec2(px.x * 1.5, px.y * 1.5)) + vec2(t * 61.0, t * 17.0));
	col += (n - 0.5) * grain;

	// poeira e riscos ocasionais (não 24/7: probabilidades pequenas, só com motion).
	float dust = step(0.99985, hash(floor(uv * vec2(320.0, 180.0)) + floor(t * 2.5)));
	col = mix(col, vec3(0.06, 0.05, 0.04), dust * 0.30 * motion * sujeira);
	float scratch = step(0.99993, hash(vec2(floor(uv.x * 420.0), floor(t * 7.0))));
	col *= 1.0 - scratch * 0.12 * motion * sujeira;

	// head-switch no rodapé (16–20 px): faixa torta/ruidosa que troca de lado.
	float hs_h = head_switch_h * px.y;
	if (uv.y > 1.0 - hs_h) {
		float hn = hash(vec2(floor(uv.y / px.y), floor(t * 10.0)));
		vec3 torta = mix(col, vec3(0.10, 0.10, 0.09) + hn * 0.22, 0.55) * vec3(0.92, 1.0, 1.05);
		col = mix(col, torta, sujeira);
	}

	// dropout branco (pulse "burst"): riscos horizontais claros.
	if (burst > 0.001) {
		float row = hash(vec2(floor(uv.y / (px.y * 2.0)), floor(t * 30.0)));
		float lines = step(0.92, row);
		col = mix(col, vec3(0.92, 0.93, 0.90), burst * (0.25 + 0.65 * lines));
	}

	// visão noturna: mesma curva da v2 (ganho em curva, piso de sombra, verdes).
	if (nv > 0.001) {
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		float ngain = 1.0 - exp(-lum * 5.0);
		ngain = pow(clamp(ngain, 0.0, 1.0), 0.65);
		ngain = clamp(max(ngain, 0.08), 0.0, 0.96);
		vec3 shadow = vec3(0.010, 0.022, 0.012);
		vec3 mid = vec3(0.080, 0.450, 0.120);
		vec3 high = vec3(0.580, 0.820, 0.540);
		vec3 nvc = mix(shadow, mid, smoothstep(0.0, 0.48, ngain));
		nvc = mix(nvc, high, smoothstep(0.48, 1.0, ngain));
		vec3 pre_nv = col;
		col = mix(col, nvc, nv);
		col += vec3(0.003, 0.010, 0.004) * nv * (1.0 - lum);
		float red = smoothstep(0.08, 0.30, pre_nv.r - max(pre_nv.g, pre_nv.b));
		col = mix(col, pre_nv, red * nv);
		col += (n - 0.5) * 0.022 * nv;
		col *= 1.0 - 0.042 * nv * (0.5 + 0.5 * sin(uv.y * 1800.0));
	}

	// vinheta leve (não é holofote).
	float v = 1.0 - smoothstep(0.30, 0.98, length(centered));
	col *= mix(1.0, v, vignette * (1.0 - 0.65 * nv));

	// sem multiplicar pela intensidade: em 0% a imagem sai limpa, não preta
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
