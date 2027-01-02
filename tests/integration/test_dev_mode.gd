extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/integration/test_dev_mode.gd
## Ligar, usar tudo e desligar: o save normal não pode mudar em nada.

const PATH: String = "user://devtest_save.json"
var _failures: int = 0
var mine: Node
var player: CharacterBody2D


func _init() -> void:
	_run()


func _open() -> void:
	paused = false
	mine = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
	mine.set("save_path", PATH)
	mine.set("show_help", false)
	root.add_child(mine)
	player = mine.get_node("Player")


# O jogo recarrega a cena; aqui, fora da cena principal, o teste faz o mesmo.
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


func _run() -> void:
	_clean()
	_open()
	await _wait(20)
	var progress: Progress = mine.get("progress")
	progress.storage = {&"copper": 7}
	(mine.get("inventory") as Inventory).add(&"iron", 2)
	_press(KEY_V)
	_check(not player.get("flying"), "V não faz nada no jogo normal")
	mine.call("_save")
	var before: Dictionary = _data()
	player.call("restore", Vector2(600, 117), 117.0, 0.0)
	_press(KEY_R)
	_check(player.position.x == 600.0 and not paused and (mine.get("inventory") as Inventory).count(&"iron") == 2, "R não faz mais nada")
	player.call("restore", Vector2(960, 117), 117.0, 0.0)
	_press(KEY_F4)
	_check(paused and mine.get("_dev").visible, "F4 abre o painel")
	mine.call("_set_dev", true)
	_reopen()
	await _wait(5)
	progress = mine.get("progress")
	_check(DevMode.active and mine.get("save_path") != PATH and progress.stored(&"copper") == 7, "começa de uma cópia")

	# Itens e melhorias, para cima e para baixo.
	var pickaxe: UpgradeDefinition = UpgradeCatalog.find(&"copper_pickaxe")
	mine.call("_dev_item", &"gold_ingot", 100)
	mine.call("_dev_item", &"copper", -10)
	_check(progress.stored(&"gold_ingot") == 100 and progress.stored(&"copper") == 0, "itens")
	for level: int in [3, 1, 99]:
		mine.call("_dev_level", pickaxe, level)
		_check(progress.pickaxe_level == mini(level, 3) and mine.get("_mining").tool_level == mini(level, 3), "picareta %d" % level)
	mine.call("_dev_level", UpgradeCatalog.find(&"elevator"), 1)
	_check(mine.get("_elevator").working, "elevador ligado")
	mine.call("_dev_level", UpgradeCatalog.find(&"elevator"), 0)
	_check(not mine.get("_elevator").working, "elevador desligado")

	# Queda mortal não tira vida; desligando o poder, mata de novo.
	player.call("restore", Vector2(960, -140), 999.0, 0.0)
	await _wait(120)
	_check(int(mine.get("health")) == 100 and not paused, "não toma dano")

	# Voa para dentro da pedra; ao desligar, aparece num espaço livre.
	_press(KEY_V)
	Input.action_press("move_down")
	await _wait(150)
	Input.action_release("move_down")
	_check(player.position.y > 600.0, "atravessa o chão")
	_press(KEY_V)
	await _wait(5)
	var cell: Vector2i = Vector2i((player.position / 16.0).floor())
	_check(not player.get("flying") and mine.get("_world").grid.get_block(cell) == null, "sai da pedra ao parar de voar")

	# Os outros poderes.
	for power: StringName in [&"light", &"dig", &"bag", &"forge"]:
		mine.call("_flip_power", power)
	await _wait(3)
	_check(not mine.get("_fog").visible and mine.get("_mining").damage_per_second > 9999.0, "luz e mineração")
	_check((mine.get("inventory") as Inventory).add(&"gold", 5000), "mochila sem limite")
	progress.storage[&"copper"] = 40
	Forge.start(progress, RecipeCatalog.find(&"copper_ingot"), 20, false)
	for i: int in 10:
		await process_frame
	_check(progress.stored(&"copper_ingot") == 20, "forja na hora")

	# Mina com tudo, e um salto a cada lugar.
	mine.call("_dev_mine", true)
	_reopen()
	await _wait(5)
	_check(DevMode.active and mine.get("_structures").list.size() == 2, "mina com acampamento e cofre")
	mine.call("_flip_power", &"safe")
	for place: StringName in [&"golden", &"camp", &"vault", &"key", &"base"]:
		_check(place in mine.call("_dev_places"), "lugar %s" % place)
		mine.call("_dev_go", place)
		var at: Vector2 = player.position
		await _wait(3)
		_check(mine.get("_world").grid.get_block(Vector2i((player.position / 16.0).floor())) == null and player.position.distance_to(at) < 20.0, "chega a %s" % place)
	mine.call("_dev_go", &"base")
	player.call("restore", Vector2(960, -140), 999.0, 0.0)
	await _wait(120)
	_check(paused, "sem o poder, a queda mata")
	paused = false

	# De volta ao normal: igual ao que era.
	mine.call("_set_dev", false)
	_reopen()
	_check(not DevMode.active and not player.get("flying") and mine.get("_fog").visible, "poderes desligados")
	_check(_data() == before, "save normal idêntico")
	_check((mine.get("progress") as Progress).stored(&"gold_ingot") == 0 and (mine.get("inventory") as Inventory).count(&"iron") == 2, "itens do jogo normal")
	mine.free()
	_clean()
	print("dev_mode: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _data() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PATH))["data"]


func _clean() -> void:
	for name: String in DirAccess.get_files_at(ProjectSettings.globalize_path("user://")):
		if name.begins_with("devtest_save"):
			DirAccess.remove_absolute("user://" + name)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
