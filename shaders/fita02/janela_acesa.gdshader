shader_type spatial;
render_mode unshaded, shadows_disabled;
// A única janela acesa da escola: luz de lâmpada velha, cortina e a sombra dela passando (atlas: esquerda escreve, direita encara).
uniform sampler2D sombra : filter_linear_mipmap, repeat_disable;
uniform float acesa : hint_range(0.0, 1.0) = 0.0;
uniform float pos = 0.0;          // -1 .. 1 na largura da janela
uniform float frente = 0.0;       // 0 = de perfil, escrevendo; 1 = virada para a rua
uniform float forca = 1.7;
void fragment() {
	vec2 u = UV;
	float cort = smoothstep(0.30, 0.10, min(u.x, 1.0 - u.x)) * (0.72 + 0.28 * sin(u.x * 95.0));
	vec3 l = mix(vec3(1.0, 0.70, 0.34), vec3(0.62, 0.33, 0.13), smoothstep(0.0, 1.0, distance(u, vec2(0.55, 0.12))));
	l *= 1.0 - 0.45 * cort;
	vec2 q = vec2((u.x - 0.5 - pos * 0.62) * 0.78 + 0.5, (u.y - 0.06) * 0.60);
	float s = 0.0;
	if (q.x > 0.02 && q.x < 0.98 && q.y > 0.0 && q.y < 1.0) { s = texture(sombra, vec2(q.x * 0.5 + 0.5 * step(0.5, frente), q.y)).a; }
	vec3 c = l * (1.0 - 0.94 * s);
	ALBEDO = mix(vec3(0.010, 0.014, 0.020), c * forca, acesa);
}
