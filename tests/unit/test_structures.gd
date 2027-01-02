extends SceneTree
## godot --headless --script res://tests/unit/test_structures.gd
## Golden, elevador, acampamento, cofre e chave em muitas minas.

const SEEDS: int = 300
var _failures: int = 0


func _init() -> void:
	var camps: int = 0
	var vaults: int = 0
	var visible_keys: int = 0
	var gold: int = 0
	for seed_value: int in range(1, SEEDS + 1):
		var structures: Array[Dictionary] = []
		var cells: Dictionary[Vector2i, StringName] = WorldGenerator.generate(seed_value, structures)
		var count: Callable = func(id: StringName, area: Rect2i) -> int:
			return cells.keys().filter(func(cell: Vector2i) -> bool: return cells[cell] == id and area.has_point(cell)).size()
		var deep: Rect2i = Rect2i(0, WorldGenerator.MINE_END + 1, WorldGenerator.WIDTH, WorldGenerator.GOLDEN_END - WorldGenerator.MINE_END - 1)
		if seed_value <= 40:
			gold += count.call(&"gold_ore", Rect2i(0, 0, 999, 999))
			_check(count.call(&"gold_ore", Rect2i(0, 0, WorldGenerator.WIDTH, WorldGenerator.GOLDEN_START - 1)) == 0, "ouro só em Golden, seed %d" % seed_value)
			for id: StringName in [&"copper_ore", &"iron_ore", &"stone", &"dirt"]:
				_check(count.call(id, deep) == 0, "%s em Golden, seed %d" % [id, seed_value])
			for id: StringName in [&"impulse_crystal", &"mining_crystal", &"dynamite"]:
				_check(count.call(id, deep) <= WorldGenerator.GOLDEN_RARE + 1, "%s raro em Golden, seed %d" % [id, seed_value])
		var room: Rect2i = WorldGenerator.ELEVATOR_ROOM
		for x: int in range(room.position.x, room.end.x):
			for y: int in range(room.position.y, room.end.y):
				_check(not cells.has(Vector2i(x, y)), "sala do elevador livre, seed %d" % seed_value)
			_check(cells.get(Vector2i(x, room.end.y)) == &"old_planks", "piso do elevador, seed %d" % seed_value)
		for structure: Dictionary in structures:
			var inner: Rect2i = StructurePlanner.inner(structure)
			_check(not inner.grow(2).intersects(room), "longe do elevador, seed %d" % seed_value)
			var feet: int = inner.end.y - WorldGenerator.SURFACE
			for y: int in range(inner.position.y, inner.end.y):
				for x: int in range(inner.position.x, inner.end.x):
					_check(not cells.has(Vector2i(x, y)), "interior livre, seed %d" % seed_value)
			if structure["kind"] == "camp":
				camps += 1
				_check(feet >= 20 and feet <= 55, "acampamento a %d, seed %d" % [feet, seed_value])
				_check(int(structure["loot"].get("copper", 0)) == 8 or int(structure["loot"].get("iron", 0)) == 5, "saque do acampamento")
				_check(structure["loot"].size() == 2, "um extra no acampamento")
				for x: int in range(inner.position.x, inner.end.x):
					_check(cells.has(Vector2i(x, inner.end.y)), "chão do acampamento, seed %d" % seed_value)
				continue
			vaults += 1
			_check(feet >= 40 and feet <= 90, "cofre a %d, seed %d" % [feet, seed_value])
			_check(int(structure["loot"]["gold_ingot"]) >= 3, "saque do cofre")
			var walls: Rect2i = inner.grow(1)
			var doors: Array[Vector2i] = StructurePlanner.door_cells(structure)
			for y: int in range(walls.position.y, walls.end.y):
				for x: int in range(walls.position.x, walls.end.x):
					var cell: Vector2i = Vector2i(x, y)
					if not inner.has_point(cell):
						_check(cells.get(cell) == (&"vault_door" if cell in doors else &"vault_wall"), "parede inteira, seed %d em %s" % [seed_value, cell])
			var key: Vector2i = StructurePlanner.key_cell(structure)
			var gap: Vector2i = Vector2i(maxi(walls.position.x - key.x, key.x - walls.end.x + 1), maxi(walls.position.y - key.y, key.y - walls.end.y + 1))
			var away: int = maxi(gap.x, gap.y)
			_check(cells.get(key) == &"key_stone" and away >= 5 and away <= 10, "chave a %d blocos, seed %d" % [away, seed_value])
			visible_keys += int(WorldGenerator.STEPS.any(func(step: Vector2i) -> bool: return not cells.has(key + step)))
		if seed_value <= 20:
			var again: Array[Dictionary] = []
			_check(WorldGenerator.generate(seed_value, again) == cells and again == structures, "mesma seed, mesma mina")
	_check(camps > SEEDS * 0.42 and camps < SEEDS * 0.58, "acampamento em metade das minas: %d de %d" % [camps, SEEDS])
	_check(vaults > SEEDS * 0.18 and vaults < SEEDS * 0.32, "cofre em um quarto das minas: %d de %d" % [vaults, SEEDS])
	_check(visible_keys == vaults, "chave sempre com um lado à mostra: %d de %d" % [visible_keys, vaults])
	for id: String in ["vault_wall", "vault_door", "old_planks"]:
		var block: BlockDefinition = load("res://resources/blocks/%s.tres" % id)
		_check(block.unbreakable and block.blast_proof, "%s não quebra" % id)
	var strong: BlockDefinition = load("res://resources/blocks/vault_wall.tres")
	var grid: WorldGrid = WorldGrid.new()
	var wall: BlockState = grid.place(strong, Vector2i(2, 0))
	var result: MiningRules.Result = MiningRules.strike(grid, func(_b: BlockState) -> BlockDefinition: return strong,
		Vector2(8, 8), Vector2(40, 8), 3, 9999.0, RandomNumberGenerator.new(), Inventory.new().can_accept)
	_check(result == MiningRules.Result.UNBREAKABLE and not wall.is_destroyed, "nem a picareta de aço")
	print("structures: %d falha(s) | %d acampamentos e %d cofres em %d minas | %.0f minérios de ouro por mina" % [_failures, camps, vaults, SEEDS, gold / 40.0])
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		if _failures < 15:
			printerr("FALHOU: " + name)
