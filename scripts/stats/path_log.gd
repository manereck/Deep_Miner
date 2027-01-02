class_name PathLog
extends RefCounted
## Caminho de cada expedição: por onde o jogador passou, cavou e se feriu. Não afeta regras.
## Um JSON por linha, à parte das estatísticas. Só fica no computador do jogador.

const VERSION: int = 2
const MAX_TRIPS: int = 200
const RIDE: int = 10  # salto maior que isto foi o elevador, não caminhada
const NEAR_BASE: int = 8  # passeio até aqui, sem cavar, não é expedição

var trips: Array = []
var _path: String
var _read_only: bool = false
var _trip: Dictionary = {}
var _time: float = 0.0
var _idle: float = 0.0
var _cell: Vector2i
var dirty: bool = false


func _init(path: String, read_only: bool = false) -> void:
	_path = path
	_read_only = read_only
	if _read_only:
		return
	if not FileAccess.file_exists(path):
		return
	var json: JSON = JSON.new()
	for line: String in FileAccess.get_file_as_string(path).split("\n", false):
		# Uma linha estragada não perde as outras.
		if json.parse(line) != OK or not json.data is Dictionary:
			continue
		if SaveService.is_count(json.data.get("v"), VERSION + 1):
			_read_only = true
			return
		if json.data.get("passos") is Array and json.data.get("resumo") is Dictionary:
			trips.append(json.data)
	if trips.size() > MAX_TRIPS:
		trips = trips.slice(-MAX_TRIPS)
		dirty = true
		flush()


func active() -> bool:
	return not _trip.is_empty()


## `context`: dados da mina e das melhorias na saída (seed, versão, terreno...).
func start(context: Dictionary) -> void:
	if _read_only or active():
		return
	_trip = context.duplicate(true)
	_trip.merge({"v": VERSION, "quando": Time.get_datetime_string_from_system(false, true),
		"expedicao": GameStats.new_id(), "sessoes": [context.get("sessao", "")],
		"passos": [], "cavados": [], "eventos": [], "descartes": {}}, true)
	_time = 0.0
	_idle = 0.0


func checkpoint() -> Dictionary:
	if not active():
		return {}
	var state: Dictionary = {"percurso": _trip, "tempo": _time, "parado": _idle}
	# Ao fechar com o histórico cheio, a interrupção provisória ocupa uma vaga.
	if trips.size() == MAX_TRIPS:
		state["oldest"] = trips.front()
	return state


func resume(state: Dictionary, session: String) -> void:
	if state.is_empty() or _read_only:
		return
	if state.has("oldest") and trips.size() == MAX_TRIPS - 1 and trips.front().get("expedicao") != state["oldest"].get("expedicao"):
		trips.push_front(state["oldest"])
		dirty = true
	_trip = state["percurso"]
	_time = state["tempo"]
	_idle = state["parado"]
	var steps: Array = _trip["passos"]
	if not steps.is_empty():
		_cell = Vector2i(steps[-3], steps[-2])
	if not _trip["sessoes"].has(session):
		_trip["sessoes"].append(session)
	event("interrupcao")
	event("retomada")


func discarded(id: StringName, amount: int) -> void:
	if active():
		var totals: Dictionary = _trip["descartes"]
		totals[String(id)] = int(totals.get(String(id), 0)) + amount
		event("descarte." + String(id), amount)


## `passos` é uma lista corrida x, y, décimos de segundo: um trio por célula em que se entra.
func tick(delta: float, cell: Vector2i, idle: bool) -> void:
	if not active():
		return
	if _trip["passos"].is_empty() or cell != _cell:
		_cell = cell
		_trip["passos"].append_array([cell.x, cell.y, _now()])
	_time += delta
	if idle:
		_idle += delta


func dig(cell: Vector2i, block_id: StringName) -> void:
	if active():
		_trip["cavados"].append([cell.x, cell.y, _now(), String(block_id)])


func event(kind: String, value: int = 0) -> void:
	if active():
		_trip["eventos"].append([_cell.x, _cell.y, _now(), kind, value])


func finish(outcome: String, reason: String, weight: int, capacity: int, persist: bool = true) -> Dictionary:
	if not active():
		return {}
	var trip: Dictionary = _trip
	_trip = {}
	var summary: Dictionary = summarize(trip["passos"], trip["base"], trip["superficie"])
	if outcome != "derrota" and weight == 0 and trip["cavados"].is_empty() and trip["descartes"].is_empty() and summary["prof"] == 0 and absi(summary["lateral"]) <= NEAR_BASE:
		return {}
	trip.merge({"fim": outcome, "causa": reason, "carga": weight, "capacidade": capacity, "resumo": summary}, true)
	summary.merge({"duracao": roundi(_time), "decimos": _now(), "parado": roundi(_idle), "cavados": trip["cavados"].size()})
	if outcome == "retorno":
		var index: int = int(summary["fundo"]) * 3 + 2
		summary["volta"] = maxi(0, roundi(_time - float(trip["passos"][index]) / 10.0)) if index < trip["passos"].size() else 0
	else:
		summary.erase("mesma_volta")
	append_trip(trip)
	if persist:
		flush()
	return trip


