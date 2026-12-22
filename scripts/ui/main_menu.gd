extends Control

@onready var content: VBoxContainer = $Margin/Content
@onready var heading: Label = $Margin/Content/Heading
@onready var subtitle: Label = $Margin/Content/Subtitle
@onready var tagline: Label = $Margin/Content/Tagline
@onready var options: VBoxContainer = $Margin/Content/Options
@onready var version_label: Label = $Version

func _ready() -> void:
	App.language_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	heading.text = "SILENT DUSK"
	subtitle.text = tr("MENU_SUBTITLE")
	tagline.text = tr("TAGLINE")
	version_label.text = tr("PROTOTYPE")
	_show_main()

func _clear_options() -> void:
	for child: Node in options.get_children():
		options.remove_child(child)
		child.queue_free()

func _add_button(key: StringName, callback: Callable, disabled: bool = false) -> Button:
	var b: Button = SDUI.button(key)
	b.disabled = disabled
	if disabled:
		b.tooltip_text = tr("SAVE_UNAVAILABLE")
	options.add_child(b)
	if not disabled:
		b.pressed.connect(callback)
	return b

func _show_main() -> void:
	_clear_options()
	_add_button(&"MENU_CONTINUE", Callable(), true)
	var start: Button = _add_button(&"MENU_NEW", _start)
	_add_button(&"MENU_LOAD", Callable(), true)
	_add_button(&"MENU_SETTINGS", _show_settings)
	_add_button(&"MENU_GUIDE", func() -> void: _show_text(&"GUIDE_BODY"))
	_add_button(&"MENU_CREDITS", func() -> void: _show_text(&"CREDITS_BODY"))
	_add_button(&"MENU_QUIT", func() -> void: get_tree().quit())
	start.grab_focus()

func _start() -> void:
	get_tree().change_scene_to_file("res://scenes/main/game_session.tscn")

func _show_text(key: StringName) -> void:
	_clear_options()
	var label: Label = SDUI.label(tr(key), 16)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(380, 0)
	options.add_child(label)
	_add_button(&"BACK", _show_main).grab_focus()

func _show_settings() -> void:
	_clear_options()
	var lang: Button = _add_button(&"LANGUAGE", func() -> void:
		App.set_language("en" if App.language == "vi" else "vi")
		_show_settings())
	lang.text = tr("LANGUAGE") + ": " + ("Tiếng Việt" if App.language == "vi" else "English")
	var rain: Button = _add_button(&"RAIN", func() -> void:
		App.set_rain(not App.rain_enabled)
		_show_settings())
	rain.text = tr("RAIN") + ": " + tr("ON" if App.rain_enabled else "OFF")
	var screen: Button = _add_button(&"FULLSCREEN", func() -> void:
		App.set_fullscreen(not App.fullscreen)
		_show_settings())
	screen.text = tr("FULLSCREEN") + ": " + tr("ON" if App.fullscreen else "OFF")
	_add_slider(&"BRIGHTNESS", 0.7, 1.35, App.brightness, App.set_brightness)
	_add_slider(&"VOLUME", 0.0, 1.0, App.master_volume, App.set_volume)
	_add_button(&"BACK", _show_main)
	lang.grab_focus()

func _add_slider(key: StringName, minimum: float, maximum: float, value: float, callback: Callable) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_child(SDUI.label(tr(key), 15))
	var slider: HSlider = HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(145, 26)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(callback)
	row.add_child(slider)
	options.add_child(row)
