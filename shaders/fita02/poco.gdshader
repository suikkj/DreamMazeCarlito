shader_type spatial;
render_mode unshaded, cull_disabled;
// Janela para o andar de baixo: a foto foi tirada do próprio alçapão, então basta seguir o olhar até o fundo.
uniform sampler2D foto : source_color, filter_linear, repeat_disable;
uniform float fundo = 4.4;                                       // metros abaixo desta tampa
uniform float meia = 3.3;                                        // meia largura da foto nesse fundo
uniform float brilho = 1.6;
varying vec3 pm;
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 d = normalize(pm - CAMERA_POSITION_WORLD), o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 h = (pm + d * fundo / max(-d.y, 0.05)).xz - o.xz;
	vec2 uv = h / (2.0 * meia) + 0.5;
	float dentro = smoothstep(0.0, 0.06, min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y)));
	ALBEDO = texture(foto, uv).rgb * brilho * dentro;
}
