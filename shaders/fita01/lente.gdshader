shader_type spatial;
// Lente das luminárias do túnel. INSTANCE_CUSTOM.x = quanto está acesa: sódio apaga devagar, do amarelo para a brasa.
uniform vec3 cor : source_color = vec3(1.0, 0.71, 0.36);
uniform float forca = 7.0;
varying flat float v;

void vertex() {
	v = INSTANCE_CUSTOM.x;
}

void fragment() {
	ALBEDO = vec3(0.30, 0.25, 0.17);
	ROUGHNESS = 0.3;
	vec3 brasa = mix(vec3(1.0, 0.16, 0.03), cor, smoothstep(0.0, 0.6, v));
	EMISSION = brasa * forca * v * v;
}
