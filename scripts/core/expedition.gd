extends Node2D
## Cena principal: monta a mina gerada, a mineração e o HUD.

const TILE: int = 16
const SPAWN: Vector2 = Vector2(WorldGenerator.WIDTH * TILE / 2.0, WorldGenerator.SURFACE * TILE - 11)

@export var seed_value: int = 0  # 0 = sorteia uma seed
@export var save_path: String = "user://save.json"

@export var show_help: bool = true

const MAX_HEALTH: int = 100
const EXPLOSION: Texture2D = preload("res://assets/sprites/effects/explosion.png")
const PLATFORM: Texture2D = preload("res://assets/sprites/world/platform.png")
const PLATFORM_LEFT: int = 10  # tábuas para cada lado do centro da base: à esquerda ficam as forjas, à direita o elevador
const PLATFORM_RIGHT: int = 10
const SKY_TOP: int = WorldGenerator.SURFACE - WorldGenerator.SKY_ROWS  # linha do limite de cima
const MIN_WINDOW: Vector2i = Vector2i(640, 360)
const KEY_ICON: Texture2D = preload("res://assets/sprites/icons/key.png")
const AUTOSAVE: float = 20.0  # segundos
const FIRE_HEAL: float = 5.0  # vida por segundo
const COMPASS_TIME: float = 60.0
const HARD_LANDING: float = 180.0  # abaixo disso o pouso é silencioso
static var _help_shown: bool = false
static var _carry_over: Array[StringName] = []  # cristais escolhidos que seguem para a mina nova

var health: int = MAX_HEALTH
var progress: Progress
var inventory: Inventory = Inventory.new()
var _mining: MiningController = MiningController.new()
var _hud: Hud = Hud.new()
var _saves: SaveService
var _world: WorldView = WorldView.new()
var _fog: FogOfWar = FogOfWar.new()
var _buffs: CrystalBuffs = CrystalBuffs.new()
var _explosives: Explosives = Explosives.new()
var stats: GameStats
var paths: PathLog
var _last_trip: Dictionary = {}
var _clean_legacy: bool = false
var _fps_timer: float = -3.0  # ignora o carregamento
var _refused_at: int = -10000
var _panel: InventoryPanel = InventoryPanel.new()
var _audio: GameAudio = GameAudio.new()
var _settings: GameSettings
var _save_timer: float = 0.0
var _save_failed: bool = false
var _saved_on_close: bool = false
var _packed: Dictionary = {}  # cache de MineSave.pack
var _abandoned: bool = false  # a mina atual não deve voltar no próximo jogo
var _structures: StructureView = StructureView.new()
var _elevator: ElevatorView = ElevatorView.new()
var _forges: ForgeView = ForgeView.new()
var _compass: CompassArrow = CompassArrow.new()
var _compass_time: float = 0.0
var _healing: float = 0.0
var _forge: ForgeClock = ForgeClock.new()
var _dev: DevPanel = DevPanel.new()
var _inside_base: bool = true  # começo, mina nova e renascimento já são dentro

@onready var _player: CharacterBody2D = $Player
@onready var _sprite: PlayerSprite = $Player/Body


