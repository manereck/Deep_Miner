extends SceneTree
## godot --headless --script res://tests/unit/test_stats.gd

const PATH: String = "user://test_stats.json"
var _failures: int = 0


func _init() -> void:
	var stats: GameStats = GameStats.new()
	stats.open_mine(false, 7, false)
	var first: Dictionary = stats.context
	stats.open_mine(true, 7, false)
	_check(first["mina"] == stats.context["mina"] and stats.count("minas_geradas") == 1 and stats.count("minas_carregadas") == 1, "mesma mina")
	var paths: PathLog = PathLog.new("user://stats_unit_paths.jsonl")
	var context: Dictionary = stats.context.duplicate()
	context["base"] = 10
	stats.tick(1.0, "base")
	paths.start(context)
	paths.tick(5.0, Vector2i(10, 8), false)
	paths.tick(0.0, Vector2i(10, 17), false)
	paths.tick(3.0, Vector2i(10, 7), false)
	stats.tick(8.0, "mina")
	var trip: Dictionary = paths.finish("retorno", "", 40, 100, false)
	stats.record(trip)
	stats.record(trip)
	_check(stats.trips.size() == 1 and stats.trips[0]["prof"] == 10 and stats.trips[0]["volta"] == 3, "expedição")
	paths.start(context)
	paths.tick(1.0, Vector2i(11, 7), false)
	stats.record(paths.finish("retorno", "", 0, 100, false))
	_check(stats.trips.size() == 1, "passeio não conta")
	paths.start(context)
	paths.tick(1.0, Vector2i(13, 7), false)
	_check(paths.finish("retorno", "", 12, 100, false)["carga"] == 12, "montanha com carga conta")
	stats.add("mortes.Queda fatal")
	stats.bought(&"boots", 1)
	_check(stats.upgrades[0]["tempo"] == 9 and stats.upgrades[0]["mortes"] == 1, "melhoria")
	stats.save(PATH)
	var loaded: GameStats = GameStats.load_from(PATH)
	_check(loaded.play_time == 9.0 and loaded.total("mortes.") == 1 and loaded.trips.size() == 1, "relê")
	_check(loaded.report("x").contains("boots nv1: 0:00:09, 1 mortes"), "relatório")
	var history: GameStats = GameStats.new()
	history.open_mine(false, 7, true)
	history.bought(&"instruments", 2)
	_check(history.count("instrumentos.2") == 1 and history.upgrades[0]["modo"] == "dev", "compra no modo correto")
	var log: PathLog = PathLog.new("user://stats_retention.jsonl")
	log.reset(false)
	for i: int in GameStats.MAX_TRIPS + 1:
		log.start(context)
		log.tick(0.5, Vector2i(11, 7), false)
		log.discarded(&"iron", 2)
		history.record(log.finish("retorno", "", 0, 100, false))
	_check(log.flush() and log.trips.size() == 200 and history.trips.size() == 200 and history.total("expedicoes.") == 201, "retenção sem perder totais")
	_check(history.trips.back()["descartes"]["iron"] == 2 and history.trips.front()["expedicao"] == log.trips.front()["expedicao"], "descartes e IDs coerentes")
	log.start(context)
	log.tick(0.1, Vector2i(10, 15), false)
	var checkpoint: Dictionary = log.checkpoint().duplicate(true)
	log.finish("interrompida", "Teste", 0, 100)
	var reopened: PathLog = PathLog.new("user://stats_retention.jsonl")
	reopened.reconcile(history.trips, log.trips[-2])
	reopened.resume(checkpoint, "nova")
	_check(reopened.trips.size() == 200 and reopened.trips.front()["expedicao"] == history.trips.front()["expedicao"], "retomada com histórico cheio")
	reopened.reset(false)
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string("{ruim")
	file.close()
	_check(GameStats.load_from(PATH).play_time == 0.0 and FileAccess.file_exists(PATH + ".corrompido"), "corrompido")
	DirAccess.remove_absolute(PATH)
	DirAccess.remove_absolute(PATH + ".corrompido")
	print("stats: %d falha(s)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, name: String) -> void:
	if not ok:
		_failures += 1
		printerr("FALHOU: " + name)
