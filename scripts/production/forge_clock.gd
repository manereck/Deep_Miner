class_name ForgeClock
extends Node
## Faz as forjas andarem com o jogo aberto, também nas telas que pausam a mina.

signal finished(items: Dictionary[StringName, int])

var progress: Progress


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	var done: Dictionary[StringName, int] = Forge.tick(progress, delta * (DevMode.FORGE_SPEED if DevMode.has(&"forge") else 1.0))
	if not done.is_empty():
		finished.emit(done)
