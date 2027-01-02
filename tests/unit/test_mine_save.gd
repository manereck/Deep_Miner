extends SceneTree
## godot --headless --script res://tests/unit/test_mine_save.gd
## Tenta estragar o save da mina de todo jeito: os itens da base nunca podem sumir.

const PATH: String = "user://test_mine_save/save.json"
var _failures: int = 0


func _init() -> void:
	_clean()
	var saves: SaveService = SaveService.new(PATH)
	var progress: Progress = Progress.new()
	progress.storage = {&"coal": 79, &"gold_ingot": 3}
	progress.upgrades = {&"copper_pickaxe": 2}
	progress.forges = [{"recipe": "steel", "left": 2, "elapsed": 3.5, "coal": 1}]
	progress.elevator_found = true
	progress.mine = _mine(31)
	_check(MineSave.is_valid(progress.mine), "a mina de teste é válida")
	_check(saves.save_progress(progress), "grava com a mina")
	var size: int = FileAccess.get_file_as_string(PATH).length()
	_check(size < 40000, "arquivo pequeno (%d bytes)" % size)
	var again: Progress = saves.load_progress()
	_check(again.storage == progress.storage and again.upgrades == progress.upgrades and again.elevator_found, "progresso relido")
	_check(again.forges == progress.forges, "forja continua de onde estava")
	_check(MineSave.unpack(again.mine) == MineSave.unpack(progress.mine), "mesmos blocos")
	_check(MineSave.structures(again.mine) == progress.mine["structures"], "mesmas estruturas")
	_check(again.mine["bag"] == {"iron": 4.0} and again.mine["held"] == ["crystal_mining"], "mesma carga")
	# Salvar muitas vezes não cria arquivos nem cresce.
	for i: int in 40:
		_check(saves.save_progress(again), "grava de novo")
		again = saves.load_progress()
	_check(DirAccess.get_files_at(ProjectSettings.globalize_path(PATH.get_base_dir())).size() == 2, "só o save e um backup")
	_check(absi(FileAccess.get_file_as_string(PATH).length() - size) < 200, "o arquivo não cresce")
	_check(again.storage == progress.storage and MineSave.unpack(again.mine) == MineSave.unpack(progress.mine), "40 voltas sem mudar nada")
	var good: String = FileAccess.get_file_as_string(PATH)

	# Um save v5, com a mina de 90 blocos, é expandido sem perder células ou visibilidade.
	_clean()
	var legacy: Dictionary = JSON.parse_string(good)
	legacy["schema_version"] = 5
	legacy["generator_version"] = 12
	var old_mine: Dictionary = legacy["data"]["mine"]
	var old_size: int = WorldGenerator.WIDTH * WorldGenerator.GOLDEN_END
	var old_blocks: PackedByteArray = MineSave.stretch(old_mine["blocks"]).slice(0, old_size)
	var old_seen: PackedByteArray = MineSave.stretch(old_mine["seen"]).slice(0, old_size)
	old_mine["blocks"] = MineSave.squeeze(old_blocks)
	old_mine["seen"] = MineSave.squeeze(old_seen)
	old_mine.erase("width")
	old_mine.erase("height")
	legacy["check"] = SaveService._seal(5, legacy["data"])
	var legacy_text: String = JSON.stringify(legacy)
	_write(PATH, legacy_text)
	var migrated: Progress = saves.load_progress()
	_check(MineSave.is_valid(migrated.mine), "mina v5 ampliada")
	_check(migrated.storage == progress.storage and migrated.mine["player"] == old_mine["player"] and migrated.mine["health"] == old_mine["health"], "progresso v5 preservado")
	var new_blocks: PackedByteArray = MineSave.stretch(migrated.mine["blocks"])
	var new_seen: PackedByteArray = MineSave.stretch(migrated.mine["seen"])
	_check(new_blocks.slice(0, old_size) == old_blocks and new_seen.slice(0, old_size) == old_seen, "terreno e exploração originais intactos")
	var stone: int = migrated.mine["ids"].find("stone") + 1
	_check(Array(new_blocks.slice(old_size)).all(func(v: int) -> bool: return v == stone) and Array(new_seen.slice(old_size)).all(func(v: int) -> bool: return v == 0), "extensão preenchida e não revelada")
	_check(FileAccess.get_file_as_string(PATH + ".v5") == legacy_text, "backup v5 exato")
	_check(saves.save_progress(migrated) and MineSave.is_valid(saves.load_progress().mine), "grava e reabre formato novo")
	_clean()

	# Arquivo cortado em qualquer ponto (queda de energia): sempre volta pelo backup.
	for i: int in 60:
		_write(PATH, good.left(good.length() * i / 60))
		_write(PATH + ".bak", good)
		_same(SaveService.new(PATH).load_progress(), progress, "cortado em %d/60" % i)
	# Bytes trocados ao acaso: ou o arquivo ainda serve, ou o backup entra. Itens nunca somem.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	for i: int in 200:
		var bytes: PackedByteArray = good.to_utf8_buffer()
		for j: int in rng.randi_range(1, 6):
			bytes[rng.randi_range(0, bytes.size() - 1)] = rng.randi_range(32, 126)
		var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
		file.store_buffer(bytes)
		file.close()
		_write(PATH + ".bak", good)
		var read: Progress = SaveService.new(PATH).load_progress()
		_same(read, progress, "bytes trocados %d" % i)
		_check(MineSave.unpack(read.mine) == MineSave.unpack(progress.mine) and read.forges == progress.forges, "mina intacta com bytes trocados %d" % i)
	# Um .tmp pela metade, deixado por uma queda, é ignorado.
	_write(PATH, good)
	_write(PATH + ".tmp", good.left(50))
	_same(SaveService.new(PATH).load_progress(), progress, "temporário pela metade")
	# Sumiu o principal (queda entre as duas trocas de nome): vale o backup.
	DirAccess.remove_absolute(PATH)
	_write(PATH + ".bak", good)
	_same(SaveService.new(PATH).load_progress(), progress, "sem o arquivo principal")

	# Só a mina estragada, sem backup: a mina é refeita e o resto fica.
	var broken: Array[Callable] = [
		func(mine: Dictionary) -> void: mine["blocks"] = "AAAA",
		func(mine: Dictionary) -> void: mine["blocks"] = "não é texto válido",
		func(mine: Dictionary) -> void: mine["blocks"] = 7,
		func(mine: Dictionary) -> void: mine["ids"] = ["bloco_que_nao_existe"],
		func(mine: Dictionary) -> void: mine["ids"] = [],
		func(mine: Dictionary) -> void: mine["seen"] = "",
		func(mine: Dictionary) -> void: mine["player"] = [1.0],
		func(mine: Dictionary) -> void: mine["player"] = [-900.0, 100.0],
		func(mine: Dictionary) -> void: mine["player"] = ["a", "b"],
		func(mine: Dictionary) -> void: mine["health"] = 0,
		func(mine: Dictionary) -> void: mine["health"] = 5000,
		func(mine: Dictionary) -> void: mine["bag"] = {"iron": -3},
		func(mine: Dictionary) -> void: mine["bag"] = {"nada": 3},
		func(mine: Dictionary) -> void: mine["held"] = ["nada"],
		func(mine: Dictionary) -> void: mine["buffs"] = {"crystal_mining": "x"},
		func(mine: Dictionary) -> void: mine["structures"] = [{"kind": "castelo"}],
		func(mine: Dictionary) -> void: mine["structures"][0]["loot"] = {"gold_ingot": 1.5},
		func(mine: Dictionary) -> void: mine["structures"][0]["x"] = 5000,
		func(mine: Dictionary) -> void: mine.erase("seed"),
	]
	for i: int in broken.size():
		_clean()
		var raw: Dictionary = JSON.parse_string(good)
		broken[i].call(raw["data"]["mine"])
		_write(PATH, JSON.stringify(raw))
		var service: SaveService = SaveService.new(PATH)
		var read: Progress = service.load_progress()
		_check(read.mine.is_empty() and read.storage == progress.storage and read.upgrades == progress.upgrades and service.message != "", "mina estragada %d: itens salvos" % i)
		_check(FileAccess.file_exists(PATH + ".corrupt"), "guarda a cópia estragada %d" % i)
		_write(PATH + ".bak", good)
		_same(SaveService.new(PATH).load_progress(), progress, "mina estragada %d com backup" % i)
	# Um save estragado nunca vira backup por cima do bom.
	_clean()
	_write(PATH, good.replace('"coal":79', '"coal":19'))
	_write(PATH + ".bak", good)
	var cautious: SaveService = SaveService.new(PATH)
	_check(cautious.load_progress().stored(&"coal") == 79, "número trocado é percebido")
	cautious.save_progress(again)
	_check(FileAccess.get_file_as_string(PATH + ".bak") == good, "backup bom preservado")
	# Uma mina inválida nunca chega a ser gravada por cima da boa.
	_clean()
	_write(PATH, good)
	progress.mine = {"seed": 1}
	_check(not SaveService.new(PATH).save_progress(progress), "recusa gravar mina inválida")
	_same(SaveService.new(PATH).load_progress(), again, "o arquivo bom continua lá")

	# Save real da 1.3 (schema 4): tudo fica, e a mina começa nova.
	_clean()
	_write(PATH, '{"schema_version":4,"data":{"storage":{"coal":79,"copper":25,"iron":9,"quartz":4,"scrap":6},"upgrades":{"amulet":1,"backpack":1,"copper_pickaxe":2,"gloves":1,"helmet":1},"max_depth":60}}')
	var old: Progress = SaveService.new(PATH).load_progress()
	_check(old.stored(&"coal") == 79 and old.bank == 25 and old.bank_iron == 9 and old.stored(&"quartz") == 4 and old.stored(&"scrap") == 6, "itens da 1.3")
	_check(old.pickaxe_level == 2 and old.level(&"amulet") == 1 and old.level(&"gloves") == 1 and old.max_depth == 60, "melhorias da 1.3")
	_check(old.mine.is_empty() and old.forges.is_empty() and not old.elevator_found, "sem mina antiga")
	_check(FileAccess.file_exists(PATH + ".v4"), "guarda o original da 1.3")
	_clean()
	print("mine_save: %d falha(s) | %d bytes" % [_failures, size])
	quit(1 if _failures > 0 else 0)


