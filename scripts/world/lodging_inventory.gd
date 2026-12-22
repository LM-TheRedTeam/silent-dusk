class_name SDLodgingInventory
extends RefCounted
const ITEMS: Array[StringName] = [&"WATER", &"BANDAGE", &"FOOD", &"BATTERY"]
var items: Dictionary = {}
var collected: Dictionary = {}

func collect(id: StringName, item: StringName) -> bool:
	if id.is_empty() or item not in ITEMS or collected.has(id):
		return false
	collected[id] = true
	items[item] = count(item) + 1
	return true

func count(item: StringName) -> int:
	return int(items.get(item, 0))

func consume(item: StringName) -> bool:
	if count(item) <= 0:
		return false
	items[item] = count(item) - 1
	return true
