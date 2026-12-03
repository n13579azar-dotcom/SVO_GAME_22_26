extends Control
## Главное меню: фон — плавно сменяющиеся фото (menu_slideshow.gd), слева крупные кнопки.
## Кнопки показывают только то, что реально работает (без пустых заглушек).

const SlideshowScript := preload("res://scripts/interface/menu_slideshow.gd")
const ACCENT := Color("#facc15")

var _buttons: Array = []
var _balance: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var slideshow := Control.new()
	slideshow.set_script(SlideshowScript)
	add_child(slideshow)

	# затемнение под левой колонкой
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.88))
	g.set_color(1, Color(0, 0, 0, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0.5)
	gt.fill_to = Vector2(1, 0.5)
	gt.width = 256
	gt.height = 8
	var shade := TextureRect.new()
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	shade.custom_minimum_size = Vector2(620, 0)
	shade.offset_right = 620.0

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_top", 36)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)
	margin.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	margin.offset_right = 560.0

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var title := Label.new()
	title.text = "SVO GAME"
	title.add_theme_font_size_override("font_size", 64)
	vb.add_child(title)
	var sub := Label.new()
	sub.text = "22–26 · стратегия"
	sub.add_theme_font_size_override("font_size", 24)
	sub.modulate = Color(1, 1, 1, 0.75)
	vb.add_child(sub)
	var line := ColorRect.new()
	line.color = ACCENT
	line.custom_minimum_size = Vector2(140, 4)
	vb.add_child(line)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	vb.add_child(spacer)

	vb.add_child(_big_button("Карта и сценарии", true, _on_play))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	vb.add_child(grid)
	grid.add_child(_big_button("Бригады", false, _on_brigades))
	grid.add_child(_big_button("Мои бригады", false, _on_my_brigades))
	grid.add_child(_big_button("Техника и пехота", false, _on_equipment))
	grid.add_child(_big_button("Выход", false, _on_quit))

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(fill)

	var reset := Button.new()
	reset.text = "Сбросить прогресс"
	reset.flat = true
	reset.focus_mode = Control.FOCUS_NONE
	reset.alignment = HORIZONTAL_ALIGNMENT_LEFT
	reset.add_theme_font_size_override("font_size", 16)
	reset.modulate = Color(1, 1, 1, 0.55)
	reset.pressed.connect(_on_reset)
	vb.add_child(reset)
	var ver := Label.new()
	ver.text = "Версия %s" % str(ProjectSettings.get_setting("application/config/version", "?"))
	ver.add_theme_font_size_override("font_size", 14)
	ver.modulate = Color(1, 1, 1, 0.45)
	vb.add_child(ver)

	# баланс — справа сверху
	var bal_panel := PanelContainer.new()
	add_child(bal_panel)
	bal_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bal_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	bal_panel.offset_top = 20.0
	bal_panel.offset_right = -24.0
	_balance = Label.new()
	_balance.add_theme_font_size_override("font_size", 18)
	bal_panel.add_child(_balance)
	Economy.balance_changed.connect(func(_v): _update_balance())
	_update_balance()
	_animate_in()


func _update_balance() -> void:
	_balance.text = " Ресурсы: %s " % Economy.format_amount(Economy.balance)


func _big_button(text: String, primary: bool, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(500, 74) if primary else Vector2(245, 64)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 26 if primary else 21)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.05, 0.07, 0.1, 0.72)
	normal.border_width_left = 5
	normal.border_color = ACCENT if primary else Color(1, 1, 1, 0.35)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 18
	var hover := normal.duplicate()
	hover.bg_color = Color(0.12, 0.16, 0.22, 0.88)
	hover.border_color = ACCENT
	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.2, 0.25, 0.3, 0.95)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(cb)
	b.mouse_entered.connect(func(): _pop(b, 1.03))
	b.mouse_exited.connect(func(): _pop(b, 1.0))
	b.resized.connect(func(): b.pivot_offset = b.size * 0.5)
	_buttons.append(b)
	return b


func _pop(b: Control, k: float) -> void:
	create_tween().tween_property(b, "scale", Vector2(k, k), 0.12)


## Появление кнопок по очереди.
func _animate_in() -> void:
	var delay := 0.15
	for b in _buttons:
		var c := b as Control
		c.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(delay)
		tw.tween_property(c, "modulate:a", 1.0, 0.45)
		delay += 0.1


func _on_play() -> void:
	GameState.change_scene(GameState.SCENE_WORLD_MAP)


func _on_brigades() -> void:
	GameState.change_scene(GameState.SCENE_BRIGADES)


func _on_my_brigades() -> void:
	GameState.change_scene(GameState.SCENE_MY_BRIGADES)


func _on_equipment() -> void:
	GameState.change_scene(GameState.SCENE_EQUIPMENT)


func _on_quit() -> void:
	get_tree().quit()


func _on_reset() -> void:
	var d := ConfirmationDialog.new()
	d.dialog_text = "Сбросить прогресс кампании и баланс ресурсов? Собственные бригады сохранятся."
	d.ok_button_text = "Сбросить"
	d.cancel_button_text = "Отмена"
	d.confirmed.connect(func():
		GameState.reset_progress()
		Economy.reset()
		_update_balance())
	add_child(d)
	d.popup_centered()
