extends PanelContainer
## Панель формаций (бригад/групп) игрока в бою: сила, организация, план, быстрый выбор.
## Приказ формации отдаётся одной кнопкой; подразделения исполняют его сами.

const UPDATE_INTERVAL := 0.25
const EmblemViewScript := preload("res://scripts/interface/emblem_view.gd")

var battle: Node = null
var selection: RefCounted = null
var _cards: Array = []
var _body: VBoxContainer
var _toggle: Button
var _timer: float = 0.0
var _expanded: bool = true


func setup(p_battle: Node, p_selection: RefCounted, formations: Array) -> void:
	battle = p_battle
	selection = p_selection
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(8, 74)
	custom_minimum_size = Vector2(300, 0)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	var head := HBoxContainer.new()
	root.add_child(head)
	var title := Label.new()
	title.text = "Формации"
	title.add_theme_font_size_override("font_size", 18)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_toggle = Button.new()
	_toggle.text = "Свернуть"
	_toggle.focus_mode = Control.FOCUS_NONE
	_toggle.custom_minimum_size = Vector2(110, 40)
	_toggle.pressed.connect(_on_toggle)
	head.add_child(_toggle)

	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 8)
	root.add_child(_body)

	for f in formations:
		if f.is_player:
			_add_card(f)
	visible = not _cards.is_empty()


func _on_toggle() -> void:
	_expanded = not _expanded
	_body.visible = _expanded
	_toggle.text = "Свернуть" if _expanded else "Развернуть"
	reset_size()


func _add_card(f: RefCounted) -> void:
	var card := PanelContainer.new()
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	card.add_child(vb)

	var top := HBoxContainer.new()
	vb.add_child(top)
	if not (f.emblem as Dictionary).is_empty():
		var ev := Control.new()
		ev.set_script(EmblemViewScript)
		ev.custom_minimum_size = Vector2(34, 34)
		top.add_child(ev)
		ev.set_spec(f.emblem)
	var name_l := Label.new()
	name_l.text = f.display_name
	name_l.add_theme_font_size_override("font_size", 16)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.clip_text = true
	top.add_child(name_l)
	var count_l := Label.new()
	count_l.add_theme_font_size_override("font_size", 16)
	top.add_child(count_l)

	var str_bar := _bar(Color("#5fd35f"))
	var org_bar := _bar(Color("#5aa9ff"))
	vb.add_child(_labeled("Сила", str_bar))
	vb.add_child(_labeled("Орг.", org_bar))

	var plan_l := Label.new()
	plan_l.add_theme_font_size_override("font_size", 14)
	plan_l.modulate = Color(1, 1, 1, 0.8)
	vb.add_child(plan_l)

	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 4)
	vb.add_child(row1)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 4)
	vb.add_child(row2)
	var buttons: Array = []
	buttons.append(_btn(row1, "Выбрать", func(): _select(f)))
	buttons.append(_btn(row1, "Атака", func(): f.set_plan("attack")))
	buttons.append(_btn(row1, "Оборона", func(): f.set_plan("defend")))
	buttons.append(_btn(row2, "Отход", func(): f.set_plan("retreat")))
	buttons.append(_btn(row2, "Резерв", func(): f.set_plan("reserve")))

	_body.add_child(card)
	_cards.append({"f": f, "count": count_l, "str": str_bar, "org": org_bar, "plan": plan_l, "buttons": buttons})
	_refresh_card(_cards[_cards.size() - 1])


func _bar(col: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.min_value = 0.0
	b.max_value = 100.0
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, 12)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.modulate = col
	return b


func _labeled(text: String, bar: ProgressBar) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(48, 0)
	l.add_theme_font_size_override("font_size", 13)
	h.add_child(l)
	h.add_child(bar)
	return h


func _btn(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 40)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 14)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _select(f: RefCounted) -> void:
	var members: Array = f.alive_units()
	if members.is_empty():
		return
	selection.set_units(members)
	battle.camera.focus_on(f.centroid())


func _process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = UPDATE_INTERVAL
	for c in _cards:
		_refresh_card(c)


func _refresh_card(c: Dictionary) -> void:
	var f: RefCounted = c["f"]
	var alive: int = f.alive_count()
	(c["count"] as Label).text = "%d/%d" % [alive, f.initial_count]
	(c["str"] as ProgressBar).value = f.strength() * 100.0
	(c["org"] as ProgressBar).value = f.org * 100.0
	var plan_text := "Уничтожена" if f.is_destroyed() else "План: %s  (эффективность %d%%)" % [f.PLAN_NAMES.get(f.plan, f.plan), int(f.effectiveness() * 100.0)]
	(c["plan"] as Label).text = plan_text
	for b in c["buttons"]:
		(b as Button).disabled = f.is_destroyed()