func _ready() -> void:
	var settings_path: String = save_path.get_basename() + "_settings.cfg"  # as mesmas nos dois modos
	if DevMode.active:
		save_path = DevMode.path_for(save_path)
		if DevMode.next_seed > 0:
			seed_value = DevMode.next_seed
			DevMode.next_seed = 0
	_saves = SaveService.new(save_path)
	progress = _saves.load_progress()
	_clean_legacy = save_path == "user://save.json" and not DevMode.active and OS.get_name() == "Windows" \
		and ProjectSettings.get_setting("application/config/custom_user_dir_name") == "Deep Miner - 1.5 Teste" \
		and not progress.journal.get("legacy_done", false)
	# Uma seed escolhida à mão sempre cria a mina; sem ela, continua a que estava salva.
	var saved: Dictionary = progress.mine if seed_value == 0 else {}
	if not saved.is_empty():
		seed_value = int(saved["seed"])
	elif seed_value == 0:
		seed_value = randi_range(1, 999999)
	print("seed=%d gerador=v%d" % [seed_value, WorldGenerator.VERSION])
	var rows: PackedInt32Array = WorldGenerator.surface_rows(seed_value)
	var backdrop: Backdrop = Backdrop.new()
	add_child(backdrop)
	backdrop.setup(rows, WorldGenerator.crystal_area(seed_value), WorldGenerator.complex_area(seed_value), SPAWN.x)
	var world: WorldView = _world
	world.name = "World"
	world.chunked = true
	world.loot_seed = seed_value
	add_child(world)
	var definitions: Dictionary[StringName, BlockDefinition] = {}
	var structures: Array[Dictionary] = []
	var cells: Dictionary[Vector2i, StringName] = {}
	if saved.is_empty():
		cells = WorldGenerator.generate(seed_value, structures)
	else:
		cells = MineSave.unpack(saved)
		structures = MineSave.structures(saved)
	for cell: Vector2i in cells:
		var id: StringName = cells[cell]
		if not definitions.has(id):
			definitions[id] = load("res://resources/blocks/%s.tres" % id)
		world.add_block(definitions[id], cell)
	for x: int in rows.size():
		if cells.has(Vector2i(x, rows[x])) and not _on_platform(x * TILE + TILE / 2.0):
			world.grass[Vector2i(x, rows[x])] = true
	_add_bounds()
	_add_base_platform()

	_settings = GameSettings.new(settings_path)
	add_child(_audio)
	_audio.setup(_settings)
	get_window().min_size = MIN_WINDOW
	get_viewport().size_changed.connect(_apply_view)
	_apply_view()
	stats = GameStats.new() if _saves.read_only else GameStats.load_from(_stats_path())
	paths = PathLog.new(_paths_path(), _saves.read_only)
	if progress.known_guessed:
		for key: String in stats.counters:
			if key.begins_with("coletado.") or key.begins_with("cristais_usados."):
				progress.learn(StringName(key.get_slice(".", 1)))
	if stats.play_time == 0.0 and not progress.upgrades.is_empty():
		stats.partial = true
	_open_journal(not saved.is_empty())
	_player.position = SPAWN
	if not saved.is_empty():
		_player.restore(Vector2(saved["player"][0], saved["player"][1]), saved["from"], saved["speed"])
		health = int(saved["health"])
		_compass_time = float(saved["compass"])
	_inside_base = _at_base() and not paths.active()
	add_child(_structures)
	_structures.setup(structures)
	_structures.settle(world.grid, false)
	add_child(_elevator)
	_elevator.setup(SPAWN, progress.level(&"elevator") > 0)
	add_child(_forges)
	_forges.setup(SPAWN, progress)
	_player.add_child(_compass)
	_forge.progress = progress
	_forge.finished.connect(_on_forged)
	add_child(_forge)
	_world.focus(_view_center())
	var camera: Camera2D = _player.get_node("Camera")
	_player.z_index = 6
	camera.limit_top = SKY_TOP * TILE
	camera.limit_right = WorldGenerator.WIDTH * TILE
	camera.limit_bottom = WorldGenerator.HEIGHT * TILE

	_mining.tool_level = progress.pickaxe_level
	_sprite.tool_level = progress.pickaxe_level
	_mining.tool_rejected.connect(func(level: int) -> void:
		_hud.notify("Precisa da %s." % UpgradeCatalog.find(&"copper_pickaxe").name_at(level).to_lower()))
	_mining.unbreakable_struck.connect(_on_unbreakable)
	_mining.world = world
	_mining.player = _player
	_mining.inventory = inventory
	inventory.capacity = progress.capacity()
	inventory.slots = maxi(int(progress.stat(&"gloves")), 1)
	_mining.cargo_refused.connect(func() -> void: _hud.notify("Mochila cheia: não cabe. Volte à base."))
	_mining.damage_per_second = progress.damage_per_second()
	inventory.held = _carry_over
	_carry_over = []
	if not saved.is_empty():
		for item_id: String in saved["bag"]:
			inventory.restore(StringName(item_id), int(saved["bag"][item_id]))
		inventory.held.assign(saved["held"])
		for crystal: String in saved["buffs"]:
			_buffs.restore(StringName(crystal), float(saved["buffs"][crystal]))
	_mining.crystal_collected.connect(_on_crystal_collected)
	_mining.item_collected.connect(func(id: StringName, amount: int) -> void:
		_hud.notify("+%d de %s" % [amount, ItemCatalog.label(id)]))
	_mining.dynamite_struck.connect(_light_fuse)
	_mining.block_mined.connect(func(id: StringName, cell: Vector2i) -> void:
		stats.add("blocos." + id)
		paths.dig(cell, id)
		if id == &"key_stone":
			_take_key())
	_mining.item_collected.connect(func(id: StringName, amount: int) -> void:
		stats.add("coletado." + id, amount)
		if _learn(id):
			_hud.notify("%s: novidades na base!" % ItemCatalog.find(id).display_name))
	_mining.cargo_refused.connect(_count_refusal)
	add_child(_mining)
	_connect_sounds()
	_player.landed.connect(_on_landed)
	var highlight: TargetHighlight = TargetHighlight.new()
	highlight.world = world
	highlight.player = _player
	highlight.mining = _mining
	highlight.fog = _fog
	highlight.z_index = 10
	add_child(highlight)
	add_child(_fog)
	_fog.setup(Vector2i(WorldGenerator.WIDTH, WorldGenerator.HEIGHT), rows)
	_fog.reduced = _settings.reduced_darkness
	_fog.radius = progress.stat(&"lantern")
	_fog.depth = mini(progress.level(&"lantern"), 1)
	_mining.block_destroyed.connect(_fog.invalidate)
	_fog.lamps = _structures.lamps() + _elevator.lamps()
	if not saved.is_empty():
		_fog.restore(MineSave.stretch(saved["seen"]))
	_fog.follow(world.grid, _player.position)
	add_child(_hud)
	_hud.setup(inventory, _settings)
	_hud.reset_confirmed.connect(_on_reset_confirmed)
	_hud.exit_requested.connect(_on_exit_requested)
	add_child(_panel)
	_panel.setup(progress, inventory)
	_panel.purchased.connect(_on_purchased)
	_panel.crafted.connect(_on_crafted)
	_panel.forging_started.connect(_on_forging_started)
	_panel.forge_changed.connect(_save)
	_panel.crystal_requested.connect(_take_crystal)
	_panel.discard_requested.connect(_on_discard_requested)
	add_child(_dev)
	_dev.setup(progress)
	_dev.mode_requested.connect(_set_dev)
	_dev.power_flipped.connect(_flip_power)
	_dev.level_requested.connect(_dev_level)
	_dev.item_requested.connect(_dev_item)
	_dev.place_requested.connect(_dev_go)
	_dev.mine_requested.connect(_dev_mine)
	_apply_powers()
	_hud.export_requested.connect(_export_stats)
	_hud.paths_requested.connect(_open_paths)
	if _saves.message != "":
		_hud.notify(_saves.message)
	if show_help and not _help_shown:
		_help_shown = true
		_hud.toggle_help()


# Entrar é pisar na base vindo de fora. Roda depois do dano de queda do quadro anterior.
func _physics_process(delta: float) -> void:
	_buffs.tick(delta)  # pausa junto com o jogo
	_tick_explosives(delta)
	_tick_structures(delta)
	stats.tick(delta, _region())
	if not paths.active() and not _at_base():
		paths.start(_path_context())
	paths.tick(delta, _player_cell(), _player.velocity.length_squared() < 1.0 and not Input.is_action_pressed("mine"))
	_fps_timer += delta
	if _fps_timer >= 1.0:
		_fps_timer = 0.0
		_sample_fps()
	_player.speed_factor = _buffs.speed()
	_player.jump_factor = _buffs.jump()
	_mining.damage_per_second = DevMode.DIG_DAMAGE if DevMode.has(&"dig") else progress.damage_per_second() * _buffs.mining()
	_world.focus(_view_center())  # antes de o jogador se mover
	_fog.follow(_world.grid, _player.position)
	if not _at_base():
		_inside_base = false
	elif not _inside_base and _player.is_on_floor():
		_inside_base = true
		return_to_base()