## O checkpoint prevalece se o processo parou entre a gravação dos arquivos.
func reconcile(summaries: Array, last: Dictionary) -> void:
	if _read_only:
		return
	var ids: Dictionary = {}
	for summary: Dictionary in summaries:
		if summary.has("expedicao"):
			ids[summary["expedicao"]] = true
	var retained: Array = []
	for trip: Dictionary in trips:
		if not trip.has("expedicao") or ids.erase(trip["expedicao"]):
			retained.append(trip)
	if retained.size() != trips.size():
		trips = retained
		dirty = true
	if not last.is_empty() and ids.has(last["expedicao"]):
		append_trip(last)


func append_trip(trip: Dictionary) -> void:
	trips.append(trip)
	if trips.size() > MAX_TRIPS:
		trips.pop_front()
	dirty = true


## Números do caminho. A volta começa no ponto mais fundo, na última vez em que foi alcançado,
## ou no mais distante da base, se não desceu (montanhas).
static func summarize(steps: Array, base_x: int, surface: int) -> Dictionary:
	var visited: Dictionary[Vector2i, bool] = {}
	var outbound: Dictionary[Vector2i, bool] = {}
	var distance: int = 0
	var side: int = 0
	var deepest: int = 0
	var farthest: int = 0
	var last: Vector2i
	for i: int in range(0, steps.size(), 3):
		var cell: Vector2i = Vector2i(steps[i], steps[i + 1])
		if i > 0:
			var step: int = maxi(absi(cell.x - last.x), absi(cell.y - last.y))
			distance += step if step <= RIDE else 0
		if absi(cell.x - base_x) > absi(side):
			side = cell.x - base_x
			farthest = i
		if cell.y >= int(steps[deepest + 1]):
			deepest = i
		visited[cell] = true
		last = cell
	var depth: int = maxi(int(steps[deepest + 1]) - surface + 1, 0) if not steps.is_empty() else 0
	if depth == 0:
		deepest = farthest
	var way_back: int = 0
	var known: int = 0
	for i: int in range(0, steps.size(), 3):
		var cell: Vector2i = Vector2i(steps[i], steps[i + 1])
		if i <= deepest:
			outbound[cell] = true
		else:
			way_back += 1
			known += int(outbound.has(cell))
	var entries: int = steps.size() / 3
	return {"distancia": distance, "celulas": visited.size(), "lateral": side,
		"prof": depth,
		"fundo": deepest / 3,
		"repetido": roundi(100.0 * (entries - visited.size()) / maxi(entries, 1)),
		"mesma_volta": roundi(100.0 * known / maxi(way_back, 1))}


## Linhas para o relatório de texto.
func report() -> String:
	var lines: PackedStringArray = ["\nCAMINHOS (fim; blocos andados; prof.; lateral; % repetido; % da volta pelo mesmo caminho; parado; cavados; seed)"]
	for trip: Dictionary in trips.slice(maxi(trips.size() - 30, 0)):
		var r: Dictionary = trip["resumo"]
		lines.append("%s; %d; %d; %+d; %d%%; %s; %ds; %d; %d" % [trip["fim"], r["distancia"], r["prof"], r["lateral"],
			r["repetido"], ("%d%%" % r["mesma_volta"]) if trip["fim"] == "retorno" else "-", r["parado"], r["cavados"], trip["seed"]])
	return "\n".join(lines)


func reset(archive: bool = true) -> void:
	if _read_only:
		return
	if FileAccess.file_exists(_path):
		if archive and not SaveService.archive_file(_path, _path + ".before-reset"):
			return
		if DirAccess.remove_absolute(_path) != OK:
			return
	trips = []
	_trip = {}


func _now() -> int:
	return roundi(_time * 10.0)


func flush() -> bool:
	if not dirty:
		return true
	if _read_only:
		return false
	var file: FileAccess = FileAccess.open(_path + ".tmp", FileAccess.WRITE)
	if file == null:
		return false
	for trip: Dictionary in trips:
		file.store_line(JSON.stringify(trip))
	file.flush()
	var ok: bool = file.get_error() == OK
	file.close()
	dirty = not ok or DirAccess.rename_absolute(_path + ".tmp", _path) != OK
	return not dirty
