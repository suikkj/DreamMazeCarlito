shader_type spatial;
render_mode diffuse_burley;
// O gramado visto de longe: mesma cor e mesmo vento do fio, com o grão sumindo conforme a distância.
#include "campo.gdshaderinc"
uniform vec4 furo = vec4(0.0, 0.0, 0.0, 0.0);                   // buraco do alçapão: x, z, raio
varying vec3 pm;
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (distance(pm.xz, furo.xy) < furo.z) discard;
	float dist = distance(pm, CAMERA_POSITION_WORLD), fw = max(fwidth(pm.x), fwidth(pm.z));
	vec3 c = cor_do_gramado(pm.xz);
	float g = (rv(pm.xz * 4.6 + 3.0) - 0.5) * 0.22 * (1.0 - smoothstep(0.05, 0.22, fw)) + (rv(pm.xz * 13.0) - 0.5) * 0.36 * (1.0 - smoothstep(0.018, 0.085, fw)) + (rv(pm.xz * 44.0 + 7.0) - 0.5) * 0.46 * (1.0 - smoothstep(0.006, 0.026, fw));
	float perto = 1.0 - smoothstep(5.0, 34.0, dist), s = sobra(pm.xz);
	c *= 1.0 + g;
	c *= mix(1.02, 0.46, perto);                                 // embaixo do fio é sombra
	c = mix(vec3(0.085, 0.062, 0.030) * (0.8 + 0.6 * rv(pm.xz * 21.0)), c, clamp(s * 1.3, 0.0, 1.0));
	c *= 1.0 + rajada(pm.xz) * 0.20 * (1.0 - perto * 0.6);
	ALBEDO = c * sol_nuvem(pm.xz);
	ROUGHNESS = 1.0;
	SPECULAR = 0.05;
}
