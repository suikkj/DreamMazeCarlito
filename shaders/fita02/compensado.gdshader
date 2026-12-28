shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Árvore de cenário: a frente é pintura, o verso é compensado cru com a mesma silhueta.
uniform sampler2D pintura : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D madeira : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 onde;

void vertex() { onde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec4 t = texture(pintura, UV);
	vec3 md = texture(madeira, onde.zy * 0.7 + onde.xy * 0.7).rgb;
	float l = dot(md, vec3(0.333));
	ALBEDO = FRONT_FACING ? t.rgb * (0.62 + 0.75 * l) : md * vec3(0.92, 0.78, 0.58);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.8;
	SPECULAR = 0.25;
}
