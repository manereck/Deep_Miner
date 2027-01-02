extends SceneTree
## Rode duas vezes com -- --session-start e depois -- --session-resume
## para validar a troca de processo. Sem argumentos testa a recarga local.

const PATH: String = "user://session_ids_test.json"


func _init() -> void:
	_run()


func _open() -> Node:
	var mine: Node = (load("res://scenes/main/mine.tscn") as PackedScene).instantiate()
	mine.set("save_path", PATH)
	mine.set("show_help", false)
	root.add_child(mine)
	return mine


func _run() -> void:
	await process_frame
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var restarted: bool = args.has("--session-resume")
	if not restarted:
		_clean()
		var first: Node = _open()
		var player: CharacterBody2D = first.get_node("Player")
		player.position.x += 11 * 16
		await physics_frame
		await physics_frame
		var paths: PathLog = first.get("paths")
		if not paths.active() or not first.call("_prepare_exit"):
			printerr("FALHOU: não iniciou uma expedição")
			quit(1)
			return
		first.free()
		await process_frame
		await process_frame
		if args.has("--session-start"):
			print("Checkpoint criado no processo ", OS.get_process_id())
			quit()
			return
	var saved: Progress = SaveService.new(PATH).load_progress()
	if saved.journal.get("active", {}).is_empty():
		printerr("FALHOU: falta checkpoint da primeira execução")
		quit(1)
		return
	var before: Dictionary = saved.journal["active"]["percurso"]
	var mine: Node = _open()
	var stats: GameStats = mine.get("stats")
	var paths: PathLog = mine.get("paths")
	var current: String = stats.context["sessao"]
	var ok: bool = (current != before["sessao"]) == restarted
	for key: String in ["campanha", "ciclo", "mina", "modo", "seed"]:
		ok = ok and stats.context[key] == before[key]
	var miner: CharacterBody2D = mine.get_node("Player")
	miner.restore(mine.get("SPAWN"), miner.position.y, 0.0)
	for i: int in 20:
		await physics_frame
	ok = ok and paths.trips.size() == 1 and stats.trips.size() == 1 and stats.count("retomadas") == 1
	for trip: Dictionary in paths.trips + stats.trips:
		ok = ok and trip["expedicao"] == before["expedicao"] and trip["fim"] == "retorno"
		ok = ok and trip["sessoes"].size() == (2 if restarted else 1)
		ok = ok and trip["sessoes"].front() == before["sessao"] and trip["sessoes"].back() == current
	print("Sessões no processo %d: %s -> %s, %s" % [OS.get_process_id(), before["sessao"], current, "ok" if ok else "FALHOU"])
	mine.free()
	await process_frame
	await process_frame
	_clean()
	quit(0 if ok else 1)


func _clean() -> void:
	for name: String in DirAccess.get_files_at(ProjectSettings.globalize_path("user://")):
		if name.begins_with("session_ids_test"):
			DirAccess.remove_absolute("user://" + name)
