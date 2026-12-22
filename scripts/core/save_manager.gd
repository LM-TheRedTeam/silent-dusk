class_name SDSaveManager
extends RefCounted
const SCHEMA: int = 1
static var path: String = "user://survival_slot.cfg"
static func write(data: Dictionary) -> bool:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("save","schema",SCHEMA)
	cfg.set_value("save","state",data)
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
	return data
