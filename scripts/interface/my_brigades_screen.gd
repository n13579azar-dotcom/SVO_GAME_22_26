extends Control
## «Мои бригады»: создание собственных бригад (название, командир, эмблема и флаг из элементов, состав за ресурсы),
## пополнение после потерь, выбор бригады для следующего боя, история финансовых операций.

const Emblem := preload("res://scripts/units/emblem.gd")
const CustomBrigades := preload("res://scripts/core/custom_brigades.gd")
const EmblemViewScript := preload("res://scripts/interface/emblem_view.gd")

var _list_box: VBoxContainer
var _right: VBoxContainer
var _balance: Label

var _draft: Dictionary = {}
var _slot: String = "c1"
var _preview: Control
var _cost_label: Label
var _error_label: Label
var _create_btn: Button
var _count_labels: Dictionary = {}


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
	head.add_theme_constant_override("separation", 8)
	root.add_child(head)
	var back := _btn("← Меню", 130)
	back.pressed.connect(func(): GameState.change_scene(GameState.SCENE_MAIN_MENU))
	head.add_child(back)
	var title := Label.new()
	title.text = "Мои бригады"
	title.add_theme_font_size_override("font_size", 28)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(title)
	_balance = Label.new()
	_balance.add_theme_font_size_override("font_size", 18)
	head.add_child(_balance)
	var hist := _btn("История", 110)
	hist.pressed.connect(_show_history)
	head.add_child(hist)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 12)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(cols)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(290, 0)
	left.add_theme_constant_override("separation", 8)
	cols.add_child(left)
	var create := _btn("+ Создать бригаду", 0)
	create.pressed.connect(_start_editor)
	left.add_child(create)
	var lscroll := ScrollContainer.new()
	lscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(lscroll)
	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 6)
	lscroll.add_child(_list_box)

	var rscroll := ScrollContainer.new()
	rscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cols.add_child(rscroll)
	_right = VBoxContainer.new()
	_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right.add_theme_constant_override("separation", 8)
	rscroll.add_child(_right)

	Economy.balance_changed.connect(func(_v): _update_balance())
	_update_balance()
	_rebuild_list()
	_show_hint()


# ---------------------------------------------------------------- общие помощники

func _btn(text: String, min_w: float) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, 48)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 17)
	return b


