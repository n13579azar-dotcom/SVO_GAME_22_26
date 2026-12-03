extends RefCounted
## Процедурные модели вида сверху: пехотное отделение, танк, БМП, колёсный БТР, гусеничный
## транспортёр, грузовик. Рисуются векторно в _draw() любого CanvasItem (без файлов-текстур),
## поэтому масштабируются без потери качества и дёшевы для Android.
##
## Модель смотрит вдоль +X; корпус поворачивается на facing, башня — на turret.
## Камуфляж — пятна, детерминированные по seed. Цвет формирования — полоса/нарукавная повязка.

const MODELS := ["infantry", "tank", "tank_t72", "tank_t80", "ifv", "ifv1", "bmd", "apc_wheeled", "brdm", "apc_tracked", "truck", "car", "arv", "plane", "heli", "drone"]
const TRACK_COLOR := Color(0.10, 0.10, 0.10)
const METAL := Color(0.16, 0.16, 0.17)


## Смещение начала координат модели (для превью в интерфейсе); у подразделений в бою его нет.
static func _origin(ci: CanvasItem) -> Vector2:
	return ci.get_meta("model_origin", Vector2.ZERO)


## Анимационные параметры, передаваемые через метаданные узла рисования (чтобы не менять сигнатуры).
static func _recoil(ci: CanvasItem) -> float:
	return float(ci.get_meta("model_recoil", 0.0))


static func _odo(ci: CanvasItem) -> float:
	return float(ci.get_meta("model_odo", 0.0))


static func _style(ci: CanvasItem) -> Dictionary:
	return ci.get_meta("model_style", {})


## Палитры пиксельного камуфляжа (стилизация, не точная копия расцветок).
const CAMO_PALETTES := {
	"pixel": ["#6c7b4a", "#a89870", "#4b503a", "#3a3126"],
	"emr": ["#6a7852", "#9ca37e", "#4f5a3d", "#c3b48c"],
}


## Цифровой/пиксельный камуфляж формы: мелкие квадраты поверх основного цвета.
static func _uniform(ci: CanvasItem, body: Rect2, base: Color, seed_v: int) -> void:
	ci.draw_rect(body, base)
	var camo := str(_style(ci).get("camo", "plain"))
	if not CAMO_PALETTES.has(camo):
		return
	var pal: Array = CAMO_PALETTES[camo]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var cols := 3
	var rows := 5
	var cw := body.size.x / float(cols)
	var ch := body.size.y / float(rows)
	for r in rows:
		for c in cols:
			if rng.randf() < 0.62:
				ci.draw_rect(Rect2(body.position + Vector2(float(c) * cw, float(r) * ch), Vector2(cw, ch)), Color(str(pal[rng.randi() % pal.size()])))


## Цветной скотч на рукаве: полосы по списку цветов стиля формирования.
static func _armband(ci: CanvasItem, o: Vector2, sway: float, s: float, accent: Color) -> void:
	var cols: Array = _style(ci).get("armband", [])
	if cols.is_empty():
		ci.draw_rect(Rect2(o + Vector2(-1.0, 3.0 + sway) * s, Vector2(2.2, 2.0) * s), accent)
		return
	var n := cols.size()
	var w := 2.4 / float(n)
	for i in n:
		ci.draw_rect(Rect2(o + Vector2(-1.2 + float(i) * w, 3.0 + sway) * s, Vector2(w, 2.2) * s), Color(str(cols[i])))


## Тактические знаки на технике: у РФ — Z, V или O; у Украины — белый равносторонний треугольник или крест.
static func _marks(ci: CanvasItem, s: float, cx: float, cy: float) -> void:
	var kind := str(_style(ci).get("marks", "none"))
	if kind == "none":
		return
	var seed_v := int(ci.get_meta("model_seed", 0))
	var white := Color(1, 1, 1, 0.95)
	var shadow := Color(0, 0, 0, 0.75)
	var strokes: Array = []
	if kind == "ru":
		match seed_v % 3:
			0:
				strokes = [[[-2.2, -2.4], [2.2, -2.4], [-2.2, 2.4], [2.2, 2.4]]]
			1:
				strokes = [[[-2.4, -2.4], [0.0, 2.6], [2.4, -2.4]]]
			_:
				var ring: Array = []
				for i in 13:
					var a := TAU * float(i) / 12.0
					ring.append([cos(a) * 2.6, sin(a) * 2.9])
				strokes = [ring]
	else:
		if seed_v % 2 == 0:
			strokes = [[[0.0, -3.0], [2.8, 2.0], [-2.8, 2.0], [0.0, -3.0]]]
		else:
			strokes = [[[0.0, -3.0], [0.0, 3.0]], [[-3.0, 0.0], [3.0, 0.0]]]
	for pass_i in 2:
		for st in strokes:
			var pts := PackedVector2Array()
			for pt in st:
				pts.append(Vector2(cx + float(pt[0]), cy + float(pt[1])) * s)
			ci.draw_polyline(pts, shadow if pass_i == 0 else white, (2.8 if pass_i == 0 else 1.5) * s)


