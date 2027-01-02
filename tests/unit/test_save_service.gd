extends SceneTree
## godot --headless --script res://tests/unit/test_save_service.gd

const PATH: String = "user://test_saves/save.json"
var _failures: int = 0


func _init() -> void:
	_clean()
	var saves: SaveService = SaveService.new(PATH)
	_write('{"game_version":"1.4.0","schema_version":5}')
	DirAccess.copy_absolute(PATH, PATH + ".bak")
	_check(SaveService.remove_14_slots(PATH) and not FileAccess.file_exists(PATH) and not FileAccess.file_exists(PATH + ".bak"), "remove só os slots da 1.4")
	_write('{"game_version":"1.4.0","schema_version":6}')
	_check(SaveService.remove_14_slots(PATH) and FileAccess.file_exists(PATH), "preserva testes da 1.5 com versão antiga")
	_clean()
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
	# Proteção mesmo quando o serviço grava ou reseta sem chamar load_progress antes.
	_check(SaveService.new(PATH).reset() == null, "reset não apaga backup futuro")
	_check(not SaveService.new(PATH).save_progress(Progress.new()), "gravação direta protege backup futuro")
	_check(FileAccess.get_file_as_string(PATH + ".bak") == newer, "backup futuro permanece intacto")
	_clean()
	_write(newer)
	_check(SaveService.new(PATH).reset() == null, "reset não apaga save futuro")
	_check(not SaveService.new(PATH).save_progress(Progress.new()), "gravação direta protege save futuro")
	_check(FileAccess.get_file_as_string(PATH) == newer, "save futuro permanece intacto")
	_clean()
	var service: SaveService = SaveService.new(PATH)
	var good: Progress = Progress.new()
	good.bank = 42
	_check(service.save_progress(good), "grava antes da falha de backup")
	var original: String = FileAccess.get_file_as_string(PATH)
	DirAccess.make_dir_absolute(PATH + ".bak.part")
	good.bank = 70
	_check(not service.save_progress(good), "recusa troca se backup falhar")
	_check(FileAccess.get_file_as_string(PATH) == original, "save anterior intacto após falha")
	DirAccess.remove_absolute(PATH + ".bak.part")
	_check(service.save_progress(good), "recupera após falha de backup")
	_check(FileAccess.get_file_as_string(PATH + ".bak") == original, "backup verificado")
	# Até um principal válido deve respeitar um backup de schema futuro.
	var current: String = FileAccess.get_file_as_string(PATH)
	var future_file: FileAccess = FileAccess.open(PATH + ".bak", FileAccess.WRITE)
	future_file.store_string(newer)
	future_file.close()
	var guarded: SaveService = SaveService.new(PATH)
	_check(guarded.load_progress().bank == 70 and guarded.read_only, "principal válido com backup futuro é somente leitura")
	_check(not guarded.save_progress(good) and guarded.reset() == null, "protege backup futuro com principal válido")
	_check(FileAccess.get_file_as_string(PATH) == current and FileAccess.get_file_as_string(PATH + ".bak") == newer, "ambos os arquivos intactos")
	future_file = FileAccess.open(PATH + ".bak", FileAccess.WRITE)
	future_file.store_string(original)
	future_file.close()
	# Reset falho não apaga os dados e reset válido preserva os dois arquivos históricos.
	var last: String = FileAccess.get_file_as_string(PATH)
	DirAccess.make_dir_absolute(PATH + ".before-reset.part")
	_check(service.reset() == null and FileAccess.get_file_as_string(PATH) == last, "reset recusado sem arquivo exclusivo")
	DirAccess.remove_absolute(PATH + ".before-reset.part")
	_check(service.reset() != null and service.load_progress().bank == 0, "reset válido")
	_check(FileAccess.get_file_as_string(PATH + ".before-reset") == last, "arquiva principal anterior")
	_check(FileAccess.get_file_as_string(PATH + ".bak.before-reset") == original, "arquiva backup anterior")
	_check(SaveService.new(PATH).load_progress().bank == 0, "perfil zerado")
	# Repetir reset nunca substitui o arquivo histórico.
	good.bank = 71
	_check(service.save_progress(good) and service.reset() != null, "segundo reset")
	_check(FileAccess.get_file_as_string(PATH + ".before-reset") == last, "primeiro arquivo histórico intacto")
	_check(FileAccess.file_exists(PATH + ".before-reset.1"), "segundo arquivo histórico separado")
	good.bank = 70
	# Checksum inválido sem backup: não sobrescreve um progresso cuja integridade é incerta.
	_clean()
	_check(service.save_progress(good), "save para teste de selo")
	var bad_seal: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	bad_seal["check"] = "invalido"
	_write(JSON.stringify(bad_seal))
	var read: SaveService = SaveService.new(PATH)
	_check(read.load_progress().bank == 70 and read.read_only, "selo inválido sem backup é somente leitura")
	_check(not read.save_progress(Progress.new()) and read.reset() == null, "protege dados incertos")
	_check(FileAccess.file_exists(PATH + ".corrupt"), "cópia de selo inválido")
	_clean()
	print("save_service: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _write(text: String) -> void:
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _count(part: String) -> int:
	var total: int = 0
	for name: String in DirAccess.get_files_at(ProjectSettings.globalize_path(PATH.get_base_dir())):
		total += int(name.contains(part))
	return total


func _clean() -> void:
	DirAccess.make_dir_recursive_absolute(PATH.get_base_dir())
	for name: String in DirAccess.get_files_at(ProjectSettings.globalize_path(PATH.get_base_dir())):
		DirAccess.remove_absolute(PATH.get_base_dir().path_join(name))


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
