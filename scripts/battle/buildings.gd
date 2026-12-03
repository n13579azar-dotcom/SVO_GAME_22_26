extends Node2D
## Отдельные здания на боевой карте: прочность, повреждения, обрушение, руины.
##
## Здания берутся из features сценария:
##   {"type": "building", "rect": [x, y, w, h], "kind": "house|shop|industrial|hospital|school", "hp": 260}
## а для каждого блока {"type": "town", "rect": ...} дома достраиваются автоматически
## (детерминированно по положению блока). Укрытие в целом здании сильнее, чем в «городе»;
## разрушенное здание превращается в руины: укрытие хуже, проходимость выше.
## Урон зданиям наносят взрывные боеприпасы (см. battle.on_shot / damage_area).

signal building_destroyed(b: Dictionary)

const STATE_INTACT := 0
const STATE_DAMAGED := 1
const STATE_DESTROYED := 2
const CELL := 128.0
const TONES := [Color("#8b5e3c"), Color("#7a4b3a"), Color("#6f7b86"), Color("#9a8f7a"), Color("#7d6b52")]
const HP_BY_KIND := {"house": 220.0, "shop": 260.0, "industrial": 520.0, "hospital": 420.0, "school": 380.0,
	"apartment": 520.0, "garage": 130.0, "warehouse": 600.0}
const COLLAPSE_DAMAGE := 35.0

var battle: Node = null
var list: Array = []
## Декор без прочности и укрытия: дворы, заборы, парковки, деревья (рисуется под/над зданиями)
var _yards: Array = []
var _fences: Array = []
var _parking: Array = []
var _trees: Array = []
var _grid: Dictionary = {}


func setup(p_battle: Node, features: Array) -> void:
	battle = p_battle
	list.clear()
	_grid.clear()
	_yards.clear()
	_fences.clear()
	_parking.clear()
	_trees.clear()
	for f in features:
		var t := str(f.get("type", ""))
		if t == "building":
			var a: Array = f.get("rect", [0, 0, 0, 0])
			_add(Rect2(float(a[0]), float(a[1]), float(a[2]), float(a[3])), str(f.get("kind", "house")), float(f.get("hp", 0.0)))
		elif t == "town":
			_generate_town(f)
	_index()
	queue_redraw()


func _add(rect: Rect2, kind: String, hp: float) -> void:
	var max_hp := hp if hp > 0.0 else float(HP_BY_KIND.get(kind, 220.0))
	var sd := int(rect.position.x * 31.0 + rect.position.y * 17.0) & 0x7fffffff
	list.append({
		"rect": rect, "kind": kind, "hp": max_hp, "max_hp": max_hp, "state": STATE_INTACT,
		"tone": sd % TONES.size(), "seed": sd,
	})


## Блок «город» заполняется по сетке 44×44. Стиль блока (поле "style"): urban — многоэтажки, магазины, дворы;
## village — редкие дома с огородами, заборами и деревьями; industrial — склады и гаражи; mixed (по умолчанию) — всего понемногу.
func _generate_town(f: Dictionary) -> void:
	var a: Array = f.get("rect", [0, 0, 0, 0])
	var r := Rect2(float(a[0]), float(a[1]), float(a[2]), float(a[3]))
	var style := str(f.get("style", "mixed"))
	var cell := 44.0
	var cols := maxi(1, int(r.size.x / cell))
	var rows := maxi(1, int(r.size.y / cell))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(r.position.x * 7.0 + r.position.y * 13.0) + 1
	var ox := r.position.x + (r.size.x - float(cols) * cell) * 0.5
	var oy := r.position.y + (r.size.y - float(rows) * cell) * 0.5
	for cy in rows:
		for cx in cols:
			var center := Vector2(ox + (float(cx) + 0.5) * cell, oy + (float(cy) + 0.5) * cell)
			var roll := rng.randf()
			var kind := "house"
			var w := rng.randf_range(26.0, 36.0)
			var h := rng.randf_range(22.0, 32.0)
			match style:
				"urban":
					if roll < 0.55:
						kind = "apartment"
						w = rng.randf_range(38.0, 44.0)
						h = rng.randf_range(20.0, 26.0)
					elif roll < 0.8:
						kind = "shop"
					elif roll < 0.9:
						kind = "garage"
						w = rng.randf_range(24.0, 32.0)
						h = rng.randf_range(12.0, 16.0)
				"village":
					if roll < 0.25:
						continue
					w = rng.randf_range(20.0, 28.0)
					h = rng.randf_range(16.0, 24.0)
				"industrial":
					if roll < 0.55:
						kind = "warehouse"
						w = rng.randf_range(36.0, 42.0)
						h = rng.randf_range(28.0, 38.0)
					elif roll < 0.85:
						kind = "garage"
						w = rng.randf_range(24.0, 32.0)
						h = rng.randf_range(12.0, 16.0)
					else:
						kind = "industrial"
						w = rng.randf_range(34.0, 42.0)
						h = rng.randf_range(26.0, 34.0)
				_:
					if roll < 0.12:
						kind = "shop"
					elif roll < 0.27:
						kind = "apartment"
						w = rng.randf_range(38.0, 44.0)
						h = rng.randf_range(20.0, 26.0)
					elif roll < 0.35:
						kind = "garage"
						w = rng.randf_range(24.0, 32.0)
						h = rng.randf_range(12.0, 16.0)
					elif roll < 0.4:
						kind = "warehouse"
						w = rng.randf_range(36.0, 42.0)
						h = rng.randf_range(28.0, 36.0)
			var rect := Rect2(center - Vector2(w, h) * 0.5, Vector2(w, h))
			_add(rect, kind, 0.0)
			_decorate(rect, kind, Rect2(center - Vector2(cell, cell) * 0.5, Vector2(cell, cell)), style, rng)


