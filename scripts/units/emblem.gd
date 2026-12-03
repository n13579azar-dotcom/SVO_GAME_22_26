extends RefCounted
## Конструктор эмблем из доступных элементов: форма щита, рисунок поля, заряд (символ) и цвета.
## Эмблема — словарь: {"shape", "pattern", "charge", "c1", "c2", "c3"} (цвета — строки #RRGGBB).
## Рисуется векторно в _draw() любого CanvasItem. Эмблемы созданных игроком бригад — условные, не повторяют настоящие знаки.

const SHAPES := {"shield": "Щит", "round": "Круг", "square": "Квадрат", "diamond": "Ромб"}
const PATTERNS := {"plain": "Однотонное", "split_v": "Делено вертикально", "split_h": "Делено горизонтально",
	"cross": "Крест", "stripes": "Полосы", "diagonal": "Диагональ"}
const CHARGES := {"none": "Без символа", "star": "Звезда", "cross": "Крест", "sword": "Меч", "wings": "Крылья",
	"gear": "Шестерня", "laurel": "Лавр", "castle": "Башня", "bolt": "Молния", "sun": "Солнце"}
const PALETTE := ["#1f2937", "#f3f4f6", "#b91c1c", "#ea580c", "#facc15", "#16a34a", "#0d9488", "#2563eb", "#7c3aed", "#db2777", "#78716c", "#365314"]

static func default_spec() -> Dictionary:
	return {"shape": "shield", "pattern": "split_v", "charge": "star", "c1": "#2563eb", "c2": "#facc15", "c3": "#f3f4f6"}


