class_name InventoryPanel
extends CanvasLayer
## Tela do E: carga e saldo da base em qualquer lugar; na casa, também a loja e a forja; na frente de uma forja, a forja.
## Só aparece o que o jogador já conhece (ver Progress.knows).
## Um item ou melhoria nova entra sozinho, pelos catálogos.

signal purchased(upgrade: UpgradeDefinition)
signal crystal_requested(id: StringName)
signal crafted(recipe: RecipeDefinition)
signal forging_started
signal forge_changed  # recebeu carvão ou foi cancelada
signal discard_requested(id: StringName, amount: int)

const ROW: Vector2 = Vector2(410, 18)
const BAR: float = 200.0
const HINT_WIDTH: float = 230.0

var _progress: Progress
var _inventory: Inventory
var _at_base: bool = false
var _at_forge: bool = false
var _tab: StringName = &"bag"
var _amounts: Dictionary[StringName, int] = {}  # receita -> quantas fazer
var _use_coal: bool = false
var _live: Array[Callable] = []  # o que muda sozinho na aba da forja, atualizado a cada quadro
var _hints: Array[Array] = []  # [controle, título, texto]; o último que contém o mouse vence
var _root: Control = Control.new()
var _scroll: ScrollContainer = ScrollContainer.new()
var _rows: VBoxContainer = VBoxContainer.new()
var _tabs: Dictionary[StringName, Button] = {}
var _weight: Label
var _footer: Label
var _discard_id: StringName = &""
var _discard_bar: HBoxContainer = HBoxContainer.new()
var _discard_label: Label = UiStyle.label("", UiStyle.ACCENT)
var _discard_amount: LineEdit = _quantity_box(7)
var _discard_less: Button
var _discard_more: Button
var _discard_max: Button
var _discard_button: Button
var _hint: PanelContainer = PanelContainer.new()
var _hint_title: Label = UiStyle.label("", UiStyle.ACCENT)
var _hint_text: Label = UiStyle.label("")


func setup(progress: Progress, inventory: Inventory) -> void:
	_progress = progress
	_inventory = inventory
	layer = 2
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
	var header: HBoxContainer = HBoxContainer.new()
	body.add_child(header)
	for entry: Array in [[&"bag", "Inventário"], [&"shop", "Loja"], [&"forge", "Forja"]]:
		var tab: Button = UiStyle.button(entry[1], show_tab.bind(entry[0]))
		tab.toggle_mode = true
		_tabs[entry[0]] = tab
		header.add_child(tab)
	_weight = UiStyle.label("")
	_weight.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weight.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_weight)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(_scroll)
	_rows.custom_minimum_size.x = ROW.x
	_rows.add_theme_constant_override("separation", 2)
	_scroll.add_child(_rows)
	body.add_child(_discard_bar)
	_discard_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_discard_bar.add_child(_discard_label)
	_discard_less = UiStyle.button("-", _change_discard_amount.bind(-1))
	_discard_more = UiStyle.button("+", _change_discard_amount.bind(1))
	_discard_max = UiStyle.button("Máx", _max_discard)
	_discard_button = UiStyle.button("Descartar", _discard_selected)
	_discard_button.add_theme_color_override("font_color", UiStyle.BAD)
	for part: Control in [_discard_less, _discard_amount, _discard_more, _discard_max, _discard_button]:
		part.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_discard_bar.add_child(part)
	_discard_amount.text_changed.connect(func(typed: String) -> void:
		_keep_digits(_discard_amount, typed)
		_update_discard_limits())
	_discard_amount.text_submitted.connect(func(_text: String) -> void: _discard_amount.release_focus())
	_discard_amount.focus_exited.connect(func() -> void: _set_discard_amount(_discard_count()))
	_discard_bar.hide()
	var bottom: HBoxContainer = HBoxContainer.new()
	body.add_child(bottom)
	_footer = UiStyle.label("", UiStyle.MUTED)
	_footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(_footer)
	bottom.add_child(UiStyle.button("Fechar (E)", close))
	_build_hint()
	get_viewport().size_changed.connect(_fit)
	_fit()


