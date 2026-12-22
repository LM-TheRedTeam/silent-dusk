class_name SDLodgingInventory
extends RefCounted
const ITEMS: Array[StringName] = [&"WATER", &"BANDAGE", &"FOOD", &"BATTERY", &"PIPE"]
const CAPACITY: float = 8.0
const WEIGHTS: Dictionary = {&"WATER":0.6,&"BANDAGE":0.1,&"FOOD":0.25,&"BATTERY":0.1,&"PIPE":1.4}
var items: Dictionary = {}
var pipe_durability: int = 0
var pipe_equipped: bool = false
var collected: Dictionary = {}

func collect(id: StringName, item: StringName) -> bool:
	if id.is_empty() or item not in ITEMS or collected.has(id) or weight()+float(WEIGHTS.get(item,0.0)) > CAPACITY:
		return false
	collected[id] = true
	items[item] = count(item) + 1
	if item == &"PIPE":
		pipe_durability = 100
	return true

func count(item: StringName) -> int:
	return int(items.get(item, 0))

func consume(item: StringName) -> bool:
	if count(item) <= 0:
		return false
	items[item] = count(item) - 1
	return true


func weight() -> float:
	var result: float = 0.0
	for item: StringName in ITEMS:
		result += count(item)*float(WEIGHTS[item])
	return result

func toggle_pipe() -> bool:
	if count(&"PIPE") <= 0 or pipe_durability <= 0:
		return false
	pipe_equipped = not pipe_equipped
	return true

func wear_pipe() -> void:
	pipe_durability = maxi(0,pipe_durability-20)
	if pipe_durability == 0:
		pipe_equipped = false
		consume(&"PIPE")
