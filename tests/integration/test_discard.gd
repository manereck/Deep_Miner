extends SceneTree
## godot --headless --script res://tests/integration/test_discard.gd

var _failures: int = 0


func _init() -> void:
	_run()


func _run() -> void:
	var mine: Node = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
	var save_path: String = "user://test_discard_save.json"
	for suffix: String in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(save_path + suffix)
	DirAccess.remove_absolute(save_path.get_basename() + "_stats.json")
	mine.set("save_path", save_path)
	mine.set("show_help", false)
	mine.set("seed_value", 12345)
	root.add_child(mine)
	await process_frame
	var bag: Inventory = mine.get("inventory")
	var progress: Progress = mine.get("progress")
	var panel: InventoryPanel = mine.get("_panel")
	var stats: GameStats = mine.get("stats")
	var crystal: ConsumableDefinition = ConsumableCatalog.find(&"crystal_impulse")
	bag.add(&"copper", 5)
	bag.add(&"iron", 2)
	bag.hold(crystal)
	progress.storage[&"copper"] = 10
	var before: int = bag.current_weight()
	var copper_weight: int = ItemCatalog.weight_of(&"copper")
	panel.open(false)
	await process_frame
	var choices: Array[Button] = []
	for row: Node in panel._rows.get_children():
		for child: Node in row.get_children():
			if child is Button and child.text == "Escolher":
				choices.append(child)
	_check(choices.size() == 2, "somente recursos carregados podem ser escolhidos")
	if choices.size() != 2:
		mine.queue_free()
		await process_frame
		quit(1)
		return
	_check(panel._area(panel._scroll).encloses(panel._area(choices[0])), "botão de seleção visível")
	choices[0].pressed.emit()
	await process_frame
	print("interface: %s, barra: %s, área de rolagem: %s" % [panel._root.size, panel._area(panel._discard_bar), panel._area(panel._scroll)])
	_check(Rect2(Vector2.ZERO, panel._root.size).encloses(panel._area(panel._discard_bar)), "seletor dentro da tela")
	_check(panel._discard_id == &"copper" and panel._discard_bar.visible and panel._discard_amount.text.to_int() == 1, "seleção de cobre começa em 1")
	_check(bag.count(&"copper") == 5, "selecionar não descarta")
	_check(panel._discard_less.disabled and not panel._discard_more.disabled, "limite mínimo dos botões")
	panel._discard_more.pressed.emit()
	_check(panel._discard_amount.text == "2" and not panel._discard_less.disabled, "botão mais aumenta quantidade")
	panel._discard_more.pressed.emit()
	panel._discard_less.pressed.emit()
	_check(panel._discard_amount.text == "2" and bag.count(&"copper") == 5, "botão menos reduz quantidade sem descartar")
	panel._discard_max.pressed.emit()
	_check(panel._discard_amount.text == "5" and panel._discard_more.disabled and panel._discard_max.disabled, "limite máximo dos botões")
	panel._discard_amount.grab_focus()
	panel._discard_amount.text = "2"
	panel._discard_button.pressed.emit()
	await process_frame
	_check(bag.count(&"copper") == 3 and bag.current_weight() == before - 2 * copper_weight, "descarte parcial pelo botão")
	_check(panel._weight.text.begins_with("Peso %d/" % bag.current_weight()), "peso da interface atualizado")
	_check(stats.count("descartado.copper") == 2, "estatística parcial registrada")
	panel._discard_amount.release_focus()
	panel._discard_max.pressed.emit()
	_check(panel._discard_amount.text.to_int() == 3 and bag.count(&"copper") == 3, "máximo só seleciona")
	await process_frame
	panel._discard_button.pressed.emit()
	await process_frame
	_check(bag.count(&"copper") == 0 and not panel._discard_bar.visible, "descarte total esconde seletor")
	_check(bag.count(&"iron") == 2 and bag.held == [crystal.id] and progress.stored(&"copper") == 10, "protege outros recursos, cristais e depósito")
	_check(stats.count("descartado.copper") == 5, "estatística acumulada")
	_check(GameStats.load_from(save_path.get_basename() + "_stats.json").count("descartado.copper") == 5, "estatística gravada")
	var loaded: Progress = SaveService.new(save_path).load_progress()
	var saved_bag: Dictionary = loaded.mine.get("bag", {})
	_check(not loaded.mine.is_empty() and int(saved_bag.get("copper", 0)) == 0 and int(saved_bag.get("iron", 0)) == 2, "mochila gravada após descarte")
	panel._discard_selected()
	_check(stats.count("descartado.copper") == 5, "ação sem seleção não duplica estatística")
	panel.close()
	mine.queue_free()
	await process_frame
	print("discard: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
