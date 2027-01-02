class_name SaveService
extends RefCounted
## Lê e grava o progresso e a mina atual, sempre no mesmo arquivo, com uma única cópia de segurança. Nunca descarta um save inválido sem guardar cópia.

const SCHEMA_VERSION: int = 6
const MAX_VALUE: int = 1_000_000_000

var path: String
var read_only: bool = false  # ligado quando gravar poderia destruir dados
var message: String = ""
var _last_text: String = ""  # o que esta sessão gravou por último, já conferido


func _init(save_path: String = "user://save.json") -> void:
	path = save_path


## Só os dois slots de progresso da instalação anterior. Não percorre diretórios.
static func remove_14_slots(old_path: String) -> bool:
	for slot: String in [old_path + ".bak", old_path]:
		var raw: Variant = _read(slot)
		if raw is Dictionary and raw.get("schema_version") == 5 and raw.get("game_version") == "1.4.0":
			if DirAccess.remove_absolute(slot) != OK:
				return false
	return true


func load_progress() -> Progress:
	read_only = false
	message = ""
	_last_text = ""
	var has_main: bool = FileAccess.file_exists(path)
	var raw: Variant = _read(path)
	var backup: Variant = _read(path + ".bak")
	if _protect_future(raw, backup):
		return _decode(raw) if _is_perfect(raw) else Progress.new()
	if not has_main and not FileAccess.file_exists(path + ".bak"):
		return Progress.new()

	if _is_perfect(raw):
		if _archive_legacy(raw, path) and raw.get("schema_version") == 5 and not raw["data"].get("mine", {}).is_empty():
			message = "Mina ampliada até 150 blocos. Progresso mantido e save antigo arquivado."
		return _decode(raw)

	# Antes de substituir qualquer arquivo inválido, preservar uma cópia conferida.
	if has_main and not _keep_corrupt():
		_block("Não foi possível preservar o save com problema.")
	if _is_perfect(backup):
		_archive_legacy(backup, path + ".bak")
		if not read_only:
			message = "Save com problema: backup recuperado."
		return _decode(backup)

	var progress: Progress = _decode(raw)
	if progress != null:
		if _mine_broken(raw):
			if not read_only:
				message = "A mina salva tinha um problema e foi refeita. Seus itens da base estão a salvo."
			return progress
		# Selo errado, mas estrutura legível: não há como saber quais dados mudaram.
		_block("Save com verificação inválida e sem backup íntegro.")
		return progress

	# Um backup com apenas a mina inválida também pode preservar o depósito.
	progress = _decode(backup)
	if progress != null and _mine_broken(backup):
		if not archive_file(path + ".bak", path + ".bak.corrupt"):
			_block("Não foi possível preservar o backup com problema.")
		if not read_only:
			message = "Backup recuperado parcialmente: a mina foi refeita."
		return progress
	if not read_only:
		message = "Save ilegível: cópia preservada, começando do zero."
	return Progress.new()


func save_progress(progress: Progress) -> bool:
	if read_only:
		return false
	var raw: Variant = _read(path)
	if _protect_future(raw, _read(path + ".bak")):
		return false
	var envelope: Dictionary = {
		"schema_version": SCHEMA_VERSION,
		"game_version": ProjectSettings.get_setting("application/config/version", ""),
		"generator_version": WorldGenerator.VERSION,
		"created_at": Time.get_datetime_string_from_system(true),
		"data": {"storage": progress.storage, "upgrades": progress.upgrades, "max_depth": progress.max_depth,
			"forges": progress.forges, "elevator_found": progress.elevator_found, "known": progress.known.keys(), "mine": progress.mine, "journal": progress.journal},
	}
	envelope["check"] = _seal(SCHEMA_VERSION, JSON.parse_string(JSON.stringify(envelope["data"])))
	var temp: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	var text: String = JSON.stringify(envelope)
	file.store_string(text)
	file.close()
	if not _is_perfect(_read(temp)):
		return false
	if FileAccess.file_exists(path):
		# Um save perfeito vira backup; um estragado nunca apaga a última cópia boa.
		var main_ok: bool = (_last_text != "" and FileAccess.get_file_as_string(path) == _last_text) or _is_perfect(raw)
		if main_ok:
			if not _archive_legacy(raw, path):
				return false
			if not _verified_copy(path, path + ".bak"):
				return false
		elif not _keep_corrupt():
			_block("Não foi possível preservar o save com problema.")
			return false
	if DirAccess.rename_absolute(temp, path) != OK:
		return false
	_last_text = text
	return true


