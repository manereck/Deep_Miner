extends SceneTree
## godot --headless --script res://tests/unit/test_progress.gd


func _init() -> void:
	var pickaxe: UpgradeDefinition = load("res://resources/upgrades/copper_pickaxe.tres")
	var boots: UpgradeDefinition = load("res://resources/upgrades/boots.tres")
	var failures: int = 0
	var inventory: Inventory = Inventory.new()
	inventory.capacity = 1000
	var progress: Progress = Progress.new()
	inventory.add(&"copper", 31)
	if progress.apply_defeat(inventory)[&"copper"] != 31 or inventory.count(&"copper") != 0:
		failures += 1
	for case: Array in [[1, 27], [2, 22], [3, 18], [4, 13]]:
		var warded: Progress = Progress.new()
		warded.upgrades[&"amulet"] = case[0]
		inventory.add(&"copper", 31)
		if warded.apply_defeat(inventory)[&"copper"] != case[1]:
			failures += 1
		inventory.remove(&"copper", 999)
	var protected: Progress = Progress.new()
	protected.upgrades[&"amulet"] = 4
	protected.bank = 10
	inventory.add(&"copper", 20)
	inventory.add(&"iron", 1)
	protected.apply_defeat(inventory, 30)
	if inventory.count(&"copper") != 16 or inventory.count(&"iron") != 0 or protected.bank != 10:
		failures += 1
	inventory.remove(&"copper", 16)
	inventory.add(&"copper_ingot", 8)
	progress.deposit(inventory)
	if not progress.buy(pickaxe) or progress.stored(&"copper_ingot") != 0 or progress.damage_per_second() != 7.0:
		failures += 1
	# Bordas: compra repetida ou sem saldo, depósito repetido, quantidades inválidas.
	progress.bank = 100
	if progress.buy(pickaxe) or progress.bank != 100 or Progress.new().buy(pickaxe):
		failures += 1
	inventory.add(&"copper", -5)
	inventory.add(&"", 5)
	progress.deposit(inventory)
	progress.deposit(inventory)
	if progress.bank != 100 or inventory.remove(&"copper", 3) != 0 or inventory.count(&"") != 0:
		failures += 1
	inventory.add(&"iron_ingot", 7)
	progress.deposit(inventory)
	if not progress.buy(boots) or progress.stored(&"iron_ingot") != 1 or progress.buy(boots) or progress.fall_damage(10.0) != 45:
		failures += 1
	var lantern: UpgradeDefinition = load("res://resources/upgrades/lantern.tres")
	var miner: Progress = Progress.new()
	miner.storage[&"copper_ingot"] = 10
	if miner.can_buy(lantern):
		failures += 1
	miner.storage[&"coal"] = 10
	if not miner.buy(lantern) or miner.stored(&"copper_ingot") != 0 or miner.stored(&"coal") != 0 or miner.stat(&"lantern") != 7.0:
		failures += 1
	var miner2: Progress = Progress.new()
	miner2.storage = {&"copper_ingot": 8, &"iron_ingot": 9, &"steel": 10}
	if not miner2.buy(pickaxe) or not miner2.buy(pickaxe) or miner2.damage_per_second() != 11.0 or not miner2.buy(pickaxe) \
			or miner2.damage_per_second() != 16.0 or miner2.stored(&"steel") != 0 or miner2.buy(pickaxe):
		failures += 1
	# Tabela aprovada: blocos de queda -> dano sem botas.
	for case: Array in [[3.0, 0], [5.0, 0], [5.9, 0], [6.0, 12], [8.0, 36], [10.0, 60], [12.0, 84], [13.0, 96], [14.0, 108]]:
		if FallDamage.for_height(case[0]) != case[1]:
			failures += 1
	# O elevador só entra na loja depois de achado; a bússola é feita na hora.
	var elevator: UpgradeDefinition = UpgradeCatalog.find(&"elevator")
	var explorer: Progress = Progress.new()
	explorer.storage = {&"coal": 20, &"copper_ingot": 10, &"iron_ingot": 10, &"gold_ingot": 7}
	if explorer.buy(elevator):
		failures += 1
	explorer.elevator_found = true
	if not explorer.buy(elevator) or explorer.stored(&"gold_ingot") != 2 or explorer.buy(elevator):
		failures += 1
	if not explorer.craft(RecipeCatalog.COMPASS) or explorer.stored(&"compass") != 1 or explorer.stored(&"gold_ingot") != 0 or explorer.craft(RecipeCatalog.COMPASS):
		failures += 1
	print("progress: %d falha(s)" % failures)
	quit(1 if failures > 0 else 0)
