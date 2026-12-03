extends Control
## Каталог техники и пехоты: модель, категория, игровые характеристики.
## Характеристики условные (игровые); справки о технике кратки и не сверены с источниками.

const PreviewScript := preload("res://scripts/interface/model_preview.gd")

var _list_box: VBoxContainer
var _preview: Control
var _info: VBoxContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#111827")
	add_child(bg)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	add_child(margin)
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	var head := HBoxContainer.new()
	root.add_child(head)
	var back := Button.new()
	back.text = "← Меню"
	back.custom_minimum_size = Vector2(130, 52)
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_size_override("font_size", 20)
	back.pressed.connect(func(): GameState.change_scene(GameState.SCENE_MAIN_MENU))
	head.add_child(back)
	var title := Label.new()
	title.text = "Техника и пехота"
	title.add_theme_font_size_override("font_size", 30)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(title)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 12)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(cols)

	var lscroll := ScrollContainer.new()
	lscroll.custom_minimum_size = Vector2(300, 0)
	lscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cols.add_child(lscroll)
	_list_box = VBoxContainer.new()
	_list_box.add_theme_constant_override("separation", 6)
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lscroll.add_child(_list_box)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	cols.add_child(right)
	_preview = Control.new()
	_preview.set_script(PreviewScript)
	_preview.custom_minimum_size = Vector2(0, 260)
	right.add_child(_preview)
	var rscroll := ScrollContainer.new()
	rscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(rscroll)
	_info = VBoxContainer.new()
	_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info.add_theme_constant_override("separation", 4)
	rscroll.add_child(_info)

	var last_cat := ""
	var first: Dictionary = {}
	var types: Array = DataLoader.unit_types.values()
	types.sort_custom(func(a, b): return str(a.get("category_ru", "")) + str(a.get("name", "")) < str(b.get("category_ru", "")) + str(b.get("name", "")))
	for t in types:
		var cat := str(t.get("category_ru", t.get("category", "")))
		if cat != last_cat:
			var h := Label.new()
			h.text = cat
			h.add_theme_font_size_override("font_size", 16)
			h.modulate = Color(1, 1, 1, 0.6)
			_list_box.add_child(h)
			last_cat = cat
		var b := Button.new()
		b.text = str(t.get("name", ""))
		b.custom_minimum_size = Vector2(0, 48)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 17)
		b.pressed.connect(_show.bind(str(t.get("id", ""))))
		_list_box.add_child(b)
		if first.is_empty():
			first = t
	if not first.is_empty():
		_show(str(first.get("id", "")))


func _line(text: String, size: int = 15, dim: float = 1.0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.modulate = Color(1, 1, 1, dim)
	return l


func _show(id: String) -> void:
	var t: Dictionary = DataLoader.get_unit_type(id)
	if t.is_empty():
		return
	_preview.show_type(t)
	for c in _info.get_children():
		_info.remove_child(c)
		c.queue_free()
	_info.add_child(_line(str(t.get("name", id)), 24))
	_info.add_child(_line(str(t.get("info", "")), 15, 0.85))
	_info.add_child(_line("Здоровье: %d   Скорость: %d / бег %d" % [int(t.get("max_hp", 0)), int(t.get("speed", 0)), int(t.get("run_speed", 0))]))
	_info.add_child(_line("Урон: %s   Дальность: %d   Обзор: %d" % [str(t.get("attack", 0)), int(t.get("attack_range", 0)), int(t.get("vision", 0))]))
	_info.add_child(_line("Против пехоты ×%s, против техники ×%s" % [str(t.get("dmg_vs_infantry", 1.0)), str(t.get("dmg_vs_vehicle", 1.0))]))
	if int(t.get("capacity", 0)) > 0:
		_info.add_child(_line("Вместимость десанта: %d" % int(t.get("capacity", 0))))
	_info.add_child(_line("Оружие (для эффектов): %s" % str(t.get("weapon", "—")), 14, 0.7))
	_info.add_child(_line(str(t.get("info_status", "")), 13, 0.55))
