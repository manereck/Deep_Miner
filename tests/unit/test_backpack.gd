extends SceneTree
## godot --headless --script res://tests/unit/test_backpack.gd

var _failures: int = 0


func _init() -> void:
	var bag: Inventory = Inventory.new()
	var copper: int = ItemCatalog.weight_of(&"copper")
	bag.capacity = copper * 3
	_check(bag.add(&"copper", 3) and bag.current_weight() == bag.capacity, "enche até o limite")
	_check(not bag.add(&"copper", 1) and bag.count(&"copper") == 3, "recusa sem alterar")
	_check(bag.remove(&"copper", 2) == 2 and not bag.add(&"copper", 3) and bag.count(&"copper") == 1, "tudo ou nada")
	_check(not bag.add(&"desconhecido", 1) and not bag.add(&"copper", 0), "entradas inválidas")
	# Golpe final com mochila cheia: bloco intacto; depois de esvaziar, mesmo drop.
	bag.add(&"copper", 2)
	var ore: BlockDefinition = load("res://resources/blocks/copper_ore.tres")
	var grid: WorldGrid = WorldGrid.new()
	var block: BlockState = grid.place(ore, Vector2i(2, 0))
	var of: Callable = func(_b: BlockState) -> BlockDefinition: return ore
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var result: MiningRules.Result = MiningRules.strike(grid, of, Vector2(8, 8), Vector2(40, 8), 0, 99.0, rng, bag.can_accept)
	_check(result == MiningRules.Result.CARGO_REFUSED and block.current_health == ore.max_health, "bloco intacto")
	var drops: Dictionary = block.drops.duplicate()
	_check(bag.discard(&"copper", 3) and bag.current_weight() == 0, "descarte libera o peso")
	result = MiningRules.strike(grid, of, Vector2(8, 8), Vector2(40, 8), 0, 99.0, rng, bag.can_accept)
	_check(result == MiningRules.Result.DESTROYED and block.drops == drops, "mesmo drop depois")
	# Descarte exato, sem afetar outros recursos nem cristais guardados.
	bag.capacity = 100
	bag.add(&"copper", 3)
	bag.add(&"iron", 2)
	var crystal: ConsumableDefinition = ConsumableCatalog.find(&"crystal_impulse")
	_check(bag.hold(crystal), "guarda cristal para teste de descarte")
	var before: int = bag.current_weight()
	var changes: Array[int] = []
	bag.changed.connect(func(_id: StringName, amount: int) -> void: changes.append(amount))
	for invalid: int in [-1, 0, 4]:
		_check(not bag.discard(&"copper", invalid), "recusa quantidade inválida")
	_check(not bag.discard(&"desconhecido", 1) and not bag.discard(&"compass", 1)
		and not bag.discard(crystal.id, 1), "protege itens especiais e desconhecidos")
	_check(bag.count(&"copper") == 3 and bag.current_weight() == before and changes.is_empty(), "descarte inválido não altera estado")
	_check(bag.discard(&"copper", 1) and bag.count(&"copper") == 2
		and bag.current_weight() == before - copper and changes == [2], "descarte parcial emite saldo")
	_check(bag.discard(&"copper", 2) and bag.count(&"copper") == 0
		and bag.current_weight() == before - 3 * copper and changes == [2, 0], "descarte total libera peso")
	_check(bag.count(&"iron") == 2 and bag.held == [crystal.id], "preserva os outros recursos e cristais")
	_check(not bag.discard(&"copper", 1) and changes == [2, 0], "não descarta item ausente")
	# Todo drop possível cabe na mochila inicial.
	var initial: int = Progress.new().capacity()
	for file: String in DirAccess.get_files_at("res://resources/blocks"):
		var definition: BlockDefinition = load("res://resources/blocks/" + file.trim_suffix(".remap"))
		var heaviest: int = 0
		for entry: DropEntry in definition.drops:
			if ConsumableCatalog.find(entry.item_id) != null:
				continue
			_check(ItemCatalog.weight_of(entry.item_id) > 0, "peso de " + String(entry.item_id))
			heaviest += ItemCatalog.weight_of(entry.item_id) * entry.max_amount
		_check(heaviest <= initial, "drop cabe: " + file)
	print("backpack: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