func _process(_delta: float) -> void:
	var depth: int = _depth()
	progress.max_depth = maxi(progress.max_depth, depth)
	# Fechar o jogo já salva; isto é para quedas de energia e travamentos.
	_save_timer += _delta
	if _save_timer >= AUTOSAVE and _player.is_on_floor():
		_save()
	_audio.set_ambient(_ambient())
	var debug: String = "FPS %d\nchunks %d\nseed %d" % [Engine.get_frames_per_second(), _world.loaded_chunks(), seed_value]
	if progress.level(&"instruments") > 0:
		debug += "\nprof. %d" % depth
	_hud.refresh(health, progress, _hint(), _buffs.active(), debug, _status_extras())
	_hud.show_instruments(_instrument_readings())


# Centro da câmera, que para nas bordas do mapa.
func _view_center() -> Vector2:
	var half: Vector2 = _world.view / 2.0
	var size: Vector2 = Vector2(WorldGenerator.WIDTH, WorldGenerator.HEIGHT) * TILE
	return _player.position.clamp(half + Vector2(0, SKY_TOP * TILE), size - half)


# A janela pode ser fechada antes de o próximo autosave acontecer.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		_saved_on_close = _save()


# Sair ou trocar de mina salva o recorde.
func _exit_tree() -> void:
	if not _saved_on_close and not _save():
		return
	# O checkpoint continua aberto. A interrupção é provisória até a retomada.
	if paths.active():
		paths.event("interrupcao")
		_finish_trip("interrompida", "Jogo fechado")
		_save_stats()


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_F:
		use_crystal()
		return
	if key.physical_keycode == KEY_L:
		_settings.set_reduced_darkness(not _settings.reduced_darkness)
		_fog.reduced = _settings.reduced_darkness
		_hud.notify("Escurecimento reduzido" if _fog.reduced else "Escurecimento normal")
	elif key.physical_keycode == KEY_F3:
		_hud.toggle_debug()
	elif key.physical_keycode == KEY_F4:
		_dev.open(_dev_places())
	elif key.physical_keycode == KEY_V and DevMode.active:
		_flip_power(&"fly")
	elif key.physical_keycode == KEY_B:
		use_compass()
	elif key.physical_keycode == KEY_E and _interact():
		return
	elif key.physical_keycode == KEY_E:
		_audio.play(&"menu")
		_panel.open(_at_base(), _panel_info())
	elif not _at_base():
		return
	elif key.physical_keycode == KEY_N:
		_carry_over = inventory.held
		inventory.held = []
		return_to_base()
		_abandoned = true
		get_tree().reload_current_scene()


func _on_discard_requested(id: StringName, amount: int) -> void:
	if not _panel.visible or not inventory.discard(id, amount):
		return
	stats.add("descartado." + String(id), amount)
	paths.discarded(id, amount)
	_hud.notify("-%d de %s (descartado)" % [amount, ItemCatalog.label(id)])
	_save()


func _on_purchased(upgrade: UpgradeDefinition) -> void:
	_audio.play(&"buy")
	stats.bought(upgrade.id, progress.level(upgrade.id))
	_apply_upgrades()
	_hud.notify("%s: %s!" % [upgrade.display_name, "consertado" if upgrade.id == &"elevator" else "comprado"])
	_save()


func _apply_upgrades() -> void:
	_mining.damage_per_second = progress.damage_per_second()
	_mining.tool_level = progress.pickaxe_level
	_sprite.tool_level = progress.pickaxe_level
	inventory.capacity = DevMode.NO_LIMIT if DevMode.has(&"bag") else progress.capacity()
	inventory.slots = maxi(int(progress.stat(&"gloves")), 1)
	_elevator.refresh(progress.level(&"elevator") > 0)
	_fog.lamps = _structures.lamps() + _elevator.lamps()
	_fog.radius = progress.stat(&"lantern")
	_fog.depth = mini(progress.level(&"lantern"), 1)
	_fog.invalidate()
	_apply_view()


func reset_progress() -> bool:
	if _saves.read_only:
		_hud.notify(_saves.message)
		return false
	for source: String in [_stats_path(), _paths_path()]:
		if FileAccess.file_exists(source) and not SaveService.archive_file(source, source + ".before-reset"):
			_hud.notify("Não foi possível guardar os registros. Progresso mantido.")
			return false
	var fresh: Progress = _saves.reset()
	if fresh == null:
		_hud.notify(_saves.message if _saves.message != "" else "Não foi possível guardar o save. Progresso mantido.")
		return false
	progress = fresh
	stats = GameStats.new()
	paths.reset(false)
	_last_trip = {}
	_save_stats()
	inventory = Inventory.new()
	_abandoned = true
	return true


func _prepare_exit() -> bool:
	if not _save():
		_hud.show_exit_failed()
		return false
	_saved_on_close = true
	return true


func _on_exit_requested() -> void:
	if _prepare_exit():
		get_tree().quit()


func _on_reset_confirmed() -> void:
	if reset_progress():
		get_tree().paused = false
		get_tree().reload_current_scene()
	else:
		_hud.toggle_help()


func _stats_path() -> String:
	return save_path.get_basename() + "_stats.json"


func _paths_path() -> String:
	return save_path.get_basename() + "_caminhos.jsonl"


func _player_cell() -> Vector2i:
	return Vector2i((_player.position / TILE).floor())


