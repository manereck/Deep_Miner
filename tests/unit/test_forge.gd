extends SceneTree
## godot --headless --script res://tests/unit/test_forge.gd

var _failures: int = 0


func _init() -> void:
	var copper: RecipeDefinition = RecipeCatalog.find(&"copper_ingot")
	var steel: RecipeDefinition = RecipeCatalog.find(&"steel")
	for case: Array in [[&"copper_ingot", 5.0], [&"iron_ingot", 8.0], [&"gold_ingot", 12.0], [&"steel", 15.0]]:
		var recipe: RecipeDefinition = RecipeCatalog.find(case[0])
		_check(recipe.is_valid() and recipe.seconds == case[1] and recipe.inputs.values() == [2], "receita " + String(case[0]))
		_check(absf(Forge.seconds(recipe, true) - case[1] * 2.0 / 3.0) < 0.001, "carvão deixa um terço mais rápida")
	var progress: Progress = Progress.new()
	progress.storage = {&"copper": 9, &"coal": 2, &"iron_ingot": 4}
	_check(Forge.affordable(progress, copper, false) == 4 and Forge.affordable(progress, copper, true) == 2, "quanto dá para fazer")
	_check(not Forge.start(progress, copper, 5, false) and not Forge.start(progress, copper, 0, false) and not Forge.start(progress, copper, -3, false), "recusa quantidade inválida")
	_check(not Forge.start(progress, RecipeCatalog.COMPASS, 1, false) and progress.stored(&"copper") == 9, "recusa não gasta nada")
	_check(Forge.start(progress, copper, 3, false) and progress.stored(&"copper") == 3 and progress.stored(&"coal") == 2, "debita ao começar")
	_check(not Forge.start(progress, steel, 1, false) and progress.stored(&"iron_ingot") == 4, "uma receita por vez")
	_check(Forge.tick(progress, 4.9).is_empty() and progress.stored(&"copper_ingot") == 0, "ainda não")
	_check(Forge.tick(progress, 0.2) == {&"copper_ingot": 1} and progress.stored(&"copper_ingot") == 1, "um por vez")
	_check(Forge.tick(progress, 1000.0) == {&"copper_ingot": 2} and Forge.tick(progress, 1000.0).is_empty(), "entrega o resto uma única vez")
	_check(progress.stored(&"copper_ingot") == 3 and Forge.free_slot(progress) == 0, "forja livre no fim")
	progress.upgrades[&"forge"] = 2
	_check(Forge.start(progress, copper, 1, true) and Forge.start(progress, steel, 2, false) and progress.stored(&"coal") == 1, "forjas ao mesmo tempo")
	Forge.tick(progress, 3.4)
	_check(progress.stored(&"copper_ingot") == 4 and progress.stored(&"steel") == 0, "carvão acelera só a dele")
	# Passos pequenos ou um só passo: mesmo resultado.
	for i: int in 3000:
		Forge.tick(progress, 1.0 / 60.0)
	_check(progress.stored(&"steel") == 2 and progress.stored(&"iron_ingot") == 0, "nada se perde em passos pequenos")
	for bad: Variant in [null, 3, {"recipe": "x"}, {"recipe": "steel", "left": 0, "elapsed": 0.0, "coal": false},
			{"recipe": "steel", "left": 1, "elapsed": -1.0, "coal": false}, {"recipe": "steel", "left": 1, "elapsed": 0.0, "coal": 2}, {"recipe": "steel", "left": 1, "elapsed": 0.0}]:
		_check(Forge.parse(bad) == null, "recusa trabalho inválido %s" % [bad])
	_check(Forge.parse({"recipe": "steel", "left": 3.0, "elapsed": 0.0, "coal": true})["coal"] == 3 and Forge.parse({"recipe": "steel", "left": 3.0, "elapsed": 0.0, "coal": false})["coal"] == 0, "lê o save da alpha.1")

	# Carvão no meio: só acelera o que falta, e o avanço da unidade atual não se perde.
	var iron: RecipeDefinition = RecipeCatalog.find(&"iron_ingot")
	progress = Progress.new()
	progress.storage = {&"iron": 64}
	_check(Forge.start(progress, iron, 32, false) and not Forge.add_coal(progress, 0), "32 sem carvão")
	Forge.tick(progress, 8.0 * 2 + 4.0)
	progress.storage[&"coal"] = 100
	_check(absf(Forge.time_left(progress.forges[0]) - 236.0) < 0.01, "tempo antes")
	_check(Forge.add_coal(progress, 0) and progress.stored(&"coal") == 70 and not Forge.add_coal(progress, 0), "gasta um por unidade que falta")
	_check(absf(Forge.time_left(progress.forges[0]) - 236.0 * 2.0 / 3.0) < 0.01, "um terço mais rápida")
	Forge.tick(progress, 236.0 * 2.0 / 3.0 + 0.01)
	_check(progress.stored(&"iron_ingot") == 32 and progress.forges[0].is_empty(), "entrega tudo")
	# Pouco carvão: acelera só as primeiras.
	progress.storage = {&"iron": 20, &"coal": 3}
	Forge.start(progress, iron, 10, false)
	_check(Forge.add_coal(progress, 0) and absf(Forge.time_left(progress.forges[0]) - 72.0) < 0.01, "carvão para três")
	Forge.tick(progress, 16.1)
	_check(progress.stored(&"iron_ingot") == 3 and int(progress.forges[0]["coal"]) == 0, "acabou o carvão")
	Forge.tick(progress, 7.0)
	_check(progress.stored(&"iron_ingot") == 3, "volta ao ritmo normal")

	# Cancelar: o pronto e o que está na forja ficam; o resto volta.
	for case: Array in [[40, 10, 29], [5, 0, 4]]:
		progress = Progress.new()
		progress.storage = {&"iron": 80, &"coal": 50}
		Forge.start(progress, iron, case[0], true)
		Forge.tick(progress, 8.0 * 2.0 / 3.0 * case[1] + 1.0)
		var before: int = progress.stored(&"iron")
		_check(Forge.cancel(progress, 0) and progress.stored(&"iron") == before + case[2] * 2, "devolve o material de %d" % case[2])
		_check(progress.stored(&"coal") == 50 - case[1] - 1, "devolve o carvão não usado")
		_check(not Forge.cancel(progress, 0) and progress.stored(&"iron") == before + case[2] * 2, "cancelar de novo não devolve nada")
		Forge.tick(progress, 1000.0)
		_check(progress.stored(&"iron_ingot") == case[1] + 1 and progress.stored(&"iron") + 2 * (case[1] + 1) == 80, "nada se perde nem se cria")
	_check(not Forge.cancel(progress, 0) and not Forge.cancel(progress, 9), "forja livre")
	print("forge: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
