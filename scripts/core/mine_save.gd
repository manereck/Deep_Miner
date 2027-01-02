class_name MineSave
extends RefCounted
## A mina atual dentro do save: blocos em um texto compacto e o resto em campos simples.

const PICKED: Array[String] = ["seed", "blocks", "ids", "seen", "structures", "player", "from", "speed", "health", "bag", "held", "buffs", "compass"]


static var _base64: RegEx


## Um byte por célula (0 = vazio), comprimido: poucos KB, com a mina inteira.
## Com `cache` (guardado por quem salva), só refaz as células mexidas desde a última vez.
static func pack(grid: WorldGrid, cache: Dictionary = {}) -> Dictionary:
	var fresh: bool = not cache.has("bytes")
	if fresh:
		var empty: PackedByteArray = PackedByteArray()
		empty.resize(WorldGenerator.WIDTH * WorldGenerator.HEIGHT)
		cache["bytes"] = empty
		cache["ids"] = []
	var bytes: PackedByteArray = cache["bytes"]
	var ids: Array = cache["ids"]
	for cell: Vector2i in (grid.cells() if fresh else grid.changed.keys()):
		if cell.x < 0 or cell.y < 0 or cell.x >= WorldGenerator.WIDTH or cell.y >= WorldGenerator.HEIGHT:
			continue
		var block: BlockState = grid.get_block(cell)
		var value: int = 0
		if block != null:
			value = ids.find(String(block.definition_id)) + 1
			if value == 0:
				ids.append(String(block.definition_id))
				value = ids.size()
		bytes[cell.y * WorldGenerator.WIDTH + cell.x] = value
	cache["bytes"] = bytes
	return {"width": WorldGenerator.WIDTH, "height": WorldGenerator.HEIGHT, "ids": ids.duplicate(), "blocks": squeeze(bytes)}


static func unpack(mine: Dictionary) -> Dictionary[Vector2i, StringName]:
	var cells: Dictionary[Vector2i, StringName] = {}
	var bytes: PackedByteArray = stretch(mine["blocks"])
	for i: int in bytes.size():
		if bytes[i] > 0:
			cells[Vector2i(i % WorldGenerator.WIDTH, i / WorldGenerator.WIDTH)] = StringName(mine["ids"][bytes[i] - 1])
	return cells