## Дворы, заборы, парковки и деревья вокруг здания в пределах своей клетки.
func _decorate(rect: Rect2, kind: String, cell_rect: Rect2, style: String, rng: RandomNumberGenerator) -> void:
	if kind == "house":
		_yards.append(cell_rect.grow(-2.0))
		var fr := cell_rect.grow(-3.0)
		_fences.append([fr.position, Vector2(fr.end.x, fr.position.y)])
		_fences.append([Vector2(fr.end.x, fr.position.y), fr.end])
		_fences.append([fr.end, Vector2(fr.position.x, fr.end.y)])
		_fences.append([Vector2(fr.position.x, fr.end.y), fr.position])
	elif kind == "apartment":
		_yards.append(cell_rect.grow(-1.0))
		var pr := Rect2(cell_rect.position + Vector2(4, cell_rect.size.y - 11.0), Vector2(cell_rect.size.x - 8.0, 8.0))
		_parking.append(pr)
	var n_trees := 3 if style == "village" else (2 if kind == "house" or kind == "apartment" else 0)
	for i in n_trees:
		for attempt in 6:
			var p := cell_rect.position + Vector2(rng.randf_range(4.0, cell_rect.size.x - 4.0), rng.randf_range(4.0, cell_rect.size.y - 4.0))
			if not rect.grow(5.0).has_point(p):
				_trees.append({"p": p, "r": rng.randf_range(4.0, 7.0), "t": rng.randf_range(0.0, 1.0)})
				break


func _index() -> void:
	for i in list.size():
		var r: Rect2 = list[i]["rect"]
		var x0 := int(floor(r.position.x / CELL))
		var x1 := int(floor(r.end.x / CELL))
		var y0 := int(floor(r.position.y / CELL))
		var y1 := int(floor(r.end.y / CELL))
		for gx in range(x0, x1 + 1):
			for gy in range(y0, y1 + 1):
				var key := Vector2i(gx, gy)
				if not _grid.has(key):
					_grid[key] = []
				(_grid[key] as Array).append(i)


# ---------------------------------------------------------------- запросы

## Здание в точке или пустой словарь.
func building_at(p: Vector2) -> Dictionary:
	var key := Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL)))
	if not _grid.has(key):
		return {}
	for i in _grid[key]:
		var b: Dictionary = list[i]
		if (b["rect"] as Rect2).has_point(p):
			return b
	return {}


## Тип рельефа для логики: "building" (целое/повреждённое), "rubble" (руины) или "" (нет здания).
func terrain_kind_at(p: Vector2) -> String:
	var b := building_at(p)
	if b.is_empty():
		return ""
	return "rubble" if int(b["state"]) == STATE_DESTROYED else "building"


func count_by_state() -> Dictionary:
	var out := {"intact": 0, "damaged": 0, "destroyed": 0}
	for b in list:
		match int(b["state"]):
			STATE_INTACT:
				out["intact"] += 1
			STATE_DAMAGED:
				out["damaged"] += 1
			_:
				out["destroyed"] += 1
	return out


# ---------------------------------------------------------------- урон

## Урон по площади (взрыв, снаряд). Убывает к краю радиуса.
func damage_area(center: Vector2, radius: float, amount: float) -> void:
	var seen: Dictionary = {}
	var x0 := int(floor((center.x - radius) / CELL))
	var x1 := int(floor((center.x + radius) / CELL))
	var y0 := int(floor((center.y - radius) / CELL))
	var y1 := int(floor((center.y + radius) / CELL))
	for gx in range(x0, x1 + 1):
		for gy in range(y0, y1 + 1):
			var key := Vector2i(gx, gy)
			if not _grid.has(key):
				continue
			for i in _grid[key]:
				if seen.has(i):
					continue
				seen[i] = true
				_hit(list[i], center, radius, amount)