func open(at_base: bool, info: String = "") -> void:
	_at_base = at_base
	_at_forge = at_base
	_tab = &"bag"
	_discard_id = &""
	_footer.text = info
	visible = true
	get_tree().paused = true
	_scroll.scroll_vertical = 0
	refresh()


func open_forge(info: String = "") -> void:
	open(false, info)
	_at_forge = true
	show_tab(&"forge")


func _allows(tab: StringName) -> bool:
	return _at_base or tab == &"bag" or (_at_forge and tab == &"forge")


func close() -> void:
	visible = false
	get_tree().paused = false


## Só vende dentro da base.
func buy(upgrade: UpgradeDefinition) -> void:
	if _at_base and _progress.buy(upgrade):
		purchased.emit(upgrade)
		refresh()


func craft(recipe: RecipeDefinition) -> void:
	if _at_base and _progress.craft(recipe):
		crafted.emit(recipe)
		refresh()


func forge(recipe: RecipeDefinition) -> void:
	if _at_forge and Forge.start(_progress, recipe, _amount(recipe), _use_coal):
		forging_started.emit()


func refresh() -> void:
	_live.clear()
	_hints.clear()
	for child: Node in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	for id: StringName in _tabs:
		_tabs[id].visible = _allows(id)
		_tabs[id].set_pressed_no_signal(id == _tab)
	_weight.text = "Peso %d/%s" % [_inventory.current_weight(), "sem limite" if DevMode.has(&"bag") else str(_progress.capacity())]
	match _tab:
		&"shop": _fill_shop()
		&"forge": _fill_forge()
		_: _fill_bag()
	_update_discard_bar()


## A forja entregou algo: os saldos na tela mudam. A aba da forja se atualiza sozinha.
func stock_changed() -> void:
	if visible and _tab != &"forge" and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		refresh()


func show_tab(id: StringName) -> void:
	_tab = id if _allows(id) else &"bag"
	_scroll.scroll_vertical = 0
	refresh()


func _fill_bag() -> void:
	var titles: HBoxContainer = _row()
	titles.add_child(_cell("", 150, false))
	for title: String in ["Mochila", "Peso", "Na base"]:
		titles.add_child(_cell(title, 56, true, UiStyle.MUTED))
	var items: Array[ItemDefinition] = ItemCatalog.ALL.filter(func(item: ItemDefinition) -> bool: return _inventory.count(item.id) > 0 or _progress.knows(item.id))
	if items.is_empty():
		_rows.add_child(UiStyle.label("Nada ainda. Os minérios aparecem aqui quando você pega o primeiro.", UiStyle.MUTED))
	for category: String in _categories(items):
		_heading(category)
		for item: ItemDefinition in items:
			if item.category == category:
				var carried: int = _inventory.count(item.id)
				var row: HBoxContainer = _item_row(item.icon, item.display_name, carried, carried * item.weight_per_unit, _progress.stored(item.id))
				if carried > 0:
					var choose: Button = UiStyle.button("Escolher", _select_discard.bind(item.id))
					choose.toggle_mode = true
					choose.set_pressed_no_signal(_discard_id == item.id)
					row.add_child(choose)
					_hints.append([choose, "Descartar recurso", "Escolha a quantidade abaixo. O descarte é permanente."])
	var crystals: Array[ConsumableDefinition] = ConsumableCatalog.ALL.filter(func(crystal: ConsumableDefinition) -> bool: return _inventory.held.has(crystal.id) or _progress.knows(crystal.id))
	if not crystals.is_empty():
		_heading("Cristais")
	for crystal: ConsumableDefinition in crystals:
		var held: int = _inventory.held.count(crystal.id)
		var stock: int = _progress.stored(crystal.id)
		var row: HBoxContainer = _item_row(crystal.icon, crystal.display_name, held, crystal.weight * held, stock)
		if _at_base and _progress.level(&"gloves") > 0:
			var take: Button = UiStyle.button("Levando" if held > 0 and _inventory.held.size() >= _inventory.slots else "Levar", crystal_requested.emit.bind(crystal.id))
			take.disabled = _inventory.held.size() >= _inventory.slots or stock <= 0
			row.add_child(take)
	if _progress.knows(&"compass") or _progress.knows_all(RecipeCatalog.COMPASS.inputs):
		_heading("Ferramentas")
		_item_row(RecipeCatalog.COMPASS.icon, RecipeCatalog.COMPASS.display_name, 0, 0, _progress.stored(&"compass"))


