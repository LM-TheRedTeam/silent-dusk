extends Node

signal language_changed
signal settings_changed

var language: String = "vi"
var rain_enabled: bool = true
var brightness: float = 1.0
var master_volume: float = 0.8
var fullscreen: bool = false
const SETTINGS_PATH: String = "user://settings.cfg"

func _ready() -> void:
	_install_translations()
	_install_input()
	_load_settings()
	load_tutorials()
	_apply_settings()

func _install_translations() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://localization/strings.json"))
	if not raw is Dictionary:
		push_error("Localization data unavailable")
		return
	for locale: String in ["vi", "en"]:
		var catalog: Translation = Translation.new()
		catalog.locale = locale
		for key: String in raw:
			var entry: Dictionary = raw[key]
			catalog.add_message(StringName(key), StringName(entry[locale]))
		TranslationServer.add_translation(catalog)

func _install_input() -> void:
	_map_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], -1.0)
	_map_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], 1.0)
	_map_action("sprint", [KEY_SHIFT], [JOY_BUTTON_RIGHT_SHOULDER])
	_map_action("crouch", [KEY_C, KEY_CTRL], [JOY_BUTTON_B])
	_map_action("interact", [KEY_E], [JOY_BUTTON_A])
	_map_action("flashlight", [KEY_F], [JOY_BUTTON_X])
	_map_action("pause_game", [KEY_ESCAPE], [JOY_BUTTON_START])
	_map_action("preview_time", [KEY_T], [JOY_BUTTON_Y])
	_map_action("journal", [KEY_J], [JOY_BUTTON_BACK])
	_map_action("inventory", [KEY_I], [JOY_BUTTON_LEFT_SHOULDER])
	_map_action("bandage", [KEY_Q], [JOY_BUTTON_RIGHT_STICK])
	_map_action("punch", [KEY_K], [])
	_map_action("push", [KEY_G], [])
	_map_action("dodge", [KEY_SPACE], [JOY_BUTTON_LEFT_STICK])
	var mouse: InputEventMouseButton = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("punch", mouse)
	for entry: Array in [["punch", JOY_AXIS_TRIGGER_RIGHT], ["push", JOY_AXIS_TRIGGER_LEFT]]:
		var trigger: InputEventJoypadMotion = InputEventJoypadMotion.new()
		trigger.axis = entry[1]
		trigger.axis_value = 1.0
		InputMap.action_add_event(entry[0], trigger)

func _map_action(action: StringName, keys: Array, buttons: Array, axis: float = 0.0) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.25)
	for key: int in keys:
		var event: InputEventKey = InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
	for button: int in buttons:
		var event: InputEventJoypadButton = InputEventJoypadButton.new()
		event.button_index = button
		InputMap.action_add_event(action, event)
	if axis != 0.0:
		var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
		event.axis = JOY_AXIS_LEFT_X
		event.axis_value = axis
		InputMap.action_add_event(action, event)

func _load_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		language = str(cfg.get_value("preferences", "language", "vi"))
		if language not in ["vi", "en"]:
			language = "vi"
		rain_enabled = bool(cfg.get_value("preferences", "rain", true))
		brightness = clampf(float(cfg.get_value("preferences", "brightness", 1.0)), 0.7, 1.35)
		master_volume = clampf(float(cfg.get_value("preferences", "volume", 0.8)), 0.0, 1.0)
		fullscreen = bool(cfg.get_value("preferences", "fullscreen", false))

func save_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("preferences", "language", language)
	cfg.set_value("preferences", "rain", rain_enabled)
	cfg.set_value("preferences", "brightness", brightness)
	cfg.set_value("preferences", "volume", master_volume)
	cfg.set_value("preferences", "fullscreen", fullscreen)
	cfg.save(SETTINGS_PATH)

func _apply_settings() -> void:
	TranslationServer.set_locale(language)
	AudioServer.set_bus_mute(0, master_volume <= 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.001)))
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func set_language(locale: String) -> void:
	if locale not in ["vi", "en"]:
		return
	language = locale
	TranslationServer.set_locale(locale)
	save_settings()
	language_changed.emit()

func set_rain(value: bool) -> void:
	rain_enabled = value
	save_settings()
	settings_changed.emit()

func set_brightness(value: float) -> void:
	brightness = clampf(value, 0.7, 1.35)
	save_settings()
	settings_changed.emit()

func set_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	_apply_settings()
	save_settings()

func set_fullscreen(value: bool) -> void:
	fullscreen = value
	_apply_settings()
	save_settings()

var tutorial_seen: Dictionary = {}
var tutorial_path: String = "user://tutorials.cfg"
var pending_save: Dictionary = {}

func load_tutorials() -> void:
	tutorial_seen.clear()
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(tutorial_path) == OK:
		for id: StringName in SDTutorialCatalog.IDS:
			if bool(cfg.get_value("seen",String(id),false)):
				tutorial_seen[id] = true

func mark_tutorial_seen(id: StringName) -> bool:
	if id not in SDTutorialCatalog.IDS or tutorial_seen.has(id):
		return false
	tutorial_seen[id] = true
	var cfg: ConfigFile = ConfigFile.new()
	for key: StringName in tutorial_seen:
		cfg.set_value("seen",String(key),true)
	cfg.save(tutorial_path)
	return true