func _label(text: String, size: int = 15, dim: float = 1.0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.modulate = Color(1, 1, 1, dim)
	return l


func _clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


func _update_balance() -> void:
	_balance.text = "Ресурсы: %s" % Economy.format_amount(Economy.balance)


func _emblem_view(spec: Dictionary, flag: Dictionary, w: float, h: float) -> Control:
	var v := Control.new()
	v.set_script(EmblemViewScript)
	v.custom_minimum_size = Vector2(w, h)
	v.set_spec(spec, str(flag.get("c1", "")), str(flag.get("c2", "")))
	return v


func _rebuild_list() -> void:
	_clear(_list_box)
	var arr := CustomBrigades.load_all()
	if arr.is_empty():
		_list_box.add_child(_label("Пока нет своих бригад.", 15, 0.7))
	for b in arr:
		var btn := _btn(str(b.get("name", "")), 0)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if str(b.get("id", "")) == GameState.selected_custom_brigade:
			btn.text += "  [в бой]"
		btn.pressed.connect(_show_brigade.bind(str(b.get("id", ""))))
		_list_box.add_child(btn)


func _show_hint() -> void:
	_clear(_right)
	_right.add_child(_label("Создайте свою бригаду или выберите существующую.", 20))
	_right.add_child(_label("Бригаду можно взять в любой сценарий: она появится у вашей стартовой точки отдельной формацией. Потери переносятся между боями; состав пополняется за ресурсы.", 15, 0.7))


# ---------------------------------------------------------------- карточка бригады

func _show_brigade(id: String) -> void:
	var b := CustomBrigades.get_brigade(id)
	if b.is_empty():
		return
	_clear(_right)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	_right.add_child(top)
	top.add_child(_emblem_view(b.get("emblem", {}), b.get("flag", {}), 120, 150))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(info)
	info.add_child(_label(str(b.get("name", "")), 26))
	var cmd: Dictionary = b.get("commander", {})
	var tr: Dictionary = CustomBrigades.TRAITS.get(str(cmd.get("trait", "")), {})
	info.add_child(_label("Командир: %s %s" % [str(cmd.get("rank", "")), str(cmd.get("name", ""))], 16))
	info.add_child(_label("Черта: %s" % str(tr.get("name", "—")), 14, 0.8))
	info.add_child(_label("Сторона: %s · боёв: %d" % [DataLoader.get_faction_name(str(b.get("faction", ""))), int(b.get("battles", 0))], 14, 0.8))

	_right.add_child(HSeparator.new())
	_right.add_child(_label("Состав (сейчас / полный)", 18))
	var full: Dictionary = b.get("full", {})
	var cur: Dictionary = b.get("units", {})
	for k in full.keys():
		var tn := str(DataLoader.get_unit_type(str(k)).get("name", k))
		_right.add_child(_label("%s: %d / %d" % [tn, int(cur.get(k, 0)), int(full[k])], 15))

	var rc := CustomBrigades.replenish_cost(b)
	var msg := _label("", 14, 0.85)
	var rep := _btn("Пополнить (%d р.)" % rc if rc > 0 else "Полный состав", 0)
	rep.disabled = rc <= 0
	rep.pressed.connect(func():
		var err := CustomBrigades.replenish(id)
		if err != "":
			msg.text = err
		else:
			_show_brigade(id))
	_right.add_child(rep)
	var use := _btn("Не брать в бой" if GameState.selected_custom_brigade == id else "Взять в следующий бой", 0)
	use.pressed.connect(func():
		GameState.selected_custom_brigade = "" if GameState.selected_custom_brigade == id else id
		_rebuild_list()
		_show_brigade(id))
	_right.add_child(use)
	var del := _btn("Удалить бригаду", 0)
	del.pressed.connect(func():
		CustomBrigades.delete(id)
		if GameState.selected_custom_brigade == id:
			GameState.selected_custom_brigade = ""
		_rebuild_list()
		_show_hint())
	_right.add_child(del)
	_right.add_child(msg)


# ---------------------------------------------------------------- редактор

func _start_editor() -> void:
	_draft = {
		"name": "", "commander": {"name": "", "rank": CustomBrigades.RANKS[1], "trait": "organizer"},
		"faction": "ua_af", "emblem": Emblem.default_spec(), "flag": {"c1": "#2563eb", "c2": "#facc15"}, "units": {},
	}
	_slot = "c1"
	_build_editor()


func _build_editor() -> void:
	_clear(_right)
	_count_labels.clear()
	_right.add_child(_label("Новая бригада", 24))

	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "Название бригады"
	name_edit.max_length = CustomBrigades.MAX_NAME
	name_edit.custom_minimum_size = Vector2(0, 48)
	name_edit.text_changed.connect(_on_name)
	_right.add_child(name_edit)

	var cmd_edit := LineEdit.new()
	cmd_edit.placeholder_text = "Имя командира"
	cmd_edit.max_length = 32
	cmd_edit.custom_minimum_size = Vector2(0, 48)
	cmd_edit.text_changed.connect(_set_cmd.bind("name"))
	_right.add_child(cmd_edit)

	var row1 := HBoxContainer.new()
	_right.add_child(row1)
	row1.add_child(_option(CustomBrigades.RANKS, func(i: int): _set_cmd(CustomBrigades.RANKS[i], "rank")))
	var trait_ids: Array = CustomBrigades.TRAITS.keys()
	var trait_names: Array = []
	for k in trait_ids:
		trait_names.append(str(CustomBrigades.TRAITS[k]["name"]))
	row1.add_child(_option(trait_names, func(i: int): _set_cmd(str(trait_ids[i]), "trait")))
	var fac_names: Array = []
	for f in CustomBrigades.FACTIONS:
		fac_names.append(DataLoader.get_faction_name(str(f)))
	row1.add_child(_option(fac_names, func(i: int): _on_faction(i)))

	_right.add_child(HSeparator.new())
	_right.add_child(_label("Эмблема и флаг", 18))
	var em_row := HBoxContainer.new()
	em_row.add_theme_constant_override("separation", 12)
	_right.add_child(em_row)
	_preview = _emblem_view(_draft["emblem"], _draft["flag"], 130, 170)
	em_row.add_child(_preview)
	var em_ctrl := VBoxContainer.new()
	em_ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	em_row.add_child(em_ctrl)
	var shape_keys: Array = Emblem.SHAPES.keys()
	var pat_keys: Array = Emblem.PATTERNS.keys()
	var ch_keys: Array = Emblem.CHARGES.keys()
	em_ctrl.add_child(_option(Emblem.SHAPES.values(), func(i: int): _set_emblem("shape", str(shape_keys[i]))))
	em_ctrl.add_child(_option(Emblem.PATTERNS.values(), func(i: int): _set_emblem("pattern", str(pat_keys[i]))))
	em_ctrl.add_child(_option(Emblem.CHARGES.values(), func(i: int): _set_emblem("charge", str(ch_keys[i]))))

	var slot_row := HFlowContainer.new()
	em_ctrl.add_child(slot_row)
	var group := ButtonGroup.new()
	for s in [["c1", "Фон"], ["c2", "Узор"], ["c3", "Символ"], ["f1", "Флаг 1"], ["f2", "Флаг 2"]]:
		var sb := Button.new()
		sb.text = str(s[1])
		sb.toggle_mode = true
		sb.button_group = group
		sb.button_pressed = (str(s[0]) == _slot)
		sb.custom_minimum_size = Vector2(0, 40)
		sb.focus_mode = Control.FOCUS_NONE
		sb.pressed.connect(func(): _slot = str(s[0]))
		slot_row.add_child(sb)
	var pal := GridContainer.new()
	pal.columns = 6
	em_ctrl.add_child(pal)
	for hex in Emblem.PALETTE:
		var cb := Button.new()
		cb.custom_minimum_size = Vector2(44, 40)
		cb.focus_mode = Control.FOCUS_NONE
		var sbx := StyleBoxFlat.new()
		sbx.bg_color = Color(str(hex))
		sbx.set_border_width_all(2)
		sbx.border_color = Color(1, 1, 1, 0.6)
		cb.add_theme_stylebox_override("normal", sbx)
		cb.add_theme_stylebox_override("hover", sbx)
		cb.add_theme_stylebox_override("pressed", sbx)
		cb.pressed.connect(_pick_color.bind(str(hex)))
		pal.add_child(cb)

	_right.add_child(HSeparator.new())
	_right.add_child(_label("Состав (покупка за ресурсы)", 18))
	var types: Array = DataLoader.unit_types.values()
	types.sort_custom(func(a, b): return str(a.get("category_ru", "")) + str(a.get("name", "")) < str(b.get("category_ru", "")) + str(b.get("name", "")))
	for t in types:
		if int(t.get("cost", 0)) <= 0:
			continue
		_right.add_child(_unit_row(t))

	_cost_label = _label("", 17)
	_right.add_child(_cost_label)
	_error_label = _label("", 14)
	_error_label.modulate = Color("#fca5a5")
	_right.add_child(_error_label)
	_create_btn = _btn("Создать бригаду", 0)
	_create_btn.pressed.connect(_on_create)
	_right.add_child(_create_btn)
	_validate()


func _option(items: Array, cb: Callable) -> OptionButton:
	var o := OptionButton.new()
	o.custom_minimum_size = Vector2(0, 44)
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.focus_mode = Control.FOCUS_NONE
	for it in items:
		o.add_item(str(it))
	o.item_selected.connect(cb)
	return o


func _unit_row(t: Dictionary) -> HBoxContainer:
	var id := str(t.get("id", ""))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var name_l := _label("%s — %d р." % [str(t.get("name", "")), int(t.get("cost", 0))], 15)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(name_l)
	var minus := _btn("-", 52)
	var count := _label("0", 18)
	count.custom_minimum_size = Vector2(32, 0)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var plus := _btn("+", 52)
	minus.pressed.connect(_change_count.bind(id, -1))
	plus.pressed.connect(_change_count.bind(id, 1))
	h.add_child(minus)
	h.add_child(count)
	h.add_child(plus)
	_count_labels[id] = count
	return h


func _change_count(id: String, delta: int) -> void:
	var units: Dictionary = _draft["units"]
	var n := clampi(int(units.get(id, 0)) + delta, 0, CustomBrigades.MAX_PER_TYPE)
	if n == 0:
		units.erase(id)
	else:
		units[id] = n
	(_count_labels[id] as Label).text = str(n)
	_validate()


func _on_name(t: String) -> void:
	_draft["name"] = t
	_validate()


func _set_cmd(value: String, key: String) -> void:
	var cmd: Dictionary = _draft["commander"]
	cmd[key] = value


func _on_faction(i: int) -> void:
	_draft["faction"] = CustomBrigades.FACTIONS[i]


func _set_emblem(key: String, value: String) -> void:
	var em: Dictionary = _draft["emblem"]
	em[key] = value
	_preview.set_spec(_draft["emblem"], str(_draft["flag"]["c1"]), str(_draft["flag"]["c2"]))


func _pick_color(hex: String) -> void:
	var flag: Dictionary = _draft["flag"]
	var em: Dictionary = _draft["emblem"]
	if _slot == "f1":
		flag["c1"] = hex
	elif _slot == "f2":
		flag["c2"] = hex
	else:
		em[_slot] = hex
	_preview.set_spec(_draft["emblem"], str(_draft["flag"]["c1"]), str(_draft["flag"]["c2"]))


func _validate() -> void:
	if _create_btn == null:
		return
	var cost := CustomBrigades.cost_of(_draft["units"])
	_cost_label.text = "Стоимость: %d р.   (баланс: %d р.)   подразделений: %d" % [cost, Economy.balance, CustomBrigades.total_units(_draft["units"])]
	var err := CustomBrigades.validate(_draft)
	if err == "" and not Economy.can_afford(cost):
		err = "Недостаточно ресурсов"
	_error_label.text = err
	_create_btn.disabled = err != ""


func _on_create() -> void:
	var err := CustomBrigades.create(_draft)
	if err != "":
		_error_label.text = err
		return
	_rebuild_list()
	_show_hint()


# ---------------------------------------------------------------- история операций

func _show_history() -> void:
	_clear(_right)
	_right.add_child(_label("История финансовых операций", 24))
	var hist: Array = Economy.history.duplicate()
	hist.reverse()
	if hist.is_empty():
		_right.add_child(_label("Операций пока нет.", 15, 0.7))
	var n := 0
	for h in hist:
		var amount := int(h.get("amount", 0))
		var line := "%+d р.  —  %s  (баланс %d)" % [amount, str(h.get("reason", "")), int(h.get("balance", 0))]
		var l := _label(line, 15)
		l.modulate = Color("#86efac") if amount > 0 else Color("#fca5a5")
		_right.add_child(l)
		n += 1
		if n >= 60:
			break