# Retrato da mina na saída: o terreno (1 bit por célula) já inclui os túneis das saídas anteriores.
func _path_context() -> Dictionary:
	var solid: PackedByteArray = PackedByteArray()
	solid.resize(WorldGenerator.WIDTH * WorldGenerator.HEIGHT / 8)
	for y: int in WorldGenerator.HEIGHT:
		for x: int in WorldGenerator.WIDTH:
			if _world.grid.get_block(Vector2i(x, y)) != null:
				var bit: int = y * WorldGenerator.WIDTH + x
				solid[bit / 8] |= 1 << (bit % 8)
	var levels: Dictionary = {}
	for id: StringName in progress.upgrades:
		levels[String(id)] = progress.upgrades[id]
	var areas: Dictionary = {}
	for entry: Array in [["cavernas", WorldGenerator.crystal_area(seed_value)], ["complexo", WorldGenerator.complex_area(seed_value)],
			["golden", Rect2i(0, WorldGenerator.GOLDEN_START, WorldGenerator.WIDTH, WorldGenerator.GOLDEN_END - WorldGenerator.GOLDEN_START)],
			["volcanic", Rect2i(0, WorldGenerator.GOLDEN_END, WorldGenerator.WIDTH, WorldGenerator.VOLCANIC_END - WorldGenerator.GOLDEN_END)],
			["forgotten", Rect2i(0, WorldGenerator.VOLCANIC_END, WorldGenerator.WIDTH, WorldGenerator.HEIGHT - WorldGenerator.VOLCANIC_END)]]:
		var area: Rect2i = entry[1]
		areas[entry[0]] = [area.position.x, area.position.y, area.size.x, area.size.y]
	var context: Dictionary = stats.context.duplicate()
	context.merge({"base": int(SPAWN.x) / TILE, "terreno": Marshalls.raw_to_base64(solid),
		"areas": areas, "melhorias": levels, "instrumentos": progress.level(&"instruments")})
	return context


func _open_paths() -> void:
	var path: String = "user://caminhos.html"
	var written: bool = ReportPage.write(path, paths.trips, stats, progress)
	_hud.show_paths(ProjectSettings.globalize_path(path), written)
	if written and DisplayServer.get_name() != "headless":
		OS.shell_open(ProjectSettings.globalize_path(path))


# Pela célula do corpo: os pés ficam uma fração acima do chão e contariam um bloco a menos.
func _depth() -> int:
	return maxi(_player_cell().y - WorldGenerator.SURFACE + 1, 0)


func _region() -> String:
	var cell: Vector2i = Vector2i((_player.position / TILE).floor())
	if _at_base():
		return "base"
	if WorldGenerator.crystal_area(seed_value).has_point(cell):
		return "cavernas"
	if cell.y >= WorldGenerator.VOLCANIC_END:
		return "forgotten"
	if cell.y >= WorldGenerator.GOLDEN_END:
		return "volcanic"
	if cell.y >= WorldGenerator.GOLDEN_START:
		return "golden"
	return "complexo" if WorldGenerator.complex_area(seed_value).has_point(cell) else "mina"


func _sample_fps() -> void:
	var fps: int = roundi(Engine.get_frames_per_second())
	if fps <= 0:
		return
	stats.add("fps.soma", fps)
	stats.add("fps.amostras")
	if stats.count("fps.minimo") == 0 or fps < stats.count("fps.minimo"):
		stats.counters["fps.minimo"] = fps


# O golpe recusado se repete a cada quadro: conta uma vez por tentativa.
func _count_refusal() -> void:
	var now: int = Time.get_ticks_msec()
	if now - _refused_at > 1000:
		stats.add("mochila_cheia")
		paths.event("cheia")
	_refused_at = now


func _export_stats() -> void:
	var text: String = stats.report(str(ProjectSettings.get_setting("application/config/version"))) + "\n" + paths.report()
	DisplayServer.clipboard_set(text)
	var path: String = "user://estatisticas.txt"
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(text)
	_hud.show_exported(ProjectSettings.globalize_path(path))


# Cada pixel de arte ocupa um número inteiro de pixels da tela (decisão 015).
func _apply_view() -> void:
	var window: Vector2 = get_viewport().get_visible_rect().size
	var factor: int = ViewScale.camera(window, progress.stat(&"visor"))
	(_player.get_node("Camera") as Camera2D).zoom = Vector2.ONE * factor
	_world.view = window / factor


func _connect_sounds() -> void:
	_sprite.stepped.connect(func() -> void: _audio.step(_ground()))
	_player.connect("jumped", func() -> void: _audio.play(&"jump"))
	_mining.block_struck.connect(func() -> void: _audio.play(&"pick", 0.27))
	_mining.block_destroyed.connect(func() -> void: _audio.play(&"break"))
	_mining.item_collected.connect(func(_id: StringName, _amount: int) -> void: _audio.play(&"collect"))
	_mining.cargo_refused.connect(func() -> void: _audio.play(&"deny", 0.8))
	_mining.tool_rejected.connect(func(_level: int) -> void: _audio.play(&"deny", 0.8))


# Material sob os pés: tábuas da base, grama ou o bloco pisado (também na beirada).
func _ground() -> StringName:
	var feet: Vector2 = _player.position + Vector2(0, 12)
	if floori(feet.y / TILE) == WorldGenerator.SURFACE and _on_platform(feet.x):
		return &"wood"
	for side: int in [0, -5, 5]:
		var cell: Vector2i = Vector2i(((feet + Vector2(side, 0)) / TILE).floor())
		var block: BlockState = _world.grid.get_block(cell)
		if block != null:
			return &"grass" if _world.grass.has(cell) else _world.definition_of(block).footstep
	return &"dirt"


func _ambient() -> StringName:
	if _player.position.y < WorldGenerator.SURFACE * TILE:
		return &"ambient_surface"
	match _region():
		"cavernas":
			return &"ambient_crystal"
		"complexo":
			return &"ambient_complex"
		"golden":
			return &"ambient_golden"
	return &"ambient_mine"


func _light_fuse(cell: Vector2i, fuse: float) -> void:
	if _explosives.ignite(cell, fuse):
		stats.add("dinamites_acesas")
		_hud.notify("Pavio aceso! Afaste-se!")


