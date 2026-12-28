shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Facho de luz no ar: malha de cone (UV.y = 0 na lâmpada). Some na borda, perto da câmera e onde encosta em parede.
uniform vec3 cor : source_color = vec3(1.0, 0.9, 0.7);
uniform float forca = 0.2;
uniform float queda = 1.6;
uniform sampler2D fundo : hint_depth_texture, filter_nearest;
varying vec3 pm;
float rv(vec3 p) { return 0.5 + 0.25 * sin(p.x * 1.7 + TIME * 0.31) + 0.25 * sin(p.y * 1.1 - TIME * 0.23 + p.z * 1.9); }
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float b = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.8);
	float z = textureLod(fundo, SCREEN_UV, 0.0).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); v.xyz /= v.w;
	float macio = clamp((VERTEX.z - v.z) / 0.8, 0.0, 1.0) * smoothstep(0.4, 2.2, -VERTEX.z);
	ALBEDO = cor * forca * b * pow(max(1.0 - UV.y, 0.0), queda) * macio * (0.75 + 0.5 * rv(pm));
}