func _hit(b: Dictionary, center: Vector2, radius: float, amount: float) -> void:
	if int(b["state"]) == STATE_DESTROYED:
		return
	var r: Rect2 = b["rect"]
	var closest := Vector2(clampf(center.x, r.position.x, r.end.x), clampf(center.y, r.position.y, r.end.y))
	var d := closest.distance_to(center)
	if d > radius:
		return
	var falloff := 1.0 - 0.6 * (d / maxf(radius, 1.0))
	b["hp"] = float(b["hp"]) - amount * falloff
	var old_state := int(b["state"])
	if float(b["hp"]) <= 0.0:
		b["hp"] = 0.0
		b["state"] = STATE_DESTROYED
	elif float(b["hp"]) <= 0.6 * float(b["max_hp"]):
		b["state"] = STATE_DAMAGED
	if int(b["state"]) != old_state:
		_on_state_changed(b)
		queue_redraw()


func _on_state_changed(b: Dictionary) -> void:
	var r: Rect2 = b["rect"]
	var fx: Node = battle.fx if battle != null else null
	if int(b["state"]) == STATE_DAMAGED:
		if fx != null:
			fx.explosion(r.get_center(), 0.7)
			fx.burn(r.get_center(), 10.0)
	elif int(b["state"]) == STATE_DESTROYED:
		if fx != null:
			fx.building_collapse(r)
			fx.burn(r.get_center(), 22.0)
		if battle != null:
			for u in battle.units.duplicate():
				if is_instance_valid(u) and u.alive and u.carried_by == null and r.has_point(u.position):
					u.take_damage(COLLAPSE_DAMAGE, null)
		building_destroyed.emit(b)


# ---------------------------------------------------------------- отрисовка

func _draw() -> void:
	for y in _yards:
		draw_rect(y, Color(0.27, 0.38, 0.22, 0.55))
	for pk in _parking:
		draw_rect(pk, Color(0.22, 0.23, 0.25, 0.9))
		var cars := int(pk.size.x / 9.0)
		for i in cars:
			if (i * 7 + int(pk.position.x)) % 3 != 0:
				draw_rect(Rect2(pk.position + Vector2(1.5 + float(i) * 9.0, 1.5), Vector2(6.0, 5.0)), Color.from_hsv(float((i * 37 + int(pk.position.y)) % 100) / 100.0, 0.35, 0.7))
	for fe in _fences:
		draw_line(fe[0], fe[1], Color(0.45, 0.33, 0.2, 0.8), 1.2)
	for b in list:
		var r: Rect2 = b["rect"]
		var rng := RandomNumberGenerator.new()
		rng.seed = int(b["seed"])
		var tone: Color = TONES[int(b["tone"])]
		match int(b["state"]):
			STATE_INTACT:
				_draw_roof(r, tone, false, rng, str(b["kind"]))
			STATE_DAMAGED:
				_draw_roof(r, tone.darkened(0.25), true, rng, str(b["kind"]))
			_:
				_draw_rubble(r, rng)
	for t in _trees:
		var tp: Vector2 = t["p"]
		var tr: float = float(t["r"])
		draw_circle(tp + Vector2(2, 3), tr, Color(0, 0, 0, 0.25))
		draw_circle(tp, tr, Color(0.16 + 0.1 * float(t["t"]), 0.36 + 0.14 * float(t["t"]), 0.15, 0.95))
		draw_circle(tp + Vector2(-tr * 0.25, -tr * 0.25), tr * 0.5, Color(0.28, 0.5, 0.22, 0.7))


