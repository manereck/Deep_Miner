extends SceneTree
## godot --headless --script res://tests/unit/test_world_generator.gd
## São 1000 minas. Para dividir em processos: -- parte total (ex.: -- 1 4, -- 2 4...).


func _init() -> void:
	var failures: int = 0
	if WorldGenerator.HEIGHT - WorldGenerator.SURFACE != 150:
		failures += 1
	if WorldGenerator.generate(7) != WorldGenerator.generate(7):
		failures += 1
	if WorldGenerator.generate(7) == WorldGenerator.generate(8):
		failures += 1
	var low: int = 1 << 30
	var high: int = 0
	var bounds: Rect2i = Rect2i(0, WorldGenerator.SURFACE, WorldGenerator.WIDTH, WorldGenerator.HEIGHT - WorldGenerator.SURFACE)
	var least_gold: int = 9999
	var part: PackedStringArray = OS.get_cmdline_user_args()
	for seed_value: int in range(1 if part.is_empty() else int(part[0]), 1001, 1 if part.is_empty() else int(part[1])):
		var cells: Dictionary[Vector2i, StringName] = WorldGenerator.generate(seed_value)
		var copper: int = cells.values().count(&"copper_ore")
		low = mini(low, copper)
		high = maxi(high, copper)
		if copper < 60 or cells.size() >= bounds.get_area():
			failures += 1
		var rows: PackedInt32Array = WorldGenerator.surface_rows(seed_value)
		failures += _mountain_failures(cells, rows)
		for cell: Vector2i in cells:
			if cell.x < 0 or cell.x >= WorldGenerator.WIDTH or cell.y >= WorldGenerator.HEIGHT or cell.y < rows[cell.x]:
				failures += 1
			if cells[cell] == &"iron_ore" and cell.y < WorldGenerator.IRON_START:
				failures += 1
		for y: int in range(WorldGenerator.GOLDEN_END, WorldGenerator.HEIGHT):
			for x: int in WorldGenerator.WIDTH:
				if cells.get(Vector2i(x, y)) != &"stone":
					failures += 1
		var crystal: Rect2i = WorldGenerator.crystal_area(seed_value)
		var gold: int = cells.values().count(&"gold_ore")
		var iron: int = cells.values().count(&"golden_iron_ore")
		least_gold = mini(least_gold, gold)
		if gold < 60 or iron < 12 or iron >= gold:
			failures += 1
		for cell: Vector2i in cells:
			if cells[cell] in [&"gold_ore", &"golden_iron_ore"] and cell.y < WorldGenerator.GOLDEN_START - 1:
				failures += 1
			if cells[cell] in [&"quartz_ore", &"impulse_crystal", &"mining_crystal"] and cell.y < WorldGenerator.GOLDEN_START and not crystal.has_point(cell):
				failures += 1
		var extra: int = WorldGenerator.GOLDEN_RARE
		if cells.values().count(&"impulse_crystal") > 10 + extra or cells.values().count(&"impulse_crystal") < 10 \
				or cells.values().count(&"mining_crystal") > 10 + extra or cells.values().count(&"mining_crystal") < 10:
			failures += 1
		if _widest_hall(cells) < 12:
			failures += 1  # sempre há um salão em Golden
		var ruins: Rect2i = WorldGenerator.complex_area(seed_value)
		for cell: Vector2i in cells:
			if cells[cell] in [&"scrap_pile", &"dynamite", &"metal_wall"] and cell.y < WorldGenerator.GOLDEN_START and not ruins.grow(1).has_point(cell):
				failures += 1
		if mini(ruins.position.x, crystal.position.x) != 0 or maxi(ruins.end.x, crystal.end.x) != WorldGenerator.WIDTH:
			failures += 1  # os dois biomas vão até a parede do mundo
		if ruins.intersects(crystal) or not cells.values().has(&"scrap_pile") or not cells.values().has(&"dynamite"):
			failures += 1
		if not cells.values().has(&"coal_ore") or not cells.values().has(&"quartz_ore"):
			failures += 1
		if not cells.values().has(&"iron_ore") or not _reaches_bottom(cells):
			failures += 1
		for x: int in WorldGenerator.WIDTH:
			if cells[Vector2i(x, rows[x])] != &"dirt":
				failures += 1  # grama só sobre terra
			for y: int in range(WorldGenerator.SURFACE, WorldGenerator.SURFACE + 5):
				if not cells.has(Vector2i(x, y)):
					failures += 1
	print("menos ouro em um mapa: %d blocos" % least_gold)
	print("cobre por mapa: %d a %d (1000 seeds)" % [low, high])
	print("world_generator: %d falha(s)" % failures)
	quit(1 if failures > 0 else 0)


## Altura, degraus, base livre, conteúdo e carvão só no interior oculto.
func _mountain_failures(cells: Dictionary[Vector2i, StringName], rows: PackedInt32Array) -> int:
	var failures: int = 0
	var coal: int = 0
	for x: int in WorldGenerator.WIDTH:
		var height: int = WorldGenerator.SURFACE - rows[x]
		if height < 0 or height > 6 or (x > 0 and absi(rows[x] - rows[x - 1]) > 3):
			failures += 1
		if height > 0 and x > 19 and x < WorldGenerator.WIDTH - 20:
			failures += 1
		for y: int in range(rows[x], WorldGenerator.SURFACE):
			var id: StringName = cells.get(Vector2i(x, y), &"")
			if not id in [&"dirt", &"stone", &"coal_ore"]:
				failures += 1
			if id == &"coal_ore":
				coal += 1
				if WorldGenerator.is_exposed(rows, Vector2i(x, y)):
					failures += 1
	var peaks: Array = Array(rows)
	if peaks.slice(0, 20).min() > 3 or peaks.slice(-20).min() > 3 or coal < 2 or coal > 8:
		failures += 1
	return failures


## Maior trecho livre, na horizontal, com 4 blocos ou mais de altura.
func _widest_hall(cells: Dictionary[Vector2i, StringName]) -> int:
	var best: int = 0
	for y: int in range(WorldGenerator.MINE_END + 3, WorldGenerator.HEIGHT - 4):
		var run: int = 0
		for x: int in WorldGenerator.WIDTH:
			run = run + 1 if range(4).all(func(up: int) -> bool: return not cells.has(Vector2i(x, y - up))) else 0
			best = maxi(best, run)
			if best >= 12:
				return best
	return best


## O ferro não pode fechar o caminho de quem tem a picareta básica.
func _reaches_bottom(cells: Dictionary[Vector2i, StringName]) -> bool:
	var start: Vector2i = Vector2i(WorldGenerator.WIDTH / 2, WorldGenerator.SURFACE - 1)
	var seen: Dictionary[Vector2i, bool] = {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_back()
		if at.y == WorldGenerator.HEIGHT - 1:
			return true
		for step: Vector2i in WorldGenerator.STEPS:
			var next: Vector2i = at + step
			if next.x >= 0 and next.x < WorldGenerator.WIDTH and next.y >= start.y and not seen.has(next) and not cells.get(next) in [&"iron_ore", &"golden_iron_ore", &"gold_ore"]:
				seen[next] = true
				queue.append(next)
	return false
