class_name ForgeView
extends Node2D
## As forjas ao lado da oficina: aparece uma por forja que o jogador tem, acesa enquanto trabalha.

const TILE: int = 16
const FORGE: Texture2D = preload("res://assets/sprites/structures/forge.png")  # apagada e quatro quadros acesa
const FRAMES: int = 5
const FIRST: float = 76.0  # da base ao centro da primeira, para a esquerda
const GAP: float = 32.0
const FPS: float = 7.0
const REACH: float = 18.0

var _progress: Progress
var _base: Vector2
var _sprites: Array[Sprite2D] = []
var _clock: float = 0.0


func setup(base: Vector2, progress: Progress) -> void:
	_progress = progress
	_base = base
	process_mode = Node.PROCESS_MODE_ALWAYS  # a forja anda também com as telas abertas
	for slot: int in int(UpgradeCatalog.find(&"forge").values[-1]):
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = FORGE
		sprite.hframes = FRAMES
		sprite.position = Vector2(base.x - FIRST - GAP * slot, WorldGenerator.SURFACE * TILE - FORGE.get_height() / 2.0)
		sprite.z_index = -5
		add_child(sprite)
		_sprites.append(sprite)
	_process(0.0)


## Está na frente de alguma das forjas que tem?
func near(at: Vector2) -> bool:
	return absf(at.y - _base.y) <= REACH and range(Forge.slots(_progress)).any(func(slot: int) -> bool: return absf(at.x - _sprites[slot].position.x) <= REACH)


func _process(delta: float) -> void:
	_clock += delta
	for slot: int in _sprites.size():
		_sprites[slot].visible = slot < Forge.slots(_progress)
		var working: bool = not Forge.job(_progress, slot).is_empty()
		_sprites[slot].frame = 1 + (int(_clock * FPS) + slot) % (FRAMES - 1) if working else 0