func _tick_explosives(delta: float) -> void:
	_audio.set_fuse(not _explosives.lit_cells().is_empty())
	for cell: Vector2i in _explosives.lit_cells():
		_world.flash_block(cell, Time.get_ticks_msec() % 300 < 150)
	for cell: Vector2i in _explosives.tick(delta):
		_explode(cell)


# Quebra terreno e paredes; minérios ficam expostos; outra dinamite acende em cadeia.
func _explode(center: Vector2i) -> void:
	_audio.play(&"explosion")
	_world.remove_block(center)
	for cell: Vector2i in Explosives.cells_in_blast(center):
		var block: BlockState = _world.grid.get_block(cell)
		if block == null:
			continue
		var definition: BlockDefinition = _world.definition_of(block)
		if definition.fuse_time > 0.0:
			_explosives.ignite(cell, Explosives.CHAIN_FUSE)
		elif not definition.blast_proof and Explosives.breaks(center, cell, definition.max_health):
			stats.add("blocos_explodidos")
			paths.dig(cell, &"explosao")
			_world.remove_block(cell)
	_fog.invalidate()
	var middle: Vector2 = Vector2(center * TILE) + Vector2.ONE * TILE / 2.0
	_flash(middle)
	var damage: int = roundi(Explosives.damage_at(_player.position.distance_to(middle) / TILE) * progress.stat(&"helmet"))
	if damage > 0:
		stats.add("dano.explosao", damage)
		paths.event("explosao", damage)
		if _hurt("Explosão", damage):
			defeat("Explosão")


## Devolve true se o golpe matou.
func _hurt(cause: String, damage: int) -> bool:
	if DevMode.has(&"safe"):
		_hud.notify("%s: tiraria %d de vida" % [cause, damage])
		return false
	health -= damage
	_hud.notify("%s: -%d de vida" % [cause, damage])
	if health <= 0:
		return true  # a derrota salva somente depois de aplicar todas as perdas
	if damage > 0:
		_save()
	return false


func _flash(at: Vector2) -> void:
	var flash: Sprite2D = Sprite2D.new()
	flash.texture = EXPLOSION
	flash.hframes = EXPLOSION.get_width() / EXPLOSION.get_height()
	flash.position = at
	flash.z_index = 8
	add_child(flash)
	flash.create_tween().tween_property(flash, "frame", flash.hframes - 1, 0.45).finished.connect(flash.queue_free)


func use_crystal() -> void:
	if not inventory.held.is_empty():
		_activate(ConsumableCatalog.find(inventory.held.pop_front()))


func _activate(crystal: ConsumableDefinition) -> void:
	_audio.play(&"crystal")
	stats.add("cristais_usados." + crystal.id)
	_buffs.activate(crystal)
	_hud.notify(crystal.display_name + " ativado!")


const REGION_NAMES: Dictionary[String, String] = {
	"base": "Base", "mina": "Mina", "complexo": "Complexo Abandonado",
	"cavernas": "Cavernas Cristalinas", "golden": "Golden",
	"volcanic": "Volcanic Depths", "forgotten": "Forgotten Depths",
}


func _instrument_readings() -> String:
	var level: int = progress.level(&"instruments")
	if level == 0:
		return ""
	var text: String = "Profundidade: %d" % _depth()
	if level >= 2:
		var offset: int = _player_cell().x - floori(SPAWN.x / TILE)
		text += "\nHorizontal: " + ("+" if offset > 0 else "") + str(offset)
	if level >= 3:
		var region: String = _region()
		text += "\n" + ("Superfície" if region == "mina" and _depth() == 0 else REGION_NAMES[region])
	return text


func _panel_info() -> String:
	if progress.level(&"instruments") == 0:
		return "Seed %d" % seed_value
	return "Profundidade %d   Máximo %d   Seed %d" % [_depth(), progress.max_depth, seed_value]


## Primeira vez que pega um item. Devolve true se isso liberou algo na loja ou na forja.
func _learn(id: StringName) -> bool:
	var before: int = _offers()
	return progress.learn(id) and _offers() > before


func _offers() -> int:
	return UpgradeCatalog.ALL.filter(progress.is_offered).size() + UpgradeCatalog.ALL.filter(progress.is_next_known).size() \
		+ (RecipeCatalog.FORGE + [RecipeCatalog.COMPASS]).filter(func(recipe: RecipeDefinition) -> bool: return progress.knows_all(recipe.inputs)).size()


func _on_crystal_collected(crystal: ConsumableDefinition) -> void:
	progress.learn(crystal.id)
	if progress.level(&"gloves") > 0 and inventory.hold(crystal):
		_audio.play(&"collect")
		_hud.notify(crystal.display_name + " guardado. F: usar")
	else:
		_activate(crystal)


func _take_crystal(id: StringName) -> void:
	if progress.level(&"gloves") > 0 and progress.stored(id) > 0 and inventory.hold(ConsumableCatalog.find(id)):
		progress.storage[id] = progress.stored(id) - 1
		_save()
	_panel.refresh()


func _store_crystal() -> void:
	for crystal: StringName in inventory.held:
		progress.storage[crystal] = progress.stored(crystal) + 1
	inventory.held.clear()


func return_to_base() -> void:
	if inventory.current_weight() > 0:
		_audio.play(&"deposit")
	_finish_trip("retorno", "")
	for item_id: StringName in ItemCatalog.ids():
		if inventory.count(item_id) > 0:
			stats.add("depositado." + item_id, inventory.count(item_id))
	_store_crystal()
	progress.deposit(inventory)
	health = MAX_HEALTH
	_hud.notify("Minérios protegidos na base.")
	_save()


func defeat(reason: String) -> void:
	_audio.play(&"death")
	stats.add("mortes." + reason)
	_finish_trip("derrota", reason)
	var lost: Dictionary[StringName, int] = progress.apply_defeat(inventory)
	for item_id: StringName in lost:
		if lost[item_id] > 0:
			stats.add("perdido." + item_id, lost[item_id])
	inventory.held.clear()
	_buffs.clear()
	_drop_key()
	health = MAX_HEALTH
	_player.restore(SPAWN, SPAWN.y, 0.0)
	_inside_base = true
	_hud.show_death(reason, lost)
	_save()


