class_name Forge
extends RefCounted
## Regras da forja, sem nós. O material sai da base ao começar; cada unidade pronta volta sozinha para a base.
## Um trabalho é {"recipe", "left", "elapsed", "coal"}; vazio quando a forja está livre.
## `coal` é quantas das unidades que faltam têm carvão; elas são feitas primeiro.

const COAL_FACTOR: float = 2.0 / 3.0  # com carvão, um terço mais rápida
const COAL: StringName = &"coal"


static func slots(progress: Progress) -> int:
	return int(progress.stat(&"forge"))


static func job(progress: Progress, slot: int) -> Dictionary:
	return progress.forges[slot] if slot < progress.forges.size() else {}


static func free_slot(progress: Progress) -> int:
	for slot: int in slots(progress):
		if job(progress, slot).is_empty():
			return slot
	return -1


static func seconds(recipe: RecipeDefinition, coal: bool) -> float:
	return recipe.seconds * (COAL_FACTOR if coal else 1.0)


## Quantas unidades o saldo da base paga.
static func affordable(progress: Progress, recipe: RecipeDefinition, coal: bool) -> int:
	var most: int = progress.stored(COAL) if coal else SaveService.MAX_VALUE
	for item_id: StringName in recipe.inputs:
		most = mini(most, progress.stored(item_id) / int(recipe.inputs[item_id]))
	return most


static func start(progress: Progress, recipe: RecipeDefinition, amount: int, coal: bool) -> bool:
	var slot: int = free_slot(progress)
	if slot < 0 or amount < 1 or recipe.seconds <= 0.0 or amount > affordable(progress, recipe, coal):
		return false
	for item_id: StringName in recipe.inputs:
		progress.storage[item_id] = progress.stored(item_id) - int(recipe.inputs[item_id]) * amount
	if coal:
		progress.storage[COAL] = progress.stored(COAL) - amount
	while progress.forges.size() <= slot:
		progress.forges.append({})
	progress.forges[slot] = {"recipe": String(recipe.id), "left": amount, "elapsed": 0.0, "coal": amount if coal else 0}
	return true


## Quantos carvões ainda podem entrar neste trabalho.
static func coal_room(progress: Progress, slot: int) -> int:
	var work: Dictionary = job(progress, slot)
	return 0 if work.is_empty() else mini(int(work["left"]) - int(work["coal"]), progress.stored(COAL))


## Põe carvão no meio do trabalho, até onde o saldo der. A unidade em andamento mantém o quanto já avançou.
static func add_coal(progress: Progress, slot: int) -> bool:
	var amount: int = coal_room(progress, slot)
	if amount <= 0:
		return false
	var work: Dictionary = progress.forges[slot]
	if int(work["coal"]) == 0:
		work["elapsed"] = float(work["elapsed"]) * COAL_FACTOR
	work["coal"] = int(work["coal"]) + amount
	progress.storage[COAL] = progress.stored(COAL) - amount
	return true


## Cancela o que ainda não começou: a unidade em andamento termina e o material das outras volta para a base.
static func cancel(progress: Progress, slot: int) -> bool:
	var work: Dictionary = job(progress, slot)
	if work.is_empty() or int(work["left"]) <= 1:
		return false
	var recipe: RecipeDefinition = RecipeCatalog.find(StringName(work["recipe"]))
	for item_id: StringName in recipe.inputs:
		progress.storage[item_id] = progress.stored(item_id) + int(recipe.inputs[item_id]) * (int(work["left"]) - 1)
	var kept: int = mini(int(work["coal"]), 1)
	progress.storage[COAL] = progress.stored(COAL) + int(work["coal"]) - kept
	work["coal"] = kept
	work["left"] = 1
	return true


## Avança todas e devolve o que ficou pronto: id do item -> quantidade.
static func tick(progress: Progress, delta: float) -> Dictionary[StringName, int]:
	var done: Dictionary[StringName, int] = {}
	for slot: int in progress.forges.size():
		var work: Dictionary = progress.forges[slot]
		if work.is_empty():
			continue
		var recipe: RecipeDefinition = RecipeCatalog.find(StringName(work["recipe"]))
		work["elapsed"] = float(work["elapsed"]) + delta
		while int(work["left"]) > 0 and float(work["elapsed"]) >= unit_seconds(work):
			work["elapsed"] = float(work["elapsed"]) - unit_seconds(work)
			work["left"] = int(work["left"]) - 1
			work["coal"] = maxi(int(work["coal"]) - 1, 0)
			progress.storage[recipe.output] = progress.stored(recipe.output) + 1
			done[recipe.output] = done.get(recipe.output, 0) + 1
		if int(work["left"]) <= 0:
			progress.forges[slot] = {}
	return done


static func time_left(work: Dictionary) -> float:
	if work.is_empty():
		return 0.0
	var recipe: RecipeDefinition = RecipeCatalog.find(StringName(work["recipe"]))
	var fast: int = int(work["coal"])
	return seconds(recipe, true) * fast + seconds(recipe, false) * (int(work["left"]) - fast) - float(work["elapsed"])


## Duração da unidade em andamento.
static func unit_seconds(work: Dictionary) -> float:
	return seconds(RecipeCatalog.find(StringName(work["recipe"])), int(work["coal"]) > 0)


## Trabalho lido do save: null se algo não fizer sentido.
static func parse(raw: Variant) -> Variant:
	if not raw is Dictionary:
		return null
	if raw.is_empty():
		return {}
	var recipe: RecipeDefinition = RecipeCatalog.find(StringName(str(raw.get("recipe", ""))))
	var elapsed: Variant = raw.get("elapsed")
	if recipe == null or not SaveService.is_count(raw.get("left"), 1):
		return null
	var coal: Variant = raw.get("coal")
	if coal is bool:  # até a 1.4.0-alpha.1 era sim ou não para o trabalho todo
		coal = int(raw["left"]) if coal else 0
	if not SaveService.is_count(coal, 0) or int(coal) > int(raw["left"]) \
			or not (elapsed is float or elapsed is int) or not is_finite(elapsed) or elapsed < 0.0:
		return null
	return {"recipe": String(recipe.id), "left": int(raw["left"]), "elapsed": float(elapsed), "coal": int(coal)}
