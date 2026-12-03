extends Control
## Фон главного меню: плавная смена фото (перекрёстное затухание), медленный «наезд» камеры (Ken Burns),
## затемнение, виньетка и плывущие пылинки — для атмосферы. Список фото и флаги показа — data/menu/photos.json
## (показываются только фото с enabled: true).

const CONFIG_PATH := "res://data/menu/photos.json"

var _paths: Array = []
var _front: TextureRect
var _back: TextureRect
var _idx: int = -1
var _hold: float = 7.0
var _fade: float = 1.8
var _dust: CPUParticles2D


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_load_config()
	_back = _make_layer()
	_front = _make_layer()
	_make_grade()
	_make_dust()
	resized.connect(_on_resized)
	if _paths.is_empty():
		var fallback := ColorRect.new()
		fallback.color = Color("#111827")
		add_child(fallback)
		move_child(fallback, 0)
		fallback.set_anchors_preset(Control.PRESET_FULL_RECT)
		return
	_run()


func _load_config() -> void:
	var f := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if f == null:
		push_warning("MenuSlideshow: нет %s" % CONFIG_PATH)
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	_hold = float(parsed.get("hold_seconds", 7.0))
	_fade = float(parsed.get("fade_seconds", 1.8))
	for p in parsed.get("photos", []):
		if bool(p.get("enabled", false)):
			_paths.append(str(p.get("file", "")))


func _make_layer() -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate.a = 0.0
	add_child(t)
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	return t


## Затемнение и виньетка поверх фото.
func _make_grade() -> void:
	var tint := ColorRect.new()
	tint.color = Color(0.03, 0.05, 0.07, 0.42)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.0))
	g.set_color(1, Color(0, 0, 0, 0.78))
	g.set_offset(0, 0.45)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 256
	gt.height = 256
	var vig := TextureRect.new()
	vig.texture = gt
	vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)


func _make_dust() -> void:
	_dust = CPUParticles2D.new()
	_dust.amount = 36
	_dust.lifetime = 10.0
	_dust.preprocess = 10.0
	_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dust.emission_rect_extents = Vector2(640, 360)
	_dust.direction = Vector2(0.3, -1.0)
	_dust.spread = 30.0
	_dust.gravity = Vector2.ZERO
	_dust.initial_velocity_min = 6.0
	_dust.initial_velocity_max = 16.0
	_dust.scale_amount_min = 1.0
	_dust.scale_amount_max = 2.6
	_dust.color = Color(1, 1, 1, 0.22)
	add_child(_dust)
	_on_resized()


func _on_resized() -> void:
	if _dust != null:
		_dust.position = size * 0.5
		_dust.emission_rect_extents = size * 0.5
	for t in [_front, _back]:
		if t != null:
			(t as TextureRect).pivot_offset = size * 0.5


func _run() -> void:
	while is_inside_tree():
		_advance()
		await get_tree().create_timer(_hold).timeout


func _advance() -> void:
	_idx = (_idx + 1) % _paths.size()
	var tex := load(str(_paths[_idx])) as Texture2D
	if tex == null:
		return
	var incoming := _back
	var outgoing := _front
	_back = outgoing
	_front = incoming
	incoming.texture = tex
	incoming.scale = Vector2.ONE
	# точка «наезда» меняется от кадра к кадру: движение не повторяется
	var corners := [Vector2(0.35, 0.4), Vector2(0.65, 0.45), Vector2(0.5, 0.65), Vector2(0.4, 0.3)]
	incoming.pivot_offset = size * (corners[_idx % corners.size()] as Vector2)
	incoming.modulate.a = 0.0
	move_child(incoming, 1 if get_child_count() > 1 else 0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(incoming, "modulate:a", 1.0, _fade)
	tw.tween_property(outgoing, "modulate:a", 0.0, _fade)
	tw.tween_property(incoming, "scale", Vector2(1.08, 1.08), _hold + _fade).set_trans(Tween.TRANS_SINE)