# O seletor trabalha apenas com recursos da mochila; a ação é uma intenção para o Core.
func _select_discard(id: StringName) -> void:
	if _tab != &"bag" or ItemCatalog.find(id) == null or _inventory.count(id) <= 0:
		return
	_discard_id = id
	_set_discard_amount(1)
	refresh()


func _update_discard_bar() -> void:
	var item: ItemDefinition = ItemCatalog.find(_discard_id)
	var carried: int = _inventory.count(_discard_id)
	if item == null or carried <= 0:
		_discard_id = &""
	_discard_bar.visible = _tab == &"bag" and _discard_id != &""
	if _discard_bar.visible:
		_discard_label.text = "Descartar: " + item.display_name
		_set_discard_amount(_discard_count())
	_fit()


func _discard_count() -> int:
	return clampi(_discard_amount.text.to_int(), 1, maxi(_inventory.count(_discard_id), 1))


func _update_discard_limits() -> void:
	var amount: int = _discard_count()
	var limit: int = _inventory.count(_discard_id)
	_discard_less.disabled = amount <= 1
	_discard_more.disabled = amount >= limit
	_discard_max.disabled = amount >= limit
	_discard_button.disabled = limit <= 0


func _set_discard_amount(amount: int) -> void:
	_discard_amount.text = str(clampi(amount, 1, maxi(_inventory.count(_discard_id), 1)))
	_update_discard_limits()


func _change_discard_amount(delta: int) -> void:
	if _discard_bar.visible:
		_set_discard_amount(_discard_count() + delta)


func _max_discard() -> void:
	if _discard_bar.visible:
		_set_discard_amount(_inventory.count(_discard_id))


func _discard_selected() -> void:
	if not visible or _tab != &"bag" or not _discard_bar.visible:
		return
	var id: StringName = _discard_id
	var amount: int = _discard_count()
	var before: int = _inventory.count(id)
	if amount <= 0 or amount > before:
		return
	discard_requested.emit(id, amount)
	if _inventory.count(id) < before:
		_set_discard_amount(1)
	refresh()


func _item_row(icon: Texture2D, title: String, carried: int, weight: int, stored: int) -> HBoxContainer:
	var row: HBoxContainer = _row()
	var color: Color = UiStyle.TEXT if carried > 0 or stored > 0 else UiStyle.MUTED
	row.add_child(UiStyle.icon(icon))
	row.add_child(_cell(title, 130, false, color))
	for value: int in [carried, weight, stored]:
		row.add_child(_cell(str(value) if value > 0 else "-", 56, true, color if value > 0 else UiStyle.MUTED))
	return row


func _fill_shop() -> void:
	_balance()
	var offered: Array[UpgradeDefinition] = UpgradeCatalog.ALL.filter(_progress.is_offered)
	for category: String in _categories(offered):
		_heading(category)
		for upgrade: UpgradeDefinition in offered:
			if upgrade.category == category:
				_upgrade_row(upgrade)
	var compass: bool = _progress.knows_all(RecipeCatalog.COMPASS.inputs)
	if compass:
		_heading("Uso único")
		_craft_row(RecipeCatalog.COMPASS)
	if not compass or UpgradeCatalog.ALL.any(func(upgrade: UpgradeDefinition) -> bool: return upgrade.id != &"elevator" and not (_progress.is_offered(upgrade) and _progress.is_next_known(upgrade))):
		_rows.add_child(UiStyle.label("Cada material novo que você pega libera mais coisas aqui.", UiStyle.MUTED))


