class_name SDTutorialGuide
extends PanelContainer
signal closed
func _ready() -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#101b1c")
	style.border_color = Color("#b08b5b")
	style.border_width_top = 2
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	add_theme_stylebox_override("panel",style)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation",8)
	add_child(column)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	var heading: Label = SDUI.label(tr("MENU_GUIDE"),26,Color("#e5cba0"))
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	var back: Button = SDUI.button(&"BACK",Vector2(110,34))
	back.pressed.connect(func() -> void: closed.emit())
	header.add_child(back)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0,300)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var lessons: VBoxContainer = VBoxContainer.new()
	lessons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lessons.add_theme_constant_override("separation",10)
	scroll.add_child(lessons)
	for id: StringName in SDTutorialCatalog.IDS:
		var block: VBoxContainer = VBoxContainer.new()
		block.add_theme_constant_override("separation",3)
		lessons.add_child(block)
		var title_text: String = SDTutorialCatalog.title(id)
		if App.tutorial_seen.has(id):
			title_text += "  ·  "+tr("TUTORIAL_SEEN")
		block.add_child(SDUI.label(title_text,18,Color("#e5cba0")))
		block.add_child(SDUI.label("   ".join(SDTutorialCatalog.KEYS[id]),13,Color("#b5c7c2")))
		var desc: Label = SDUI.label(SDTutorialCatalog.body(id),15)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		block.add_child(desc)
		block.add_child(HSeparator.new())
	back.grab_focus()
