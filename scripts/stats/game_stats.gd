class_name GameStats
extends RefCounted
## Estatísticas de jogo, salvas à parte do progresso. Não afetam regras.

const VERSION: int = 2
const MAX_TRIPS: int = PathLog.MAX_TRIPS

var play_time: float = 0.0  # segundos jogando (pausas não contam)
var partial: bool = false  # começou com progresso que já existia
var counters: Dictionary = {}  # ex.: "blocos.dirt" -> 12
var upgrades: Array = []  # {id, nivel, tempo, mortes, expedicoes}
var trips: Array = []  # expedições: da saída ao retorno ou derrota
var context: Dictionary = {}
var read_only: bool = false
static var _session: String = ""


static func new_id() -> String:
	return Crypto.new().generate_random_bytes(16).hex_encode()


func open_mine(restored: bool, seed_value: int, dev: bool) -> void:
	if _session.is_empty():
		_session = new_id()
	var campaign: String = context.get("campanha", new_id())
	context = {"campanha": campaign, "ciclo": context.get("ciclo", campaign + "-1"),
		"mina": context.get("mina", new_id()) if restored else new_id(),
		"sessao": _session, "modo": "dev" if dev else "normal", "seed": seed_value,
		"versao": ProjectSettings.get_setting("application/config/version"),
		"gerador": WorldGenerator.VERSION, "largura": WorldGenerator.WIDTH,
		"altura": WorldGenerator.HEIGHT, "superficie": WorldGenerator.SURFACE}
	add("minas_carregadas" if restored else "minas_geradas")


func add(key: String, amount: float = 1.0) -> void:
	counters[key] = float(counters.get(key, 0.0)) + amount


func count(key: String) -> int:
	return int(counters.get(key, 0))


func total(prefix: String) -> int:
	var sum: int = 0
	for key: String in counters:
		if key.begins_with(prefix):
			sum += count(key)
	return sum


func tick(delta: float, region: String) -> void:
	play_time += delta
	add("tempo_em." + region, delta)


## O caminho decide se a saída conta e fornece os tempos e a profundidade.
func record(trip: Dictionary) -> void:
	if trip.is_empty() or trips.any(func(item: Dictionary) -> bool: return item.get("expedicao") == trip["expedicao"]):
		return
	var summary: Dictionary = trip["resumo"].duplicate()
	for key: String in context:
		summary[key] = trip.get(key, context[key])
	for key: String in ["expedicao", "fim", "causa", "carga", "capacidade", "quando", "sessoes", "descartes", "instrumentos"]:
		summary[key] = trip.get(key)
	trips.append(summary)
	if trips.size() > MAX_TRIPS:
		trips.pop_front()
	add("expedicoes." + trip["fim"])


func bought(id: StringName, new_level: int) -> void:
	var entry: Dictionary = context.duplicate()
	entry.merge({"id": String(id), "nivel": new_level, "tempo": roundi(play_time),
		"mortes": total("mortes."), "expedicoes": total("expedicoes.")})
	upgrades.append(entry)
	if id == &"instruments":
		add("instrumentos." + str(new_level))


func report(game_version: String) -> String:
	var lines: PackedStringArray = ["DEEP MINER %s | estatísticas v%d" % [game_version, VERSION],
		"Tempo jogado: %s%s" % [_clock(play_time), " (registro parcial: já havia progresso)" if partial else ""]]
	var frames: int = count("fps.amostras")
	if frames > 0:
		lines.append("FPS médio %d, mínimo amostrado %d" % [count("fps.soma") / frames, count("fps.minimo")])
	lines.append("\nMELHORIAS (tempo de jogo, mortes e expedições até a compra)")
	for entry: Dictionary in upgrades:
		lines.append("%s nv%d: %s, %d mortes, %d expedições" % [entry["id"], entry["nivel"], _clock(entry["tempo"]), entry["mortes"], entry["expedicoes"]])
	lines.append("\nCONTADORES")
	var keys: Array = counters.keys()
	keys.sort()
	for key: String in keys:
		if not key.begins_with("fps."):
			lines.append("%s = %d" % [key, count(key)])
	lines.append("Expedições no histórico: %d de %d" % [trips.size(), total("expedicoes.")])
	if not trips.is_empty() and trips.front().has("quando"):
		lines.append("Período: %s a %s" % [trips.front()["quando"], trips.back()["quando"]])
	lines.append("\nÚLTIMAS EXPEDIÇÕES (fim; duração; prof.; tempo de volta; carga)")
	for trip: Dictionary in trips.slice(maxi(trips.size() - 30, 0)):
		lines.append("%s; %ds; %d; %s; %d/%d" % [trip["fim"], trip["duracao"], trip["prof"], ("%ds" % trip["volta"]) if trip["fim"] == "retorno" else "-", trip["carga"], trip["capacidade"]])
	return "\n".join(lines)


func snapshot() -> Dictionary:
	return {"version": VERSION, "context": context, "play_time": play_time, "partial": partial,
		"counters": counters, "upgrades": upgrades, "trips": trips}


func save(path: String) -> bool:
	if read_only:
		return false
	var file: FileAccess = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return false
	var text: String = JSON.stringify(snapshot())
	file.store_string(text)
	file.close()
	return FileAccess.get_file_as_string(path + ".tmp") == text and DirAccess.rename_absolute(path + ".tmp", path) == OK


## Arquivo ilegível é guardado à parte e o registro recomeça.
static func load_from(path: String) -> GameStats:
	var stats: GameStats = GameStats.new()
	if not FileAccess.file_exists(path):
		return stats
	var json: JSON = JSON.new()
	var data: Variant = json.data if json.parse(FileAccess.get_file_as_string(path)) == OK else null
	if data is Dictionary and SaveService.is_count(data.get("version"), VERSION + 1):
		stats.read_only = true
		return stats
	if not (data is Dictionary and data.get("counters") is Dictionary and data.get("upgrades") is Array
			and data.get("trips") is Array):
		DirAccess.copy_absolute(path, path + ".corrompido")
		return stats
	stats.restore(data)
	return stats


func restore(data: Dictionary) -> void:
	if data.get("context") is Dictionary:
		context = data["context"]
	play_time = float(data.get("play_time", 0.0))
	partial = bool(data.get("partial", false))
	counters = data["counters"]
	upgrades = data["upgrades"]
	trips = data["trips"].slice(-MAX_TRIPS)


static func _clock(seconds: float) -> String:
	var s: int = int(seconds)
	return "%d:%02d:%02d" % [s / 3600, s / 60 % 60, s % 60]