func _balance() -> void:
	for ingots: bool in [false, true]:
		var items: Array[ItemDefinition] = ItemCatalog.ALL.filter(func(item: ItemDefinition) -> bool: return (item.category == "Lingotes") == ingots and _progress.knows(item.id))
		if items.is_empty():
			continue
		var row: HBoxContainer = _row()
		row.add_child(_cell("Lingotes:" if ingots else "Na base:", 52, false, UiStyle.MUTED))
		for item: ItemDefinition in items:
			var amount: Label = _item_tag(row, item)
			_live.append(func() -> void: amount.text = str(_progress.stored(item.id)))
	_tick_live()


## Ícone e número de um item, com o nome ao passar o mouse.
func _item_tag(row: HBoxContainer, item: ItemDefinition, text: String = "", color: Color = UiStyle.TEXT) -> Label:
	var tag: HBoxContainer = HBoxContainer.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(UiStyle.icon(item.icon))
	var amount: Label = UiStyle.label(text, color)
	tag.add_child(amount)
	row.add_child(tag)
	_hints.append([tag, item.display_name, ""])
	return amount


func _cost(row: HBoxContainer, cost: Dictionary) -> void:
	for item: ItemDefinition in ItemCatalog.ALL:
		if cost.has(item.id):
			_item_tag(row, item, str(cost[item.id]), UiStyle.TEXT if _progress.stored(item.id) >= cost[item.id] else UiStyle.BAD)


func _craft_row(recipe: RecipeDefinition) -> void:
	var row: HBoxContainer = _row()
	_hints.append([row, recipe.display_name, recipe.description])
	row.add_child(UiStyle.icon(recipe.icon))
	var text: VBoxContainer = _two_lines(recipe.display_name, "Na base: %d" % _progress.stored(recipe.output))
	row.add_child(text)
	_cost(row, recipe.inputs)
	var button: Button = UiStyle.button("Fabricar", craft.bind(recipe))
	button.disabled = not _progress.can_pay(recipe.inputs)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(button)


func _two_lines(title: String, detail: String) -> VBoxContainer:
	var text: VBoxContainer = VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 0)
	text.add_child(UiStyle.label(title))
	text.add_child(UiStyle.label(detail, UiStyle.MUTED))
	return text


# --- Forja ------------------------------------------------------------------

func _amount(recipe: RecipeDefinition) -> int:
	return maxi(mini(_amounts.get(recipe.id, 1), Forge.affordable(_progress, recipe, _use_coal)), 1)


func _fill_forge() -> void:
	_balance()
	_heading("Forjas")
	var extra: UpgradeDefinition = UpgradeCatalog.find(&"forge")
	for slot: int in int(extra.values[-1]) if _progress.is_offered(extra) else Forge.slots(_progress):
		_forge_row(slot)
	var recipes: Array[RecipeDefinition] = RecipeCatalog.FORGE.filter(func(recipe: RecipeDefinition) -> bool: return _progress.knows_all(recipe.inputs))
	if recipes.is_empty():
		_rows.add_child(UiStyle.label("As receitas aparecem quando você pega o primeiro minério que derrete.", UiStyle.MUTED))
		_tick_live()
		return
	var head: HBoxContainer = _row()
	var heading: Label = _cell("RECEITAS", 80, false, UiStyle.ACCENT)
	head.add_child(heading)
	var coal: Button = UiStyle.button("", func() -> void: _use_coal = not _use_coal)
	coal.toggle_mode = true
	coal.set_pressed_no_signal(_use_coal)
	coal.visible = _progress.knows(Forge.COAL)
	head.add_child(coal)
	_hints.append([coal, "Carvão", "Gasta 1 carvão por unidade e deixa a forja um terço mais rápida. É opcional."])
	_live.append(func() -> void: coal.text = "Usar carvão: %s" % ("sim" if _use_coal else "não"))
	for recipe: RecipeDefinition in recipes:
		_recipe_row(recipe)
	_tick_live()