static func _shape_points(shape: String, c: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	match shape:
		"round":
			for i in 40:
				var a := TAU * float(i) / 40.0
				out.append(c + Vector2(cos(a), sin(a)) * r)
		"square":
			out = PackedVector2Array([c + Vector2(-r, -r), c + Vector2(r, -r), c + Vector2(r, r), c + Vector2(-r, r)])
		"diamond":
			out = PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
		_:
			out = PackedVector2Array([c + Vector2(-r * 0.85, -r), c + Vector2(r * 0.85, -r), c + Vector2(r * 0.85, r * 0.15),
				c + Vector2(r * 0.45, r * 0.7), c + Vector2(0, r), c + Vector2(-r * 0.45, r * 0.7), c + Vector2(-r * 0.85, r * 0.15)])
	return out


## Отсечение выпуклого многоугольника полуплоскостью dot(p - c, n) >= off.
static func _clip(poly: PackedVector2Array, c: Vector2, n: Vector2, off: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var cnt := poly.size()
	for i in cnt:
		var a := poly[i]
		var b := poly[(i + 1) % cnt]
		var da := (a - c).dot(n) - off
		var db := (b - c).dot(n) - off
		if da >= 0.0:
			out.append(a)
		if (da >= 0.0) != (db >= 0.0):
			out.append(a.lerp(b, da / (da - db)))
	return out


static func _band(poly: PackedVector2Array, c: Vector2, n: Vector2, lo: float, hi: float) -> PackedVector2Array:
	var p := _clip(poly, c, n, lo)
	if p.size() < 3:
		return PackedVector2Array()
	return _clip(p, c, -n, -hi)


static func _fill(ci: CanvasItem, poly: PackedVector2Array, col: Color) -> void:
	if poly.size() >= 3:
		ci.draw_colored_polygon(poly, col)


static func draw_emblem(ci: CanvasItem, spec: Dictionary, c: Vector2, size: float) -> void:
	var r := size * 0.5
	var shape := str(spec.get("shape", "shield"))
	var c1 := Color(str(spec.get("c1", "#2563eb")))
	var c2 := Color(str(spec.get("c2", "#facc15")))
	var c3 := Color(str(spec.get("c3", "#f3f4f6")))
	var poly := _shape_points(shape, c, r)
	_fill(ci, poly, c1)
	match str(spec.get("pattern", "plain")):
		"split_v":
			_fill(ci, _band(poly, c, Vector2(1, 0), 0.0, r * 2.0), c2)
		"split_h":
			_fill(ci, _band(poly, c, Vector2(0, 1), 0.0, r * 2.0), c2)
		"cross":
			_fill(ci, _band(poly, c, Vector2(1, 0), -r * 0.22, r * 0.22), c2)
			_fill(ci, _band(poly, c, Vector2(0, 1), -r * 0.22, r * 0.22), c2)
		"stripes":
			_fill(ci, _band(poly, c, Vector2(1, 0), -r * 0.6, -r * 0.2), c2)
			_fill(ci, _band(poly, c, Vector2(1, 0), r * 0.2, r * 0.6), c2)
		"diagonal":
			_fill(ci, _band(poly, c, Vector2(0.7071, 0.7071), -r * 0.3, r * 0.3), c2)
	_draw_charge(ci, str(spec.get("charge", "none")), c, r * 0.62, c3)
	var outline := poly.duplicate()
	outline.append(poly[0])
	ci.draw_polyline(outline, Color(0, 0, 0, 0.9), maxf(1.5, size * 0.04))


static func _draw_charge(ci: CanvasItem, kind: String, c: Vector2, r: float, col: Color) -> void:
	var dark := Color(0, 0, 0, 0.55)
	match kind:
		"star":
			var pts := PackedVector2Array()
			for i in 10:
				var a := -PI * 0.5 + TAU * float(i) / 10.0
				pts.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.42))
			ci.draw_colored_polygon(pts, col)
			ci.draw_polyline(_closed(pts), dark, 1.2)
		"cross":
			var t := r * 0.28
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-t, -r), c + Vector2(t, -r), c + Vector2(t, -t), c + Vector2(r, -t), c + Vector2(r, t),
				c + Vector2(t, t), c + Vector2(t, r), c + Vector2(-t, r), c + Vector2(-t, t), c + Vector2(-r, t), c + Vector2(-r, -t), c + Vector2(-t, -t)]), col)
		"sword":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.14, -r * 0.6), c + Vector2(r * 0.14, r * 0.45),
				c + Vector2(-r * 0.14, r * 0.45), c + Vector2(-r * 0.14, -r * 0.6)]), col)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.45, r * 0.4), Vector2(r * 0.9, r * 0.14)), col)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.09, r * 0.5), Vector2(r * 0.18, r * 0.4)), col)
		"wings":
			for s in [-1.0, 1.0]:
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(s * r * 0.1, r * 0.3), c + Vector2(s * r, -r * 0.5), c + Vector2(s * r * 0.75, -r * 0.1),
					c + Vector2(s * r * 0.55, r * 0.05), c + Vector2(s * r * 0.4, r * 0.25)]), col)
		"gear":
			var gp := PackedVector2Array()
			for i in 16:
				var a := TAU * float(i) / 16.0
				gp.append(c + Vector2(cos(a), sin(a)) * (r if (i / 2) % 2 == 0 else r * 0.78))
			ci.draw_colored_polygon(gp, col)
			ci.draw_circle(c, r * 0.32, dark)
		"laurel":
			for s in [-1.0, 1.0]:
				for i in 5:
					var a := PI * 0.25 + float(i) * 0.3
					ci.draw_circle(c + Vector2(s * cos(a) * r * 0.85, sin(a) * r * 0.9 - r * 0.2), r * 0.13, col)
		"castle":
			ci.draw_rect(Rect2(c + Vector2(-r * 0.6, -r * 0.3), Vector2(r * 1.2, r * 1.1)), col)
			for i in 3:
				ci.draw_rect(Rect2(c + Vector2(-r * 0.6 + float(i) * r * 0.45, -r * 0.62), Vector2(r * 0.3, r * 0.32)), col)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.15, r * 0.3), Vector2(r * 0.3, r * 0.5)), dark)
		"bolt":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.2, -r), c + Vector2(-r * 0.5, r * 0.1), c + Vector2(-r * 0.05, r * 0.1),
				c + Vector2(-r * 0.25, r), c + Vector2(r * 0.55, -r * 0.2), c + Vector2(r * 0.1, -r * 0.2)]), col)
		"sun":
			ci.draw_circle(c, r * 0.45, col)
			for i in 8:
				var a := TAU * float(i) / 8.0
				ci.draw_line(c + Vector2(cos(a), sin(a)) * r * 0.62, c + Vector2(cos(a), sin(a)) * r, col, maxf(1.5, r * 0.12))


static func _closed(p: PackedVector2Array) -> PackedVector2Array:
	var o := p.duplicate()
	o.append(p[0])
	return o
