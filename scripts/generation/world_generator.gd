class_name WorldGenerator
extends RefCounted
## Gera o mapa como dados (célula -> id do bloco). Mesma seed e versão = mesmo mapa.

const VERSION: int = 13
const WIDTH: int = 120
const MAX_DEPTH: int = 150
const HEIGHT: int = SURFACE + MAX_DEPTH
const GOLDEN_END: int = 98
const VOLCANIC_END: int = 128
const MINE_END: int = 68     # fim da mina antiga; daqui para baixo é Golden
const SURFACE: int = 8       # primeira linha de terreno
const SKY_ROWS: int = 32     # céu acima da superfície; o limite nunca aparece na tela
const MOUNTAIN_HEIGHT: int = 6
const MOUNTAIN_WIDTH: Vector2i = Vector2i(14, 19)  # mínimo e máximo
const MOUNTAIN_STEP: int = 2  # degrau entre colunas; o pulo alcança 3
const MOUNTAIN_COAL: Vector2i = Vector2i(2, 4)  # blocos por montanha
const STONE_START: int = 30
const CAVES: int = 32
const VEINS: int = 110
const IRON_START: int = 35
const IRON_VEINS: int = 60
const COAL_VEINS: int = 130
const CRYSTAL_SIZE: Vector2i = Vector2i(42, 34)  # encosta na parede do mundo; o complexo tem a mesma largura
const CRYSTAL_TOP: int = 24
const CRYSTALS_EACH: int = 10
const COMPLEX_TOP: int = 30
const ROOMS: int = 6
const DYNAMITES: int = 12
const GOLDEN_START: int = 67  # profundidade 60
const GOLDEN_CAVES: int = 16
const GOLDEN_HALLS: int = 4  # salões, um por quarto da largura
const GOLD_VEINS: int = 57
const GOLDEN_IRON_VEINS: int = 18
const GOLDEN_RARE: int = 2  # cristais de cada tipo e dinamites em toda a região
## Sala do elevador: sempre no mesmo lugar, bem debaixo da base (profundidade 78).
const ELEVATOR_ROOM: Rect2i = Rect2i(52, 81, 16, 5)
const ELEVATOR_SHAFT: Rect2i = Rect2i(58, 77, 4, 4)
const STEPS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


## `structures`, se dado, recebe as estruturas desta mina (ver StructurePlanner).
static func generate(seed_value: int, structures: Array[Dictionary] = []) -> Dictionary[Vector2i, StringName]:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var cells: Dictionary[Vector2i, StringName] = {}
	for x: int in WIDTH:
		var stone_line: int = STONE_START + rng.randi_range(-2, 2)
		for y: int in range(SURFACE, MINE_END):
			cells[Vector2i(x, y)] = &"stone" if y >= stone_line else &"dirt"
	# Cavernas: passeios aleatórios abrindo áreas 2x2, longe da superfície.
	for i: int in CAVES:
		var at: Vector2i = Vector2i(rng.randi_range(2, WIDTH - 4), rng.randi_range(SURFACE + 8, MINE_END - 5))
		for j: int in 22:
			for offset: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				cells.erase(at + offset)
			at = (at + STEPS[rng.randi_range(0, 3)]).clamp(Vector2i(0, SURFACE + 5), Vector2i(WIDTH - 2, MINE_END - 2))
	# Veios de cobre, só em blocos existentes.
	for i: int in VEINS:
		var at: Vector2i = Vector2i(rng.randi_range(0, WIDTH - 1), rng.randi_range(SURFACE + 2, MINE_END - 1))
		for j: int in rng.randi_range(3, 6):
			if cells.has(at):
				cells[at] = &"copper_ore"
			at += STEPS[rng.randi_range(0, 3)]
	# Ferro por último: seeds antigas mantêm terreno e cobre.
	for i: int in IRON_VEINS:
		var at: Vector2i = Vector2i(rng.randi_range(0, WIDTH - 1), rng.randi_range(IRON_START, MINE_END - 1))
		for j: int in rng.randi_range(2, 4):
			if at.y >= IRON_START and cells.get(at) == &"stone":
				cells[at] = &"iron_ore"
			at += STEPS[rng.randi_range(0, 3)]
	for i: int in COAL_VEINS:
		var at: Vector2i = Vector2i(rng.randi_range(0, WIDTH - 1), rng.randi_range(SURFACE + 2, MINE_END - 1))
		for j: int in rng.randi_range(3, 5):
			if cells.get(at) in [&"dirt", &"stone"]:
				cells[at] = &"coal_ore"
			at += STEPS[rng.randi_range(0, 3)]
	var area: Rect2i = crystal_area(seed_value)
	_add_crystal_cavern(cells, rng, area)
	for id: StringName in [&"impulse_crystal", &"mining_crystal"]:
		var placed: int = 0
		while placed < CRYSTALS_EACH:
			var at: Vector2i = area.position + Vector2i(rng.randi_range(0, area.size.x - 1), rng.randi_range(0, area.size.y - 1))
			if cells.get(at) in [&"dirt", &"stone"]:
				cells[at] = id
				placed += 1
	_add_complex(cells, rng, complex_area(seed_value))
	_add_golden(cells, seed_value)
	_add_elevator_room(cells)
	structures.assign(StructurePlanner.plan(seed_value, cells))
	StructurePlanner.carve(cells, structures, seed_value)
	_add_mountains(cells, seed_value)
	# A camada da grama é só terra: os veios podem subir até ela.
	var rows: PackedInt32Array = surface_rows(seed_value)
	for x: int in WIDTH:
		cells[Vector2i(x, rows[x])] = &"dirt"
	# Extensão provisória: as novas regiões terão conteúdo próprio na próxima etapa.
	for y: int in range(GOLDEN_END, HEIGHT):
		for x: int in WIDTH:
			cells[Vector2i(x, y)] = rock_at(y)
	return cells


