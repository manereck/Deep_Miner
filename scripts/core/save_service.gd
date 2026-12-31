class_name SaveService
extends RefCounted
## Lê e grava o progresso e a mina atual, sempre no mesmo arquivo, com uma única cópia de segurança. Nunca descarta um save inválido sem guardar cópia.

const SCHEMA_VERSION: int = 5
const MAX_VALUE: int = 1_000_000_000

var path: String
var read_only: bool = false  # ligado quando gravar poderia destruir dados
var message: String = ""
var _last_text: String = ""  # o que esta sessão gravou por último, já conferido


func _init(save_path: String = "user://save.json") -> void:
	path = save_path


func load_progress() -> Progress:
	read_only = false
	message = ""
	var has_main: bool = FileAccess.file_exists(path)
	if not has_main and not FileAccess.file_exists(path + ".bak"):
		return Progress.new()
	var raw: Variant = _read(path)
	# Uma versão futura tem prioridade sobre recuperação por backup: não sabemos
	# validar seu selo nem migrar seus dados sem risco de destruir progresso.
	if raw is Dictionary and _is_future(raw):
		read_only = true
		message = "Save de versão mais nova: nada será gravado."
		return Progress.new()
	if raw is Dictionary and not _sealed(raw):
		# Legível, mas não é o que o jogo gravou: vale o backup, se ele estiver perfeito.
		var older: Variant = _read(path + ".bak")
		if _is_perfect(older) and _keep_corrupt():
			message = "Save com problema: backup recuperado."
			return _decode(older)
	var progress: Progress = _decode(raw)
	if progress != null:
		# Formato antigo: guarda o original antes de qualquer gravação.
		var old: int = 1 if raw.has("version") else int(raw["schema_version"])
		if old < SCHEMA_VERSION and not _keep_copy("%s.v%d" % [path, old]):
			read_only = true
		if _mine_broken(raw):
			# Só a mina estragou e não há backup: os itens ficam e a mina é refeita.
			_keep_corrupt()
			message = "A mina salva tinha um problema e foi refeita. Seus itens da base estão a salvo."
		return progress
	if has_main and not _keep_corrupt():
		read_only = true
	var backup: Variant = _read(path + ".bak")
	if backup is Dictionary and _is_future(backup):
		read_only = true
		message = "Backup de versão mais nova: nada será gravado."
		return Progress.new()
	progress = _decode(backup)
	if progress != null:
		message = "Save com problema: backup recuperado."
		return progress
	message = "Save ilegível: cópia preservada, começando do zero."
	return Progress.new()


func save_progress(progress: Progress) -> bool:
	if read_only:
		return false
	var envelope: Dictionary = {
		"schema_version": SCHEMA_VERSION,
		"game_version": ProjectSettings.get_setting("application/config/version", ""),
		"generator_version": WorldGenerator.VERSION,
		"created_at": Time.get_datetime_string_from_system(true),
		"data": {"storage": progress.storage, "upgrades": progress.upgrades, "max_depth": progress.max_depth,
			"forges": progress.forges, "elevator_found": progress.elevator_found, "known": progress.known.keys(), "mine": progress.mine},
	}
	envelope["check"] = _seal(SCHEMA_VERSION, JSON.parse_string(JSON.stringify(envelope["data"])))
	var temp: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	var text: String = JSON.stringify(envelope)
	file.store_string(text)
	file.close()
	var written: Variant = _read(temp)
	if not _is_perfect(written):
		return false
	# Só um save perfeito vira backup: um estragado nunca apaga a última cópia boa.
	if (_last_text != "" and FileAccess.get_file_as_string(path) == _last_text) or _is_perfect(_read(path)):
		DirAccess.copy_absolute(path, path + ".bak")
	_last_text = text
	return DirAccess.rename_absolute(temp, path) == OK


## Zera a pedido do jogador, guardando uma cópia do save anterior.
func reset() -> Progress:
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, path + ".before-reset")
	for suffix: String in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(path + suffix)
	read_only = false
	var fresh: Progress = Progress.new()
	save_progress(fresh)
	return fresh


# Uma cópia só, sempre no mesmo arquivo: nada se acumula.
func _keep_corrupt() -> bool:
	return DirAccess.copy_absolute(path, path + ".corrupt") == OK


func _keep_copy(to: String) -> bool:
	return FileAccess.file_exists(to) or DirAccess.copy_absolute(path, to) == OK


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
	return not (mine is Dictionary and mine.is_empty()) and not MineSave.is_valid(mine)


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
			if MineSave.is_valid(data.get("mine")):
				progress.mine = data["mine"]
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