func _at_base() -> bool:
	return absf(_player.position.x - SPAWN.x) <= 2.0 * TILE and _player.position.y <= SPAWN.y + 4.0


func _on_landed(speed: float, height: float) -> void:
	if speed > HARD_LANDING:
		_audio.play(&"land")
	var damage: int = roundi(progress.fall_damage(height) * _buffs.fall())
	if damage <= 0:
		return
	_audio.play(&"hurt")
	stats.add("dano.queda", damage)
	paths.event("queda", damage)
	if _hurt("Queda", damage):
		defeat("Queda fatal")


# Fora da grade: não pode ser minerada. S + pulo atravessa para baixo.
func _add_base_platform() -> void:
	var size: Vector2 = Vector2((PLATFORM_LEFT + PLATFORM_RIGHT) * TILE, 4)
	var body: StaticBody2D = StaticBody2D.new()
	body.name = "BasePlatform"
	body.position = Vector2(SPAWN.x + (PLATFORM_RIGHT - PLATFORM_LEFT) * TILE / 2.0, WorldGenerator.SURFACE * TILE + size.y / 2.0)
	body.collision_layer = 2
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	collision.one_way_collision = true
	body.add_child(collision)
	var visual: TextureRect = TextureRect.new()
	visual.texture = PLATFORM
	visual.stretch_mode = TextureRect.STRETCH_TILE
	visual.position = -size / 2.0
	visual.size = Vector2(size.x, PLATFORM.get_height())
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(visual)
	add_child(body)


func _on_platform(x: float) -> bool:
	return x >= SPAWN.x - PLATFORM_LEFT * TILE and x <= SPAWN.x + PLATFORM_RIGHT * TILE


# --- Save -------------------------------------------------------------------

func _open_journal(restored: bool) -> void:
	var journal: Dictionary = progress.journal
	if journal.has("stats"):
		stats.restore(journal["stats"])
		_last_trip = journal.get("last", {})
		paths.reconcile(stats.trips, _last_trip)
	stats.open_mine(restored, seed_value, DevMode.active)
	if restored and not journal.get("active", {}).is_empty():
		paths.resume(journal["active"], stats.context["sessao"])
		if paths.active():
			stats.add("retomadas")
			_save_stats()


func _finish_trip(outcome: String, reason: String) -> void:
	var trip: Dictionary = paths.finish(outcome, reason, inventory.current_weight(), inventory.capacity, false)
	if not trip.is_empty():
		_last_trip = trip
		stats.record(trip)


## Progresso e mina vão sempre juntos: um baú aberto e o que saiu dele nunca se separam.
func _save() -> bool:
	_save_timer = 0.0
	progress.mine = {} if _abandoned else _snapshot()
	progress.journal = {"stats": stats.snapshot(), "active": paths.checkpoint(), "last": _last_trip,
		"legacy_done": not _clean_legacy}
	var ok: bool = _saves.save_progress(progress)
	if ok:
		if _clean_legacy:
			# A 1.4 usava o diretório padrão do Godot. A 1.5 tem pasta própria.
			var old_path: String = OS.get_user_data_dir().get_base_dir().path_join("Godot/app_userdata/Deep Miner/save.json")
			_clean_legacy = not SaveService.remove_14_slots(old_path)
		_save_stats()
	if not ok and not _save_failed and not _saves.read_only and _hud.is_inside_tree():
		_hud.notify("Não foi possível salvar. O último save foi mantido.")
	_save_failed = not ok
	return ok


func _save_stats() -> void:
	if not _saves.read_only:
		var saved: bool = stats.save(_stats_path())
		if (not paths.flush() or not saved) and _hud.is_inside_tree():
			_hud.notify("Registros locais indisponíveis. Dados mantidos no save.")


func _snapshot() -> Dictionary:
	var bag: Dictionary = {}
	for item_id: StringName in ItemCatalog.ids():
		if inventory.count(item_id) > 0:
			bag[String(item_id)] = inventory.count(item_id)
	var buffs: Dictionary = {}
	for crystal: StringName in _buffs.active():
		buffs[String(crystal)] = _buffs.active()[crystal]
	var mine: Dictionary = MineSave.pack(_world.grid, _packed)
	_world.grid.changed.clear()
	mine.merge({"seed": seed_value, "seen": MineSave.squeeze(_fog.seen_bytes()), "structures": _structures.list,
		"player": [_player.position.x, _player.position.y], "from": _player.fall_from, "speed": _player.velocity.y,
		"health": clampi(health, 1, MAX_HEALTH), "bag": bag, "held": inventory.held.map(func(id: StringName) -> String: return String(id)),
		"buffs": buffs, "compass": _compass_time})
	return mine


# --- Estruturas, elevador e bússola -----------------------------------------

func _hint() -> String:
	var at: Vector2 = _player.position
	if _at_base():
		return "E: inventário, loja e forja    N: nova mina"
	if _forges.near(at):
		return "E: usar a forja"
	if _elevator.near_top(at):
		return "E: descer para Golden" if _elevator.working else "E: ver o elevador quebrado"
	if _elevator.near_bottom(at):
		return "E: subir para a base" if progress.level(&"elevator") > 0 else "E: ver o conserto do elevador"
	if not _structures.chest_near(at).is_empty():
		return "E: abrir o baú"
	if not _structures.door_near(at).is_empty():
		return "E: destrancar o cofre" if _structures.door_near(at)["key_taken"] else "E: tentar abrir o cofre"
	return "Fogueira: recuperando vida" if health < MAX_HEALTH and _structures.at_fire(at) else ""


