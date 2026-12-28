shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Cúpula de lona pintada. A malha é só a tela: a tinta (mapa azimutal, centro = zênite) é lida pela direção do olhar, e
// "gruda" um pouco no lugar (segue < 1), que é o que a entrega para quem anda. manha acende o refletor do oeste.
uniform sampler2D tinta : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 centro = vec3(0.0);
uniform float segue = 0.86;
uniform float forca = 1.0;
uniform float manha : hint_range(0.0, 1.0) = 0.0;
varying vec3 pm;
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 olho = mix(centro, CAMERA_POSITION_WORLD, segue);
	vec3 n = normalize(pm - olho);
	float r = acos(clamp(n.y, 0.0, 1.0)) / 1.5707963;
	vec2 u = 0.5 + 0.5 * r * n.xz / max(length(n.xz), 1e-4);
	vec3 c = textureGrad(tinta, u, dFdx(n.xz) * 0.5, dFdy(n.xz) * 0.5).rgb;
	float oeste = pow(clamp(0.5 - 0.5 * n.x, 0.0, 1.0), 2.2);
	float baixo = 1.0 - smoothstep(0.0, 0.62, n.y);
	float lamp = 1.0 - smoothstep(0.035, 0.050, distance(n, normalize(vec3(-1.0, 0.20, 0.02))));
	vec3 noite = c * forca;
	// de manhã a pintura da noite continua lá, só que acesa por trás: a lona clareia inteira e aparece a trama
	vec3 claro = c * vec3(2.7, 1.95, 1.40) + vec3(0.20, 0.105, 0.055);
	vec3 dia = claro * (0.62 + 0.45 * oeste * baixo) + vec3(1.0, 0.46, 0.16) * (0.13 * baixo + 0.30 * oeste * baixo) + vec3(1.0, 0.86, 0.6) * lamp * 5.0;
	ALBEDO = mix(noite, dia, manha);
}