func _forge_row(slot: int) -> void:
	var row: HBoxContainer = _row()
	row.add_child(UiStyle.icon(UpgradeCatalog.find(&"forge").icon_at(0)))
	var text: VBoxContainer = _two_lines("", "")
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(text)
	var title: Label = text.get_child(0)
	text.get_child(1).free()
	var frame: ColorRect = ColorRect.new()
	frame.color = Color("0e0a15")
	frame.custom_minimum_size = Vector2(BAR + 2.0, 8)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_child(frame)
	var bar: ColorRect = ColorRect.new()
	bar.color = Color("e8743b")
	bar.position = Vector2(1, 1)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(bar)
	var coal: Button = UiStyle.button("Pôr carvão", _change_forge.bind(Forge.add_coal, slot))
	var stop: Button = UiStyle.button("Cancelar", _change_forge.bind(Forge.cancel, slot))
	for button: Button in [coal, stop]:
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(button)
	var coal_hint: Array = [coal, "Pôr carvão", ""]
	var stop_hint: Array = [stop, "Cancelar", ""]
	_hints.append_array([coal_hint, stop_hint])
	_live.append(func() -> void:
		var work: Dictionary = Forge.job(_progress, slot)
		var busy: bool = not work.is_empty()
		for part: Control in [frame, coal, stop]:
			part.visible = busy and (part != coal or _progress.knows(Forge.COAL))
		if not busy:
			title.text = "Forja %d: %s" % [slot + 1, "livre" if slot < Forge.slots(_progress) else "compre na loja"]
			return
		var recipe: RecipeDefinition = RecipeCatalog.find(StringName(work["recipe"]))
		var rest: int = int(work["left"]) - 1
		title.text = "%s: faltam %d (%s)" % [recipe.display_name, work["left"], _clock(Forge.time_left(work))]
		bar.size = Vector2(roundf(BAR * clampf(float(work["elapsed"]) / Forge.unit_seconds(work), 0.0, 1.0)), 6)
		var room: int = Forge.coal_room(_progress, slot)
		coal.disabled = room <= 0
		if int(work["coal"]) >= int(work["left"]):
			coal_hint[2] = "Tudo o que falta já tem carvão."
		elif room <= 0:
			coal_hint[2] = "Não há carvão na base."
		else:
			coal_hint[2] = "Gasta %d de carvão da base: %s." % [room, "o que falta fica um terço mais rápido" if room + int(work["coal"]) >= int(work["left"]) else "as próximas %d unidades ficam um terço mais rápidas" % (room + int(work["coal"]))]
		stop.disabled = rest <= 0
		stop_hint[2] = "Só falta a unidade que já está na forja: ela vai até o fim." if rest <= 0 \
			else "A unidade que está na forja termina. O material das outras %d volta para a base." % rest)


func _change_forge(action: Callable, slot: int) -> void:
	if _at_forge and action.call(_progress, slot):
		forge_changed.emit()


static func _clock(seconds: float) -> String:
	var total: int = ceili(seconds)
	return "%ds" % total if total < 60 else "%dmin %02ds" % [total / 60, total % 60]


## Mesmo campo numérico para forja e descarte.
static func _quantity_box(max_digits: int) -> LineEdit:
	var box: LineEdit = LineEdit.new()
	box.max_length = max_digits
	box.alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.custom_minimum_size.x = 38
	box.select_all_on_focus = true
	box.context_menu_enabled = false
	return box


static func _keep_digits(box: LineEdit, typed: String) -> String:
	var digits: String = ""
	for letter: String in typed:
		if letter >= "0" and letter <= "9":
			digits += letter
	if digits != typed:
		box.text = digits
		box.caret_column = digits.length()
	return digits