## Reset explícito: arquiva os dois arquivos antes de substituir o principal, sem apagá-los primeiro.
## Null significa que a operação foi recusada; o jogo deve manter o estado anterior.
func reset() -> Progress:
	if read_only or _protect_future(_read(path), _read(path + ".bak")):
		return null
	for source: String in [path, path + ".bak"]:
		if FileAccess.file_exists(source) and not archive_file(source, source + ".before-reset"):
			return null
	var fresh: Progress = Progress.new()
	if not save_progress(fresh):
		return null
	# Depois do reset, o backup ativo também deve ser novo; o anterior já está arquivado.
	if not _verified_copy(path, path + ".bak"):
		message = "Progresso reiniciado, mas não foi possível atualizar o backup."
	return fresh


func _archive_legacy(raw: Dictionary, source: String) -> bool:
	var old: int = 1 if raw.has("version") else int(raw["schema_version"])
	if old < SCHEMA_VERSION and not archive_file(source, "%s.v%d" % [source, old]):
		_block("Não foi possível guardar o save antigo.")
		return false
	return true


func _block(reason: String) -> void:
	read_only = true
	message = reason + " Nada será gravado."


func _protect_future(raw: Variant, backup: Variant) -> bool:
	if raw is Dictionary and _is_future(raw):
		_block("Save de versão mais nova.")
	elif backup is Dictionary and _is_future(backup):
		_block("Backup de versão mais nova.")
	else:
		return false
	return true


# A cópia mais recente de corrupção é limitada a um arquivo.
func _keep_corrupt() -> bool:
	return _verified_copy(path, path + ".corrupt")


# Arquivos históricos nunca são sobrescritos, mesmo após outro reset/migração.
static func archive_file(source: String, to: String) -> bool:
	var digest: String = FileAccess.get_sha256(source)
	if digest.is_empty():
		return false
	for i: int in 1000:
		var candidate: String = to if i == 0 else "%s.%d" % [to, i]
		if FileAccess.file_exists(candidate):
			if FileAccess.get_sha256(candidate) == digest:
				return true
			continue
		return _verified_copy(source, candidate)
	return false


## Copia para um temporário, verifica os bytes e só então substitui o destino.
static func _verified_copy(source: String, destination: String) -> bool:
	var digest: String = FileAccess.get_sha256(source)
	if digest.is_empty():
		return false
	var temp: String = destination + ".part"
	if DirAccess.copy_absolute(source, temp) != OK:
		return false
	if FileAccess.get_sha256(temp) != digest:
		DirAccess.remove_absolute(temp)
		return false
	if DirAccess.rename_absolute(temp, destination) != OK:
		DirAccess.remove_absolute(temp)
		return false
	return true


## Código de verificação: qualquer mudança nos dados feita fora do jogo aparece aqui.
static func _seal(schema: int, data: Variant) -> String:
	return ("%d:" % schema + JSON.stringify(data)).md5_text()


## Saves de antes do schema 5 não têm o código.
static func _sealed(raw: Dictionary) -> bool:
	var schema: Variant = raw.get("schema_version", 0)
	if not raw.has("check") and is_count(schema, 0, 4):
		return true
	return is_count(schema, 0) and raw.get("check") is String and raw["check"] == _seal(int(schema), raw.get("data"))


static func _is_perfect(raw: Variant) -> bool:
	if not raw is Dictionary or not _sealed(raw):
		return false
	var progress: Progress = _decode(raw)
	var mine: Variant = raw["data"].get("mine", {}) if progress != null and raw.get("data") is Dictionary else {}
	# _decode já conferiu a mina e deixa de fora a que não presta.
	return progress != null and mine is Dictionary and progress.mine.is_empty() == mine.is_empty()


