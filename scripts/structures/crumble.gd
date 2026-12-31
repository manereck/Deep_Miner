class_name Crumble
extends Node2D
## Um desenho que se desfaz em pedacinhos: eles caem, quicam no chão que restou e somem.

const BIT: int = 4
const GRAVITY: float = 520.0
const LIFE: float = 2.2
const FADE: float = 0.6
const DUST: int = 9

var _texture: Texture2D
var _flip: bool
var _grid: WorldGrid
var _bits: Array[Dictionary] = []  # {"at" (centro), "from" (pedaço do desenho), "speed", "wait", "still"}
var _dust: Array[Vector3] = []  # x e y de onde sai, e a direção
var _time: float = 0.0


func setup(sprite: Sprite2D, grid: WorldGrid) -> void:
	_texture = sprite.texture
	_flip = sprite.flip_h
	_grid = grid
	z_index = 1
	var area: Rect2 = sprite.region_rect
	if not sprite.region_enabled:
		area = Rect2(Vector2(sprite.frame * _texture.get_width() / float(sprite.hframes), 0), Vector2(_texture.get_width() / float(sprite.hframes), _texture.get_height()))
	var image: Image = _texture.get_image()
	for y: int in range(0, int(area.size.y), BIT):
		for x: int in range(0, int(area.size.x), BIT):
			var from: Rect2 = Rect2(area.position + Vector2(x, y), Vector2(BIT, BIT)).intersection(area)
			if image != null and not image.is_empty() and image.get_region(Rect2i(from)).is_invisible():
				continue
			var left: float = area.size.x - x - from.size.x / 2.0 if _flip else x + from.size.x / 2.0
			_bits.append({"at": sprite.position + Vector2(left, y + from.size.y / 2.0), "from": from, "still": false,
				"speed": Vector2(randf_range(-38.0, 38.0), randf_range(-70.0, 10.0)),
				"wait": (area.size.y - y) / area.size.y * 0.28 + randf_range(0.0, 0.08)})  # a base cede primeiro
	for i: int in DUST:
		_dust.append(Vector3(sprite.position.x + area.size.x * randf(), sprite.position.y + area.size.y - randf_range(1.0, 14.0), randf_range(-12.0, 12.0)))


func _process(delta: float) -> void:
	_time += delta
	if _time >= LIFE:
		queue_free()
		return
	for bit: Dictionary in _bits:
		if _time >= bit["wait"]:
			_fall(bit, minf(delta, 0.05))
	queue_redraw()


func _fall(bit: Dictionary, delta: float) -> void:
	if bit["still"]:
		return
	bit["speed"].y += GRAVITY * delta
	var next: Vector2 = bit["at"] + bit["speed"] * delta
	if _grid.get_block(Vector2i((next / 16.0).floor())) == null:
		bit["at"] = next
	elif bit["speed"].y > 60.0:
		bit["speed"] *= Vector2(0.5, -0.3)
	else:
		bit["still"] = true


func _draw() -> void:
	var alpha: float = clampf((LIFE - _time) / FADE, 0.0, 1.0)
	for bit: Dictionary in _bits:
		draw_set_transform((bit["at"] as Vector2).round(), 0.0, Vector2(-1, 1) if _flip else Vector2.ONE)
		var from: Rect2 = bit["from"]
		draw_texture_rect_region(_texture, Rect2(-from.size / 2.0, from.size), from, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)
	var age: float = _time / 0.9
	if age < 1.0:
		for puff: Vector3 in _dust:
			var size: float = 3.0 + roundf(age * 5.0)
			draw_rect(Rect2((Vector2(puff.x + puff.z * age, puff.y - 12.0 * age) - Vector2(size, size) / 2.0).round(), Vector2(size, size)), Color(0.72, 0.62, 0.5, 0.35 * (1.0 - age)))