## Caixa para digitar a quantidade; só aceita algarismos. Passar do que o saldo paga vira o máximo.
func _count_box(recipe: RecipeDefinition) -> LineEdit:
	var box: LineEdit = _quantity_box(4)
	box.text_changed.connect(func(typed: String) -> void:
		var digits: String = _keep_digits(box, typed)
		if digits.to_int() > 0:
			_amounts[recipe.id] = digits.to_int())
	box.text_submitted.connect(func(_text: String) -> void: box.release_focus())
	box.focus_exited.connect(func() -> void:
		_amounts[recipe.id] = _amount(recipe)
		box.text = str(_amount(recipe)))
	return box


func _recipe_row(recipe: RecipeDefinition) -> void:
	var row: HBoxContainer = _row()
	_hints.append([row, recipe.display_name, recipe.description])
	row.add_child(UiStyle.icon(recipe.icon))
	var text: VBoxContainer = _two_lines(recipe.display_name, "")
	row.add_child(text)
	var tags: Dictionary[StringName, Label] = {}
	for item: ItemDefinition in ItemCatalog.ALL:
		if recipe.inputs.has(item.id):
			tags[item.id] = _item_tag(row, item)
	var fuel: Label = _item_tag(row, ItemCatalog.find(Forge.COAL))
	var less: Button = UiStyle.button("-", func() -> void: _amounts[recipe.id] = maxi(_amount(recipe) - 1, 1))
	var count: LineEdit = _count_box(recipe)
	var more: Button = UiStyle.button("+", func() -> void: _amounts[recipe.id] = _amount(recipe) + 1)
	var most: Button = UiStyle.button("Máx", func() -> void: _amounts[recipe.id] = Forge.affordable(_progress, recipe, _use_coal))
	var go: Button = UiStyle.button("Forjar", forge.bind(recipe))
	for part: Control in [less, count, more, most, go]:
		part.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(part)
	_live.append(func() -> void:
		var amount: int = _amount(recipe)
		var limit: int = Forge.affordable(_progress, recipe, _use_coal)
		(text.get_child(1) as Label).text = "%s no total" % _clock(Forge.seconds(recipe, _use_coal) * amount)
		for item_id: StringName in tags:
			tags[item_id].text = str(int(recipe.inputs[item_id]) * amount)
			tags[item_id].add_theme_color_override("font_color", UiStyle.TEXT if _progress.stored(item_id) >= int(recipe.inputs[item_id]) * amount else UiStyle.BAD)
		(fuel.get_parent() as Control).visible = _use_coal
		fuel.text = str(amount)
		fuel.add_theme_color_override("font_color", UiStyle.TEXT if _progress.stored(Forge.COAL) >= amount else UiStyle.BAD)
		if not count.has_focus():
			count.text = str(amount)
		less.disabled = amount <= 1
		more.disabled = amount >= limit
		most.disabled = amount >= limit
		go.disabled = limit < 1 or Forge.free_slot(_progress) < 0)


func _tick_live() -> void:
	for update: Callable in _live:
		update.call()


func _upgrade_row(upgrade: UpgradeDefinition) -> void:
	var level: int = _progress.level(upgrade.id)
	var maxed: bool = level >= upgrade.max_level()
	var shown: bool = _progress.is_next_known(upgrade)
	var row: HBoxContainer = _row()
	row.add_child(UiStyle.icon(upgrade.icon_at(level + 1 if shown else level)))
	var effect: String = "%s: %s" % [upgrade.effect_label, upgrade.value_text(level)]
	if not maxed and shown:
		effect += " → " + upgrade.value_text(level + 1)
	row.add_child(_two_lines("%s  (nível %d/%d)" % [upgrade.name_at(mini(level + 1, upgrade.max_level()) if shown else level), level, upgrade.max_level()], effect))
	row.set_meta(&"upgrade", upgrade)
	_hints.append([row, upgrade.display_name, upgrade.description])
	if maxed:
		row.add_child(UiStyle.label("Máximo", UiStyle.ACCENT))
		return
	if not shown:
		row.add_child(UiStyle.label("Falta achar um material", UiStyle.MUTED))
		return
	_cost(row, upgrade.costs[level])
	var button: Button = UiStyle.button("Comprar", buy.bind(upgrade))
	button.disabled = not _progress.can_buy(upgrade)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(button)


