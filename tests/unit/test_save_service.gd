extends SceneTree
## godot --headless --script res://tests/unit/test_save_service.gd

const PATH: String = "user://test_saves/save.json"
var _failures: int = 0


func _init() -> void:
	_clean()
	var saves: SaveService = SaveService.new(PATH)
	_check(saves.load_progress().bank == 0, "sem arquivo")
	_write('{"version":1,"bank":9,"pickaxe_level":1,"max_depth":20}')
	var progress: Progress = saves.load_progress()
	_check(progress.bank == 9 and progress.pickaxe_level == 1, "migra versão 1")
	_check(FileAccess.file_exists(PATH + ".v1"), "guarda o original v1")
	_check(saves.save_progress(progress), "grava")
	progress.bank = 30
	saves.save_progress(progress)
	_check(saves.load_progress().bank == 30, "relê")
	_write("{quebrado")
	_check(saves.load_progress().bank == 9 and saves.message != "", "recupera o backup")
	_check(_count(".corrupt") == 1, "preserva o corrompido")
	for bad: String in ['{"version":1,"bank":-1,"pickaxe_level":0,"max_depth":0}',
			'{"version":1,"bank":"9","pickaxe_level":0,"max_depth":0}',
			'{"version":1,"bank":1,"pickaxe_level":7,"max_depth":0}', '[]']:
		_clean()
		_write(bad)
		_check(saves.load_progress().bank == 0 and saves.message != "", "rejeita " + bad)
	_clean()
	_write('{"schema_version":2,"data":{"bank":5,"pickaxe_level":1,"max_depth":3}}')
	progress = saves.load_progress()
	_check(progress.bank == 5 and progress.bank_iron == 0 and not progress.has_boots, "migra schema 2")
	_check(FileAccess.file_exists(PATH + ".v2"), "guarda o original v2")
	progress.bank_iron = 4
	progress.has_boots = true
	saves.save_progress(progress)
	progress = saves.load_progress()
	_check(progress.bank_iron == 4 and progress.has_boots, "grava ferro e botas")
	_clean()
	_write('{"schema_version":3,"data":{"bank":5,"bank_iron":9,"has_boots":true,"pickaxe_level":1,"max_depth":33}}')
	progress = saves.load_progress()
	_check(progress.bank == 5 and progress.bank_iron == 9 and progress.has_boots
			and progress.pickaxe_level == 1 and progress.max_depth == 33, "migra o save 1.1.0 inteiro")
	_check(FileAccess.file_exists(PATH + ".v3"), "guarda o original v3")
	progress.storage[&"futuro"] = 2
	saves.save_progress(progress)
	progress = saves.load_progress()
	_check(progress.bank_iron == 9 and progress.has_boots and progress.stored(&"futuro") == 2, "relê schema 4")
	_write("{quebrado")
	_check(saves.load_progress().bank_iron == 9, "backup schema 4")
	for upgrade: UpgradeDefinition in UpgradeCatalog.ALL:
		_check(upgrade.is_valid(), "melhoria " + String(upgrade.id))
	_clean()
	_write('{"schema_version":99,"data":{}}')
	saves.load_progress()
	_check(not saves.save_progress(Progress.new()), "não sobrescreve versão futura")
	_check(FileAccess.get_file_as_string(PATH).contains("99"), "arquivo futuro intacto")
	# Um backup antigo não pode permitir rebaixar o save principal de uma versão futura.
	_clean()
	var previous: SaveService = SaveService.new(PATH)
	var old_progress: Progress = Progress.new()
	old_progress.bank = 17
	previous.save_progress(old_progress)
	previous.save_progress(old_progress)
	var newer: String = '{"schema_version":99,"data":{},"check":"formato-futuro"}'
	_write(newer)
	var protected: SaveService = SaveService.new(PATH)
	protected.load_progress()
	_check(protected.read_only, "save futuro com backup antigo abre somente leitura")
	_check(not protected.save_progress(Progress.new()), "não rebaixa save futuro com backup")
	_check(FileAccess.get_file_as_string(PATH) == newer, "save futuro com backup intacto")
	_clean()
	_write(newer)
	DirAccess.rename_absolute(PATH, PATH + ".bak")
	protected = SaveService.new(PATH)
	protected.load_progress()
	_check(protected.read_only and not protected.save_progress(Progress.new()), "backup futuro sem principal também protegido")
	_check(FileAccess.get_file_as_string(PATH + ".bak") == newer, "backup futuro intacto")
	_clean()
	print("save_service: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _write(text: String) -> void:
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _count(part: String) -> int:
	var total: int = 0
	for name: String in DirAccess.get_files_at(PATH.get_base_dir()):
		total += int(name.contains(part))
	return total


func _clean() -> void:
	DirAccess.make_dir_recursive_absolute(PATH.get_base_dir())
	for name: String in DirAccess.get_files_at(PATH.get_base_dir()):
		DirAccess.remove_absolute(PATH.get_base_dir().path_join(name))


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
