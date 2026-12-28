shader_type spatial;
// Projeção de cinema: troca de quadro, tremor, risco e poeira.
uniform sampler2D imagem : source_color, filter_linear_mipmap, hint_default_black;
uniform float ligado = 0.0;
uniform float forca = 1.4;

float sorte(uint a) { a = (a ^ (a >> 15u)) * 2654435761u; a ^= a >> 13u; return float(a & 0xffffffu) / 16777215.0; }

void fragment() {
	uint q = uint(mod(TIME * 18.0, 100000.0));
	vec2 p = UV + vec2(sorte(q) - 0.5, sorte(q + 77u) - 0.5) * vec2(0.0025, 0.005);
	vec3 c = texture(imagem, p).rgb;
	float risco = smoothstep(0.0016, 0.0, abs(UV.x - (0.2 + 0.6 * sorte(q / 7u)))) * step(0.55, sorte(q / 7u + 5u));
	c = mix(c, vec3(0.92, 0.88, 0.78), risco * 0.55);
	c *= 0.90 + 0.14 * sorte(q + 9u);
	ALBEDO = vec3(0.55) * (1.0 - ligado * 0.8);
	ROUGHNESS = 0.9;
	EMISSION = c * forca * ligado;
}