## Небольшой флаг на корме техники (виден у части машин): развевается.
static func _flag(ci: CanvasItem, s: float, px: float, py: float) -> void:
	var cols: Array = _style(ci).get("flag", [])
	var seed_v := int(ci.get_meta("model_seed", 0))
	if cols.is_empty() or seed_v % 4 != 0:
		return
	var t := float(ci.get_meta("model_time", 0.0))
	var n := cols.size()
	var h := 3.6 / float(n)
	ci.draw_line(Vector2(px, py + 2.0) * s, Vector2(px, py - 4.0) * s, METAL, 1.0 * s)
	for i in n:
		var wave := sin(t * 6.0 + float(i) * 0.8) * 0.7
		var y0 := py - 4.0 + float(i) * h
		ci.draw_colored_polygon(PackedVector2Array([Vector2(px, y0) * s, Vector2(px - 6.0, y0 + wave) * s, Vector2(px - 6.0, y0 + h + wave) * s, Vector2(px, y0 + h) * s]), Color(str(cols[i])))


## Красный крест на крыше санитарной машины.
static func _medical(ci: CanvasItem, s: float, cx: float, cy: float) -> void:
	if not bool(_style(ci).get("medical", false)):
		return
	ci.draw_rect(Rect2(Vector2(cx - 4.5, cy - 4.5) * s, Vector2(9.0, 9.0) * s), Color(1, 1, 1, 0.95))
	ci.draw_rect(Rect2(Vector2(cx - 1.0, cy - 3.6) * s, Vector2(2.0, 7.2) * s), Color("#dc2626"))
	ci.draw_rect(Rect2(Vector2(cx - 3.6, cy - 1.0) * s, Vector2(7.2, 2.0) * s), Color("#dc2626"))


