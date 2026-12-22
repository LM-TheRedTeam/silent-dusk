class_name SDHUD
extends CanvasLayer

var location: Label
var period: Label
var prompt: Label
var note: PanelContainer
var note_body: Label
var pause_panel: PanelContainer
var fade: ColorRect
var intro: Label
var chapter_title: Label
var tutorial_panel: PanelContainer
var tutorial_title: Label
var tutorial_body: Label
var tutorial_keys: HBoxContainer
var tutorial_queue: Array[StringName] = []
var tutorial_active: StringName = &""
var tutorial_remaining: float = 0.0
var guide: SDTutorialGuide
var needs_label: Label
var bag_needs: Label
signal save_requested
signal use_food_requested
signal use_water_requested
signal equip_requested
signal rest_requested
signal resume_requested
signal menu_requested
var note_open: bool = false
var journal: SDEvidenceJournal
var note_title: Label
var bag: PanelContainer
var bag_text: Label
var status: Label
var goal: Label
var health_label: Label
var stamina_label: Label
var stamina_bar: ProgressBar
var defeat: PanelContainer
var status_tween: Tween
signal retry_requested

func _ready() -> void:
	var root: Control = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	location = SDUI.label("", 17, Color("#ecdfc0"))
	location.position = Vector2(24, 20)
	root.add_child(location)
	location.hide()
	period = SDUI.label("", 12, Color("#c1cdca"))
	period.position = Vector2(24, 47)
	root.add_child(period)
	period.hide()
	intro = SDUI.label("", 17)
	intro.position = Vector2(180, 402)
	intro.size = Vector2(600, 46)
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.custom_minimum_size = Vector2(600, 0)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(intro)
	chapter_title = SDUI.label("",36,Color("#f1d8ac"))
	chapter_title.position = Vector2(180, 74)
	chapter_title.size = Vector2(600, 60)
	chapter_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(chapter_title)
	chapter_title.hide()
	prompt = SDUI.label("", 18)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.position = Vector2(160, 482)
	prompt.size = Vector2(640, 40)
	root.add_child(prompt)
	note = _panel(Vector2(190, 92), Vector2(580, 200))
	var box: VBoxContainer = VBoxContainer.new()
	note.add_child(box)
	note_title = SDUI.label("", 24, Color("#e5cba0"))
	box.add_child(note_title)
	note_body = SDUI.label("", 18)
	note_body.custom_minimum_size = Vector2(524, 0)
	note_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(note_body)
	box.add_child(SDUI.label(tr("CLOSE_NOTE"), 15, Color("#c7ae79")))
	root.add_child(note)
	note.hide()
	journal = SDEvidenceJournal.new()
	journal.position = Vector2(116, 65)
	var journal_style: StyleBoxFlat = note.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	journal.add_theme_stylebox_override("panel", journal_style)
	root.add_child(journal)
	pause_panel = _panel(Vector2(325, 104), Vector2(310, 320))
	var pause_box: VBoxContainer = VBoxContainer.new()
	pause_panel.add_child(pause_box)
	pause_box.add_child(SDUI.label(tr("PAUSED"), 28))
	var resume: Button = SDUI.button(&"RESUME")
	resume.pressed.connect(func() -> void: resume_requested.emit())
	pause_box.add_child(resume)
	var save_button: Button = SDUI.button(&"SAVE_GAME")
	save_button.pressed.connect(func() -> void: save_requested.emit())
	pause_box.add_child(save_button)
	var guide_button: Button = SDUI.button(&"MENU_GUIDE")
	guide_button.pressed.connect(show_guide)
	pause_box.add_child(guide_button)
	var menu: Button = SDUI.button(&"RETURN_MENU")
	menu.pressed.connect(func() -> void: menu_requested.emit())
	pause_box.add_child(menu)
	root.add_child(pause_panel)
	pause_panel.hide()
	fade = ColorRect.new()
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0.015, 0.025, 0.032, 0.0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)
	goal = SDUI.label("", 16, Color("#e0ca9d"))
	goal.position = Vector2(628, 20)
	goal.size = Vector2(308, 50)
	goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(goal)
	health_label = SDUI.label("", 16, Color("#e7a18c"))
	health_label.position = Vector2(24, 480)
	root.add_child(health_label)
	needs_label = SDUI.label("",13,Color("#e0c5a0"))
	needs_label.position = Vector2(24,500)
	root.add_child(needs_label)
	stamina_label = SDUI.label(tr("STAMINA"), 13, Color("#d8c7a6"))
	stamina_label.position = Vector2(815, 479)
	root.add_child(stamina_label)
	stamina_bar = ProgressBar.new()
	stamina_bar.position = Vector2(815, 500)
	stamina_bar.size = Vector2(120, 5)
	stamina_bar.show_percentage = false
	stamina_bar.max_value = 100
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = Color("#263835")
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = Color("#d5bf84")
	stamina_bar.add_theme_stylebox_override("background", track)
	stamina_bar.add_theme_stylebox_override("fill", fill)
	root.add_child(stamina_bar)
	update_stamina(100.0)
	status = SDUI.label("", 17, Color("#e0c5a0"))
	status.position = Vector2(170, 440)
	status.size = Vector2(620, 35)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(status)
	bag = _panel(Vector2(245, 45), Vector2(470, 435))
	var bag_box: VBoxContainer = VBoxContainer.new()
	bag.add_child(bag_box)
	bag_box.add_child(SDUI.label(tr("BAG"), 28, Color("#e5cba0")))
	bag_text = SDUI.label("", 19)
	bag_text.custom_minimum_size = Vector2(400, 70)
	bag_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bag_box.add_child(bag_text)
	bag_needs = SDUI.label("",15,Color("#d8c7a6"))
	bag_box.add_child(bag_needs)
	var use_row: HBoxContainer = HBoxContainer.new()
	bag_box.add_child(use_row)
	for item: Array in [[&"EAT",use_food_requested],[&"DRINK",use_water_requested]]:
		var button: Button = SDUI.button(item[0],Vector2(190,35))
		button.pressed.connect(func() -> void: item[1].emit())
		use_row.add_child(button)
	var equip_row: HBoxContainer = HBoxContainer.new()
	bag_box.add_child(equip_row)
	var equip: Button = SDUI.button(&"EQUIP_PIPE",Vector2(190,35))
	equip.pressed.connect(func() -> void: equip_requested.emit())
	equip_row.add_child(equip)
	var rest: Button = SDUI.button(&"REST",Vector2(190,35))
	rest.pressed.connect(func() -> void: rest_requested.emit())
	equip_row.add_child(rest)
	bag_box.add_child(SDUI.label(tr("USE_BANDAGE"), 15))
	bag_box.add_child(SDUI.label(tr("BAG_CLOSE"), 15))
	root.add_child(bag)
	bag.hide()
	defeat = _panel(Vector2(260, 150), Vector2(440, 180))
	var death_box: VBoxContainer = VBoxContainer.new()
	defeat.add_child(death_box)
	death_box.add_child(SDUI.label(tr("DEFEAT"), 24))
	var retry: Button = SDUI.button(&"RETRY")
	retry.pressed.connect(func() -> void: retry_requested.emit())
	death_box.add_child(retry)
	root.add_child(defeat)
	defeat.hide()
	tutorial_panel = _panel(Vector2(24,270),Vector2(330,100))
	var tutorial_style: StyleBoxFlat = tutorial_panel.get_theme_stylebox("panel").duplicate()
	tutorial_style.bg_color = Color(0.04,0.07,0.075,0.92)
	tutorial_style.border_color = Color("#d8ae6b")
	tutorial_style.border_width_left = 3
	tutorial_style.border_width_top = 0
	tutorial_style.content_margin_left = 12
	tutorial_style.content_margin_right = 12
	tutorial_style.content_margin_top = 9
	tutorial_style.content_margin_bottom = 9
	tutorial_panel.add_theme_stylebox_override("panel",tutorial_style)
	var tutorial_box: VBoxContainer = VBoxContainer.new()
	tutorial_box.add_theme_constant_override("separation",4)
	tutorial_panel.add_child(tutorial_box)
	tutorial_title = SDUI.label("",19,Color("#efce98"))
	tutorial_box.add_child(tutorial_title)
	tutorial_keys = HBoxContainer.new()
	tutorial_box.add_child(tutorial_keys)
	tutorial_body = SDUI.label("",14)
	tutorial_body.custom_minimum_size = Vector2(300,0)
	tutorial_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_box.add_child(tutorial_body)
	tutorial_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tutorial_panel)
	tutorial_panel.hide()

