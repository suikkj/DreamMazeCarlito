class_name RewindBuffer
extends Node
## Buffer circular de 8 s a 10 fps, 480x270.
## A captura usa a textura do viewport atual (fallback declarado em vez de um
## SubViewport dedicado). O mundo NÃO faz rollback: só a imagem é rebobinada.

const WIDTH := 480
const HEIGHT := 270
const FPS := 10.0
const MAX_FRAMES := 80

var frames: Array[ImageTexture] = []
var _accum := 0.0


func capture(delta: float) -> void:
	if DisplayServer.get_name() == "headless" or get_viewport() == null:
		return
	_accum += delta
	if _accum < 1.0 / FPS:
		return
	_accum = 0.0
	var tex := get_viewport().get_texture()
	if tex == null:
		return
	var image := tex.get_image()
	if image == null:
		return
	image.resize(WIDTH, HEIGHT, Image.INTERPOLATE_BILINEAR)
	frames.append(ImageTexture.create_from_image(image))
	while frames.size() > MAX_FRAMES:
		frames.pop_front()


func has_frames() -> bool:
	return not frames.is_empty()


func texture_at(index: int) -> ImageTexture:
	if frames.is_empty():
		return null
	return frames[clampi(index, 0, frames.size() - 1)]


func newest_index() -> int:
	return maxi(0, frames.size() - 1)


func clear() -> void:
	frames.clear()


func debug_fill() -> void:
	frames.clear()
	for i in 3:
		var image := Image.create(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8)
		image.fill(Color(0.03 + i * 0.02, 0.09 + i * 0.02, 0.07 + i * 0.02, 1.0))
		frames.append(ImageTexture.create_from_image(image))
