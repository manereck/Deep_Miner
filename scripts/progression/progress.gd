class_name Progress
extends RefCounted
## O que é permanente: itens protegidos, melhorias e recorde. A gravação fica no SaveService.

var storage: Dictionary[StringName, int] = {}
var upgrades: Dictionary[StringName, int] = {}  # id -> nível
var journal: Dictionary = {}  # checkpoint dos registros da campanha
var max_depth: int = 0
var forges: Array[Dictionary] = []  # trabalhos em andamento (ver Forge)
var elevator_found: bool = false  # já mexeu no elevador lá embaixo
var known: Dictionary[StringName, bool] = {}  # itens e cristais que o jogador já pegou alguma vez
var known_guessed: bool = false  # save de antes desta lista: ela foi deduzida do que o jogador tem
var mine: Dictionary = {}  # a mina atual, como está no save (ver MineSave); vazia = criar outra

var bank: int:  # cobre protegido
	get:
		return stored(&"copper")
	set(value):
		storage[&"copper"] = value
var bank_iron: int:
	get:
		return stored(&"iron")
	set(value):
		storage[&"iron"] = value
var pickaxe_level: int:
	get:
		return level(&"copper_pickaxe")
	set(value):
		upgrades[&"copper_pickaxe"] = value
var has_boots: bool:
	get:
		return level(&"boots") > 0
	set(value):
		upgrades[&"boots"] = 1 if value else 0


func stored(item_id: StringName) -> int:
	return storage.get(item_id, 0)


func level(upgrade_id: StringName) -> int:
	return upgrades.get(upgrade_id, 0)


func deposit(inventory: Inventory) -> void:
	for item_id: StringName in ItemCatalog.ids():
		storage[item_id] = stored(item_id) + inventory.remove(item_id, inventory.count(item_id))


## Bônus ancestral em pontos percentuais. Arredonda a retenção por recurso.
func apply_defeat(inventory: Inventory, bonus_percent: int = 0) -> Dictionary[StringName, int]:
	var lost: Dictionary[StringName, int] = {}
	var retention: int = clampi(roundi(stat(&"amulet")) + bonus_percent, 0, 80)
	for item_id: StringName in ItemCatalog.ids():
		var amount: int = inventory.count(item_id)
		@warning_ignore("integer_division")
		var kept: int = amount * retention / 100
		lost[item_id] = inventory.remove(item_id, amount - kept)
	return lost


func can_pay(cost: Dictionary) -> bool:
	return cost.keys().all(func(item_id: StringName) -> bool: return stored(item_id) >= cost[item_id])


func _pay(cost: Dictionary) -> void:
	for item_id: StringName in cost:
		storage[item_id] = stored(item_id) - cost[item_id]


## Feito na hora, sem forja (a bússola).
func craft(recipe: RecipeDefinition) -> bool:
	if not recipe.is_valid() or recipe.seconds > 0.0 or not can_pay(recipe.inputs):
		return false
	_pay(recipe.inputs)
	storage[recipe.output] = stored(recipe.output) + 1
	return true


## Devolve true na primeira vez.
func learn(item_id: StringName) -> bool:
	if known.has(item_id):
		return false
	known[item_id] = true
	return true


## Já pegou o item, ou tudo o que é preciso para fazê-lo na forja.
func knows(item_id: StringName) -> bool:
	if known.has(item_id) or stored(item_id) > 0:
		return true
	return RecipeCatalog.FORGE.any(func(recipe: RecipeDefinition) -> bool: return recipe.output == item_id and knows_all(recipe.inputs))


func knows_all(cost: Dictionary) -> bool:
	return cost.keys().all(knows)


## Para saves antigos: o que está guardado, na mochila ou na forja e o que já foi gasto em melhorias.
func guess_known() -> void:
	known_guessed = true
	for item_id: StringName in storage:
		if stored(item_id) > 0:
			learn(item_id)
	for item_id: String in mine.get("bag", {}):
		learn(StringName(item_id))
	for work: Dictionary in forges:
		if not work.is_empty():
			_learn_inputs(RecipeCatalog.find(StringName(work["recipe"])))
	for upgrade: UpgradeDefinition in UpgradeCatalog.ALL:
		for paid: int in level(upgrade.id):
			for item_id: StringName in upgrade.costs[paid]:
				learn(item_id)
	for recipe: RecipeDefinition in RecipeCatalog.FORGE:
		if known.has(recipe.output):
			_learn_inputs(recipe)


func _learn_inputs(recipe: RecipeDefinition) -> void:
	for item_id: StringName in recipe.inputs:
		learn(item_id)


## A melhoria aparece na loja quando o jogador conhece os materiais; o elevador, depois de mexer nele lá embaixo.
func is_offered(upgrade: UpgradeDefinition) -> bool:
	if upgrade.id == &"elevator":
		return elevator_found
	return level(upgrade.id) > 0 or knows_all(upgrade.costs[0])


## O próximo nível já pode ser mostrado?
func is_next_known(upgrade: UpgradeDefinition) -> bool:
	var next: int = level(upgrade.id)
	return next >= upgrade.max_level() or upgrade.id == &"elevator" or knows_all(upgrade.costs[next])


func can_buy(upgrade: UpgradeDefinition) -> bool:
	if not is_offered(upgrade):
		return false
	if not upgrade.is_valid() or UpgradeCatalog.find(upgrade.id) == null or level(upgrade.id) >= upgrade.max_level():
		return false
	return can_pay(upgrade.costs[level(upgrade.id)])


func buy(upgrade: UpgradeDefinition) -> bool:
	if not can_buy(upgrade):
		return false
	_pay(upgrade.costs[level(upgrade.id)])
	upgrades[upgrade.id] = level(upgrade.id) + 1
	return true


func stat(upgrade_id: StringName) -> float:
	return UpgradeCatalog.find(upgrade_id).values[level(upgrade_id)]


func capacity() -> int:
	return int(stat(&"backpack"))


func damage_per_second() -> float:
	return stat(&"copper_pickaxe")


## height em blocos, desde o ponto mais alto.
func fall_damage(height: float) -> int:
	return roundi(FallDamage.for_height(height) * stat(&"boots"))
