shader_type spatial;
render_mode cull_disabled, diffuse_burley, depth_prepass_alpha;
// Pano, folha, lona, cortina, bandeirola: balança pelo UV.y (0 = preso, 1 = solto).
uniform sampler2D imagem : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform vec4 cor : source_color = vec4(1.0);
uniform float forca = 0.08;
uniform float ritmo = 1.0;
uniform float luz_atravessa : hint_range(0.0, 1.0) = 0.4;
uniform float rug : hint_range(0.0, 1.0) = 0.9;
uniform bool preso_em_cima = true;

void vertex() {
	float solto = preso_em_cima ? UV.y : 1.0 - UV.y;
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * ritmo;
	float a = sin(t * 1.1 + m.x * 0.9 + m.z * 0.7) * 0.6 + sin(t * 2.3 + m.x * 2.1 + m.y * 1.3) * 0.25 + sin(t * 0.37 + m.z) * 0.5;
	VERTEX += NORMAL * a * forca * solto * solto;
}

void fragment() {
	vec4 c = texture(imagem, UV) * cor;
	ALBEDO = c.rgb;
	ALPHA = c.a;
	ROUGHNESS = rug;
	BACKLIGHT = c.rgb * luz_atravessa;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