func _panel(at: Vector2, dimensions: Vector2) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.position = at
	p.custom_minimum_size = dimensions
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.05, 0.06, 0.97)
	style.border_color = Color("#8c927f")
	style.border_width_top = 2
	style.content_margin_left = 25
	style.content_margin_right = 25
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	p.add_theme_stylebox_override("panel", style)
	return p

func show_note(key: StringName, title: StringName = &"", thought: StringName = &"") -> void:
	note_title.text = tr(title) if not title.is_empty() else ""
	note_body.text = tr(key)
	if not thought.is_empty():
		note_body.text += "\n\n" + tr("MINH_SPEAKER") + ": " + tr(thought)
	note_open = true
	note.show()
	prompt.hide()

func close_note() -> void:
	note_open = false
	note.hide()
	prompt.show()

func show_pause(value: bool) -> void:
	pause_panel.visible = value
	if value:
		var first: Button = pause_panel.get_child(0).get_child(1) as Button
		first.grab_focus()

func set_intro() -> void:
	chapter_title.text = tr("CHAPTER")
	chapter_title.modulate.a = 1.0
	chapter_title.show()
	intro.text = tr("INTRO")
	intro.modulate.a = 1.0
	var chapter_tween: Tween = create_tween()
	chapter_tween.tween_interval(2.4)
	chapter_tween.tween_property(chapter_title,"modulate:a",0.0,0.7)
	var tween: Tween = create_tween()
	tween.tween_interval(5.0)
	tween.tween_property(intro,"modulate:a",0.0,0.7)

