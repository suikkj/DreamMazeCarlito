shader_type spatial;
render_mode cull_back;
// Pele de quem atua: o atlas do boneco e, no retângulo da cabeça, os humores pintados (tools/fita02/bonecos/humor.py).
// Olhos e boca trocam separados e cada um mistura dois humores vizinhos: a expressão se mexe em vez de pular.

uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2DArray humores : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 ret;                       // retângulo da cabeça no atlas (x, y, largura, altura)
uniform float corte = 0.47;             // altura em que a metade dos olhos emenda na da boca
uniform vec3 cima = vec3(0.0);          // humor de, humor para, quanto
uniform vec3 baixo = vec3(0.0);
uniform float lagrima : hint_range(0.0, 1.2) = 0.0;      // 0 seca, 1 chegou ao queixo
uniform float seca : hint_range(0.0, 1.0) = 0.0;         // o rastro some
uniform vec4 tinta : source_color = vec4(0.84, 0.84, 0.84, 1.0);
uniform float rug = 0.62;
uniform float espec = 0.28;
uniform float macia : hint_range(0.0, 1.0) = 0.35;        // luz que dá a volta no rosto
uniform float franja_leve : hint_range(0.0, 1.0) = 0.25;  // quanto da sombra do sol não chega na pele

void fragment() {
	vec3 c = texture(atlas, UV).rgb;
	vec2 q = (UV - ret.xy) / ret.zw;
	float dentro = step(0.004, q.x) * step(q.x, 0.996) * step(0.004, q.y) * step(q.y, 0.996);
	vec4 u0 = texture(humores, vec3(q, cima.x));
	vec4 u1 = texture(humores, vec3(q, cima.y));
	vec4 b0 = texture(humores, vec3(q, baixo.x));
	vec4 b1 = texture(humores, vec3(q, baixo.y));
	float hora = texture(humores, vec3(q, 0.0)).a;
	float forma = texture(humores, vec3(q, 1.0)).a;
	vec3 f = mix(mix(u0.rgb, u1.rgb, cima.z), mix(b0.rgb, b1.rgb, baixo.z), smoothstep(corte - 0.018, corte + 0.018, q.y));
	c = mix(c, f, dentro);
	float molha = forma * smoothstep(lagrima + 0.004, lagrima - 0.02, hora) * step(0.001, lagrima) * dentro;
	float gota = molha * smoothstep(lagrima - 0.09, lagrima - 0.02, hora);
	molha *= mix(1.0, 0.0, seca);
	ALBEDO = mix(c * tinta.rgb, vec3(0.90, 0.93, 0.98), clamp(molha * 0.42 + gota * 0.75, 0.0, 0.9));
	ROUGHNESS = mix(rug, 0.06, clamp(molha + gota, 0.0, 1.0));
	SPECULAR = mix(espec, 0.75, clamp(molha + gota, 0.0, 1.0));
}

// A franja não pode virar máscara: a luz dá a volta no rosto e a sombra do sol nunca fecha de todo.
void light() {
	float nl = dot(NORMAL, LIGHT);
	float d = clamp((nl + macia) / (1.0 + macia), 0.0, 1.0);
	d = mix(clamp(nl, 0.0, 1.0), d * d * (1.0 + macia * 0.35), step(0.001, macia));
	float at = LIGHT_IS_DIRECTIONAL ? mix(franja_leve, 1.0, ATTENUATION) : ATTENUATION;
	DIFFUSE_LIGHT += d * at * LIGHT_COLOR / PI;
	vec3 h = normalize(VIEW + LIGHT);
	float g = mix(180.0, 14.0, ROUGHNESS);
	SPECULAR_LIGHT += pow(clamp(dot(NORMAL, h), 0.0, 1.0), g) * (g + 8.0) * 0.0398 * 0.08 * espec * SPECULAR_AMOUNT * clamp(nl * 4.0, 0.0, 1.0) * at * LIGHT_COLOR;
}