static func squeeze(bytes: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(bytes.compress(FileAccess.COMPRESSION_DEFLATE))


## Vazio se o texto estiver estragado ou não tiver o tamanho da mina.
static func stretch(text: String, height: int = WorldGenerator.HEIGHT) -> PackedByteArray:
	var size: int = WorldGenerator.WIDTH * height
	# O alfabeto é conferido antes: assim um texto estragado não vira erro no console.
	if _base64 == null:
		_base64 = RegEx.create_from_string("^[A-Za-z0-9+/]+={0,2}$")
	if text.length() % 4 != 0 or _base64.search(text) == null:
		return PackedByteArray()
	var bytes: PackedByteArray = Marshalls.base64_to_raw(text)
	if bytes.is_empty():
		return PackedByteArray()
	bytes = bytes.decompress(size, FileAccess.COMPRESSION_DEFLATE)
	return bytes if bytes.size() == size else PackedByteArray()


## Confere tudo antes de usar. Uma mina que não passa aqui é descartada inteira, sem tocar no resto do save.
static func is_valid(mine: Variant, height: int = WorldGenerator.HEIGHT, dimensions: bool = true) -> bool:
	if not mine is Dictionary or not mine.has_all(PICKED):
		return false
	if dimensions and (mine.get("width") != WorldGenerator.WIDTH or mine.get("height") != height):
		return false
	if not SaveService.is_count(mine["seed"], 1) or not SaveService.is_count(mine["health"], 1) or int(mine["health"]) > 100:
		return false
	if not mine["ids"] is Array or not mine["blocks"] is String or not mine["seen"] is String:
		return false
	if mine["ids"].size() > 255 or (not dimensions and mine["ids"].size() == 255 and not "stone" in mine["ids"]):
		return false
	for id: Variant in mine["ids"]:
		if not id is String or not ResourceLoader.exists("res://resources/blocks/%s.tres" % id):
			return false
	var bytes: PackedByteArray = stretch(mine["blocks"], height)
	if bytes.is_empty() or stretch(mine["seen"], height).is_empty():
		return false
	for value: int in bytes:
		if value > mine["ids"].size():
			return false
	if not _numbers(mine["player"], 2) or not _numbers([mine["from"], mine["speed"], mine["compass"]], 3):
		return false
	var spot: Vector2 = Vector2(mine["player"][0], mine["player"][1]) / 16.0
	if not Rect2(0, -WorldGenerator.SKY_ROWS, WorldGenerator.WIDTH, height + WorldGenerator.SKY_ROWS).has_point(spot):
		return false
	if not _amounts(mine["bag"], func(id: String) -> bool: return ItemCatalog.find(StringName(id)) != null):
		return false
	if not mine["held"] is Array or not mine["held"].all(func(id: Variant) -> bool: return id is String and ConsumableCatalog.find(StringName(id)) != null):
		return false
	if not mine["buffs"] is Dictionary:
		return false
	for id: Variant in mine["buffs"]:
		if not id is String or ConsumableCatalog.find(StringName(id)) == null or not _numbers([mine["buffs"][id]], 1):
			return false
	return mine["structures"] is Array and mine["structures"].all(func(raw: Variant) -> bool: return _structure_ok(raw, height))


## Amplia a mina de teste v5 sem regenerar nenhum bloco ou revelar a área nova.
static func expand_legacy(mine: Dictionary) -> Dictionary:
	var result: Dictionary = mine.duplicate(true)
	var blocks: PackedByteArray = stretch(result["blocks"], WorldGenerator.GOLDEN_END)
	var seen: PackedByteArray = stretch(result["seen"], WorldGenerator.GOLDEN_END)
	var old_size: int = blocks.size()
	var size: int = WorldGenerator.WIDTH * WorldGenerator.HEIGHT
	var ids: Array = result["ids"]
	if not "stone" in ids:
		ids.append("stone")
	var stone: int = ids.find("stone") + 1
	blocks.resize(size)
	seen.resize(size)
	for i: int in range(old_size, size):
		blocks[i] = stone
		seen[i] = 0
	result["width"] = WorldGenerator.WIDTH
	result["height"] = WorldGenerator.HEIGHT
	result["blocks"] = squeeze(blocks)
	result["seen"] = squeeze(seen)
	return result


## O JSON devolve todo número como decimal: aqui voltam a ser inteiros.
static func structures(mine: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for raw: Dictionary in mine["structures"]:
		var structure: Dictionary = raw.duplicate(true)
		for field: String in ["x", "y"]:
			structure[field] = int(structure[field])
		for id: String in structure["loot"]:
			structure["loot"][id] = int(structure["loot"][id])
		if structure.has("key"):
			structure["key"] = [int(structure["key"][0]), int(structure["key"][1])]
		result.append(structure)
	return result


static func _structure_ok(raw: Variant, height: int) -> bool:
	if not raw is Dictionary or not raw.get("kind") in ["camp", "vault"] or not raw.get("flip") is bool:
		return false
	if not SaveService.is_count(raw.get("x"), 0) or not SaveService.is_count(raw.get("y"), 0) \
			or int(raw["x"]) >= WorldGenerator.WIDTH or int(raw["y"]) >= height:
		return false
	if not _amounts(raw.get("loot"), func(id: String) -> bool: return ItemCatalog.find(StringName(id)) != null or ConsumableCatalog.find(StringName(id)) != null):
		return false
	return raw["kind"] == "camp" or (raw.get("open") is bool and raw.get("key_taken") is bool and _numbers(raw.get("key"), 2))


static func _amounts(raw: Variant, known: Callable) -> bool:
	if not raw is Dictionary:
		return false
	for id: Variant in raw:
		if not id is String or not known.call(id) or not SaveService.is_count(raw[id], 0):
			return false
	return true


static func _numbers(raw: Variant, count: int) -> bool:
	return raw is Array and raw.size() == count and raw.all(func(value: Variant) -> bool: return (value is float or value is int) and is_finite(value))
