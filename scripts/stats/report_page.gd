class_name ReportPage
extends RefCounted
## Monta a página do relatório: caminhos, estatísticas e os desenhos do jogo em um arquivo só, que não usa a internet.

const TEMPLATE: String = "res://assets/reports/caminhos.html"
const ART: Dictionary[String, String] = {
	"ceu": "world/sky", "estrelas": "world/stars", "serra_longe": "world/hills_far", "serra_perto": "world/hills_near",
	"casa": "world/base", "tabuas": "world/platform", "elevador": "structures/elevator_top", "elevador_quebrado": "structures/elevator_top_broken",
	"parede_mina": "world/wall_mine", "parede_cristal": "world/wall_crystal", "parede_complexo": "world/wall_complex",
	"parede_golden": "world/wall_golden", "bloco_terra": "blocks/dirt", "bloco_pedra": "blocks/stone",
	"bloco_metal": "blocks/metal_wall", "bloco_golden": "blocks/golden_rock", "grama": "blocks/grass",
}


static func write(path: String, trips: Array, stats: GameStats, progress: Progress) -> bool:
	var page: String = FileAccess.get_file_as_string(TEMPLATE)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if page == "" or file == null:
		return false
	file.store_string(page.replace("/*JOGO*/{}", _json(_game(stats, progress))).replace("/*DADOS*/[]", _json(trips)))
	return true


static func _game(stats: GameStats, progress: Progress) -> Dictionary:
	var items: Array = []
	for definition: Resource in ItemCatalog.ALL + ConsumableCatalog.ALL + [RecipeCatalog.COMPASS]:
		var id: StringName = definition.get("output") if definition is RecipeDefinition else definition.get("id")
		items.append({"id": id, "nome": definition.get("display_name"), "icone": _png(definition.get("icon")), "base": progress.stored(id)})
	var upgrades: Dictionary = {}
	for upgrade: UpgradeDefinition in UpgradeCatalog.ALL:
		var levels: Array = range(upgrade.max_level() + 1)
		upgrades[upgrade.id] = {"nivel": progress.level(upgrade.id), "maximo": upgrade.max_level(),
			"nomes": levels.map(upgrade.name_at), "icones": levels.map(func(level: int) -> String: return _png(upgrade.icon_at(level)))}
	var blocks: Dictionary = {}
	for key: String in stats.counters:
		var block: String = "res://resources/blocks/%s.tres" % key.trim_prefix("blocos.")
		if key.begins_with("blocos.") and ResourceLoader.exists(block):
			var definition: BlockDefinition = load(block)
			blocks[definition.id] = {"nome": definition.display_name, "icone": _png(definition.texture, Rect2i(0, 0, 16, 16))}
	var art: Dictionary = {}
	for key: String in ART:
		art[key] = _png(load("res://assets/sprites/%s.png" % ART[key]))
	art["forja"] = _png(ForgeView.FORGE, Rect2i(0, 0, ForgeView.FORGE.get_width() / ForgeView.FRAMES * 2, ForgeView.FORGE.get_height()))
	art["mineiro"] = _miner()
	return {"versao": str(ProjectSettings.get_setting("application/config/version")), "dev": DevMode.active,
		"schema": GameStats.VERSION, "contexto": stats.context,
		"quando": Time.get_datetime_string_from_system(false, true), "tempo": stats.play_time, "parcial": stats.partial,
		"recorde": progress.max_depth, "contadores": stats.counters, "compras": stats.upgrades, "expedicoes": stats.trips,
		"forjas": Forge.slots(progress), "itens": items, "melhorias": upgrades, "blocos": blocks, "arte": art}


static func _miner() -> String:
	var legs: Image = PlayerSprite.LEGS.get_image()
	var body: Image = (load("res://assets/sprites/player/miner.png") as Texture2D).get_image()
	var side: int = legs.get_height()
	var result: Image = Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	for part: Image in [legs, body]:
		part.convert(Image.FORMAT_RGBA8)
		result.blend_rect(part, Rect2i(0, 0, side, side), Vector2i.ZERO)
	return Marshalls.raw_to_base64(result.save_png_to_buffer())


static func _png(texture: Texture2D, part: Rect2i = Rect2i()) -> String:
	if texture == null:
		return ""
	var image: Image = texture.get_image()
	if part.has_area():
		image = image.get_region(part)
	return Marshalls.raw_to_base64(image.save_png_to_buffer())


# O texto vai dentro de um <script>: nenhum dado pode fechar a marca.
static func _json(data: Variant) -> String:
	return JSON.stringify(data).replace("<", "\\u003c")
