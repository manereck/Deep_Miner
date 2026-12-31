class_name DevPanel
extends CanvasLayer
## Tela do F4. Só mostra e avisa; quem muda o jogo é a expedição.

signal mode_requested(on: bool)
signal power_flipped(power: StringName)
signal level_requested(upgrade: UpgradeDefinition, level: int)
signal item_requested(id: StringName, amount: int)
signal place_requested(place: StringName)
signal mine_requested(with_structures: bool)

const WIDTH: float = 410.0
const PLACES: Array[Array] = [[&"base", "Base"], [&"golden", "Golden"], [&"camp", "Acampamento"], [&"vault", "Cofre"], [&"key", "Chave"]]

var _progress: Progress
var _places: Array[StringName] = []  # os que existem nesta mina
var _root: Control = Control.new()
var _scroll: ScrollContainer = ScrollContainer.new()
var _rows: VBoxContainer = VBoxContainer.new()
var _bottom: HBoxContainer = HBoxContainer.new()


func setup(progress: Progress) -> void:
	_progress = progress
	layer = 3
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_root.theme = UiStyle.theme()
	add_child(_root)
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.04, 0.03, 0.07, 0.8)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	center.add_child(panel)
	var body: VBoxContainer = VBoxContainer.new()
	panel.add_child(body)
	body.add_child(UiStyle.label("MODO DESENVOLVEDOR", UiStyle.ACCENT))
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(_scroll)
	_rows.custom_minimum_size.x = WIDTH
	_rows.add_theme_constant_override("separation", 2)
	_scroll.add_child(_rows)
	_bottom.add_theme_constant_override("separation", 8)
	body.add_child(_bottom)
	get_viewport().size_changed.connect(_fit)
	_fit()


func open(places: Array[StringName]) -> void:
	_places = places
	visible = true
	get_tree().paused = true
	refresh()


func close() -> void:
	visible = false
	get_tree().paused = false


func refresh() -> void:
	for box: Container in [_rows, _bottom]:
		for child: Node in box.get_children():
			box.remove_child(child)
			child.queue_free()
	if DevMode.active:
		_fill()
		_bottom.add_child(UiStyle.button("Voltar ao jogo normal", mode_requested.emit.bind(false)))
	else:
		var text: Label = UiStyle.label("Para testar o jogo: voar, atravessar paredes, pegar itens, trocar a picareta e ir direto a cada lugar.\n\nEle usa uma cópia do seu save. Ao desligar ou fechar o jogo, você volta ao jogo normal, exatamente como estava.")
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size.x = WIDTH
		_rows.add_child(text)
		_bottom.add_child(UiStyle.button("Ligar", mode_requested.emit.bind(true)))
	_bottom.add_child(UiStyle.button("Fechar (F4)", close))
	_fit()


func _fill() -> void:
	_heading("Poderes")
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	_rows.add_child(grid)
	for power: Array in DevMode.POWERS:
		var on: bool = DevMode.has(power[0])
		var toggle: Button = UiStyle.button("%s: %s" % [power[1], "sim" if on else "não"], power_flipped.emit.bind(power[0]))
		toggle.toggle_mode = true
		toggle.set_pressed_no_signal(on)
		toggle.custom_minimum_size.x = WIDTH / 2.0 - 4.0
		grid.add_child(toggle)
	_heading("Ir para")
	var places: HBoxContainer = _row()
	for place: Array in PLACES:
		var go: Button = UiStyle.button(place[1], place_requested.emit.bind(place[0]))
		go.disabled = not _places.has(place[0])
		places.add_child(go)
	_heading("Mina")
	var mines: HBoxContainer = _row()
	mines.add_child(UiStyle.button("Nova mina", mine_requested.emit.bind(false)))
	mines.add_child(UiStyle.button("Nova com acampamento e cofre", mine_requested.emit.bind(true)))
	_heading("Melhorias")
	for upgrade: UpgradeDefinition in UpgradeCatalog.ALL:
		_upgrade_row(upgrade)
	_heading("Itens na base")
	for item: ItemDefinition in ItemCatalog.ALL:
		_item_row(item.id, item.display_name, item.icon)
	for crystal: ConsumableDefinition in ConsumableCatalog.ALL:
		_item_row(crystal.id, crystal.display_name, crystal.icon)
	_item_row(RecipeCatalog.COMPASS.output, RecipeCatalog.COMPASS.display_name, RecipeCatalog.COMPASS.icon)


func _upgrade_row(upgrade: UpgradeDefinition) -> void:
	var level: int = _progress.level(upgrade.id)
	var row: HBoxContainer = _row()
	row.add_child(UiStyle.icon(upgrade.icon_at(level)))
	_text(row, upgrade.name_at(level))
	row.add_child(UiStyle.label("nível %d/%d" % [level, upgrade.max_level()], UiStyle.MUTED))
	for entry: Array in [["-", level - 1], ["+", level + 1], ["Máx", upgrade.max_level()]]:
		var button: Button = UiStyle.button(entry[0], level_requested.emit.bind(upgrade, entry[1]))
		button.disabled = entry[1] < 0 or entry[1] > upgrade.max_level() or entry[1] == level
		row.add_child(button)


func _item_row(id: StringName, title: String, icon: Texture2D) -> void:
	var row: HBoxContainer = _row()
	row.add_child(UiStyle.icon(icon))
	_text(row, title)
	row.add_child(UiStyle.label(str(_progress.stored(id)), UiStyle.MUTED))
	for amount: int in [-10, 1, 10, 100]:
		var button: Button = UiStyle.button("%+d" % amount, item_requested.emit.bind(id, amount))
		button.disabled = amount < 0 and _progress.stored(id) == 0
		row.add_child(button)


func _text(row: HBoxContainer, text: String) -> void:
	var title: Label = UiStyle.label(text)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)


func _heading(text: String) -> void:
	_rows.add_child(UiStyle.label(text.to_upper(), UiStyle.ACCENT))


func _row() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	_rows.add_child(row)
	return row


func _fit() -> void:
	var area: Vector2 = UiStyle.fit(self, _root)
	_scroll.custom_minimum_size = Vector2(WIDTH + 12.0, minf(area.y - 76.0, 270.0) if DevMode.active else 80.0)


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if visible and key != null and key.pressed and not key.echo and key.physical_keycode in [KEY_ESCAPE, KEY_F4]:
		close()
		get_viewport().set_input_as_handled()
