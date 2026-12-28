shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled;
// A projeção do quarto sem número se desenha no tempo do áudio do RAM-509.
// O alfa de cada camada guarda o instante do traço (0..1). t > 1 = desenho pronto.
uniform sampler2D predio : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D rota : source_color, filter_linear_mipmap, repeat_disable;
uniform float t = 1.01;
uniform float forca = 0.62;

vec3 camada(vec4 c) {
	float visto = smoothstep(c.a - 0.004, c.a + 0.004, t);
	float ponta = exp(-pow((t - c.a) * 70.0, 2.0)) * step(t, 1.0);
	return c.rgb * visto * (1.0 + 1.8 * ponta);
}

void fragment() {
	ALBEDO = (camada(texture(predio, UV)) + camada(texture(rota, UV))) * forca;
}
