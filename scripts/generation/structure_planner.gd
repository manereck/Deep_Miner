class_name StructurePlanner
extends RefCounted
## Decide onde ficam o acampamento e o cofre de cada mina e abre espaço para eles.
## Uma estrutura é um dicionário simples, que vai inteiro para o save:
## {"kind", "x", "y" (canto de cima do espaço livre), "flip", "loot", "key", "key_taken", "open"}

const CAMP: StringName = &"camp"
const VAULT: StringName = &"vault"
const CAMP_SIZE: Vector2i = Vector2i(12, 4)
const VAULT_SIZE: Vector2i = Vector2i(8, 4)  # por dentro; a parede ocupa mais um bloco em volta
const CAMP_CHANCE: float = 0.5
const VAULT_CHANCE: float = 0.25
const CAMP_DEPTH: Vector2i = Vector2i(20, 55)
const VAULT_DEPTH: Vector2i = Vector2i(40, 89)
const KEY_NEAR: int = 5
const KEY_FAR: int = 10
const PLAIN: Array[StringName] = [&"dirt", &"stone", &"golden_rock"]
const CRYSTALS: Array[StringName] = [&"impulse_crystal", &"mining_crystal"]


## `cells` só é consultado para escolher uma boa pedra para a chave.
static func plan(seed_value: int, cells: Dictionary[Vector2i, StringName]) -> Array[Dictionary]:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("estruturas:%d" % seed_value)
	var result: Array[Dictionary] = []
	var blocked: Array[Rect2i] = [WorldGenerator.ELEVATOR_ROOM.grow(4), WorldGenerator.ELEVATOR_SHAFT.grow(3)]
	# Os sorteios acontecem sempre, para um não mexer no outro.
	var wants_camp: bool = rng.randf() < CAMP_CHANCE
	var wants_vault: bool = rng.randf() < VAULT_CHANCE
	if wants_camp:
		var at: Vector2i = _spot(rng, CAMP_SIZE, CAMP_DEPTH, 2, blocked + ([WorldGenerator.complex_area(seed_value).grow(1)] as Array[Rect2i]))
		if at.x >= 0:
			result.append({"kind": String(CAMP), "x": at.x, "y": at.y, "flip": rng.randf() < 0.5, "loot": _camp_loot(rng)})
			blocked.append(Rect2i(at, CAMP_SIZE).grow(3))
	if wants_vault:
		var at: Vector2i = _spot(rng, VAULT_SIZE, VAULT_DEPTH, 5, blocked)
		if at.x >= 0:
			var vault: Dictionary = {"kind": String(VAULT), "x": at.x, "y": at.y, "flip": rng.randf() < 0.5, "loot": _vault_loot(rng), "open": false, "key_taken": false}
			var key: Vector2i = _key_spot(rng, vault, cells, blocked)
			vault["key"] = [key.x, key.y]
			result.append(vault)
	return result


static func inner(structure: Dictionary) -> Rect2i:
	return Rect2i(Vector2i(structure["x"], structure["y"]), CAMP_SIZE if structure["kind"] == String(CAMP) else VAULT_SIZE)


## As duas células da porta, na altura do chão.
static func door_cells(vault: Dictionary) -> Array[Vector2i]:
	var room: Rect2i = inner(vault)
	var x: int = room.end.x if vault["flip"] else room.position.x - 1
	return [Vector2i(x, room.end.y - 2), Vector2i(x, room.end.y - 1)]


static func key_cell(vault: Dictionary) -> Vector2i:
	return Vector2i(vault["key"][0], vault["key"][1])


static func carve(cells: Dictionary[Vector2i, StringName], structures: Array[Dictionary], seed_value: int) -> void:
	var before: Array[int] = [_count(cells, CRYSTALS[0]), _count(cells, CRYSTALS[1])]
	for structure: Dictionary in structures:
		var room: Rect2i = inner(structure)
		if structure["kind"] == String(VAULT):
			for cell: Vector2i in _cells(room.grow(1)):
				cells[cell] = &"vault_wall"
			var doors: Array[Vector2i] = door_cells(structure)
			var out: int = 1 if structure["flip"] else -1
			for step: int in range(1, 4):  # corredor até a porta
				for door: Vector2i in doors:
					cells.erase(door + Vector2i(out * step, 0))
				_floor(cells, doors[1] + Vector2i(out * step, 1))
			for door: Vector2i in doors:
				cells[door] = &"vault_door"
		else:
			for x: int in range(room.position.x, room.end.x):
				_floor(cells, Vector2i(x, room.end.y))
		for cell: Vector2i in _cells(room):
			cells.erase(cell)
	for structure: Dictionary in structures:
		if structure["kind"] == String(VAULT):
			var key: Vector2i = key_cell(structure)
			cells[key] = &"key_stone"
			if not WorldGenerator.STEPS.any(func(step: Vector2i) -> bool: return not cells.has(key + step)):
				for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:  # nicho, para a pedra aparecer
					if cells.get(key + step, &"") in PLAIN:
						cells.erase(key + step)
	_restore_crystals(cells, before, seed_value)


