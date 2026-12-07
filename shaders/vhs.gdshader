shader_type canvas_item;
// VHS / found footage: scanlines, chroma, tracking, grão, vinheta e barrel.
// Aplicado num ColorRect em CanvasLayer acima do 3D e abaixo do HUD.

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

uniform float intensity : hint_range(0.0, 1.5) = 1.0;
uniform float fx_strength : hint_range(0.0, 1.0) = 1.0;
uniform float noise_amount : hint_range(0.0, 0.3) = 0.030;
uniform float scanline : hint_range(0.0, 1.0) = 0.18;
uniform float chroma : hint_range(0.0, 0.01) = 0.0010;
uniform float tracking : hint_range(0.0, 1.0) = 0.35;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.42;
uniform float distortion : hint_range(0.0, 0.05) = 0.004;
uniform float grain : hint_range(0.0, 0.2) = 0.030;
uniform float desaturate : hint_range(0.0, 1.0) = 0.08;
uniform float nv : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float t = TIME;
	vec2 centered = uv - 0.5;
	uv = uv + centered * dot(centered, centered) * distortion;

	float band_y = fract(t * 0.045);
	float band = smoothstep(0.0, 0.09, abs(uv.y - band_y));
	uv.x += (1.0 - band) * (hash(vec2(uv.y * 71.0, t)) - 0.5) * 0.010 * tracking * fx_strength;
	uv.x += sin(uv.y * 120.0 + t * 7.0) * 0.00045 * intensity * fx_strength;

	float ca = chroma * fx_strength * (0.65 + 0.35 * sin(t * 0.7));
	vec3 col;
	col.r = texture(screen_texture, uv + vec2(ca, 0.0)).r;
	col.g = texture(screen_texture, uv).g;
	col.b = texture(screen_texture, uv - vec2(ca, 0.0)).b;

	float sl = 0.88 + 0.12 * sin(uv.y * 940.0);
	col *= mix(1.0, sl, scanline * fx_strength);

	float n = hash(uv * vec2(1920.0, 1080.0) + t * 61.0);
	float nv_atten = 1.0 - 0.70 * nv;
	col += (n - 0.5) * noise_amount * fx_strength * nv_atten;
	col += (hash(uv * 830.0 + t * 13.0) - 0.5) * grain * fx_strength * nv_atten;

	float line = smoothstep(0.0, 0.03, abs(fract(uv.y - t * 0.09) - 0.5));
	col *= 1.0 - tracking * 0.08 * fx_strength * (1.0 - line);

	// sujeira de fita: poeira e riscos verticais ocasionais
	float dust = step(0.9998, hash(floor(uv * vec2(320.0, 180.0)) + floor(t * 2.5)));
	col = mix(col, vec3(0.06, 0.05, 0.04), dust * 0.30 * fx_strength);
	float scratch = step(0.9999, hash(vec2(floor(uv.x * 420.0), floor(t * 7.0))));
	col *= 1.0 - scratch * 0.12 * fx_strength;

	// leve puxada química para o âmbar (fita gasta)
	if (nv < 0.5) {
		col *= vec3(1.04, 0.99, 0.93);
	}

	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(l), desaturate);

	// visão noturna v3: intensificador real; ganho em curva, piso de sombra
	// e verdes mais altos. A cena continua a mesma, sem lanterna presa à câmera.
	if (nv > 0.001) {
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		float gain = 1.0 - exp(-lum * 5.0);
		gain = pow(clamp(gain, 0.0, 1.0), 0.65);
		gain = clamp(max(gain, 0.08), 0.0, 0.96);
		vec3 shadow = vec3(0.010, 0.022, 0.012);
		vec3 mid = vec3(0.080, 0.450, 0.120);
		vec3 high = vec3(0.580, 0.820, 0.540);
		vec3 nvc = mix(shadow, mid, smoothstep(0.0, 0.48, gain));
		nvc = mix(nvc, high, smoothstep(0.48, 1.0, gain));
		vec3 pre_nv = col;
		col = mix(col, nvc, nv);
		col += vec3(0.003, 0.010, 0.004) * nv * (1.0 - lum);
		float red = smoothstep(0.08, 0.30, pre_nv.r - max(pre_nv.g, pre_nv.b));
		col = mix(col, pre_nv, red * nv);
		col += (n - 0.5) * 0.022 * nv;
		col *= 1.0 - 0.042 * nv * (0.5 + 0.5 * sin(uv.y * 1800.0));
	}

	float v = 1.0 - smoothstep(0.28, 0.95, length(centered));
	col *= mix(1.0, v, vignette_strength * (1.0 - 0.65 * nv));

	COLOR = vec4(col, 1.0) * intensity;
}
