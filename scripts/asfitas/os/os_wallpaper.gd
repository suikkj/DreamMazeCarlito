extends Control
## Papel de parede do KALI-OS: azul-noite com brilho radial, vinheta, scanlines
## sutis e dithering (sem faixas no gradiente), mais o traçado do labirinto e a
## marca KALI-OS. Usado no desktop e na tela de login.

signal clicked

const WALL_SHADER := """
shader_type canvas_item;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = UV;
	float r = length((uv - vec2(0.64, 0.40)) * vec2(1.0 / 0.70, 1.0 / 0.80));
	vec3 base = mix(vec3(0.080, 0.130, 0.225), vec3(0.006, 0.012, 0.026), smoothstep(0.0, 1.0, r));
	float vig = smoothstep(0.55, 1.15, length((uv - 0.5) * vec2(1.05, 1.15)));
	base *= 1.0 - 0.60 * vig;
	float glare = smoothstep(0.0, 0.30, uv.x) * (1.0 - smoothstep(0.30, 0.70, uv.x)) * 0.02;
	base += vec3(glare);
	base *= 1.0 - 0.035 * step(0.5, fract(FRAGCOORD.y * 0.5));
	base += (hash(FRAGCOORD.xy) - 0.5) / 128.0;
	COLOR = vec4(base, 1.0);
}
"""

const PATHS := [
	[1100, 140, 1700, 140, 1700, 300, 1420, 300, 1420, 220, 1560, 220],
	[1100, 140, 1100, 520, 1260, 520, 1260, 380, 1380, 380],
	[1700, 300, 1700, 640, 1500, 640, 1500, 520, 1620, 520],
	[1260, 520, 1260, 760, 1480, 760],
	[1100, 520, 980, 520, 980, 840, 1340, 840, 1340, 700],
	[700, 620, 980, 620],
	[700, 620, 700, 900, 1180, 900],
	[1700, 640, 1700, 900, 1560, 900],
	[560, 300, 900, 300, 900, 460, 760, 460, 760, 380],
	[1180, 900, 1180, 980, 1500, 980, 1500, 900],
	[980, 840, 980, 1000, 820, 1000],
]

var show_wordmark := true


class Maze extends Control:
	var wordmark := true
	var paths: Array = []

	func _draw() -> void:
		var sc := Vector2(size.x / 1920.0, size.y / 1080.0)
		for path: Array in paths:
			var pts := PackedVector2Array()
			for i in range(0, path.size(), 2):
				pts.append(Vector2(float(path[i]) * sc.x, float(path[i + 1]) * sc.y))
			draw_polyline(pts, Color(0.616, 0.706, 0.910, 0.075), 2.0, true)
		if wordmark:
			var f: Font = HorrorUI.font_title()
			var fs := int(150.0 * minf(sc.x, sc.y))
			var txt := "KALI-OS"
			var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(f, Vector2(size.x - w - 90.0 * sc.x, size.y - 110.0 * sc.y), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.86, 0.84, 0.78, 0.06))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = WALL_SHADER
	var sm := ShaderMaterial.new()
	sm.shader = sh
	bg.material = sm
	add_child(bg)
	var maze := Maze.new()
	maze.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	maze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	maze.wordmark = show_wordmark
	maze.paths = PATHS
	add_child(maze)


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
		clicked.emit()