func _mine(seed_value: int) -> Dictionary:
	var structures: Array[Dictionary] = []
	var grid: WorldGrid = WorldGrid.new()
	var cells: Dictionary[Vector2i, StringName] = {}
	while structures.is_empty():
		cells = WorldGenerator.generate(seed_value, structures)
		seed_value += 1
	var definitions: Dictionary[StringName, BlockDefinition] = {}
	for cell: Vector2i in cells:
		if not definitions.has(cells[cell]):
			definitions[cells[cell]] = load("res://resources/blocks/%s.tres" % cells[cell])
		if (cell.x * 7 + cell.y * 13) % 5 > 0:  # bastante cavada
			grid.place(definitions[cells[cell]], cell)
	var mine: Dictionary = MineSave.pack(grid)
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(WorldGenerator.WIDTH * WorldGenerator.HEIGHT)
	for i: int in range(0, seen.size(), 3):
		seen[i] = 1
	mine.merge({"seed": seed_value, "seen": MineSave.squeeze(seen), "structures": structures, "player": [700.5, 900.25], "from": 850.0,
		"speed": 0.0, "health": 63, "bag": {"iron": 4}, "held": ["crystal_mining"], "buffs": {"crystal_impulse": 12.5}, "compass": 8.0})
	return mine


func _same(read: Progress, wanted: Progress, name: String) -> void:
	_check(read.storage == wanted.storage and read.upgrades == wanted.upgrades and not read.mine.is_empty(), name)


func _write(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _clean() -> void:
	DirAccess.make_dir_recursive_absolute(PATH.get_base_dir())
	for name: String in DirAccess.get_files_at(ProjectSettings.globalize_path(PATH.get_base_dir())):
		DirAccess.remove_absolute(PATH.get_base_dir().path_join(name))


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		if _failures < 25:
			printerr("FALHOU: " + name)
