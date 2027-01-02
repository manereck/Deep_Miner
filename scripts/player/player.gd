extends CharacterBody2D

signal landed(speed: float, height: float)  # altura em blocos, desde o ponto mais alto
signal jumped

const PLATFORM_LAYER: int = 2
const DROP_TIME: float = 0.2

const WARP: float = 40.0  # nenhuma queda anda tanto em um quadro: foi teleporte

const FLY_SPEED: float = 260.0

var flying: bool = false  # modo desenvolvedor: atravessa tudo e não cai
var speed_factor: float = 1.0
var jump_factor: float = 1.0
var _coyote: float = 0.0
var _buffer: float = 0.0
var _drop: float = 0.0
var fall_from: float = 0.0  # y mais alto desde que saiu do chão
var _last_y: float = 0.0


# Boneco e câmera ficam em pixels de arte inteiros, para nada tremer em movimento.
func _process(_delta: float) -> void:
	var snap: Vector2 = position.round() - position
	($Body as Node2D).position = snap
	($Camera as Node2D).position = snap


func _physics_process(delta: float) -> void:
	if flying:
		_fly(delta)
		return
	if absf(position.y - _last_y) > WARP:
		fall_from = position.y
	_coyote = PlayerMovement.COYOTE_TIME if is_on_floor() else _coyote - delta
	_buffer -= delta
	_drop -= delta
	if Input.is_action_just_pressed("jump"):
		_buffer = PlayerMovement.JUMP_BUFFER_TIME

	velocity.x = PlayerMovement.horizontal(velocity.x, Input.get_axis("move_left", "move_right"), delta, speed_factor)
	velocity.y = PlayerMovement.fall(velocity.y, delta)

	if _buffer > 0.0 and _coyote > 0.0:
		if Input.is_action_pressed("move_down") and _is_on_platform():
			_drop = DROP_TIME
		else:
			velocity.y = PlayerMovement.jump_velocity(jump_factor)
			jumped.emit()
		_buffer = 0.0
		_coyote = 0.0
	# Soltar o botão cedo encurta o pulo.
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.5

	set_collision_mask_value(PLATFORM_LAYER, _drop <= 0.0)
	var was_on_floor: bool = is_on_floor()
	var fall_speed: float = velocity.y
	move_and_slide()
	fall_from = minf(fall_from, position.y)
	_last_y = position.y
	if is_on_floor():
		var height: float = (position.y - fall_from) / 16.0
		# A queda já terminou quando os ouvintes salvarem; evita dano duplicado ao retomar.
		fall_from = position.y
		if not was_on_floor:
			landed.emit(fall_speed, height)


func _fly(delta: float) -> void:
	var way: Vector2 = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("jump", "move_down"))
	var low: Vector2 = Vector2(8, (WorldGenerator.SURFACE - WorldGenerator.SKY_ROWS) * 16 + 16)
	var high: Vector2 = Vector2(WorldGenerator.WIDTH * 16 - 8, WorldGenerator.HEIGHT * 16 - 11)
	position = (position + way.limit_length() * FLY_SPEED * delta).clamp(low, high)
	velocity = Vector2(way.x * 6.0, 0.0)  # só para o boneco virar para o lado certo
	fall_from = position.y
	_last_y = position.y


## Volta de um save: continua a queda de onde estava.
func restore(at: Vector2, from: float, speed: float) -> void:
	position = at
	_last_y = at.y
	fall_from = minf(from, at.y)
	velocity = Vector2(0.0, speed)


func _is_on_platform() -> bool:
	for i: int in get_slide_collision_count():
		var body: CollisionObject2D = get_slide_collision(i).get_collider() as CollisionObject2D
		if body != null and body.get_collision_layer_value(PLATFORM_LAYER):
			return true
	return false
