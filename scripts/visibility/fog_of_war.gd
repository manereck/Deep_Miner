class_name FogOfWar
extends Node2D
## Esconde o nunca visto, escurece o explorado e desenha a luz do lampião em pixels.
## A memória vale só para a mina atual e vai junto no save dela.

enum State { HIDDEN, EXPLORED, VISIBLE, OPEN }

const TILE: int = 16
const SUB: float = 4.0  # quadradinhos de luz por lado do bloco
const LIGHT: Shader = preload("res://scripts/visibility/pixel_light.gdshader")

var radius: float = 5.0  # percepção, em tiles
var depth: int = 0  # blocos enxergados para dentro das paredes
const LAMP_SIGHT: float = 16.0  # de quantos blocos uma luz é vista, se nada estiver na frente
const MAX_LAMPS: int = 4

var lamps: Array[Vector3] = []  # x e y em pixels, alcance em blocos
var reduced: bool = false  # acessibilidade: escurece menos
var _size: Vector2i
var _rows: PackedInt32Array  # primeira linha de terreno de cada coluna
var _image: Image
var _texture: ImageTexture
var _material: ShaderMaterial = ShaderMaterial.new()
var _visible: Dictionary[Vector2i, bool] = {}
var _explored: Dictionary[Vector2i, bool] = {}
var _last_cell: Vector2i = Vector2i(-999, -999)
var _dirty: bool = true


func setup(map_size: Vector2i, surface_rows: PackedInt32Array) -> void:
	_size = map_size
	_rows = surface_rows
	z_index = 5
	_image = Image.create_empty(map_size.x, map_size.y, false, Image.FORMAT_R8)
	for x: int in map_size.x:
		for y: int in map_size.y:
			if _is_open(Vector2i(x, y)):
				_paint(Vector2i(x, y), State.OPEN)
	_texture = ImageTexture.create_from_image(_image)
	_material.shader = LIGHT
	_material.set_shader_parameter("cells", _texture)
	_material.set_shader_parameter("map_size", Vector2(map_size))
	var cover: ColorRect = ColorRect.new()
	cover.size = Vector2(map_size * TILE)
	cover.material = _material
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cover)


## Chamado a cada quadro; só recalcula quando muda de tile ou o mapa muda.
func follow(grid: WorldGrid, eye: Vector2) -> void:
	# A luz anda de quadradinho em quadradinho, sem tremular.
	_material.set_shader_parameter("eye", ((eye / TILE * SUB).floor() + Vector2.ONE * 0.5) / SUB)
	_material.set_shader_parameter("radius", radius)
	_material.set_shader_parameter("relief", 1.0 if reduced else 0.0)
	var shown: PackedVector3Array = []
	for lamp: Vector3 in lamps.slice(0, MAX_LAMPS):
		shown.append(Vector3(lamp.x / TILE, lamp.y / TILE, lamp.z))
	_material.set_shader_parameter("lamp_count", shown.size())
	shown.resize(MAX_LAMPS)
	_material.set_shader_parameter("lamps", shown)
	var cell: Vector2i = Vector2i((eye / TILE).floor())
	if cell == _last_cell and not _dirty:
		return
	_last_cell = cell
	_dirty = false
	var before: Dictionary[Vector2i, bool] = _visible
	_visible = Visibility.compute(grid, eye, radius, depth)
	for lamp: Vector3 in lamps:
		var at: Vector2 = Vector2(lamp.x, lamp.y)
		if eye.distance_to(at) <= LAMP_SIGHT * TILE and Visibility.clear_between(grid, eye, at):
			_visible.merge(Visibility.compute(grid, at, lamp.z))
	_explored.merge(_visible)
	for old: Vector2i in before:
		if not _visible.has(old):
			_paint(old, State.EXPLORED)
	for seen: Vector2i in _visible:
		_paint(seen, State.VISIBLE)
	_texture.update(_image)


## Um byte por célula explorada, para o save.
func seen_bytes() -> PackedByteArray:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(_size.x * _size.y)
	for cell: Vector2i in _explored:
		if Rect2i(Vector2i.ZERO, _size).has_point(cell):
			bytes[cell.y * _size.x + cell.x] = 1
	return bytes


func restore(bytes: PackedByteArray) -> void:
	for i: int in bytes.size():
		if bytes[i] > 0:
			var cell: Vector2i = Vector2i(i % _size.x, i / _size.x)
			_explored[cell] = true
			_paint(cell, State.EXPLORED)
	_dirty = true


func invalidate() -> void:
	_dirty = true


func is_visible_cell(cell: Vector2i) -> bool:
	return not visible or _is_open(cell) or _visible.has(cell)


func is_explored(cell: Vector2i) -> bool:
	return _is_open(cell) or _explored.has(cell)


# Céu e contorno do terreno: sempre claros. O interior das montanhas fica oculto.
func _is_open(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.x >= _rows.size():
		return cell.y < WorldGenerator.SURFACE
	return cell.y < _rows[cell.x] or WorldGenerator.is_exposed(_rows, cell)


func _paint(cell: Vector2i, state: State) -> void:
	if Rect2i(Vector2i.ZERO, _size).has_point(cell):
		_image.set_pixelv(cell, Color((State.OPEN if _is_open(cell) else state) / 3.0, 0, 0))