## Primeira linha de terreno de cada coluna. SURFACE fora das montanhas.
## Usa sorteio próprio: as montanhas não mudam o subsolo da seed.
static func surface_rows(seed_value: int) -> PackedInt32Array:
	var rng: RandomNumberGenerator = _mountain_rng(seed_value)
	var rows: PackedInt32Array = []
	rows.resize(WIDTH)
	rows.fill(SURFACE)
	for side: int in 2:
		var width: int = rng.randi_range(MOUNTAIN_WIDTH.x, MOUNTAIN_WIDTH.y)
		var summit: int = rng.randi_range(MOUNTAIN_HEIGHT - 1, MOUNTAIN_HEIGHT)
		var at_summit: int = rng.randi_range(6, width - 4)
		var height: int = 0
		for i: int in width:  # de dentro do mapa para o canto
			var target: float = float(summit) * (i + 1) / (at_summit + 1) if i <= at_summit else summit - (i - at_summit) * 0.5
			var wanted: int = roundi(target) + (0 if i == at_summit else [-1, 0, 0, 0, 1][rng.randi_range(0, 4)])
			wanted = maxi(wanted, height) if i <= at_summit else mini(wanted, height)  # sem picos soltos
			height = clampi(clampi(wanted, height - MOUNTAIN_STEP, height + MOUNTAIN_STEP), 1, MOUNTAIN_HEIGHT)
			rows[width - 1 - i if side == 0 else WIDTH - width + i] = SURFACE - height
	return rows


## O bloco aparece contra o céu? Cima e lados; o interior da montanha não.
static func is_exposed(rows: PackedInt32Array, cell: Vector2i) -> bool:
	if cell.x < 0 or cell.x >= rows.size() or cell.y < rows[cell.x]:
		return false
	return cell.y == rows[cell.x] or (cell.x > 0 and cell.y < rows[cell.x - 1]) \
		or (cell.x < rows.size() - 1 and cell.y < rows[cell.x + 1])


static func _mountain_rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("montanhas:%d" % seed_value)
	return rng