## O que o E faz fora da base; false quando não há nada por perto.
func _interact() -> bool:
	var at: Vector2 = _player.position
	if _at_base():
		return false
	if _forges.near(at):
		_audio.play(&"menu")
		_panel.open_forge(_panel_info())
	elif _elevator.near_top(at):
		if _elevator.working:
			_ride(_elevator.bottom_spot)
		else:
			_audio.play(&"deny", 0.8)
			_hud.notify("Elevador quebrado! Conserte na loja ou no outro andar, em Golden." if progress.elevator_found \
				else "Elevador quebrado! Conserte o outro andar, lá no fundo, em Golden.")
	elif _elevator.near_bottom(at):
		if progress.level(&"elevator") > 0:
			_ride(_elevator.top_spot)
			return_to_base()
		else:
			if not progress.elevator_found:
				progress.elevator_found = true
				_save()
			_hud.show_repair(UpgradeCatalog.find(&"elevator"), progress, _repair_elevator)
	elif not _structures.chest_near(at).is_empty():
		_loot(_structures.chest_near(at))
	elif not _structures.door_near(at).is_empty():
		_try_door(_structures.door_near(at))
	else:
		return false
	return true


func _status_extras() -> Array[Array]:
	var lines: Array[Array] = []
	var vault: Dictionary = _structures.vault()
	if not vault.is_empty() and vault["key_taken"] and not vault["open"]:
		lines.append([KEY_ICON, "chave do cofre"])
	if _compass_time > 0.0:
		lines.append([RecipeCatalog.COMPASS.icon, "%ds" % ceili(_compass_time)])
	elif progress.stored(&"compass") > 0 and not _at_base():
		lines.append([RecipeCatalog.COMPASS.icon, "B: usar"])
	return lines


func _ride(to: Vector2) -> void:
	_audio.play(&"elevator")
	_player.restore(to, to.y, 0.0)
	_world.focus(_view_center())
	_fog.invalidate()
	_hud.flash_black()
	stats.add("viagens_elevador")
	paths.event("elevador")


func _repair_elevator() -> void:
	var elevator: UpgradeDefinition = UpgradeCatalog.find(&"elevator")
	if progress.buy(elevator):
		_on_purchased(elevator)


func _tick_structures(delta: float) -> void:
	_structures.follow(_player.position)
	_on_camp_fallen(_structures.settle(_world.grid))
	if health < MAX_HEALTH and _structures.at_fire(_player.position):
		_healing += FIRE_HEAL * delta
		health = mini(health + int(_healing), MAX_HEALTH)
		_healing -= int(_healing)
	_compass_time = maxf(_compass_time - delta, 0.0)
	var target: Variant = _structures.nearest_loot(_player.position) if _compass_time > 0.0 else null
	_compass.active = target != null
	if target != null:
		_compass.target = target


func _on_camp_fallen(pieces: Array[StringName]) -> void:
	if pieces.is_empty():
		return
	_audio.play(&"crumble")
	if &"fire" in pieces:
		_fog.lamps = _structures.lamps() + _elevator.lamps()
		_fog.invalidate()
	if &"loot" in pieces:
		_hud.notify("O baú quebrou, e tudo o que havia dentro se perdeu.")
	elif &"fire" in pieces:
		_hud.notify("A fogueira desmoronou e se apagou.")
	_save()


func use_compass() -> void:
	if _compass_time > 0.0:
		return
	if progress.stored(&"compass") <= 0:
		_hud.notify("Você não tem bússola. Ela é feita na loja, com ouro.")
	elif _structures.nearest_loot(_player.position) == null:
		_hud.notify("A bússola não achou nada nesta mina. Ela não foi gasta.")
	else:
		progress.storage[&"compass"] = progress.stored(&"compass") - 1
		_compass_time = COMPASS_TIME
		_audio.play(&"unlock")
		_hud.notify("Siga a seta: a bússola dura %d segundos." % COMPASS_TIME)
		_save()


## Pega o que couber; o resto fica no baú.
func _loot(structure: Dictionary) -> void:
	var taken: PackedStringArray = []
	var loot: Dictionary = structure["loot"]
	var news: bool = false
	for id: Variant in loot.keys():
		var crystal: ConsumableDefinition = ConsumableCatalog.find(StringName(id))
		while int(loot[id]) > 0 and crystal != null:
			loot[id] = int(loot[id]) - 1
			_on_crystal_collected(crystal)
			taken.append(crystal.display_name)
		var amount: int = 0
		while int(loot[id]) > 0 and inventory.add(StringName(id), 1):
			loot[id] = int(loot[id]) - 1
			amount += 1
		if amount > 0:
			stats.add("coletado." + String(id), amount)
			news = _learn(StringName(id)) or news
			taken.append("%d de %s" % [amount, ItemCatalog.label(StringName(id))])
	_structures.refresh()
	if taken.is_empty():
		_audio.play(&"deny", 0.8)
		_hud.notify("Mochila cheia: o que está no baú não cabe.")
		return
	_audio.play(&"chest")
	stats.add("baus." + String(structure["kind"]))
	_hud.notify("Baú: +%s%s" % [", ".join(taken), "" if StructureView.is_empty(structure) else ". O resto não coube."] + (" Novidades na base!" if news else ""))
	_save()


func _take_key() -> void:
	var vault: Dictionary = _structures.vault()
	if not vault.is_empty():
		vault["key_taken"] = true
		_audio.play(&"unlock")
		_hud.notify("Você achou a chave do cofre!")
		_save()


# Quem morre com a chave a perde: ela volta para a mesma pedra.
func _drop_key() -> void:
	var vault: Dictionary = _structures.vault()
	if not vault.is_empty() and vault["key_taken"] and not vault["open"]:
		vault["key_taken"] = false
		_world.add_block(load("res://resources/blocks/key_stone.tres"), StructurePlanner.key_cell(vault))
		_fog.invalidate()


func _try_door(vault: Dictionary) -> void:
	if not vault["key_taken"]:
		_audio.play(&"deny", 0.8)
		_hud.notify("Trancado. A chave deve estar aqui por perto.")
		return
	vault["open"] = true
	for cell: Vector2i in StructurePlanner.door_cells(vault):
		_world.remove_block(cell)
	_structures.refresh()
	_fog.invalidate()
	_audio.play(&"unlock")
	stats.add("cofres_abertos")
	_hud.notify("O cofre abriu!")
	_save()


