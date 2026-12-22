class_name SDUI
extends RefCounted

const DISPLAY: Font = preload("res://assets/fonts/BarlowCondensed-Bold.ttf")
const BODY: Font = preload("res://assets/fonts/SpaceGrotesk-Regular.ttf")

static func button(key: StringName, size: Vector2 = Vector2(280, 37)) -> Button:
	var b: Button = Button.new()
	b.text = TranslationServer.translate(key)
	b.custom_minimum_size = size
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", DISPLAY)
	b.add_theme_font_size_override("font_size", 23)
	b.add_theme_color_override("font_color", Color("#e4e7dc"))
	b.add_theme_color_override("font_hover_color", Color("#ffffff"))
	b.add_theme_color_override("font_pressed_color", Color("#e0bf89"))
	b.add_theme_color_override("font_disabled_color", Color("#7d8989"))
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box: StyleBoxFlat = StyleBoxFlat.new()
		box.bg_color = Color(0.045, 0.055, 0.10, 0.38)
		box.content_margin_left = 14
		box.content_margin_right = 12
		box.border_width_left = 2
		box.border_width_bottom = 1
		box.border_color = Color("#665b59")
		if state in ["hover", "focus", "pressed"]:
			box.bg_color = Color(0.29, 0.20, 0.21, 0.94)
			box.border_color = Color("#f2b56c")
		elif state == "disabled":
			box.bg_color = Color(0.07, 0.08, 0.12, 0.25)
		b.add_theme_stylebox_override(state, box)
	return b

static func label(value: String, size: int, tint: Color = Color("#e4e7dc")) -> Label:
	var l: Label = Label.new()
	l.text = value
	l.add_theme_font_override("font", BODY)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", tint)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l
