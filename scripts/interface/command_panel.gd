extends PanelContainer
## Панель «Ресурсы и поддержка»: баланс валюты, вызов подкреплений, артиллерийская и воздушная поддержка.
## Поддержка вызывается в два касания: кнопка вида поддержки → касание области на карте.

var battle: Node = null
var support: RefCounted = null

var _balance_label: Label
var _evac_button: Button
var _hint: Label
var _reinf_scroll: ScrollContainer
var _reinf_buttons: Array = []
var _support_buttons: Dictionary = {}
var _targeting: String = ""
var _timer: float = 0.0


func setup(p_battle: Node, p_support: RefCounted) -> void:
	battle = p_battle
	support = p_support
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -330.0
	offset_right = -8.0
	offset_top = 70.0
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	custom_minimum_size = Vector2(322, 0)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	_balance_label = Label.new()
	_balance_label.add_theme_font_size_override("font_size", 18)
	root.add_child(_balance_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	root.add_child(row)
	var reinf := _button("Подкреп.", row)
	reinf.pressed.connect(func(): _reinf_scroll.visible = not _reinf_scroll.visible; reset_size())
	_support_buttons["arty"] = _button("Артиллерия", row)
	_support_buttons["arty"].pressed.connect(_start_targeting.bind("arty"))
	_support_buttons["air"] = _button("Авиация", row)
	_support_buttons["air"].pressed.connect(_start_targeting.bind("air"))
	_evac_button = _button("Эвакуация 300", root)
	_evac_button.pressed.connect(func(): _on_evac())

	_hint = Label.new()
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.modulate = Color("#fde68a")
	_hint.visible = false
	root.add_child(_hint)

	_reinf_scroll = ScrollContainer.new()
	_reinf_scroll.custom_minimum_size = Vector2(0, 230)
	_reinf_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_reinf_scroll.visible = false
	root.add_child(_reinf_scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	_reinf_scroll.add_child(list)

	var types: Array = DataLoader.unit_types.values()
	types.sort_custom(func(a, b): return int(a.get("cost", 0)) < int(b.get("cost", 0)))
	for t in types:
		if int(t.get("cost", 0)) <= 0:
			continue
		var b := Button.new()
		b.text = "%s — %d р. (%d с)" % [str(t.get("name", "")), int(t.get("cost", 0)), int(t.get("reinforce_time", 0))]
		b.custom_minimum_size = Vector2(0, 40)
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 14)
		b.pressed.connect(_on_reinforce.bind(str(t.get("id", ""))))
		list.add_child(b)
		_reinf_buttons.append({"b": b, "cost": int(t.get("cost", 0))})
	Economy.balance_changed.connect(func(_v): _refresh())
	_refresh()


func _button(text: String, parent: Node) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 44)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 14)
	parent.add_child(b)
	return b


func _on_reinforce(type_id: String) -> void:
	var err: String = battle.request_reinforcement(type_id)
	if err != "":
		battle.hud.toast(err)


func _on_evac() -> void:
	var err: String = battle.evac.request()
	if err != "":
		battle.hud.toast(err)


func _start_targeting(kind: String) -> void:
	_targeting = kind
	var t: Dictionary = support.TYPES[kind]
	_hint.text = "%s: коснитесь области на карте. Огонь по области задевает и свои войска." % str(t["name"])
	_hint.visible = true
	reset_size()


func _cancel_targeting() -> void:
	_targeting = ""
	_hint.visible = false
	reset_size()


## Перехватываем касание карты до управления подразделениями.
func _input(event: InputEvent) -> void:
	if _targeting == "":
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if get_global_rect().has_point(mb.position):
			return
		get_viewport().set_input_as_handled()
		if not mb.pressed:
			var err: String = support.request(_targeting, battle.get_global_mouse_position())
			if err != "":
				battle.hud.toast(err)
			else:
				battle.hud.toast("Запрос принят: %s" % str(support.TYPES[_targeting]["name"]))
			_cancel_targeting()


func _process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = 0.25
	_refresh()


func _refresh() -> void:
	if _balance_label == null:
		return
	_balance_label.text = "Ресурсы: %s" % Economy.format_amount(Economy.balance)
	for kind in _support_buttons.keys():
		var t: Dictionary = support.TYPES[kind]
		var left := int(support.stock.get(kind, 0))
		var cd := float(support.cooldown.get(kind, 0.0))
		var b: Button = _support_buttons[kind]
		var label := "Артиллерия" if kind == "arty" else "Авиация"
		b.text = "%s %d" % [label, left] if cd <= 0.0 else "%s %d (%d с)" % [label, left, int(ceil(cd))]
		b.disabled = left <= 0 or not Economy.can_afford(int(t["cost"]))
	if _evac_button != null:
		var wn: int = battle.evac.wounded_list().size()
		_evac_button.text = "Эвакуация %d р. (раненых: %d)" % [battle.evac.EVAC_COST, wn]
		_evac_button.disabled = wn <= 0 or not Economy.can_afford(battle.evac.EVAC_COST)
	for rb in _reinf_buttons:
		(rb["b"] as Button).disabled = not Economy.can_afford(int(rb["cost"]))