# Descrição ao passar o mouse, com a fonte e a escala do jogo (a dica padrão do Godot não segue nenhuma das duas).
func _build_hint() -> void:
	var opaque: StyleBoxFlat = UiStyle.box(Color("1d1728"), UiStyle.ACCENT, 6)
	_hint.add_theme_stylebox_override("panel", opaque)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.visible = false
	var body: VBoxContainer = VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_child(body)
	body.add_child(_hint_title)
	_hint_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_text.custom_minimum_size.x = HINT_WIDTH
	body.add_child(_hint_text)
	_root.add_child(_hint)


func _process(_delta: float) -> void:
	if visible:
		_tick_live()
		point_at(_root.get_local_mouse_position())


## Mostra o nome do item ou a descrição da linha sob o ponto, sem sair da tela.
func point_at(mouse: Vector2) -> void:
	var target: Array = []
	if _area(_scroll).has_point(mouse):
		for entry: Array in _hints:
			if (entry[0] as Control).is_visible_in_tree() and _area(entry[0]).has_point(mouse):
				target = entry
	_hint.visible = not target.is_empty()
	if target.is_empty():
		return
	_hint_title.text = target[1]
	_hint_text.text = target[2]
	_hint_text.visible = target[2] != ""
	_hint.size = Vector2.ZERO  # encolhe até o texto
	var spot: Vector2 = mouse + Vector2(10, 12)
	if spot.y + _hint.size.y > _root.size.y:
		spot.y = mouse.y - _hint.size.y - 6.0
	_hint.position = spot.clamp(Vector2.ZERO, (_root.size - _hint.size).max(Vector2.ZERO)).round()


# Retângulo do controle nas coordenadas da raiz.
func _area(control: Control) -> Rect2:
	return Rect2(control.global_position - _root.global_position, control.size)


# Categorias na ordem em que aparecem no catálogo.
static func _categories(definitions: Array) -> Array[String]:
	var result: Array[String] = []
	for definition: Resource in definitions:
		if not result.has(definition.get("category")):
			result.append(definition.get("category"))
	return result


func _heading(text: String) -> void:
	_rows.add_child(UiStyle.label(text.to_upper(), UiStyle.ACCENT))


func _row() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.custom_minimum_size.y = ROW.y
	_rows.add_child(row)
	return row


func _cell(text: String, width: float, right: bool, color: Color = UiStyle.TEXT) -> Label:
	var cell: Label = UiStyle.label(text, color)
	cell.custom_minimum_size.x = width
	cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT
	return cell


func _fit() -> void:
	var area: Vector2 = UiStyle.fit(self, _root)
	var reserved: float = 110.0 if _discard_bar.visible else 76.0
	_scroll.custom_minimum_size = Vector2(ROW.x + 12.0, minf(area.y - reserved, 270.0))


func _input(event: InputEvent) -> void:
	# Clicar fora da caixa de quantidade confirma o que foi digitado.
	var typing: LineEdit = get_viewport().gui_get_focus_owner() as LineEdit
	if visible and typing != null and event is InputEventMouseButton and event.pressed and not _area(typing).has_point(_root.get_local_mouse_position()):
		typing.release_focus()
	var key: InputEventKey = event as InputEventKey
	if visible and key != null and key.pressed and not key.echo and key.physical_keycode in [KEY_ESCAPE, KEY_E]:
		close()
		get_viewport().set_input_as_handled()
