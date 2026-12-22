class_name SDEvidenceJournal
extends PanelContainer

var entries: ItemList
var detail: Label
var ids: Array = []
var catalog: Dictionary = {}

func _ready() -> void:
	var stack: VBoxContainer = VBoxContainer.new()
	add_child(stack)
	stack.add_child(SDUI.label(tr("JOURNAL"), 27, Color("#e5cba0")))
	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 18)
	stack.add_child(columns)
	entries = ItemList.new()
	entries.custom_minimum_size = Vector2(235, 295)
	entries.add_theme_font_override("font", SDUI.BODY)
	entries.add_theme_font_size_override("font_size", 16)
	columns.add_child(entries)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(412, 295)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(scroll)
	detail = SDUI.label("", 17)
	detail.custom_minimum_size = Vector2(390, 0)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scroll.add_child(detail)
	entries.item_selected.connect(_select)
	stack.add_child(SDUI.label(tr("JOURNAL_CLOSE"), 14, Color("#c7ae79")))
	hide()

func open_records(records: Dictionary) -> void:
	catalog = records.duplicate()
	ids = catalog.keys()
	entries.clear()
	for id: StringName in ids:
		entries.add_item(tr(catalog[id]))
	detail.text = tr("JOURNAL_EMPTY")
	if not ids.is_empty():
		entries.select(0)
		_select(0)
	show()
	entries.grab_focus()

func _select(index: int) -> void:
	if index >= 0 and index < ids.size():
		detail.text = tr(catalog[ids[index]]) + "\n\n" + tr(ids[index])
