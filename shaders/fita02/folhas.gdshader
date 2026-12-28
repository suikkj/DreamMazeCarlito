shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Folhagem por instancia (arvore, sebe, trepadeira). INSTANCE_CUSTOM: x = mistura de cor, y = fase do vento, z = flor (0/1).
uniform vec4 cor : source_color = vec4(0.16, 0.30, 0.10, 1.0);
uniform vec4 cor2 : source_color = vec4(0.36, 0.46, 0.16, 1.0);
uniform vec4 flor : source_color = vec4(0.9, 0.6, 0.8, 1.0);
uniform float vento = 0.05;
uniform float luz_atravessa : hint_range(0.0, 1.0) = 0.45;
uniform float rug : hint_range(0.0, 1.0) = 0.62;
uniform float emissao = 0.0;            // chama de celofane
uniform float usa_cor = 0.0;            // 1 = cor do vértice; alfa 1 recebe a cor do pé (pétala)
varying vec4 v;

void vertex() {
	v = INSTANCE_CUSTOM;
	vec3 m = MODEL_MATRIX[3].xyz;
	float a = sin(TIME * 1.2 + m.x * 0.55 + m.z * 0.75) * 0.6 + sin(TIME * 2.7 + m.y * 1.6 + v.y * 6.283) * 0.4;
	VERTEX += vec3(a, a * 0.35, a * 0.6) * vento * (0.25 + UV.y);
}

void fragment() {
	vec3 c = mix(cor.rgb, cor2.rgb, clamp(v.x, 0.0, 1.0));
	c = mix(c, flor.rgb, step(0.5, v.z));
	if (usa_cor > 0.5) c = mix(COLOR.rgb, c * COLOR.rgb, COLOR.a);
	c *= 0.72 + 0.42 * UV.y - 0.10 * smoothstep(0.42, 0.5, abs(UV.x - 0.5));
	ALBEDO = c;
	ROUGHNESS = rug;
	SPECULAR = 0.3;
	BACKLIGHT = c * luz_atravessa;
	EMISSION = c * emissao * (1.15 - 0.6 * UV.y);
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