static func _mine_broken(raw: Variant) -> bool:
	var mine: Variant = raw["data"].get("mine", {}) if raw is Dictionary and raw.get("data") is Dictionary else {}
	return not (mine is Dictionary and mine.is_empty()) and not _valid_mine(mine, 5 if raw.get("schema_version") == 5 else SCHEMA_VERSION)


static func _valid_mine(mine: Variant, schema: int) -> bool:
	return MineSave.is_valid(mine, WorldGenerator.GOLDEN_END, false) if schema == 5 else MineSave.is_valid(mine)


static func _read(file_path: String) -> Variant:
	if not FileAccess.file_exists(file_path):
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(file_path)) != OK:
		return null
	return json.data


static func _is_future(raw: Dictionary) -> bool:
	var version: Variant = raw.get("schema_version")
	return (version is float or version is int) and version > SCHEMA_VERSION


## Devolve null se qualquer campo estiver ausente, com tipo errado ou fora da faixa.
## Cada formato antigo é lido pelos campos que ele tinha, qualquer que seja o schema atual.
static func _decode(raw: Variant) -> Progress:
	if not raw is Dictionary:
		return null
	var schema: int = 0
	var data: Variant = null
	if is_count(raw.get("version"), 1, 1):
		schema = 1
		data = raw
	elif is_count(raw.get("schema_version"), 2, SCHEMA_VERSION):
		schema = int(raw["schema_version"])
		data = raw.get("data")
	if not data is Dictionary or not is_count(data.get("max_depth"), 0, MAX_VALUE):
		return null
	var progress: Progress = Progress.new()
	progress.max_depth = int(data["max_depth"])
	if schema >= 6 and data.get("journal") is Dictionary:
		progress.journal = data["journal"]
	if schema >= 4:
		if not (_read_counts(data.get("storage"), progress.storage)
				and _read_counts(data.get("upgrades"), progress.upgrades)):
			return null
		if schema >= 5:
			if not (data.get("forges") is Array and data.get("elevator_found") is bool):
				return null
			for raw_job: Variant in data["forges"]:
				var job: Variant = Forge.parse(raw_job)
				if job == null:
					return null
				progress.forges.append(job)
			progress.elevator_found = data["elevator_found"]
			if _valid_mine(data.get("mine"), schema):
				progress.mine = MineSave.expand_legacy(data["mine"]) if schema == 5 else data["mine"]
	else:
		if not (is_count(data.get("bank"), 0, MAX_VALUE) and is_count(data.get("pickaxe_level"), 0, 1)):
			return null
		progress.bank = int(data["bank"])
		progress.pickaxe_level = int(data["pickaxe_level"])
		if schema == 3:
			if not (is_count(data.get("bank_iron"), 0, MAX_VALUE) and data.get("has_boots") is bool):
				return null
			progress.bank_iron = int(data["bank_iron"])
			progress.has_boots = data["has_boots"]
	for upgrade: UpgradeDefinition in UpgradeCatalog.ALL:
		if progress.level(upgrade.id) > upgrade.max_level():
			return null
	# Campo opcional: a 1.4.0-alpha.1 não gravava. Sem ele, a lista é deduzida.
	if data.get("known") is Array:
		for id: Variant in data["known"]:
			if id is String and id != "":
				progress.learn(StringName(id))
	else:
		progress.guess_known()
	return progress


## Copia um mapa id -> quantidade. Ids desconhecidos são mantidos, para nada se perder.
static func _read_counts(source: Variant, into: Dictionary[StringName, int]) -> bool:
	if not source is Dictionary:
		return false
	for key: Variant in source:
		if not (key is String and key != "" and is_count(source[key], 0, MAX_VALUE)):
			return false
		into[StringName(key)] = int(source[key])
	return true


static func is_count(value: Variant, low: int, high: int = MAX_VALUE) -> bool:
	if not (value is float or value is int):
		return false
	return value >= low and value <= high and value == floorf(value)
