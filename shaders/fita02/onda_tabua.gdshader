shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Onda de compensado num trilho: pintada na frente (+Z local olha a praia), madeira crua atrás. Vai e vem no lugar.
// madeira = true: as escoras de trás, que andam junto.
uniform sampler2D pintura : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D chapa : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool madeira = false;
uniform float fase = 0.0;
uniform float vai = 0.85;
uniform float sobe = 0.16;
uniform float ritmo = 0.62;
varying vec3 pm;
void vertex() {
	float a = TIME * ritmo + fase;
	VERTEX.x += vai * sin(a);
	VERTEX.y += sobe * cos(a * 1.0 + 0.6);
	pm = VERTEX;
}
void fragment() {
	vec3 crua = texture(chapa, pm.xy / 2.44 + vec2(fase, 0.0)).rgb * vec3(0.52, 0.44, 0.34);
	if (madeira) {
		ALBEDO = crua * 0.80;
	} else {
		vec4 t = texture(pintura, UV);
		if (t.a < 0.5) discard;
		ALBEDO = FRONT_FACING ? t.rgb : crua;
	}
	ROUGHNESS = 0.72;
	SPECULAR = 0.3;
}
