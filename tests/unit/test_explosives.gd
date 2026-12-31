extends SceneTree
## godot --headless --script res://tests/unit/test_explosives.gd

var _failures: int = 0


func _init() -> void:
	var explosives: Explosives = Explosives.new()
	var cell: Vector2i = Vector2i(3, 3)
	_check(explosives.ignite(cell, 2.5) and not explosives.ignite(cell, 9.0), "acende uma vez")
	_check(explosives.tick(2.0).is_empty(), "espera o pavio")
	_check(explosives.tick(0.6) == [cell] and not explosives.is_lit(cell), "explode uma vez")
	var blast: Array[Vector2i] = Explosives.cells_in_blast(cell)
	_check(blast.has(cell + Vector2i(2, 0)) and not blast.has(cell + Vector2i(3, 0)), "raio")
	_check(Explosives.damage_at(0.0) == 110 and Explosives.damage_at(3.5) == 70 and Explosives.damage_at(3.6) == 0, "dano")
	# Quanto mais duro o bloco, menos quebra.
	var broken: Array[int] = []
	for id: String in ["dirt", "stone", "metal_wall", "golden_rock"]:
		var health: float = (load("res://resources/blocks/%s.tres" % id) as BlockDefinition).max_health
		broken.append(blast.filter(func(at: Vector2i) -> bool: return at != cell and Explosives.breaks(cell, at, health)).size())
	_check(broken == [20, 20, 12, 8], "quebra por tipo de bloco: %s" % [broken])
	var dynamite: BlockDefinition = load("res://resources/blocks/dynamite.tres")
	var grid: WorldGrid = WorldGrid.new()
	var block: BlockState = grid.place(dynamite, Vector2i(2, 0))
	var result: MiningRules.Result = MiningRules.strike(grid, func(_b: BlockState) -> BlockDefinition: return dynamite,
		Vector2(8, 8), Vector2(40, 8), 0, 99.0, RandomNumberGenerator.new(), Inventory.new().can_accept)
	_check(result == MiningRules.Result.IGNITED and not block.is_destroyed, "golpe só acende")
	print("explosives: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
