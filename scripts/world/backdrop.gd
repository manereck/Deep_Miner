class_name Backdrop
extends Node2D
## Céu, serras, paredes do fundo e a oficina. Só cenário: sem colisão nem regra.

const TILE: int = 16
const WALL: Texture2D = preload("res://assets/sprites/world/wall_mine.png")
const WALL_CRYSTAL: Texture2D = preload("res://assets/sprites/world/wall_crystal.png")
const WALL_COMPLEX: Texture2D = preload("res://assets/sprites/world/wall_complex.png")
const WALL_GOLDEN: Texture2D = preload("res://assets/sprites/world/wall_golden.png")
const SKY: Texture2D = preload("res://assets/sprites/world/sky.png")
const STARS: Texture2D = preload("res://assets/sprites/world/stars.png")
const CLOUDS: Texture2D = preload("res://assets/sprites/world/clouds.png")
const HILLS_FAR: Texture2D = preload("res://assets/sprites/world/hills_far.png")
const HILLS_NEAR: Texture2D = preload("res://assets/sprites/world/hills_near.png")
const BASE: Texture2D = preload("res://assets/sprites/world/base.png")

var _rows: PackedInt32Array


func setup(rows: PackedInt32Array, crystal: Rect2i, complex: Rect2i, base_x: float) -> void:
	_rows = rows
	z_index = -20
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var ground: float = WorldGenerator.SURFACE * TILE
	var width: float = WorldGenerator.WIDTH * TILE
	_tiled(SKY, Rect2(0, ground - SKY.get_height(), width, SKY.get_height()))
	_layer(STARS, 0.05, ground - 470.0)
	_layer(CLOUDS, 0.12, ground - 190.0)
	_layer(HILLS_FAR, 0.2, ground - HILLS_FAR.get_height())
	_layer(HILLS_NEAR, 0.4, ground - HILLS_NEAR.get_height())
	# Paredes de trás, por cima das serras.
	var walls: Node2D = Node2D.new()
	walls.draw.connect(_draw_mountains.bind(walls))
	add_child(walls)
	_tiled(WALL, Rect2(0, ground, width, WorldGenerator.HEIGHT * TILE - ground))
	_tiled(WALL_CRYSTAL, Rect2(crystal.position * TILE, crystal.size * TILE))
	_tiled(WALL_COMPLEX, Rect2(complex.position * TILE, complex.size * TILE))
	var golden: float = WorldGenerator.GOLDEN_START * TILE
	_tiled(WALL_GOLDEN, Rect2(0, golden, width, WorldGenerator.GOLDEN_END * TILE - golden))
	var base: Sprite2D = Sprite2D.new()
	base.texture = BASE
	base.position = Vector2(base_x, ground - BASE.get_height() / 2.0)
	add_child(base)


# Fundo das montanhas: aparece quando o bloco da frente é minerado.
func _draw_mountains(walls: Node2D) -> void:
	for x: int in _rows.size():
		var rect: Rect2 = Rect2(x * TILE, _rows[x] * TILE, TILE, (WorldGenerator.SURFACE - _rows[x]) * TILE)
		if rect.size.y > 0.0:
			walls.draw_texture_rect_region(WALL, rect, rect)


func _tiled(texture: Texture2D, area: Rect2) -> void:
	var rect: TextureRect = TextureRect.new()
	rect.texture = texture
	rect.stretch_mode = TextureRect.STRETCH_TILE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.position = area.position
	rect.size = area.size
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)


func _layer(texture: Texture2D, scroll: float, top: float) -> void:
	var layer: Parallax2D = Parallax2D.new()
	layer.scroll_scale = Vector2(scroll, 1.0)
	layer.repeat_size = Vector2(texture.get_width(), 0)
	layer.repeat_times = 5
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.position.y = top
	layer.add_child(sprite)
	add_child(layer)
