class_name PlayerSprite
extends Sprite2D
## Anima o minerador a partir do estado do corpo. Não altera movimento nem mineração.

signal stepped

const WALK_FRAMES: int = 8
const STEP_PIXELS: float = 3.5  # distância andada por quadro
const SWING_FRAMES: int = 6
const SWING_TIME: float = 0.045
const LEGS: Texture2D = preload("res://assets/sprites/player/legs.png")
# Folha do tronco: 4 parado, 8 andando, subindo, caindo e 6 do golpe. Pernas: parado, 8 andando, subindo e caindo.
const PICKAXES: Texture2D = preload("res://assets/sprites/player/pickaxe.png")

var tool_level: int = 0
var _walked: float = 0.0
var _clock: float = 0.0
var _pickaxe: Sprite2D = Sprite2D.new()
var _legs: Sprite2D = Sprite2D.new()


func _ready() -> void:
	_pickaxe.texture = PICKAXES
	_pickaxe.hframes = SWING_FRAMES
	_pickaxe.vframes = 4
	_pickaxe.offset = offset
	add_child(_pickaxe)
	_legs.texture = LEGS
	_legs.hframes = LEGS.get_width() / LEGS.get_height()
	_legs.offset = offset
	_legs.show_behind_parent = true
	add_child(_legs)


func _process(delta: float) -> void:
	var body: CharacterBody2D = get_parent()
	_clock += delta
	# A intenção de andar continua contra a parede, mas o corpo fica parado.
	var horizontal: float = body.get_real_velocity().x
	if body.is_on_wall() and horizontal * body.get_wall_normal().x <= 0.0:
		horizontal = 0.0
	var mining: bool = Input.is_action_pressed("mine")
	if mining:
		flip_h = get_global_mouse_position().x < body.global_position.x
	elif absf(horizontal) > 5.0:
		flip_h = horizontal < 0.0
	_pickaxe.visible = mining
	_pickaxe.flip_h = flip_h
	_legs.flip_h = flip_h
	if mining:
		var swing: int = int(_clock / SWING_TIME) % SWING_FRAMES
		frame = 6 + WALK_FRAMES + swing
		_pickaxe.frame_coords = Vector2i(swing, clampi(tool_level, 0, 3))
	if not body.is_on_floor() or absf(horizontal) <= 5.0:
		_walked = 0.0
		var air: int = 0 if body.is_on_floor() else 1 if body.velocity.y < 0.0 else 2
		_legs.frame = 0 if air == 0 else WALK_FRAMES + air
		if not mining:
			frame = int(_clock * 3.2) % 4 if air == 0 else 3 + WALK_FRAMES + air
		return
	var before: int = int(_walked / STEP_PIXELS)
	_walked += absf(horizontal) * delta
	var now: int = int(_walked / STEP_PIXELS)
	_legs.frame = 1 + now % WALK_FRAMES
	if not mining:
		frame = 4 + now % WALK_FRAMES
	if now != before and now % (WALK_FRAMES / 2) == 0:  # um pé toca o chão
		stepped.emit()
