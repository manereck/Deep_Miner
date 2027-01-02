extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/integration/test_mine_smoke.gd


func _init() -> void:
	_run()


func _run() -> void:
	var mine: Node = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
	# O teste sempre começa sem save anterior.
	for suffix: String in ["", ".bak"]:
		DirAccess.remove_absolute("user://smoke_save.json" + suffix)
	mine.set("save_path", "user://smoke_save.json")
	mine.set("show_help", false)
	root.add_child(mine)
	for i: int in 60:
		await physics_frame
	var ok: bool = (mine.get_node("Player") as CharacterBody2D).is_on_floor()
	# Queda alta tira vida.
	var player: CharacterBody2D = mine.get_node("Player")
	# Pressionar contra uma parede não deve alternar entre andar e ficar parado.
	var origin: Vector2 = player.position
	var wall: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var block: RectangleShape2D = RectangleShape2D.new()
	block.size = Vector2(16, 48)
	shape.shape = block
	wall.add_child(shape)
	wall.position = origin + Vector2(30, -8)
	mine.add_child(wall)
	var sprite: PlayerSprite = player.get_node("Body")
	Input.action_press("move_right")
	for i: int in 30:
		await physics_frame
	var still: bool = player.is_on_wall() and player.position.x > origin.x
	for i: int in 30:
		await process_frame
		still = still and sprite.frame < 4 and sprite._legs.frame == 0
	Input.action_release("move_right")
	wall.free()
	player.restore(origin, origin.y, 0.0)
	print("parede: %s" % ("ok" if still else "FALHOU"))
	ok = ok and still
	player.restore(player.position - Vector2(0, 7 * 16), 999.0, 0.0)
	for i: int in 60:
		await physics_frame
	ok = ok and int(mine.get("health")) < 100
	print("vida apos queda: %d" % mine.get("health"))
	# Ciclo: coletar, depositar, melhorar e perder na derrota.
	var inventory: Inventory = mine.get("inventory")
	var progress: Progress = mine.get("progress")
	inventory.add(&"copper", 5)
	mine.call("return_to_base")
	ok = ok and progress.bank == 5
	progress.storage[&"copper_ingot"] = 8
	progress.elevator_found = true
	for item_id: StringName in ItemCatalog.ids():
		progress.learn(item_id)
	var shop: InventoryPanel = mine.get("_panel")
	shop.open(false)
	shop.buy(UpgradeCatalog.ALL[0])
	ok = ok and paused and progress.pickaxe_level == 0  # fora da base não vende
	shop.close()
	shop.open(true)
	shop.buy(UpgradeCatalog.ALL[0])
	shop.show_tab(&"shop")
	for i: int in 3:
		await process_frame
	var described: int = 0
	for row: Control in shop._rows.get_children():
		if row.has_meta(&"upgrade"):
			shop._scroll.ensure_control_visible(row)
			await process_frame
			shop.point_at(shop._area(row).get_center())
			var inside: bool = Rect2(Vector2.ZERO, shop._root.size).encloses(Rect2(shop._hint.position, shop._hint.size))
			described += int(shop._hint.visible and inside and shop._hint_text.text == (row.get_meta(&"upgrade") as UpgradeDefinition).description)
	# Todo ícone de preço mostra o nome do item.
	var named: int = 0
	for entry: Array in shop._hints:
		if entry[2] == "" and shop._area(shop._scroll).encloses(shop._area(entry[0])):
			shop.point_at(shop._area(entry[0]).get_center())
			named += int(shop._hint.visible and shop._hint_title.text == entry[1])
			ok = ok and shop._hint_title.text == entry[1]
	print("nomes nos preços: %d" % named)
	ok = ok and named > 5
	shop.point_at(Vector2.ZERO)
	print("descrições da loja: %d" % described)
	ok = ok and described == UpgradeCatalog.ALL.size() and not shop._hint.visible
	shop.close()
	ok = ok and progress.bank == 5 and progress.pickaxe_level == 1 and not paused
	inventory.add(&"copper", 4)
	mine.call("defeat", "Teste")
	ok = ok and inventory.count(&"copper") == 0 and progress.bank == 5
	# Sem blocos sob a base, a plataforma segura o jogador.
	var world: WorldView = mine.get_node("World")
	for x: int in range(54, 66):
		for y: int in range(8, 20):
			world.remove_block(Vector2i(x, y))
	paused = false
	mine.call("return_to_base")
	player.position = Vector2(960, 117)
	player.velocity = Vector2.ZERO
	for i: int in 30:
		await physics_frame
	ok = ok and player.is_on_floor() and player.position.y < 120.0
	# Em pé, 12 blocos abaixo da superfície, a profundidade é 12.
	var depth_ok: bool = int(mine.call("_depth")) == 0
	player.position = Vector2(960, 20 * 16 - 12)
	world.add_block(load("res://resources/blocks/stone.tres"), Vector2i(59, 20))
	world.add_block(load("res://resources/blocks/stone.tres"), Vector2i(60, 20))
	for i: int in 30:
		await physics_frame
	depth_ok = depth_ok and player.is_on_floor() and int(mine.call("_depth")) == 12
	print("profundidade: %s" % ("ok" if depth_ok else "FALHOU"))
	ok = ok and depth_ok
	# Queda de 14 blocos mata com vida cheia.
	inventory.add(&"copper", 6)
	player.restore(Vector2(960, -107), 999.0, 0.0)
	for i: int in 110:
		await physics_frame
	ok = ok and paused and int(mine.get("health")) == 100 and inventory.count(&"copper") < 8
	print("morte: %s" % ("ok" if paused else "FALHOU"))
	paused = false
	# Sair e voltar à base deposita e cura uma única vez.
	paused = false
	var bag: Inventory = mine.get("inventory")
	bag.remove(&"copper", 999)
	var before: int = (mine.get("progress") as Progress).bank
	player.position = Vector2(1180, 117)
	for i: int in 10:
		await physics_frame
	bag.add(&"copper", 3)
	mine.set("health", 50)
	player.position = Vector2(960, 117)
	player.velocity = Vector2.ZERO
	for i: int in 20:
		await physics_frame
	var entered: bool = bag.count(&"copper") == 0 and (mine.get("progress") as Progress).bank == before + 3 and int(mine.get("health")) == 100
	bag.add(&"copper", 1)
	for i: int in 20:
		await physics_frame
	entered = entered and bag.count(&"copper") == 1
	print("entrada na base: %s" % ("ok" if entered else "FALHOU"))
	ok = ok and entered
	# Queda máxima atravessando chunks: o chão precisa existir antes do jogador chegar.
	paused = false
	for x: int in range(20, 23):
		for y: int in range(8, 60):
			world.remove_block(Vector2i(x, y))
		world.add_block(load("res://resources/blocks/stone.tres"), Vector2i(x, 60))
	mine.set("health", 100000)
	player.position = Vector2(344, 117)
	player.velocity = Vector2.ZERO
	for i: int in 180:
		await physics_frame
	var landed: bool = absf(player.position.y - (60 * 16 - 11)) < 1.0
	print("queda entre chunks: %s (y=%.0f)" % ["ok" if landed else "FALHOU", player.position.y])
	ok = ok and landed and world.loaded_blocks() < world.grid.cells().size()
	var fog: FogOfWar = mine.get("_fog")
	var hidden: bool = not fog.is_explored(Vector2i(100, 40)) and fog.is_explored(Vector2i(60, 8))
	print("névoa: %s" % ("ok" if hidden else "FALHOU"))
	ok = ok and hidden
	# Cristal: sem luvas ativa na hora; com luvas fica guardado, volta ao estoque na base.
	paused = false
	var crystal: ConsumableDefinition = ConsumableCatalog.find(&"crystal_impulse")
	var carried: Inventory = mine.get("inventory")
	var state: Progress = mine.get("progress")
	mine.call("_on_crystal_collected", crystal)
	var crystal_ok: bool = carried.held.is_empty()
	for i: int in 3:
		await physics_frame
	crystal_ok = crystal_ok and float(player.get("speed_factor")) > 1.0
	state.upgrades[&"gloves"] = 1
	mine.call("_on_crystal_collected", crystal)
	crystal_ok = crystal_ok and carried.held == [crystal.id]
	mine.call("return_to_base")
	crystal_ok = crystal_ok and carried.held.is_empty() and state.stored(crystal.id) == 1
	mine.call("_take_crystal", crystal.id)
	crystal_ok = crystal_ok and carried.held == [crystal.id] and state.stored(crystal.id) == 0
	mine.call("defeat", "Teste")
	paused = false
	for i: int in 3:
		await physics_frame
	crystal_ok = crystal_ok and carried.held.is_empty() and float(player.get("speed_factor")) == 1.0
	print("cristais: %s" % ("ok" if crystal_ok else "FALHOU"))
	ok = ok and crystal_ok
	# Dinamite: acende, explode, quebra terreno, poupa minério e fere quem está perto.
	paused = false
	for x: int in range(10, 17):
		for y: int in range(40, 45):
			world.add_block(load("res://resources/blocks/stone.tres"), Vector2i(x, y))
	# Abre espaço para o jogador, qualquer que seja o terreno da seed.
	for x: int in range(10, 17):
		for y: int in range(36, 40):
			world.remove_block(Vector2i(x, y))
	world.add_block(load("res://resources/blocks/dynamite.tres"), Vector2i(13, 42))
	world.add_block(load("res://resources/blocks/copper_ore.tres"), Vector2i(14, 42))
	player.position = Vector2(216, 40 * 16 - 11)
	player.velocity = Vector2.ZERO
	mine.set("health", 100)
	mine.call("_light_fuse", Vector2i(13, 42), 0.5)
	for i: int in 60:
		await physics_frame
	var boom: bool = world.grid.get_block(Vector2i(13, 42)) == null and world.grid.get_block(Vector2i(12, 42)) == null \
		and world.grid.get_block(Vector2i(14, 42)) != null and int(mine.get("health")) < 100
	print("dinamite: %s (vida %d)" % ["ok" if boom else "FALHOU", mine.get("health")])
	ok = ok and boom
	mine.call("reset_progress")
	var saved: Progress = SaveService.new("user://smoke_save.json").load_progress()
	ok = ok and saved.bank == 0 and saved.pickaxe_level == 0 and saved.max_depth == 0
	var log: GameStats = mine.get("stats")
	log.add("teste")
	mine.call("_export_stats")
	paused = false
	ok = ok and log.report("x").contains("teste = 1")
	mine.call("reset_progress")
	ok = ok and (mine.get("stats") as GameStats).count("teste") == 0
	print("estatisticas: %s" % ("ok" if ok else "FALHOU"))
	# Grama some com o bloco; a preferência de volume é lembrada em arquivo próprio.
	var tuft: Vector2i = Vector2i(40, WorldGenerator.SURFACE)
	var green: bool = world.grass.has(tuft)
	world.remove_block(tuft)
	(mine.get("_settings") as GameSettings).set_effects_volume(0.0)
	var muted: bool = AudioServer.is_bus_mute(AudioServer.get_bus_index(GameAudio.EFFECTS_BUS))
	var extras: bool = green and not world.grass.has(tuft) and muted and GameSettings.new("user://smoke_save_settings.cfg").effects_volume == 0.0
	print("grama e volume: %s" % ("ok" if extras else "FALHOU"))
	ok = ok and extras
	mine.free()  # ao sair, a cena ainda grava estatísticas
	for suffix: String in ["_stats.json", "_stats.json.before-reset", "_caminhos.jsonl", "_caminhos.jsonl.before-reset", "_settings.cfg"]:
		DirAccess.remove_absolute("user://smoke_save" + suffix)
	for suffix: String in ["", ".bak", ".before-reset"]:
		DirAccess.remove_absolute("user://smoke_save.json" + suffix)
	print("mina: %s" % ("ok" if ok else "FALHOU"))
	quit(0 if ok else 1)
