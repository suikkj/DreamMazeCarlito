shader_type canvas_item;
// Ferramentas do comunicador da Oribela sobre um papel digitalizado.
uniform int canal = 0;            // 0 tudo, 1 vermelho, 2 verde, 3 azul, 4 só o amarelo
uniform bool inverter = false;
uniform float contraste : hint_range(0.0, 1.0) = 0.0;
uniform float luz : hint_range(0.0, 1.0) = 0.5;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 k = c.rgb;
	if (canal == 1) k = vec3(k.r);
	else if (canal == 2) k = vec3(k.g);
	else if (canal == 3) k = vec3(k.b);
	else if (canal == 4) k = vec3(1.0 - clamp((min(k.r, k.g) - k.b) * 5.0, 0.0, 1.0));
	float f = mix(1.0, 22.0, contraste * contraste);
	k = clamp((k - vec3(luz)) * f + vec3(mix(luz, 0.5, contraste)), 0.0, 1.0);
	if (inverter) k = 1.0 - k;
	COLOR = vec4(k, c.a);
}