func _on_unbreakable(id: StringName, _cell: Vector2i) -> void:
	if id == &"vault_door":
		_try_door(_structures.vault())
		return
	_audio.play(&"deny", 0.8)
	_hud.notify("Nenhuma picareta quebra a parede do cofre." if id == &"vault_wall" else "Estas tábuas são reforçadas: não quebram.")


func _on_crafted(recipe: RecipeDefinition) -> void:
	_audio.play(&"buy")
	stats.add("fabricado." + recipe.id)
	_hud.notify("%s pronta! Tecla B para usar." % recipe.display_name)
	_save()


func _on_forging_started() -> void:
	_audio.play(&"forge")
	_save()


func _on_forged(items: Dictionary[StringName, int]) -> void:
	for item_id: StringName in items:
		stats.add("forjado." + item_id, items[item_id])
	_panel.stock_changed()
	if progress.forges.all(func(work: Dictionary) -> bool: return work.is_empty()) and _hears_forge():
		_audio.play(&"forge")
		_hud.notify("A forja terminou: tudo já está na base.")


# Sem o rádio, o aviso só chega a quem está em cima das tábuas da base, da forja ao elevador.
func _hears_forge() -> bool:
	return progress.level(&"forge_radio") > 0 or (_on_platform(_player.position.x) and _player.position.y <= SPAWN.y + 4.0)


# --- Modo desenvolvedor -----------------------------------------------------

func _set_dev(on: bool) -> void:
	_save()
	if not on:
		DevMode.stop()
	elif not DevMode.start(progress, save_path):
		_dev.close()
		_hud.notify("Não foi possível ligar o modo desenvolvedor.")
		return
	_reload()


func _reload() -> void:
	get_tree().paused = false
	if get_tree().current_scene == self:
		get_tree().reload_current_scene()


func _flip_power(power: StringName) -> void:
	DevMode.flip(power)
	_apply_powers()
	_dev.refresh()
	if power == &"fly":
		_hud.notify("Voando: atravesse o que quiser" if DevMode.has(power) else "Voo desligado")


func _apply_powers() -> void:
	var was_flying: bool = _player.flying
	_player.flying = DevMode.has(&"fly")
	if was_flying and not _player.flying:
		_unstick()
	_fog.visible = not DevMode.has(&"light")
	inventory.capacity = DevMode.NO_LIMIT if DevMode.has(&"bag") else progress.capacity()


func _dev_level(upgrade: UpgradeDefinition, level: int) -> void:
	progress.upgrades[upgrade.id] = clampi(level, 0, upgrade.max_level())
	progress.elevator_found = progress.elevator_found or progress.level(&"elevator") > 0
	_apply_upgrades()
	_dev.refresh()
	_save()


func _dev_item(id: StringName, amount: int) -> void:
	progress.storage[id] = clampi(progress.stored(id) + amount, 0, SaveService.MAX_VALUE)
	progress.learn(id)
	_dev.refresh()
	_save()


func _dev_places() -> Array[StringName]:
	var result: Array[StringName] = [&"base", &"golden"]
	for structure: Dictionary in _structures.list:
		result.append(StringName(structure["kind"]))
	if result.has(&"vault") and not _structures.vault()["key_taken"]:
		result.append(&"key")
	return result


func _dev_go(place: StringName) -> void:
	var to: Vector2 = SPAWN
	match place:
		&"golden":
			to = _elevator.bottom_spot
		&"camp":
			for structure: Dictionary in _structures.list:
				if structure["kind"] == "camp":
					to = StructureView.fire_of(structure) + Vector2(-24, 0)
		&"vault":
			to = StructureView.door_of(_structures.vault()) + Vector2(TILE if _structures.vault()["flip"] else -TILE, 0)
		&"key":
			to = Vector2(StructurePlanner.key_cell(_structures.vault()) * TILE) + Vector2(8, 5)
	_player.restore(to, to.y, 0.0)
	if not _player.flying:
		_unstick()
	_world.focus(_view_center())
	_fog.invalidate()
	_dev.close()


func _dev_mine(with_structures: bool) -> void:
	if with_structures:
		var found: Array[Dictionary] = []
		while found.size() < 2:
			DevMode.next_seed = randi_range(1, 999999)
			WorldGenerator.generate(DevMode.next_seed, found)
	return_to_base()
	_abandoned = true
	_reload()


## Dentro de um bloco, leva o jogador ao espaço livre mais próximo em que ele cabe.
func _unstick() -> void:
	var body: Rect2 = Rect2(_player.position - Vector2(4, 10), Vector2(8, 20))
	var first: Vector2i = Vector2i((body.position / TILE).floor())
	var last: Vector2i = Vector2i((body.end / TILE).floor())
	var stuck: bool = false
	for x: int in range(first.x, last.x + 1):
		for y: int in range(first.y, last.y + 1):
			stuck = stuck or _world.grid.get_block(Vector2i(x, y)) != null
	if not stuck:
		return
	var best: Vector2 = SPAWN
	for x: int in WorldGenerator.WIDTH:
		for y: int in range(1, WorldGenerator.HEIGHT):
			var at: Vector2 = Vector2(x * TILE + 8, (y + 1) * TILE - 11)
			if at.distance_squared_to(_player.position) < best.distance_squared_to(_player.position) \
					and _world.grid.get_block(Vector2i(x, y)) == null and _world.grid.get_block(Vector2i(x, y - 1)) == null:
				best = at
	_player.restore(best, best.y, 0.0)


func _add_bounds() -> void:
	var w: float = WorldGenerator.WIDTH * TILE
	var h: float = WorldGenerator.HEIGHT * TILE
	var top: float = SKY_TOP * TILE - 64.0
	for rect: Rect2 in [Rect2(-16, top, 16, h - top + 16), Rect2(w, top, 16, h - top + 16), Rect2(0, h, w, 16)]:
		var body: StaticBody2D = StaticBody2D.new()
		body.position = rect.get_center()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = rect.size
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
