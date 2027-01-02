class_name UpgradeCatalog
extends RefCounted

const ALL: Array[UpgradeDefinition] = [
	preload("res://resources/upgrades/copper_pickaxe.tres"),
	preload("res://resources/upgrades/boots.tres"),
	preload("res://resources/upgrades/backpack.tres"),
	preload("res://resources/upgrades/lantern.tres"),
	preload("res://resources/upgrades/gloves.tres"),
	preload("res://resources/upgrades/amulet.tres"),
	preload("res://resources/upgrades/helmet.tres"),
	preload("res://resources/upgrades/visor.tres"),
	preload("res://resources/upgrades/forge.tres"),
	preload("res://resources/upgrades/forge_radio.tres"),
	preload("res://resources/upgrades/elevator.tres"),
	preload("res://resources/upgrades/instruments.tres"),
]


static func find(upgrade_id: StringName) -> UpgradeDefinition:
	for upgrade: UpgradeDefinition in ALL:
		if upgrade.id == upgrade_id:
			return upgrade
	return null
