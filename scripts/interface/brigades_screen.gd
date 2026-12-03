extends Control
## Каталог бригад: проверенные сведения (где воевала, что известно) со ссылками на источники.
## Данные — data/brigades/brigades.json (tools/brigades_research.py). Эмблемы и модели — отдельный этап.

const STATUS_TEXT := {
	"verified": "Сведения подтверждены источниками",
	"partial": "Сведения подтверждены частично",
	"needs_check": "Требует проверки",
}
const FILTERS := [["", "Все"], ["ukraine", "Украина"], ["russia", "Россия"]]

var _list_box: VBoxContainer
var _detail: VBoxContainer
var _filter: String = ""
var _filter_buttons: Dictionary = {}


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
	title.text = "Бригады"
	title.add_theme_font_size_override("font_size", 30)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(title)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 12)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(cols)

	# левая колонка: фильтр и список
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(330, 0)
	left.add_theme_constant_override("separation", 8)
	cols.add_child(left)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	left.add_child(flow)
	for f in FILTERS:
		var b := Button.new()
		b.text = str(f[1])
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(0, 44)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(_on_filter.bind(str(f[0])))
		flow.add_child(b)
		_filter_buttons[str(f[0])] = b
	var lscroll := ScrollContainer.new()
	lscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(lscroll)
	_list_box = VBoxContainer.new()
	_list_box.add_theme_constant_override("separation", 6)
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lscroll.add_child(_list_box)

	# правая колонка: карточка
	var rscroll := ScrollContainer.new()
	rscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cols.add_child(rscroll)
	_detail = VBoxContainer.new()
	_detail.add_theme_constant_override("separation", 8)
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rscroll.add_child(_detail)

	_rebuild_list()
	_show_hint()


func _clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


func _label(text: String, size: int, dim: float = 1.0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.modulate = Color(1, 1, 1, dim)
	return l


func _on_filter(key: String) -> void:
	_filter = key
	_rebuild_list()


func _rebuild_list() -> void:
	for k in _filter_buttons.keys():
		(_filter_buttons[k] as Button).button_pressed = (str(k) == _filter)
	_clear(_list_box)
	for b in DataLoader.brigades:
		if _filter != "" and str(b.get("side", "")) != _filter:
			continue
		var btn := Button.new()
		btn.text = "%s\n%s" % [str(b.get("short", "")), str(b.get("side_name", ""))]
		btn.custom_minimum_size = Vector2(0, 64)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 18)
		btn.pressed.connect(_show_brigade.bind(str(b.get("id", ""))))
		_list_box.add_child(btn)


func _show_hint() -> void:
	_clear(_detail)
	_detail.add_child(_label("Выберите бригаду в списке.", 20))
	_detail.add_child(_label("В каталоге только формирования с проверенными сведениями: где воевала, что о ней известно, со ссылками на источники. Спорные оценки не включены. Эмблемы, форма и техника будут добавлены отдельно.", 15, 0.7))


func _show_brigade(id: String) -> void:
	var b := DataLoader.get_brigade(id)
	if b.is_empty():
		return
	_clear(_detail)
	_detail.add_child(_label(str(b.get("name", id)), 26))
	_detail.add_child(_label("%s · %s" % [str(b.get("side_name", "")), str(b.get("kind", ""))], 17, 0.8))
	_detail.add_child(_label("Род войск: %s" % str(b.get("branch", "")), 15))
	_detail.add_child(_label("Штаб/дислокация: %s" % str(b.get("hq", "")), 15))
	_detail.add_child(_label("Основание: %s" % str(b.get("founded", "")), 15))
	var st := _label(str(STATUS_TEXT.get(str(b.get("status", "")), "")), 14)
	st.modulate = Color("#86efac") if str(b.get("status", "")) == "verified" else Color("#fde68a")
	_detail.add_child(st)

	_detail.add_child(HSeparator.new())
	_detail.add_child(_label("Что известно", 20))
	for fact in b.get("facts", []):
		_detail.add_child(_label("• " + str(fact), 15))

	var places: Array = b.get("places", [])
	if not places.is_empty():
		_detail.add_child(HSeparator.new())
		_detail.add_child(_label("Связанные места на карте", 20))
		for pid in places:
			var pl := DataLoader.get_place(str(pid))
			if pl.is_empty():
				continue
			var pb := Button.new()
			pb.text = str(pl.get("name", pid))
			pb.custom_minimum_size = Vector2(0, 46)
			pb.focus_mode = Control.FOCUS_NONE
			pb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			pb.add_theme_font_size_override("font_size", 16)
			pb.pressed.connect(_open_place.bind(str(pid)))
			_detail.add_child(pb)

	_detail.add_child(HSeparator.new())
	_detail.add_child(_label("Источники", 20))
	for s in b.get("sources", []):
		var link := LinkButton.new()
		link.text = str(s.get("title", ""))
		link.uri = str(s.get("url", ""))
		link.focus_mode = Control.FOCUS_NONE
		link.add_theme_font_size_override("font_size", 14)
		_detail.add_child(link)
	_detail.add_child(_label(str(b.get("note", "")), 13, 0.55))


func _open_place(pid: String) -> void:
	GameState.last_place_id = pid
	GameState.change_scene(GameState.SCENE_WORLD_MAP)
