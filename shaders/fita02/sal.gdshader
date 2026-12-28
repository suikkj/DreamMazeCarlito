shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Crosta de sal no vidro do farol. limpo 0..1 derrete de cima para baixo, em escorridos.
uniform sampler2D crosta : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float limpo : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec4 t = texture(crosta, UV);
	float fio = 0.5 + 0.5 * sin(UV.x * 71.0 + 3.0 * sin(UV.x * 17.0));
	float corte = limpo * 1.75 - UV.y * 0.55 - fio * 0.16;
	ALBEDO = t.rgb;
	ALPHA = t.a * (1.0 - smoothstep(0.0, 0.22, corte - (1.0 - t.a) * 0.2)) * step(limpo, 0.999);
	ROUGHNESS = 0.8;
	EMISSION = t.rgb * 0.05;
}
