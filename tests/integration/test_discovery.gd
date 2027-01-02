extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/integration/test_discovery.gd
## A loja e a forja só mostram o que o jogador já conhece, e a forja abre pela frente dela.

const PATH: String = "user://discovery_save.json"
var _failures: int = 0
var mine: Node
var player: CharacterBody2D
var progress: Progress
var panel: InventoryPanel


func _init() -> void:
	_run()


func _open() -> void:
	paused = false
	mine = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
	mine.set("save_path", PATH)
	mine.set("show_help", false)
	root.add_child(mine)
	player = mine.get_node("Player")
	progress = mine.get("progress")
	panel = mine.get("_panel")


func _go(x: float) -> void:
	player.call("restore", Vector2(x, 117), 117.0, 0.0)
	await physics_frame


func _press(key: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	mine.call("_unhandled_input", event)


func _shop() -> Array[StringName]:
	panel.open(true)
	panel.show_tab(&"shop")
	var result: Array[StringName] = []
	for row: Node in panel._rows.get_children():
		if row.has_meta(&"upgrade"):
			result.append((row.get_meta(&"upgrade") as UpgradeDefinition).id)
	panel.close()
	return result


func _text() -> String:
	var parts: PackedStringArray = []
	for label: Node in panel._rows.find_children("*", "Label", true, false):
		if (label as Label).is_visible_in_tree():
			parts.append((label as Label).text)
	return " ".join(parts)


func _pick(id: StringName) -> void:
	(mine.get("inventory") as Inventory).add(id, 1)
	(mine.get("_mining") as Node).emit_signal("item_collected", id, 1)


func _run() -> void:
	await process_frame
	_clean()
	_open()
	await _go(960.0)

	# Jogo novo: nada à mostra, em nenhuma aba.
	_check(_shop().is_empty(), "loja vazia no começo")
	for tab: StringName in [&"bag", &"shop", &"forge"]:
		panel.open(true)
		panel.show_tab(tab)
		for item: ItemDefinition in ItemCatalog.ALL:
			_check(not _text().contains(item.display_name), "%s não aparece em %s" % [item.display_name, tab])
		panel.close()

	# Cada material libera o que só depende dele.
	_pick(&"copper")
	_check(_shop() == ([&"copper_pickaxe", &"backpack", &"instruments"] as Array[StringName]), "cobre: %s" % [_shop()])
	_pick(&"coal")
	_check(_shop().has(&"lantern"), "carvão e cobre: lampião")
	_pick(&"quartz")
	_check(_shop().has(&"gloves") and _shop().has(&"amulet") and not _shop().has(&"forge_radio"), "quartzo")
	_pick(&"scrap")
	_check(_shop().has(&"helmet") and not _shop().has(&"visor") and _shop().has(&"forge_radio") and not _shop().has(&"boots"), "sucata")
	_check(not _shop().has(&"elevator"), "elevador só depois de mexer nele")

	# O próximo nível também espera o material.
	progress.storage[&"copper_ingot"] = 10
	_check(progress.buy(UpgradeCatalog.find(&"backpack")), "compra a mochila")
	panel.open(true)
	panel.show_tab(&"shop")
	_check(_text().contains("Falta achar um material") and not _text().contains("Ferro"), "nível 2 escondido")
	panel.close()
	_pick(&"iron")
	_check(progress.is_next_known(UpgradeCatalog.find(&"backpack")) and _shop().has(&"boots") and _shop().has(&"forge") and _shop().has(&"visor"), "ferro")

	# Perder tudo não esconde de novo, nem reabrir.
	mine.call("defeat", "Teste")
	paused = false
	var before: Array[StringName] = _shop()
	mine.free()
	_open()
	await _go(960.0)
	_check(_shop() == before and before.has(&"visor"), "continua liberado")

	# A forja abre na frente dela; a loja, não.
	progress.storage[&"iron"] = 10
	await _go(884.0)
	_check(String(mine.call("_hint")).contains("forja"), "dica da forja")
	_press(KEY_E)
	_check(paused and panel.visible and panel._tab == &"forge" and not panel._tabs[&"shop"].visible, "abre direto na forja")
	panel.forge(RecipeCatalog.find(&"iron_ingot"))
	_check(not Forge.job(progress, 0).is_empty(), "forja dali mesmo")
	panel._change_forge(Forge.cancel, 0)
	panel.show_tab(&"shop")
	_check(panel._tab == &"bag", "loja só na casa")
	progress.storage[&"copper_ingot"] = 100
	panel.buy(UpgradeCatalog.find(&"copper_pickaxe"))
	_check(progress.pickaxe_level == 0, "não compra da forja")
	panel.close()
	await _go(884.0 - 64.0)
	_check(not String(mine.call("_hint")).contains("forja"), "forja que não tem não abre")
	progress.upgrades[&"forge"] = 2
	_check(String(mine.call("_hint")).contains("forja"), "com três, a terceira abre")
	mine.free()

	# Save de antes da lista: deduz pelo que o jogador tem e pelo que já gastou.
	var old: Progress = Progress.new()
	old.storage = {&"scrap": 2, &"iron": 0}
	old.upgrades = {&"gloves": 1, &"backpack": 1}
	old.guess_known()
	_check(old.knows(&"scrap") and old.knows(&"quartz") and old.knows(&"copper") and not old.knows(&"iron") and not old.knows(&"gold"), "save antigo")
	_clean()
	print("discovery: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _clean() -> void:
	for file: String in DirAccess.get_files_at(ProjectSettings.globalize_path("user://")):
		if file.begins_with("discovery_save"):
			DirAccess.remove_absolute("user://" + file)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
