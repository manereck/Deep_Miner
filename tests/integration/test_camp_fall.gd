extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/integration/test_camp_fall.gd
## O acampamento desmorona quando perde o chão, e a forja só avisa de longe com o rádio.

const PATH: String = "user://camp_fall_save.json"
var _failures: int = 0
var mine: Node
var player: CharacterBody2D
var view: StructureView
var camp: Dictionary


func _init() -> void:
	_run()


func _open(seed_value: int = 0) -> void:
	mine = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
	mine.set("save_path", PATH)
	mine.set("show_help", false)
	mine.set("seed_value", seed_value)
	root.add_child(mine)
	player = mine.get_node("Player")
	view = mine.get("_structures")
	camp = view.list.filter(func(structure: Dictionary) -> bool: return structure["kind"] == "camp")[0]


func _wait(frames: int) -> void:
	for i: int in frames:
		await physics_frame


func _dig(piece: StringName) -> void:
	(mine.get("_world") as WorldView).remove_block(StructureView.floor_cells(camp, piece)[0])


func _standing(piece: StringName) -> bool:
	return (view._parts[view.list.find(camp)][piece] as Sprite2D).visible


func _rubble() -> int:
	return view.get_children().filter(func(child: Node) -> bool: return child is Crumble).size()


func _camp_seed(flip: bool) -> int:
	var seed_value: int = 1
	while true:
		seed_value += 1
		var found: Array[Dictionary] = []
		WorldGenerator.generate(seed_value, found)
		if found.any(func(structure: Dictionary) -> bool: return structure["kind"] == "camp" and structure["flip"] == flip):
			return seed_value
	return 0


func _run() -> void:
	await process_frame
	for flip: bool in [false, true]:
		_clean()
		_open(_camp_seed(flip))
		await _wait(5)
		_check(StructureView.PIECES.keys().all(_standing) and _rubble() == 0, "inteiro no começo")
		var used: Dictionary[Vector2i, bool] = {}
		for piece: StringName in StructureView.PIECES:
			for cell: Vector2i in StructureView.floor_cells(camp, piece):
				_check(not used.has(cell) and StructurePlanner.inner(camp).grow(1).has_point(cell), "cada peça tem o seu chão")
				used[cell] = true

		# Barraca e tronco caem sozinhos; a fogueira e o baú seguem valendo.
		var fire: Vector2 = StructureView.fire_of(camp)
		_dig(&"tent")
		_dig(&"log")
		await _wait(3)
		_check(not _standing(&"tent") and not _standing(&"log") and _standing(&"fire") and _standing(&"chest"), "só cai o que perdeu o chão")
		_check(_rubble() == 2 and view.at_fire(fire) and not StructureView.is_empty(camp), "fogueira e baú intactos")

		# Sem fogueira não há cura nem luz.
		var lamps: int = mine.get("_fog").lamps.size()
		_dig(&"fire")
		await _wait(3)
		_check(not view.at_fire(fire) and mine.get("_fog").lamps.size() == lamps - 1, "fogueira apagada")

		# Baú fechado: o conteúdo se perde.
		var chest: Vector2 = Vector2(StructureView._chest_x(camp), fire.y)
		_check(not view.chest_near(chest).is_empty(), "baú ao alcance")
		_dig(&"chest")
		await _wait(3)
		var bag: Inventory = mine.get("inventory")
		_check(view.chest_near(chest).is_empty() and StructureView.is_empty(camp) and bag.current_weight() == 0 and bag.held.is_empty(), "saque perdido")
		_check(view.nearest_loot(chest) == null or view.nearest_loot(chest) != StructureView._room(camp).get_center(), "a bússola não aponta mais para ele")
		await _wait(200)
		_check(_rubble() == 0, "os pedaços somem")

		# Continua desmoronado ao reabrir, sem repetir a animação.
		mine.free()
		_open()
		await _wait(3)
		_check(not StructureView.PIECES.keys().any(_standing) and _rubble() == 0 and StructureView.is_empty(camp), "continua quebrado")
		_check(not view.at_fire(fire) and mine.get("_fog").lamps.size() == lamps - 1, "continua apagada")
		if not flip:
			await _forge_notice()
		mine.free()
	_clean()
	print("camp_fall: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _forge_notice() -> void:
	var progress: Progress = mine.get("progress")
	var elevator: ElevatorView = mine.get("_elevator")
	var radio: UpgradeDefinition = UpgradeCatalog.find(&"forge_radio")
	for case: Array in [[Vector2(960, 117), 0, true], [elevator.top_spot, 0, true], [elevator.bottom_spot, 0, false], [elevator.bottom_spot, 1, true]]:
		progress.storage = {&"iron": 2, &"quartz": 15, &"scrap": 10}
		if case[1] == 1:
			_check(progress.buy(radio) and progress.stored(&"quartz") == 0 and progress.stored(&"scrap") == 0, "rádio custa quartzo e sucata")
		player.call("restore", case[0], case[0].y, 0.0)
		await _wait(2)
		_check(mine.call("_hears_forge") == case[2], "aviso em %s com rádio %d" % case.slice(0, 2))
		Forge.start(progress, RecipeCatalog.find(&"iron_ingot"), 1, false)
		await _wait(560)
		_check(progress.stored(&"iron_ingot") == 1, "forja termina de qualquer jeito")


func _clean() -> void:
	for file: String in DirAccess.get_files_at(ProjectSettings.globalize_path("user://")):
		if file.begins_with("camp_fall_save"):
			DirAccess.remove_absolute("user://" + file)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