func _draw_roof(r: Rect2, roof: Color, damaged: bool, rng: RandomNumberGenerator, kind: String = "house") -> void:
	var tall := kind == "apartment" or kind == "hospital" or kind == "school"
	draw_rect(Rect2(r.position + (Vector2(7, 9) if tall else Vector2(4, 5)), r.size), Color(0, 0, 0, 0.32))
	var c := r.get_center()
	match kind:
		"apartment", "hospital", "school":
			# плоская крыша: светлый бетон, вентшахты и выход на крышу
			draw_rect(r, Color(0.52, 0.53, 0.55).lerp(roof, 0.15))
			draw_rect(r, Color(0, 0, 0, 0.8), false, 2.0)
			for i in 3:
				draw_rect(Rect2(Vector2(r.position.x + 5.0 + float(i) * r.size.x * 0.3, c.y - 2.5), Vector2(5, 5)), Color(0.3, 0.31, 0.33))
			if kind == "hospital":
				draw_rect(Rect2(c - Vector2(5, 5), Vector2(10, 10)), Color(1, 1, 1, 0.9))
				draw_rect(Rect2(c - Vector2(1.2, 4), Vector2(2.4, 8)), Color("#dc2626"))
				draw_rect(Rect2(c - Vector2(4, 1.2), Vector2(8, 2.4)), Color("#dc2626"))
		"warehouse", "industrial":
			draw_rect(r, Color(0.45, 0.5, 0.55).lerp(roof, 0.1))
			draw_rect(r, Color(0, 0, 0, 0.8), false, 2.0)
			var x := r.position.x + 5.0
			while x < r.end.x - 3.0:
				draw_line(Vector2(x, r.position.y + 2), Vector2(x, r.end.y - 2), Color(0, 0, 0, 0.25), 1.0)
				x += 6.0
			if kind == "industrial":
				draw_circle(Vector2(r.end.x - 8.0, r.position.y + 8.0), 4.0, Color(0.25, 0.25, 0.27))
		"garage":
			draw_rect(r, roof.darkened(0.1))
			draw_rect(r, Color(0, 0, 0, 0.8), false, 1.6)
			var gx := r.position.x + 5.0
			while gx < r.end.x - 2.0:
				draw_line(Vector2(gx, r.position.y), Vector2(gx, r.end.y), Color(0, 0, 0, 0.35), 1.0)
				gx += 6.0
		"shop":
			draw_rect(r, roof.lightened(0.05))
			draw_rect(r, Color(0, 0, 0, 0.8), false, 2.0)
			draw_rect(Rect2(r.position, Vector2(r.size.x, 5.0)), Color.from_hsv(float(int(r.position.x) % 100) / 100.0, 0.6, 0.8))
		_:
			# жилой дом: двускатная крыша — две половины разного тона и конёк
			draw_rect(r, roof)
			var half := Rect2(r.position, Vector2(r.size.x, r.size.y * 0.5)) if r.size.x >= r.size.y else Rect2(r.position, Vector2(r.size.x * 0.5, r.size.y))
			draw_rect(half, roof.lightened(0.1))
			draw_rect(r, Color(0, 0, 0, 0.75), false, 2.0)
			if r.size.x >= r.size.y:
				draw_line(Vector2(r.position.x + 2, c.y), Vector2(r.end.x - 2, c.y), roof.darkened(0.3), 1.8)
			else:
				draw_line(Vector2(c.x, r.position.y + 2), Vector2(c.x, r.end.y - 2), roof.darkened(0.3), 1.8)
	if damaged:
		var hole := PackedVector2Array()
		var n := 7
		for i in n:
			var a := TAU * float(i) / float(n)
			var rad := rng.randf_range(0.18, 0.34)
			hole.append(c + Vector2(cos(a) * r.size.x * rad, sin(a) * r.size.y * rad))
		draw_colored_polygon(hole, Color(0.05, 0.04, 0.04, 0.9))
		for i in 3:
			var p0 := r.position + Vector2(rng.randf() * r.size.x, rng.randf() * r.size.y)
			var p1 := p0 + Vector2(rng.randf_range(-12, 12), rng.randf_range(-12, 12))
			draw_line(p0, p1, Color(0, 0, 0, 0.7), 1.4)
		for i in 4:
			var q := r.position + Vector2(rng.randf_range(-8, r.size.x + 8), rng.randf_range(-8, r.size.y + 8))
			draw_rect(Rect2(q, Vector2(3, 3)), Color(0.3, 0.26, 0.22, 0.85))


func _draw_rubble(r: Rect2, rng: RandomNumberGenerator) -> void:
	draw_rect(r.grow(3), Color(0.07, 0.06, 0.05, 0.5))
	draw_rect(r, Color(0.2, 0.18, 0.16, 0.95))
	for i in 10:
		var sz := Vector2(rng.randf_range(4, 11), rng.randf_range(3, 9))
		var p := r.position + Vector2(rng.randf() * maxf(r.size.x - sz.x, 1.0), rng.randf() * maxf(r.size.y - sz.y, 1.0))
		var g := rng.randf_range(0.25, 0.5)
		draw_rect(Rect2(p, sz), Color(g, g * 0.95, g * 0.9, 1.0))
	# остатки стен
	draw_line(r.position, r.position + Vector2(r.size.x * 0.6, 0), Color(0.35, 0.3, 0.26), 3.0)
	draw_line(r.position, r.position + Vector2(0, r.size.y * 0.5), Color(0.35, 0.3, 0.26), 3.0)
