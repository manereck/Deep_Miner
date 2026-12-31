class_name ElevatorView
extends Node2D
## O elevador de Golden e a parada dele ao lado da oficina: os dois quebrados até o conserto, que é feito embaixo ou na loja.

const TILE: int = 16
const BOTTOM: Texture2D = preload("res://assets/sprites/structures/elevator_bottom.png")  # quebrado e consertado
const TOP: Texture2D = preload("res://assets/sprites/structures/elevator_top.png")
const TOP_BROKEN: Texture2D = preload("res://assets/sprites/structures/elevator_top_broken.png")
const TOP_OFFSET: float = 116.0  # distância do centro da base
const REACH: float = 26.0

var working: bool = false
var top_spot: Vector2
var bottom_spot: Vector2
var _bottom: Sprite2D = Sprite2D.new()
var _top: Sprite2D = Sprite2D.new()


func setup(base: Vector2, repaired: bool) -> void:
	var room: Rect2i = WorldGenerator.ELEVATOR_ROOM
	var shaft: Rect2i = WorldGenerator.ELEVATOR_SHAFT
	top_spot = base + Vector2(TOP_OFFSET, 0)
	bottom_spot = Vector2(shaft.get_center().x * TILE, room.end.y * TILE - 11)
	_bottom.texture = BOTTOM
	_bottom.hframes = 2
	_bottom.position = Vector2(room.position.x, shaft.position.y) * TILE
	_top.position = Vector2(top_spot.x - TOP.get_width() / 2.0, WorldGenerator.SURFACE * TILE - TOP.get_height())
	for sprite: Sprite2D in [_bottom, _top]:
		sprite.centered = false
		sprite.z_index = -5
		add_child(sprite)
	refresh(repaired)


func refresh(repaired: bool) -> void:
	working = repaired
	_bottom.frame = int(working)
	_top.texture = TOP if working else TOP_BROKEN


func near_top(at: Vector2) -> bool:
	return _close(at, top_spot)


func near_bottom(at: Vector2) -> bool:
	return _close(at, bottom_spot)


func lamps() -> Array[Vector3]:
	var result: Array[Vector3] = []
	if working:
		for x: float in [42.0, 214.0]:
			result.append(Vector3(_bottom.position.x + x, bottom_spot.y - 40.0, 6.0))
	return result


static func _close(at: Vector2, spot: Vector2) -> bool:
	return absf(at.x - spot.x) <= REACH and absf(at.y - spot.y) <= 18.0