func show_bag(inventory: SDLodgingInventory, needs: SDSurvival = null) -> void:
	var lines: PackedStringArray = []
	for item: StringName in SDLodgingInventory.ITEMS:
		if inventory.count(item) > 0:
			lines.append("%s  ×%d" % [tr(item), inventory.count(item)])
	bag_text.text = "\n".join(lines) if not lines.is_empty() else tr("BAG_EMPTY")
	bag_text.text += "\n" + tr("WEIGHT_FMT") % [inventory.weight(),inventory.CAPACITY]
	if inventory.count(&"PIPE") > 0:
		bag_text.text += "\n" + tr("PIPE_STATE") % [inventory.pipe_durability,tr("EQUIPPED") if inventory.pipe_equipped else tr("UNEQUIPPED")]
	if needs != null:
		bag_needs.text = tr("NEEDS_FMT") % [int(needs.hunger),int(needs.thirst),int(needs.fatigue)] + ("  ·  "+tr("BLEEDING") if needs.bleeding else "")
	bag.show()

func flash_status(value: String) -> void:
	status.text = value
	status.modulate.a = 1.0
	if status_tween != null:
		status_tween.kill()
	status_tween = create_tween()
	status_tween.tween_interval(3.2)
	status_tween.tween_property(status, "modulate:a", 0.0, 0.5)

func update_health(value: int) -> void:
	health_label.text = tr("HEALTH") % value if value < 100 else ""

func show_defeat() -> void:
	defeat.show()
	(defeat.get_child(0).get_child(1) as Button).grab_focus()

func update_stamina(value: float) -> void:
	stamina_bar.value = value
	stamina_bar.visible = value < 99.5
	stamina_label.visible = stamina_bar.visible

func queue_tutorial(id: StringName) -> void:
	if id in SDTutorialCatalog.IDS and not App.tutorial_seen.has(id) and id not in tutorial_queue:
		tutorial_queue.append(id)

func tick_tutorial(delta: float, blocked: bool) -> void:
	if blocked:
		tutorial_panel.hide()
		return
	if not tutorial_active.is_empty():
		tutorial_remaining -= delta
		tutorial_panel.visible = tutorial_remaining > 0.0
		if tutorial_remaining <= 0.0:
			tutorial_active = &""
	if tutorial_active.is_empty():
		while not tutorial_queue.is_empty():
			var id: StringName = tutorial_queue.pop_front()
			if App.mark_tutorial_seen(id):
				tutorial_active = id
				tutorial_remaining = 5.5
				tutorial_title.text = SDTutorialCatalog.title(id)
				tutorial_body.text = SDTutorialCatalog.body(id)
				for child: Node in tutorial_keys.get_children():
					tutorial_keys.remove_child(child)
					child.queue_free()
				for key: String in SDTutorialCatalog.KEYS[id]:
					var cap: Label = SDUI.label(key,12,Color("#f1dfb8"))
					var style: StyleBoxFlat = StyleBoxFlat.new()
					style.bg_color = Color("#263b38")
					style.border_color = Color("#788c79")
					style.border_width_bottom = 1
					style.content_margin_left = 5
					style.content_margin_right = 5
					cap.add_theme_stylebox_override("normal",style)
					tutorial_keys.add_child(cap)
				tutorial_panel.show()
				break

func show_guide() -> void:
	if is_instance_valid(guide):
		return
	guide = SDTutorialGuide.new()
	guide.position = Vector2(145,54)
	guide.size = Vector2(670,430)
	get_child(0).add_child(guide)
	pause_panel.hide()
	guide.closed.connect(close_guide)

func close_guide() -> void:
	if is_instance_valid(guide):
		guide.queue_free()
		guide = null
	pause_panel.show()
	(pause_panel.get_child(0).get_child(1) as Button).grab_focus()

func update_needs(needs: SDSurvival) -> void:
	var warnings: PackedStringArray = []
	if needs.hunger < 35: warnings.append(tr("HUNGRY"))
	if needs.thirst < 35: warnings.append(tr("THIRSTY"))
	if needs.fatigue > 65: warnings.append(tr("FATIGUED"))
	if needs.bleeding: warnings.append(tr("BLEEDING"))
	needs_label.text = "  ·  ".join(warnings)