# O espaço aberto pode ter apagado cristais da caverna: voltam em outro ponto dela.
static func _restore_crystals(cells: Dictionary[Vector2i, StringName], before: Array[int], seed_value: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("cristais:%d" % seed_value)
	var area: Rect2i = WorldGenerator.crystal_area(seed_value)
	for i: int in CRYSTALS.size():
		var missing: int = before[i] - _count(cells, CRYSTALS[i])
		while missing > 0:
			var at: Vector2i = area.position + Vector2i(rng.randi_range(0, area.size.x - 1), rng.randi_range(0, area.size.y - 1))
			if cells.get(at) in [&"dirt", &"stone"]:
				cells[at] = CRYSTALS[i]
				missing -= 1


static func _spot(rng: RandomNumberGenerator, size: Vector2i, depth: Vector2i, margin: int, blocked: Array[Rect2i]) -> Vector2i:
	for attempt: int in 200:
		var feet: int = WorldGenerator.SURFACE - 1 + rng.randi_range(depth.x, depth.y)  # linha em que se pisa
		var at: Vector2i = Vector2i(rng.randi_range(margin, WorldGenerator.WIDTH - size.x - margin), feet - size.y + 1)
		var room: Rect2i = Rect2i(at, size).grow(1)
		if not blocked.any(func(other: Rect2i) -> bool: return other.intersects(room)):
			return at
	return Vector2i(-1, -1)


static func _key_spot(rng: RandomNumberGenerator, vault: Dictionary, cells: Dictionary[Vector2i, StringName], blocked: Array[Rect2i]) -> Vector2i:
	var walls: Rect2i = inner(vault).grow(1)
	var near: Rect2i = walls.grow(KEY_NEAR - 1)
	var limits: Rect2i = Rect2i(1, WorldGenerator.SURFACE + 3, WorldGenerator.WIDTH - 2, WorldGenerator.GOLDEN_END - WorldGenerator.SURFACE - 4)
	var shown: Array[Vector2i] = []
	var buried: Array[Vector2i] = []
	for cell: Vector2i in _cells(walls.grow(KEY_FAR).intersection(limits)):
		if near.has_point(cell) or not cells.get(cell, &"") in PLAIN or blocked.any(func(other: Rect2i) -> bool: return other.has_point(cell)):
			continue
		buried.append(cell)
		if WorldGenerator.STEPS.any(func(step: Vector2i) -> bool: return not cells.has(cell + step)):
			shown.append(cell)
	var options: Array[Vector2i] = shown if not shown.is_empty() else buried
	return options[rng.randi_range(0, options.size() - 1)]


static func _camp_loot(rng: RandomNumberGenerator) -> Dictionary:
	var loot: Dictionary = {"copper": 8} if rng.randf() < 0.5 else {"iron": 5}
	loot.merge([{"coal": 6}, {"scrap": 4}, {"crystal_impulse": 1}, {"crystal_mining": 1}][rng.randi_range(0, 3)])
	return loot


static func _vault_loot(rng: RandomNumberGenerator) -> Dictionary:
	return [{"gold_ingot": 3, "steel": 3}, {"gold_ingot": 5}, {"gold_ingot": 3, "crystal_impulse": 1}, {"gold_ingot": 3, "crystal_mining": 1}][rng.randi_range(0, 3)]


static func _floor(cells: Dictionary[Vector2i, StringName], cell: Vector2i) -> void:
	if not cells.has(cell):
		cells[cell] = WorldGenerator.rock_at(cell.y)


static func _cells(area: Rect2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			result.append(Vector2i(x, y))
	return result


static func _count(cells: Dictionary[Vector2i, StringName], id: StringName) -> int:
	return cells.values().count(id)