static func _add_mountains(cells: Dictionary[Vector2i, StringName], seed_value: int) -> void:
	var rows: PackedInt32Array = surface_rows(seed_value)
	var rng: RandomNumberGenerator = _mountain_rng(seed_value + 1)
	for side: int in 2:
		var hidden: Array[Vector2i] = []
		for x: int in range(side * WIDTH / 2, (side + 1) * WIDTH / 2):
			for y: int in range(rows[x], SURFACE):
				var cell: Vector2i = Vector2i(x, y)
				cells[cell] = &"stone" if y - rows[x] >= rng.randi_range(2, 3) else &"dirt"
				if not is_exposed(rows, cell):
					hidden.append(cell)
		for i: int in mini(rng.randi_range(MOUNTAIN_COAL.x, MOUNTAIN_COAL.y), hidden.size()):
			cells[hidden.pop_at(rng.randi_range(0, hidden.size() - 1))] = &"coal_ore"


## Terreno liso da linha: o que preenche o chão das salas.
static func rock_at(y: int) -> StringName:
	return &"golden_rock" if y >= GOLDEN_START and y < GOLDEN_END else &"stone" if y >= STONE_START else &"dirt"


## Golden: ouro e um pouco de ferro, com cristais e dinamites muito raros. Sorteio próprio: nada acima muda.
static func _add_golden(cells: Dictionary[Vector2i, StringName], seed_value: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("golden:%d" % seed_value)
	for x: int in WIDTH:
		for y: int in range(GOLDEN_START + rng.randi_range(-1, 1), GOLDEN_END):
			if y >= MINE_END or cells.get(Vector2i(x, y)) == &"stone":
				cells[Vector2i(x, y)] = &"golden_rock"
	for i: int in GOLDEN_CAVES:
		var at: Vector2i = Vector2i(rng.randi_range(2, WIDTH - 4), rng.randi_range(MINE_END + 3, GOLDEN_END - 5))
		for j: int in 26:
			for offset: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				cells.erase(at + offset)
			at = (at + STEPS[rng.randi_range(0, 3)]).clamp(Vector2i(0, MINE_END + 1), Vector2i(WIDTH - 2, GOLDEN_END - 3))
	_add_golden_halls(cells, seed_value)
	for i: int in GOLD_VEINS + GOLDEN_IRON_VEINS:
		var at: Vector2i = Vector2i(rng.randi_range(0, WIDTH - 1), rng.randi_range(MINE_END + 1, GOLDEN_END - 1))
		for j: int in rng.randi_range(2, 4):
			if cells.get(at) == &"golden_rock":
				cells[at] = &"gold_ore" if i < GOLD_VEINS else &"golden_iron_ore"
			at += STEPS[rng.randi_range(0, 3)]
	for id: StringName in [&"impulse_crystal", &"mining_crystal", &"dynamite"]:
		var placed: int = 0
		while placed < GOLDEN_RARE:
			var at: Vector2i = Vector2i(rng.randi_range(0, WIDTH - 1), rng.randi_range(MINE_END + 1, GOLDEN_END - 1))
			if cells.get(at) == &"golden_rock" and not ELEVATOR_ROOM.grow(2).has_point(at) and not ELEVATOR_SHAFT.has_point(at):
				cells[at] = id
				placed += 1


## Salões de Golden: largos e altos, com o chão quase plano, pontas no teto e colunas. Só existem aqui.
static func _add_golden_halls(cells: Dictionary[Vector2i, StringName], seed_value: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("saloes:%d" % seed_value)
	var sector: int = WIDTH / GOLDEN_HALLS
	for i: int in GOLDEN_HALLS:
		var half: int = rng.randi_range(9, 13)
		var center: int = sector * i + rng.randi_range(half, sector - half)
		var ground: int = rng.randi_range(MINE_END + 11, GOLDEN_END - 4)
		var tall: int = rng.randi_range(6, 8)
		var column: int = center + rng.randi_range(3, half - 4) * (1 if rng.randf() < 0.5 else -1)
		for x: int in range(maxi(center - half, 0), mini(center + half + 1, WIDTH)):
			var side: float = float(x - center) / (half + 1)
			var room: int = maxi(roundi(tall * sqrt(1.0 - side * side)) + rng.randi_range(-1, 0), 1)
			var spike: int = rng.randi_range(1, 3) if rng.randf() < 0.22 and room > 5 else 0
			var bump: int = 1 if rng.randf() < 0.15 and room > 3 else 0
			if x == column or x == column + 1:
				continue  # coluna de pedra, do chão ao teto
			for y: int in range(ground - room + spike, ground - bump):
				var cell: Vector2i = Vector2i(x, y)
				if not ELEVATOR_ROOM.grow(2).has_point(cell) and not ELEVATOR_SHAFT.grow(2).has_point(cell):
					cells.erase(cell)


## Sala sem minério nenhum, com piso que não quebra: o elevador nunca fica sem chão.
static func _add_elevator_room(cells: Dictionary[Vector2i, StringName]) -> void:
	for area: Rect2i in [ELEVATOR_ROOM, ELEVATOR_SHAFT]:
		for x: int in range(area.position.x, area.end.x):
			for y: int in range(area.position.y, area.end.y):
				cells.erase(Vector2i(x, y))
	for x: int in range(ELEVATOR_ROOM.position.x, ELEVATOR_ROOM.end.x):
		cells[Vector2i(x, ELEVATOR_ROOM.end.y)] = &"old_planks"


## Complexo Abandonado: sempre do lado oposto às cavernas.
static func complex_area(seed_value: int) -> Rect2i:
	var crystal: Rect2i = crystal_area(seed_value)
	var x: int = WIDTH - CRYSTAL_SIZE.x if crystal.position.x == 0 else 0
	return Rect2i(x, COMPLEX_TOP, CRYSTAL_SIZE.x, 32)


static func _add_complex(cells: Dictionary[Vector2i, StringName], rng: RandomNumberGenerator, area: Rect2i) -> void:
	# Salas retangulares com piso e teto de parede antiga.
	for i: int in ROOMS:
		var size: Vector2i = Vector2i(rng.randi_range(8, 14), rng.randi_range(3, 4))
		var at: Vector2i = area.position + Vector2i(rng.randi_range(0, area.size.x - size.x), 1 + (i * 5) % (area.size.y - 6))
		for x: int in size.x:
			cells[at + Vector2i(x, -1)] = &"metal_wall"
			cells[at + Vector2i(x, size.y)] = &"metal_wall"
			for y: int in size.y:
				cells.erase(at + Vector2i(x, y))
	for i: int in 50:
		var at: Vector2i = area.position + Vector2i(rng.randi_range(0, area.size.x - 1), rng.randi_range(0, area.size.y - 1))
		for j: int in rng.randi_range(2, 4):
			if area.has_point(at) and cells.get(at) in [&"dirt", &"stone"]:
				cells[at] = &"scrap_pile"
			at += STEPS[rng.randi_range(0, 3)]
	# Dinamites apoiadas em algum piso.
	var floors: Array[Vector2i] = []
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			if not cells.has(Vector2i(x, y)) and cells.has(Vector2i(x, y + 1)):
				floors.append(Vector2i(x, y))
	for i: int in mini(DYNAMITES, floors.size()):
		cells[floors.pop_at(rng.randi_range(0, floors.size() - 1))] = &"dynamite"


## Cavernas Cristalinas: à esquerda ou à direita, conforme a seed.
static func crystal_area(seed_value: int) -> Rect2i:
	var left: bool = posmod(hash(seed_value), 2) == 0
	return Rect2i(Vector2i(0 if left else WIDTH - CRYSTAL_SIZE.x, CRYSTAL_TOP), CRYSTAL_SIZE)


static func _add_crystal_cavern(cells: Dictionary[Vector2i, StringName], rng: RandomNumberGenerator, area: Rect2i) -> void:
	# Salões amplos, abertos por passeios 3x3.
	for i: int in 6:
		var at: Vector2i = area.position + Vector2i(rng.randi_range(4, area.size.x - 5), rng.randi_range(4, area.size.y - 5))
		for j: int in 26:
			for y: int in 3:
				for x: int in 3:
					cells.erase(at + Vector2i(x, y))
			at = (at + STEPS[rng.randi_range(0, 3)]).clamp(area.position, area.end - Vector2i(3, 3))
	for i: int in 60:
		var at: Vector2i = area.position + Vector2i(rng.randi_range(0, area.size.x - 1), rng.randi_range(0, area.size.y - 1))
		for j: int in rng.randi_range(3, 5):
			if area.has_point(at) and cells.get(at) in [&"dirt", &"stone"]:
				cells[at] = &"quartz_ore"
			at += STEPS[rng.randi_range(0, 3)]
