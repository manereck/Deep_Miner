extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/integration/test_resume.gd
## Fecha e reabre a mina de verdade, no meio de tudo: nada pode sumir, dobrar ou mudar de lugar.

const PATH: String = "user://resume_save.json"
var _failures: int = 0
var mine: Node
var player: CharacterBody2D


func _init() -> void:
	_run()


func _open(seed_value: int = 0) -> void:
	paused = false
	mine = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
	mine.set("save_path", PATH)
	mine.set("show_help", false)
	mine.set("seed_value", seed_value)
	root.add_child(mine)
	player = mine.get_node("Player")


func _reopen() -> void:
	mine.free()
	_open()


func _wait(frames: int) -> void:
	for i: int in frames:
		await physics_frame


func _press(key: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	mine.call("_unhandled_input", event)


func _go(at: Vector2) -> void:
	player.call("restore", at, at.y, 0.0)
	await _wait(20)


func _run() -> void:
	_clean()
	# Uma mina com acampamento e cofre.
	var seed_value: int = 1
	var found: Array[Dictionary] = []
	while found.size() < 2:
		seed_value += 1
		WorldGenerator.generate(seed_value, found)
	_open(seed_value)
	await _wait(20)
	var camp: Dictionary = mine.get("_structures").list[0]
	var vault: Dictionary = mine.get("_structures").vault()
	var progress: Progress = mine.get("progress")
	var instruments: UpgradeDefinition = UpgradeCatalog.find(&"instruments")
	_check(mine.call("_panel_info") == "Seed %d" % seed_value and not (mine.get("_hud") as Hud)._debug.text.contains("prof."), "profundidade oculta antes da compra")
	_check(mine.call("_instrument_readings") == "", "sem medidores no início")
	progress.storage = {&"copper": 5, &"iron": 5, &"gold": 3}
	_check(not progress.buy(instruments), "minérios brutos não pagam medidores")
	progress.storage = {&"gold_ingot": 4, &"iron_ingot": 5}
	_check(not progress.buy(instruments), "não pula o medidor de profundidade")
	progress.storage[&"copper_ingot"] = 5
	_check(progress.buy(instruments) and mine.call("_instrument_readings") == "Profundidade: 0", "primeiro medidor")
	_check("Máximo" in mine.call("_panel_info"), "máximo liberado")
	_check(progress.buy(instruments) and mine.call("_instrument_readings") == "Profundidade: 0\nHorizontal: 0", "origem na base")
	_check(not progress.buy(instruments), "quatro lingotes de ouro não bastam")
	progress.storage[&"gold_ingot"] += 1
	_check(progress.buy(instruments) and not progress.buy(instruments), "terceiro medidor encerra a sequência")
	for id: StringName in [&"copper_ingot", &"iron_ingot", &"gold_ingot"]:
		_check(progress.stored(id) == 0, "custo em lingotes de " + id)
	_check(mine.call("_instrument_readings") == "Profundidade: 0\nHorizontal: 0\nBase", "região da base")
	var start: Vector2 = player.position
	player.position = Vector2(start.x - 16, WorldGenerator.GOLDEN_END * 16)
	_check(mine.call("_instrument_readings") == "Profundidade: 91\nHorizontal: -1\nVolcanic Depths", "fronteira vulcânica")
	player.position = Vector2(start.x + 16, (WorldGenerator.HEIGHT - 1) * 16)
	_check(mine.call("_instrument_readings") == "Profundidade: 150\nHorizontal: +1\nForgotten Depths", "fundo da mina")
	player.position = start
	mine.call("_save")
	_check(SaveService.new(PATH).load_progress().level(&"instruments") == 3, "medidores salvos")
	var bag: Inventory = mine.get("inventory")
	progress.upgrades = {&"copper_pickaxe": 1, &"backpack": 1, &"gloves": 2}
	bag.capacity = progress.capacity()
	bag.slots = 2
	progress.storage = {&"iron": 20, &"coal": 3}
	Forge.start(progress, RecipeCatalog.find(&"iron_ingot"), 6, false)

	# Fogueira cura e o baú enche a mochila só até o limite.
	mine.set("health", 40)
	await _go(StructureView.fire_of(camp))
	await _wait(120)
	_check(int(mine.get("health")) >= 50 and int(mine.get("health")) <= 53, "fogueira cura 5 por segundo (%d)" % mine.get("health"))
	bag.add(&"copper", (bag.capacity - bag.current_weight()) / 4 - 1)
	var before: Dictionary = camp["loot"].duplicate()
	var ore: StringName = &"copper" if before.has("copper") else &"iron"
	var carried: int = bag.count(ore)
	await _go(Vector2(StructureView._chest_x(camp), StructureView.fire_of(camp).y))
	_press(KEY_E)
	var taken: int = bag.count(ore) - carried
	_check(taken + int(camp["loot"][String(ore)]) == int(before[String(ore)]), "baú: o que saiu mais o que ficou dá o total")
	_check(bag.current_weight() <= bag.capacity and not StructureView.is_empty(camp), "o resto fica no baú")

	# Reabre: mesmo lugar, mesma vida, mesma carga, mesmo buraco, mesmo baú.
	var world: WorldView = mine.get("_world")
	var dug: Vector2i = Vector2i(30, 20)
	world.remove_block(dug)
	var blocks: int = world.grid.cells().size()
	await _wait(5)
	var spot: Vector2 = player.position
	var health: int = mine.get("health")
	var weight: int = bag.current_weight()
	var left: Dictionary = camp["loot"].duplicate()
	var seen: PackedByteArray = mine.get("_fog").seen_bytes()
	for round: int in 5:
		_reopen()
		_check(player.position == spot, "volta exatamente onde parou (%s, era %s)" % [player.position, spot])
		_check(int(mine.get("seed_value")) == seed_value and int(mine.get("health")) == health, "mesma mina e vida")
		bag = mine.get("inventory")
		progress = mine.get("progress")
		world = mine.get("_world")
		_check(bag.current_weight() == weight and bag.capacity == progress.capacity(), "mesma carga")
		_check(world.grid.cells().size() == blocks and world.grid.get_block(dug) == null, "mesmos blocos")
		_check(mine.get("_structures").list[0]["loot"] == left, "mesmo baú")
		_check(mine.get("_fog").seen_bytes() == seen, "mesmo mapa explorado")
	await _wait(30)
	_check(player.is_on_floor() and player.position.distance_to(spot) < 2.0 and int(mine.get("health")) >= health, "continua de pé, sem dano")

	# A forja anda com o jogo aberto (também com telas abertas) e não com ele fechado.
	var work: Dictionary = Forge.job(progress, 0)
	var ingots: int = progress.stored(&"iron_ingot")
	_check(ingots + int(work["left"]) == 6, "forja: prontos mais faltando dá 6")
	paused = true
	for i: int in 60 * 60:
		mine.get("_forge")._process(1.0 / 60.0)
	paused = false
	_check(progress.stored(&"iron_ingot") == 6 and Forge.job(progress, 0).is_empty() and progress.stored(&"iron") == 8, "forja entrega 6, nem mais nem menos")
	_reopen()
	progress = mine.get("progress")
	_check(progress.stored(&"iron_ingot") == 6 and progress.stored(&"iron") == 8, "sem duplicar ao reabrir")

	# Fechar no ar: a queda continua e machuca do mesmo jeito.
	mine.set("health", 100)
	var shaft: int = 40
	world = mine.get("_world")
	for y: int in range(0, 40):
		world.remove_block(Vector2i(shaft, y))
		world.remove_block(Vector2i(shaft + 1, y))
	for x: int in [shaft, shaft + 1]:
		world.add_block(load("res://resources/blocks/stone.tres"), Vector2i(x, 30))
	player.call("restore", Vector2(shaft * 16 + 16, 20 * 16 + 5), 999.0, 0.0)
	await _wait(12)
	_check(not player.is_on_floor(), "ainda no ar")
	_reopen()
	await _wait(60)
	_check(int(mine.get("health")) == 100 - 12 * 4, "queda de 9 blocos fechada no meio: vida %d" % mine.get("health"))
	# A perda de vida já deve estar no disco, mesmo se a execução for interrompida sem sair normalmente.
	var after_fall: int = int(mine.get("health"))
	var checkpoint: Progress = SaveService.new(PATH).load_progress()
	_check(int(checkpoint.mine.get("health", -1)) == after_fall, "dano não letal salvo sem esperar autosave")
	_check(is_equal_approx(float(checkpoint.mine.get("from", -1.0)), float(checkpoint.mine["player"][1])), "checkpoint não mantém queda já concluída")
	_reopen()
	await _wait(20)
	_check(int(mine.get("health")) == after_fall, "reabre após sofrer dano sem repetir a queda")
	# A solicitação de fechamento precisa salvar antes da saída da cena.
	mine.set("health", after_fall - 3)
	mine.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	checkpoint = SaveService.new(PATH).load_progress()
	_check(int(checkpoint.mine.get("health", -1)) == after_fall - 3, "fechamento da janela grava vida atual")
	_reopen()
	_check(int(mine.get("health")) == after_fall - 3, "vida preservada no fechamento normal")

	# Esc mostra o botão no canto superior direito; o checkpoint não depende do autosave.
	var hud: Hud = mine.get("_hud")
	hud.toggle_help()
	await process_frame
	await process_frame
	var exit_button: Button = hud.get("_exit_button")
	var footer: HBoxContainer = hud._screen.get_child(0).get_child(-1) as HBoxContainer
	var resume_button: Button = footer.get_child(0) as Button
	_check(exit_button.size.y == resume_button.size.y and exit_button.size == exit_button.get_combined_minimum_size(), "saída compacta com a altura dos botões inferiores")
	_check(hud._screen.get_global_rect().encloses(exit_button.get_global_rect()), "saída dentro do painel")
	_check(paused and exit_button.is_visible_in_tree(), "menu mostra Salvar e sair")
	_check(exit_button.anchor_left == 1.0 and exit_button.anchor_top == 0.0, "botão no topo direito")
	_check(hud.exit_requested.is_connected(mine._on_exit_requested), "saída conectada ao jogo")
	# Testa o clique sem encerrar o runner.
	hud.exit_requested.disconnect(mine._on_exit_requested)
	var clicks: Array[int] = [0]
	hud.exit_requested.connect(func() -> void: clicks[0] += 1)
	exit_button.pressed.emit()
	_check(clicks[0] == 1, "clique solicita saída")
	hud.exit_requested.connect(mine._on_exit_requested)
	mine.set("health", after_fall - 4)
	_check(mine.call("_prepare_exit"), "sair salva antes de encerrar")
	checkpoint = SaveService.new(PATH).load_progress()
	_check(int(checkpoint.mine["health"]) == after_fall - 4, "checkpoint de saída com vida atual")
	_reopen()
	_check(int(mine.get("health")) == after_fall - 4, "reabre após checkpoint de saída")

	# Cofre: trancado, chave, morte devolve a chave, e o saque vale uma vez.
	vault = mine.get("_structures").vault()
	bag = mine.get("inventory")
	world = mine.get("_world")
	bag.remove(&"copper", 999)
	bag.remove(&"iron", 999)
	var door: Vector2i = StructurePlanner.door_cells(vault)[1]
	var outside: Vector2 = Vector2((door + Vector2i(1 if vault["flip"] else -1, 0)) * 16) + Vector2(8, 5)
	await _go(outside)
	_press(KEY_E)
	_check(not vault["open"] and world.grid.get_block(door) != null, "sem chave não abre")
	var key: Vector2i = StructurePlanner.key_cell(vault)
	world.remove_block(key)
	mine.call("_take_key")
	mine.call("defeat", "Teste")
	paused = false
	_check(not vault["key_taken"] and world.grid.get_block(key).definition_id == &"key_stone", "morrer devolve a chave")
	world.remove_block(key)
	mine.call("_take_key")
	_reopen()
	vault = mine.get("_structures").vault()
	world = mine.get("_world")
	bag = mine.get("inventory")
	_check(vault["key_taken"] and world.grid.get_block(key) == null, "chave continua na mão ao reabrir")
	await _go(outside)
	_press(KEY_E)
	_check(vault["open"] and world.grid.get_block(door) == null, "a chave abre")
	bag.capacity = 500
	var gold: int = vault["loot"]["gold_ingot"]
	await _go(Vector2(StructureView._chest_x(vault), outside.y))
	_press(KEY_E)
	_press(KEY_E)
	paused = false
	_check(bag.count(&"gold_ingot") == gold and StructureView.is_empty(vault), "saque do cofre uma vez")
	_reopen()
	paused = false
	bag = mine.get("inventory")
	_check(bag.count(&"gold_ingot") == gold and StructureView.is_empty(mine.get("_structures").vault()), "sem ouro dobrado ao reabrir")

	# Elevador: achar, consertar, subir com a carga, descer, e valer na próxima mina.
	progress = mine.get("progress")
	var elevator: ElevatorView = mine.get("_elevator")
	await _go(elevator.top_spot)
	_check(elevator.near_top(player.position) and String(mine.call("_hint")).contains("quebrado"), "elevador quebrado na base")
	_press(KEY_E)
	await _wait(3)
	_check(elevator.near_top(player.position) and not paused, "quebrado não leva a lugar nenhum")
	await _go(elevator.bottom_spot)
	_check(not progress.elevator_found and player.is_on_floor(), "só chegar perto não libera")
	progress.storage = {&"coal": 20, &"copper_ingot": 10, &"iron_ingot": 10, &"gold_ingot": 5}
	_press(KEY_E)
	_check(paused and progress.elevator_found, "mostra o conserto e libera na loja")
	paused = false
	mine.call("_repair_elevator")
	_check(progress.level(&"elevator") == 1 and progress.stored(&"gold_ingot") == 0, "conserto pago pela base")
	mine.get("_hud").toggle_help()
	paused = false
	_press(KEY_E)
	await _wait(10)
	_check(elevator.near_top(player.position) and player.is_on_floor() and bag.count(&"gold_ingot") == 0 and progress.stored(&"gold_ingot") == gold, "sobe e guarda a carga")
	_press(KEY_E)
	await _wait(10)
	_check(elevator.near_bottom(player.position) and player.is_on_floor(), "desce")
	_reopen()
	progress = mine.get("progress")
	_check(progress.level(&"elevator") == 1 and mine.get("_elevator").near_bottom(player.position), "reabre no elevador")

	# O salvamento rápido, que só refaz o que mudou, é igual ao completo.
	world = mine.get("_world")
	for i: int in 300:
		var cell: Vector2i = Vector2i(randi_range(0, 119), randi_range(10, WorldGenerator.HEIGHT - 1))
		if i % 3 == 0:
			world.add_block(load("res://resources/blocks/stone.tres"), cell)
		else:
			world.remove_block(cell)
		if i % 50 == 0:
			mine.call("_save")
	mine.call("_save")
	_check(MineSave.unpack(progress.mine) == MineSave.unpack(MineSave.pack(world.grid)), "salvamento rápido igual ao completo")

	# Bússola: usa uma e quebra; sem nada para achar, não gasta.
	progress.storage[&"compass"] = 2
	_press(KEY_B)
	_check(progress.stored(&"compass") == 1 and mine.get("_compass_time") > 59.0, "bússola gasta uma")
	mine.set("_compass_time", 0.0)
	mine.get("_structures").list[0]["loot"] = {}
	_press(KEY_B)
	_check(progress.stored(&"compass") == 1, "não gasta à toa")

	# O fundo físico e o checkpoint funcionam na nova extensão.
	var bottom: Vector2i = Vector2i(60, WorldGenerator.HEIGHT - 1)
	for x: int in [bottom.x, bottom.x + 1]:
		for y: int in range(bottom.y - 2, bottom.y + 1):
			world.remove_block(Vector2i(x, y))
	await _go(Vector2(bottom.x * 16 + 16, (bottom.y + 1) * 16 - 11))
	_check(mine.call("_depth") == 150 and mine.call("_region") == "forgotten" and player.is_on_floor(), "fundo físico de 150 blocos")
	_check(progress.max_depth == 150 and mine.call("_save"), "recorde no fundo gravado")
	var log_before: GameStats = mine.get("stats")
	var generated: int = log_before.count("minas_geradas")
	var trip_id: String = progress.journal["active"]["percurso"]["expedicao"]
	_reopen()
	var log_after: GameStats = mine.get("stats")
	var resumed: PathLog = mine.get("paths")
	_check(log_after.context["mina"] == log_before.context["mina"] and log_after.count("minas_geradas") == generated, "retomar preserva a mina")
	_check(resumed.checkpoint()["percurso"]["expedicao"] == trip_id and log_after.trips.size() == resumed.trips.size(), "mesma expedição sem duplicar a interrupção")
	_check(mine.call("_depth") == 150 and (mine.get("progress") as Progress).max_depth == 150, "reabre no fundo de 150 blocos")
	mine.call("defeat", "Teste")
	_check(log_after.trips.back()["expedicao"] == trip_id and resumed.trips.back()["expedicao"] == trip_id and not log_after.trips.back().has("volta"), "derrota sem volta fictícia")

	# Apagar progresso apaga a mina também.
	mine.call("reset_progress")
	_reopen()
	_check((mine.get("progress") as Progress).storage.is_empty() and int(mine.get("seed_value")) != 0 and mine.call("_at_base"), "começa do zero")
	mine.free()
	_clean()

	# Abrir uma versão futura não deve sobrescrever nem os registros associados.
	var future: String = '{"schema_version":99,"data":{},"check":"futuro"}'
	var stats_path: String = PATH.get_basename() + "_stats.json"
	var paths_path: String = PATH.get_basename() + "_caminhos.jsonl"
	for entry: Array in [[PATH, future], [stats_path, "estatística futura"], [paths_path, "caminhos futuros"]]:
		var file: FileAccess = FileAccess.open(entry[0], FileAccess.WRITE)
		file.store_string(entry[1])
		file.close()
	_open()
	await _wait(20)
	_check((mine.get("_saves") as SaveService).read_only, "save futuro abre protegido")
	_check(not mine.call("reset_progress"), "reset recusado na mina futura")
	_check(not mine.call("_prepare_exit") and paused, "falha ao salvar impede saída silenciosa")
	mine.call("_save")
	mine.free()
	_check(FileAccess.get_file_as_string(PATH) == future, "save futuro intacto ao fechar")
	_check(FileAccess.get_file_as_string(stats_path) == "estatística futura", "estatística futura intacta")
	_check(FileAccess.get_file_as_string(paths_path) == "caminhos futuros", "caminhos futuros intactos")
	_clean()
	print("resume: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _clean() -> void:
	for name: String in DirAccess.get_files_at(ProjectSettings.globalize_path("user://")):
		if name.begins_with("resume_save"):
			DirAccess.remove_absolute("user://" + name)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
