class_name DevMode
extends RefCounted
## Modo desenvolvedor: poderes para testar o jogo. Roda em uma cópia do save, então o jogo normal nunca é tocado.
## Desligado ao abrir o jogo; os poderes só valem com ele ligado.

const POWERS: Array[Array] = [
	[&"fly", "Voar e atravessar (V)"], [&"safe", "Não tomar dano"], [&"light", "Ver o mapa todo"],
	[&"dig", "Minerar na hora"], [&"bag", "Mochila sem limite"], [&"forge", "Forja na hora"],
]
const FORGE_SPEED: float = 1000.0
const DIG_DAMAGE: float = 100000.0
const NO_LIMIT: int = 1_000_000

static var active: bool = false
static var next_seed: int = 0  # mina pedida pelo painel; 0 = nenhuma
static var _on: Dictionary[StringName, bool] = {}


static func has(power: StringName) -> bool:
	return active and _on.get(power, false)


static func flip(power: StringName) -> void:
	_on[power] = not _on.get(power, false)


static func path_for(save_path: String) -> String:
	return save_path.get_basename() + "_dev.json"


## Começa sempre de uma cópia nova do jogo normal. Só apaga os arquivos do próprio modo.
static func start(progress: Progress, save_path: String) -> bool:
	var base: String = path_for(save_path)
	for file: String in [base, base + ".bak", base.get_basename() + "_stats.json", base.get_basename() + "_caminhos.jsonl"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	# A cópia recebe os equipamentos e a mina, mas inicia registros próprios.
	var journal: Dictionary = progress.journal
	progress.journal = {}
	var copied: bool = SaveService.new(base).save_progress(progress)
	progress.journal = journal
	if not copied:
		return false
	_on = {&"safe": true}
	next_seed = 0
	active = true
	return true


static func stop() -> void:
	active = false
	next_seed = 0
