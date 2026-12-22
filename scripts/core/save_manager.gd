class_name SDSaveManager
extends RefCounted
const SCHEMA: int = 1
const STREET_LAYOUT: int = 2
const STREET_EXPANSION: float = 4.0 / 3.0
static var path: String = "user://survival_slot.cfg"
static func write(data: Dictionary) -> bool:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("save","schema",SCHEMA)
	var snapshot: Dictionary = data.duplicate(true)
	snapshot["street_layout"] = STREET_LAYOUT
	cfg.set_value("save","state",snapshot)
	var tmp: String = path+".tmp"
	if cfg.save(tmp) != OK:
		return false
	var dest: String = ProjectSettings.globalize_path(path)
	var staged: String = ProjectSettings.globalize_path(tmp)
	# Rename in the same directory; retain previous good save as backup.
	if FileAccess.file_exists(path):
		if DirAccess.copy_absolute(dest,dest+".bak") != OK:
			return false
	return DirAccess.rename_absolute(staged,dest) == OK
static func read() -> Dictionary:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(path) != OK or int(cfg.get_value("save","schema",0)) != SCHEMA:
		return {}
	var raw: Variant = cfg.get_value("save","state",{})
	if not raw is Dictionary:
		return {}
	var data: Dictionary = raw
	if StringName(str(data.get("area",""))) not in [&"rental_room",&"corridor",&"room04",&"reception",&"street"]:
		return {}
	for key: String in ["inventory","collected","evidence","walker","needs"]:
		if not data.get(key) is Dictionary:
			return {}
	if not data.get("position") is Vector2 or not (data["position"] as Vector2).is_finite():
		return {}
	if int(data.get("health",0)) <= 0 or int(data.get("health",0)) > 100:
		return {}
	for item: Variant in data["inventory"]:
		if StringName(str(item)) not in SDLodgingInventory.ITEMS or not data["inventory"][item] is int or int(data["inventory"][item]) < 0 or int(data["inventory"][item]) > 100:
			return {}
	return migrate_street_layout(data)

## Old saves use the original 3520px street grid. Keep their semantic location.
static func migrate_street_layout(source: Dictionary) -> Dictionary:
	var data: Dictionary = source.duplicate(true)
	if int(data.get("street_layout", 1)) >= STREET_LAYOUT:
		return data
	if StringName(str(data.get("area", ""))) == &"street" and data.get("position") is Vector2:
		var pos: Vector2 = data["position"]
		data["position"] = Vector2(pos.x * STREET_EXPANSION, pos.y)
	var memory: Variant = data.get("street_walker", {})
	if memory is Dictionary:
		for key: String in ["x", "last_known"]:
			if memory.has(key):
				memory[key] = float(memory[key]) * STREET_EXPANSION
		data["street_walker"] = memory
	data["street_layout"] = STREET_LAYOUT
	return data