static func _p(points: Array, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(Vector2(float(p[0]) * s, float(p[1]) * s))
	return out


static func _rect(ci: CanvasItem, x0: float, y0: float, x1: float, y1: float, s: float, col: Color) -> void:
	ci.draw_rect(Rect2(Vector2(x0, y0) * s, Vector2(x1 - x0, y1 - y0) * s), col)


## Камуфляжные пятна в пределах прямоугольника корпуса.
static func _camo(ci: CanvasItem, x0: float, y0: float, x1: float, y1: float, s: float, base: Color, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	for i in 5:
		var cx := rng.randf_range(x0 + 3.0, x1 - 3.0)
		var cy := rng.randf_range(y0 + 2.0, y1 - 2.0)
		var rad := rng.randf_range(2.5, 5.5)
		var pts := PackedVector2Array()
		for k in 7:
			var a := TAU * float(k) / 7.0
			var rr := rad * rng.randf_range(0.6, 1.2)
			var px := clampf(cx + cos(a) * rr, x0, x1)
			var py := clampf(cy + sin(a) * rr * 0.7, y0, y1)
			pts.append(Vector2(px, py) * s)
		var col := base.darkened(0.28) if i % 2 == 0 else base.lightened(0.14)
		ci.draw_colored_polygon(pts, col)


static func _wheels(ci: CanvasItem, xs: Array, y_in: float, y_out: float, s: float) -> void:
	for x in xs:
		_rect(ci, float(x) - 3.5, -y_out, float(x) + 3.5, -y_in, s, TRACK_COLOR)
		_rect(ci, float(x) - 3.5, y_in, float(x) + 3.5, y_out, s, TRACK_COLOR)


static func _tracks(ci: CanvasItem, x0: float, x1: float, y_in: float, y_out: float, s: float) -> void:
	_rect(ci, x0, -y_out, x1, -y_in, s, TRACK_COLOR)
	_rect(ci, x0, y_in, x1, y_out, s, TRACK_COLOR)
	# звенья гусениц движутся с пройденным путём
	var cx := x0 + 1.0 + fposmod(_odo(ci), 4.0)
	while cx < x1 - 0.5:
		ci.draw_line(Vector2(cx, -y_out) * s, Vector2(cx, -y_in) * s, Color(0.32, 0.32, 0.32, 0.8), 1.0)
		ci.draw_line(Vector2(cx, y_in) * s, Vector2(cx, y_out) * s, Color(0.32, 0.32, 0.32, 0.8), 1.0)
		cx += 4.0
	var x := x0 + 3.0
	while x < x1 - 2.0:
		ci.draw_circle(Vector2(x, -(y_in + y_out) * 0.5) * s, 1.5 * s, Color(0.3, 0.3, 0.3))
		ci.draw_circle(Vector2(x, (y_in + y_out) * 0.5) * s, 1.5 * s, Color(0.3, 0.3, 0.3))
		x += 5.0


## Главная точка входа. radius — радиус подразделения; time_s — время для анимации шага.
static func draw_model(ci: CanvasItem, model: String, radius: float, facing: float, turret: float,
		base: Color, accent: Color, seed_v: int, moving: bool, time_s: float, recoil: float = 0.0, odo: float = 0.0, style: Dictionary = {}) -> void:
	var s := radius / 20.0
	ci.set_meta("model_style", style)
	ci.set_meta("model_time", time_s)
	ci.set_meta("model_seed", seed_v)
	ci.set_meta("model_recoil", recoil)
	ci.set_meta("model_odo", odo)
	match model:
		"infantry":
			ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
			_infantry(ci, radius / 13.0, base, accent, moving, time_s)
		"tank":
			_tank(ci, s, facing, turret, base, accent, seed_v, 0)
		"tank_t72":
			_tank(ci, s, facing, turret, base, accent, seed_v, 1)
		"tank_t80":
			_tank(ci, s, facing, turret, base, accent, seed_v, 2)
		"ifv":
			_ifv(ci, s, facing, turret, base, accent, seed_v, 0)
		"ifv1":
			_ifv(ci, s, facing, turret, base, accent, seed_v, 1)
		"bmd":
			_ifv(ci, s, facing, turret, base, accent, seed_v, 2)
		"brdm":
			_brdm(ci, s, facing, turret, base, accent, seed_v)
		"car":
			_car(ci, s, facing, base, accent, seed_v)
		"arv":
			_arv(ci, s, facing, base, accent, seed_v)
		"plane":
			_plane(ci, s, facing, base, accent)
		"heli":
			_heli(ci, s, facing, base, accent, time_s)
		"drone":
			_drone(ci, s, facing, base, accent, time_s)
		"apc_wheeled":
			_apc_wheeled(ci, s, facing, turret, base, accent, seed_v)
		"apc_tracked":
			_apc_tracked(ci, s, facing, base, accent, seed_v)
		"truck":
			_truck(ci, s, facing, base, accent, seed_v)
		_:
			return
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- пехота

static func _infantry(ci: CanvasItem, s: float, base: Color, accent: Color, moving: bool, t: float) -> void:
	var offsets := [Vector2(-4, -6.5), Vector2(-5, 6.5), Vector2(5, 0)]
	for i in offsets.size():
		var o: Vector2 = offsets[i] * s
		var sway := sin(t * 9.0 + float(i) * 2.1) * 0.9 * s if moving else 0.0
		var body := Rect2(o + Vector2(-2.2, -5.0 + sway) * s, Vector2(4.4, 10.0) * s)
		# рюкзак
		ci.draw_rect(Rect2(o + Vector2(-5.0, -3.0 + sway) * s, Vector2(3.2, 6.0) * s), base.darkened(0.35))
		_uniform(ci, body, base, int(ci.get_meta("model_seed", 0)) + i * 17)
		ci.draw_rect(body, Color(0, 0, 0, 0.55), false, 1.0)
		_armband(ci, o, sway, s, accent)
		# каска
		ci.draw_circle(o + Vector2(0.4, sway) * s, 2.7 * s, base.darkened(0.2))
		ci.draw_arc(o + Vector2(0.4, sway) * s, 2.7 * s, 0.0, TAU, 10, Color(0, 0, 0, 0.6), 1.0)
		# оружие
		ci.draw_line(o + Vector2(1.5, 2.4 + sway) * s, o + Vector2(12.0, 2.4 + sway) * s, METAL, 1.6 * s)
		ci.draw_line(o + Vector2(1.0, 2.4 + sway) * s, o + Vector2(3.0, 2.4 + sway) * s, Color(0.4, 0.28, 0.16), 2.0 * s)


# ---------------------------------------------------------------- танк

static func _tank(ci: CanvasItem, s: float, facing: float, turret: float, base: Color, accent: Color, seed_v: int, variant: int) -> void:
	var rounded := variant == 1
	var rc := _recoil(ci)
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	_tracks(ci, -18.0, 18.0, 9.0, 15.0, s)
	var hull := _p([[-18, -10], [14, -10], [19.5, -5], [19.5, 5], [14, 10], [-18, 10]], s)
	ci.draw_colored_polygon(hull, base)
	_camo(ci, -17.0, -9.0, 17.0, 9.0, s, base, seed_v)
	ci.draw_polyline(_close(hull), Color(0, 0, 0, 0.85), 1.5)
	# навесная защита (условные блоки) на лобовой части
	for i in 4:
		_rect(ci, 9.0, -8.0 + float(i) * 4.2, 13.0, -5.5 + float(i) * 4.2, s, base.darkened(0.45))
	# силовая решётка кормы
	_rect(ci, -18.0, -6.0, -14.0, 6.0, s, base.darkened(0.3))
	# полоса формирования на корпусе
	_rect(ci, -9.0, -1.2, 5.0, 1.2, s, accent)
	_marks(ci, s, -4.0, 0.0)
	_flag(ci, s, -17.0, -7.0)

	ci.draw_set_transform(_origin(ci), turret, Vector2.ONE)
	var tpts: Array = []
	var n := 12
	for i in n:
		var a := TAU * float(i) / float(n)
		var rx := 10.0 if rounded else 11.5
		var ry := 9.0 if rounded else 8.0
		tpts.append([-1.0 + cos(a) * rx, sin(a) * ry])
	var tp := _p(tpts, s)
	ci.draw_colored_polygon(tp, base.lightened(0.06))
	ci.draw_polyline(_close(tp), Color(0, 0, 0, 0.85), 1.5)
	# ствол с эжекционным кожухом
	_rect(ci, 9.0, -1.5, 33.0 - rc * 5.0, 1.5, s, METAL)
	_rect(ci, 19.0 - rc * 4.0, -2.2, 24.0 - rc * 4.0, 2.2, s, METAL.lightened(0.1))
	_rect(ci, 8.0, -3.2, 12.0, 3.2, s, base.darkened(0.35))
	# люки и зенитный пулемёт
	ci.draw_circle(Vector2(-3.0, -3.5) * s, 2.6 * s, Color(0.08, 0.08, 0.08))
	ci.draw_circle(Vector2(-3.0, 3.5) * s, 2.2 * s, Color(0.12, 0.12, 0.12))
	ci.draw_line(Vector2(-3.0, 3.5) * s, Vector2(3.0, 3.5) * s, METAL, 1.2 * s)
	# комплекс дымовых гранатомётов (7 — у «танка 72», 3 — у другого, условно)
	var smoke_n := 4 if rounded else (5 if variant == 2 else 3)
	for i in smoke_n:
		_rect(ci, 5.0, -8.0 + float(i) * 1.4, 7.0, -7.2 + float(i) * 1.4, s, METAL)
		_rect(ci, 5.0, 6.6 - float(i) * 1.4, 7.0, 7.4 - float(i) * 1.4, s, METAL)


# ---------------------------------------------------------------- БМП

static func _ifv(ci: CanvasItem, s: float, facing: float, turret: float, base: Color, accent: Color, seed_v: int, variant: int) -> void:
	var rc := _recoil(ci)
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	_tracks(ci, -17.0, 17.0, 8.0, 12.5, s)
	var hull := _p([[-17, -9], [12, -9], [19, -4], [19, 4], [12, 9], [-17, 9]], s)
	ci.draw_colored_polygon(hull, base)
	_camo(ci, -16.0, -8.0, 15.0, 8.0, s, base, seed_v)
	ci.draw_polyline(_close(hull), Color(0, 0, 0, 0.85), 1.5)
	_rect(ci, -9.0, -1.0, 4.0, 1.0, s, accent)
	_marks(ci, s, -6.0, 0.0)
	_flag(ci, s, -16.0, -7.0)
	# десантные люки сзади
	ci.draw_circle(Vector2(-12.0, -4.0) * s, 2.3 * s, Color(0.09, 0.09, 0.09))
	ci.draw_circle(Vector2(-12.0, 4.0) * s, 2.3 * s, Color(0.09, 0.09, 0.09))
	ci.draw_set_transform(_origin(ci), turret, Vector2.ONE)
	var tp := _p([[-5, -6], [4, -6.5], [8, -3], [8, 3], [4, 6.5], [-5, 6]], s)
	ci.draw_colored_polygon(tp, base.lightened(0.08))
	ci.draw_polyline(_close(tp), Color(0, 0, 0, 0.85), 1.4)
	if variant == 1:
		# короткое орудие большого калибра
		_rect(ci, 7.0, -1.8, 19.0 - rc * 2.0, 1.8, s, METAL)
	else:
		_rect(ci, 7.0, -0.9, 25.0 - rc * 3.0, 0.9, s, METAL)
		_rect(ci, 3.0, -8.5, 8.0, -6.0, s, METAL.lightened(0.15))
	ci.draw_circle(Vector2(-2.0, 2.5) * s, 2.0 * s, Color(0.1, 0.1, 0.1))


# ---------------------------------------------------------------- колёсный БТР

static func _apc_wheeled(ci: CanvasItem, s: float, facing: float, turret: float, base: Color, accent: Color, seed_v: int) -> void:
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	_wheels(ci, [-12, -4.5, 4.5, 12], 8.0, 11.5, s)
	var hull := _p([[-17, -8], [9, -8], [18, -4], [18, 4], [9, 8], [-17, 8]], s)
	ci.draw_colored_polygon(hull, base)
	_camo(ci, -16.0, -7.0, 14.0, 7.0, s, base, seed_v)
	ci.draw_polyline(_close(hull), Color(0, 0, 0, 0.85), 1.5)
	_rect(ci, -10.0, -1.0, 3.0, 1.0, s, accent)
	_marks(ci, s, -6.0, 0.0)
	_medical(ci, s, -8.0, 0.0)
	_flag(ci, s, -16.0, -6.0)
	# люки десанта на крыше
	ci.draw_circle(Vector2(-9.0, -3.5) * s, 2.2 * s, Color(0.09, 0.09, 0.09))
	ci.draw_circle(Vector2(-9.0, 3.5) * s, 2.2 * s, Color(0.09, 0.09, 0.09))
	ci.draw_set_transform(_origin(ci), turret, Vector2.ONE)
	ci.draw_circle(Vector2(3.0, 0.0) * s, 4.8 * s, base.lightened(0.1))
	ci.draw_arc(Vector2(3.0, 0.0) * s, 4.8 * s, 0.0, TAU, 14, Color(0, 0, 0, 0.85), 1.3)
	_rect(ci, 5.0, -0.8, 18.0 - _recoil(ci) * 2.0, 0.8, s, METAL)
	_rect(ci, 3.0, -1.6, 7.0, 1.6, s, METAL.lightened(0.12))


# ---------------------------------------------------------------- гусеничный транспортёр

static func _apc_tracked(ci: CanvasItem, s: float, facing: float, base: Color, accent: Color, seed_v: int) -> void:
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	_tracks(ci, -16.0, 15.0, 8.0, 12.5, s)
	var hull := _p([[-16, -9], [10, -9], [17, -5], [17, 5], [10, 9], [-16, 9]], s)
	ci.draw_colored_polygon(hull, base)
	_camo(ci, -15.0, -8.0, 14.0, 8.0, s, base, seed_v)
	ci.draw_polyline(_close(hull), Color(0, 0, 0, 0.85), 1.5)
	_rect(ci, -9.0, -1.0, 3.0, 1.0, s, accent)
	_marks(ci, s, -6.0, 3.0)
	ci.draw_arc(Vector2(3.0, -4.0) * s, 2.6 * s, 0.0, TAU, 10, METAL, 1.6)
	ci.draw_line(Vector2(3.0, -4.0) * s, Vector2(11.0, -4.0) * s, METAL, 1.4 * s)
	for i in 3:
		ci.draw_circle(Vector2(-11.0 + float(i) * 4.0, 3.5) * s, 1.8 * s, Color(0.09, 0.09, 0.09))


# ---------------------------------------------------------------- грузовик

static func _truck(ci: CanvasItem, s: float, facing: float, base: Color, accent: Color, seed_v: int) -> void:
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	_wheels(ci, [-12, -2.5, 10], 8.0, 11.5, s)
	# кузов с тентом
	_rect(ci, -19.0, -8.0, 5.0, 8.0, s, base.lightened(0.05))
	_rect(ci, -19.0, -8.0, 5.0, 8.0, s, Color(0, 0, 0, 0.0))
	ci.draw_rect(Rect2(Vector2(-19.0, -8.0) * s, Vector2(24.0, 16.0) * s), Color(0, 0, 0, 0.8), false, 1.5)
	for i in 4:
		ci.draw_line(Vector2(-15.0 + float(i) * 6.0, -8.0) * s, Vector2(-15.0 + float(i) * 6.0, 8.0) * s, Color(0, 0, 0, 0.35), 1.0)
	_camo(ci, -18.0, -7.0, 4.0, 7.0, s, base, seed_v)
	_rect(ci, -12.0, -1.0, -4.0, 1.0, s, accent)
	_marks(ci, s, -9.0, 0.0)
	# кабина
	_rect(ci, 5.0, -8.0, 17.0, 8.0, s, base.darkened(0.12))
	ci.draw_rect(Rect2(Vector2(5.0, -8.0) * s, Vector2(12.0, 16.0) * s), Color(0, 0, 0, 0.8), false, 1.5)
	_rect(ci, 12.5, -6.5, 15.5, 6.5, s, Color(0.55, 0.7, 0.8, 0.8))


static func _close(pts: PackedVector2Array) -> PackedVector2Array:
	var out := pts.duplicate()
	if pts.size() > 0:
		out.append(pts[0])
	return out


# ---------------------------------------------------------------- дополнительные модели

static func _brdm(ci: CanvasItem, s: float, facing: float, turret: float, base: Color, accent: Color, seed_v: int) -> void:
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	_wheels(ci, [-9.0, 8.0], 7.0, 10.5, s)
	var hull := _p([[-15, -7], [8, -7], [16, -3], [16, 3], [8, 7], [-15, 7]], s)
	ci.draw_colored_polygon(hull, base)
	_camo(ci, -14.0, -6.0, 12.0, 6.0, s, base, seed_v)
	ci.draw_polyline(_close(hull), Color(0, 0, 0, 0.85), 1.4)
	_rect(ci, -8.0, -1.0, 2.0, 1.0, s, accent)
	ci.draw_set_transform(_origin(ci), turret, Vector2.ONE)
	ci.draw_circle(Vector2(2.0, 0.0) * s, 4.2 * s, base.lightened(0.1))
	ci.draw_arc(Vector2(2.0, 0.0) * s, 4.2 * s, 0.0, TAU, 12, Color(0, 0, 0, 0.85), 1.2)
	_rect(ci, 4.0, -0.7, 15.0 - _recoil(ci) * 2.0, 0.7, s, METAL)


static func _car(ci: CanvasItem, s: float, facing: float, base: Color, accent: Color, seed_v: int) -> void:
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	_wheels(ci, [-8.0, 8.0], 6.0, 9.0, s)
	_rect(ci, -13.0, -6.0, 13.0, 6.0, s, base)
	ci.draw_rect(Rect2(Vector2(-13.0, -6.0) * s, Vector2(26.0, 12.0) * s), Color(0, 0, 0, 0.85), false, 1.4)
	_camo(ci, -12.0, -5.0, 12.0, 5.0, s, base, seed_v)
	_rect(ci, 2.0, -5.0, 8.0, 5.0, s, Color(0.55, 0.7, 0.8, 0.85))
	_rect(ci, -9.0, -0.8, -3.0, 0.8, s, accent)
	_rect(ci, 9.5, -4.5, 12.5, -2.5, s, Color(0.95, 0.9, 0.6))
	_rect(ci, 9.5, 2.5, 12.5, 4.5, s, Color(0.95, 0.9, 0.6))


static func _arv(ci: CanvasItem, s: float, facing: float, base: Color, accent: Color, seed_v: int) -> void:
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	_tracks(ci, -18.0, 18.0, 9.0, 15.0, s)
	var hull := _p([[-18, -10], [14, -10], [19.5, -5], [19.5, 5], [14, 10], [-18, 10]], s)
	ci.draw_colored_polygon(hull, base.darkened(0.05))
	_camo(ci, -17.0, -9.0, 17.0, 9.0, s, base, seed_v)
	ci.draw_polyline(_close(hull), Color(0, 0, 0, 0.85), 1.5)
	_rect(ci, -12.0, -1.2, 2.0, 1.2, s, accent)
	# рубка, кран-стрела и отвал
	_rect(ci, -6.0, -7.0, 6.0, 7.0, s, base.lightened(0.08))
	ci.draw_rect(Rect2(Vector2(-6.0, -7.0) * s, Vector2(12.0, 14.0) * s), Color(0, 0, 0, 0.85), false, 1.4)
	ci.draw_line(Vector2(-4.0, 5.0) * s, Vector2(16.0, 7.0) * s, METAL, 2.2 * s)
	_rect(ci, 15.0, -11.0, 20.0, 11.0, s, METAL.lightened(0.15))


static func _plane(ci: CanvasItem, s: float, facing: float, base: Color, accent: Color) -> void:
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	var body := _p([[26, 0], [8, -4], [-18, -4], [-26, 0], [-18, 4], [8, 4]], s)
	ci.draw_colored_polygon(body, base.lightened(0.05))
	ci.draw_polyline(_close(body), Color(0, 0, 0, 0.85), 1.4)
	for sg in [-1.0, 1.0]:
		ci.draw_colored_polygon(_p([[6, sg * 3], [-8, sg * 30], [-14, sg * 30], [-8, sg * 3]], s), base)
		ci.draw_colored_polygon(_p([[-18, sg * 2], [-24, sg * 12], [-28, sg * 12], [-26, sg * 2]], s), base)
	_rect(ci, -6.0, -1.0, 4.0, 1.0, s, accent)
	ci.draw_circle(Vector2(12.0, 0.0) * s, 2.2 * s, Color(0.4, 0.6, 0.8))


static func _heli(ci: CanvasItem, s: float, facing: float, base: Color, accent: Color, t: float) -> void:
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	var body := _p([[16, 0], [10, -6], [-8, -6], [-14, -2], [-30, -1.4], [-30, 1.4], [-14, 2], [-8, 6], [10, 6]], s)
	ci.draw_colored_polygon(body, base)
	ci.draw_polyline(_close(body), Color(0, 0, 0, 0.85), 1.4)
	_rect(ci, -2.0, -1.0, 8.0, 1.0, s, accent)
	ci.draw_colored_polygon(_p([[13, 0], [8, -4], [8, 4]], s), Color(0.45, 0.65, 0.8, 0.9))
	# хвостовой винт и несущий винт вращаются
	var a := t * 28.0
	ci.draw_line(Vector2(-29.0, -5.0 * sin(a)) * s, Vector2(-29.0, 5.0 * sin(a)) * s, METAL, 1.6 * s)
	var c := Vector2(0, 0)
	for i in 4:
		var ang := a + float(i) * PI * 0.5
		ci.draw_line(c, Vector2(cos(ang), sin(ang)) * 26.0 * s, Color(0.1, 0.1, 0.1, 0.55), 2.0 * s)
	ci.draw_circle(c, 2.4 * s, METAL)


static func _drone(ci: CanvasItem, s: float, facing: float, base: Color, accent: Color, t: float) -> void:
	ci.draw_set_transform(_origin(ci), facing, Vector2.ONE)
	ci.draw_rect(Rect2(Vector2(-5.0, -3.5) * s, Vector2(10.0, 7.0) * s), base)
	ci.draw_rect(Rect2(Vector2(-5.0, -3.5) * s, Vector2(10.0, 7.0) * s), Color(0, 0, 0, 0.85), false, 1.2)
	_rect(ci, 1.0, -1.0, 5.0, 1.0, s, accent)
	var a := t * 60.0
	for k in [Vector2(9, 9), Vector2(-9, 9), Vector2(9, -9), Vector2(-9, -9)]:
		ci.draw_line(Vector2.ZERO, k * s, METAL, 1.4 * s)
		var rc: Vector2 = k * s
		ci.draw_circle(rc, 4.2 * s, Color(0.1, 0.1, 0.1, 0.25))
		ci.draw_line(rc + Vector2(cos(a), sin(a)) * 4.6 * s, rc - Vector2(cos(a), sin(a)) * 4.6 * s, Color(0.85, 0.85, 0.85, 0.9), 1.3 * s)
