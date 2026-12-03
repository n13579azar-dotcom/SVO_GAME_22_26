extends Node2D
## Слой визуальных эффектов боя: вспышки выстрелов, трассеры и снаряды, попадания,
## взрывы, дым, воронки, горящие обломки. Все эффекты рисует один узел (мало вызовов
## отрисовки); число эффектов ограничено профилем качества. Эффекты — только визуальные:
## урон по юнитам и зданиям считается в игровой логике и от них не зависит.

const MAX_BY_QUALITY := [90, 180, 300, 480]
const FLY_KINDS := ["tracer", "shell"]

## Параметры оружия: длина/толщина трассера, скорость, размер вспышки, цвет.
const WEAPONS := {
	"rifle": {"fly": "tracer", "len": 22.0, "width": 1.4, "speed": 1100.0, "flash": 6.0, "color": Color(1.0, 0.92, 0.55)},
	"mg": {"fly": "tracer", "len": 32.0, "width": 1.8, "speed": 1150.0, "flash": 8.0, "color": Color(1.0, 0.85, 0.4)},
	"autocannon": {"fly": "tracer", "len": 44.0, "width": 2.6, "speed": 1000.0, "flash": 12.0, "color": Color(1.0, 0.62, 0.25)},
	"atgm": {"fly": "shell", "len": 52.0, "width": 2.2, "speed": 420.0, "flash": 15.0, "color": Color(1.0, 0.5, 0.2)},
	"cannon": {"fly": "shell", "len": 34.0, "width": 3.6, "speed": 700.0, "flash": 20.0, "color": Color(1.0, 0.8, 0.45)},
}

var battle: Node = null
## Выключается при ускорении времени: эффекты на x8 и выше не нужны и дорого стоят.
var enabled: bool = true
var quality: int = 2

var _fx: Array = []
var _emitters: Array = []
var _view_rect: Rect2 = Rect2(-1e9, -1e9, 2e9, 2e9)
var _clock: float = 0.0


func setup(p_battle: Node) -> void:
	battle = p_battle
	quality = clampi(int(GameState.fx_quality), 0, 3)
	z_index = 50
	enabled = DisplayServer.get_name() != "headless"


# ---------------------------------------------------------------- создание эффектов

func _visible(p: Vector2, margin: float = 120.0) -> bool:
	return _view_rect.grow(margin).has_point(p)


func _add(kind: String, pos: Vector2, life: float, size: float, extra: Dictionary = {}) -> Dictionary:
	var e: Dictionary = {"kind": kind, "pos": pos, "t": 0.0, "life": life, "size": size, "seed": randf() * TAU}
	for k in extra.keys():
		e[k] = extra[k]
	_fx.append(e)
	return e


## Выстрел: вспышка у дула и трассер/снаряд к точке попадания.
func fire(from: Vector2, to: Vector2, weapon: String) -> void:
	if not enabled or not (_visible(from) or _visible(to)):
		return
	var w: Dictionary = WEAPONS.get(weapon, WEAPONS["rifle"])
	var dist := from.distance_to(to)
	if dist < 4.0:
		return
	_add("flash", from, 0.06 if weapon != "cannon" else 0.1, float(w["flash"]), {"dir": (to - from).normalized()})
	_add(str(w["fly"]), from, dist / float(w["speed"]) + 0.05, 0.0, {
		"from": from, "to": to, "dist": dist, "dir": (to - from).normalized(),
		"len": float(w["len"]), "width": float(w["width"]), "speed": float(w["speed"]),
		"color": w["color"], "weapon": weapon, "arrived": false})
	if (weapon == "cannon" or weapon == "atgm") and quality >= 1:
		smoke(from + (to - from).normalized() * 10.0, 14.0, 1.2, (to - from).normalized() * 12.0)


## Попадание заряда в точку (вызывается по прилёту трассера).
func impact(pos: Vector2, weapon: String) -> void:
	if not enabled or not _visible(pos):
		return
	match weapon:
		"cannon":
			explosion(pos, 1.0)
		"atgm":
			explosion(pos, 0.85)
		"autocannon":
			_add("spark", pos, 0.2, 14.0)
			_add("dust", pos, 0.45, 14.0)
		_:
			_add("spark", pos, 0.15, 8.0)
			if quality >= 1:
				_add("dust", pos, 0.35, 9.0)


func explosion(pos: Vector2, scale: float = 1.0) -> void:
	if not enabled or not _visible(pos, 200.0):
		return
	_add("explosion", pos, 0.7 + 0.2 * scale, 34.0 * scale)
	if quality >= 1:
		var puffs := 2 + quality
		for i in puffs:
			var a := randf() * TAU
			smoke(pos + Vector2.from_angle(a) * 8.0 * scale, 16.0 * scale, 2.0 + randf() * 2.0, Vector2.from_angle(a) * (6.0 + randf() * 8.0) + Vector2(5, -8))
		for i in 4 + quality * 2:
			var a2 := randf() * TAU
			_add("debris", pos, 0.5 + randf() * 0.4, 2.0 + randf() * 2.0, {"vel": Vector2.from_angle(a2) * (60.0 + randf() * 120.0) * scale})
	if scale >= 0.8 and quality >= 1:
		_add("crater", pos + Vector2(randf_range(-4, 4), randf_range(-4, 4)), 45.0, 11.0 * scale)


func smoke(pos: Vector2, size: float, life: float, vel: Vector2 = Vector2(6, -10)) -> void:
	if not enabled or quality < 1 or not _visible(pos):
		return
	_add("smoke", pos, life, size, {"vel": vel})


## Метка области поддержки (кольцо с пульсацией) на заданное время.
func marker(pos: Vector2, radius: float, life: float) -> void:
	_add("marker", pos, life, radius)


## Самолёт (вид сверху) пролетает от точки к точке; визуально — силуэт и тень.
func plane(from: Vector2, to: Vector2, speed: float) -> void:
	if not enabled:
		return
	var dist := from.distance_to(to)
	if dist < 10.0:
		return
	_add("plane", from, dist / speed, 0.0, {"from": from, "to": to, "speed": speed, "dist": dist, "dir": (to - from).normalized()})


## Пыль за движущейся техникой (только при качестве эффектов 2 и выше).
func dust_trail(pos: Vector2) -> void:
	if not enabled or quality < 2 or not _visible(pos):
		return
	_add("dust", pos, 0.9, 9.0)


## Горящие обломки: дым и огонь некоторое время.
func burn(pos: Vector2, seconds: float) -> void:
	if quality < 1:
		return
	_emitters.append({"pos": pos, "left": seconds, "timer": 0.0})


## Гибель пехоты: небольшое облачко и искры.
func small_death(pos: Vector2) -> void:
	if not enabled or not _visible(pos):
		return
	_add("dust", pos, 0.6, 16.0)
	if quality >= 1:
		_add("spark", pos, 0.25, 12.0)


## Обрушение здания: облако пыли, несколько взрывов, обломки.
func building_collapse(rect: Rect2) -> void:
	if not _visible(rect.get_center(), 250.0):
		return
	var c := rect.get_center()
	for i in 2 + quality:
		var p := rect.position + Vector2(randf() * rect.size.x, randf() * rect.size.y)
		_add("explosion", p, 0.55, 22.0 + randf() * 10.0)
	if quality >= 1:
		for i in 3 + quality:
			smoke(c + Vector2(randf_range(-0.4, 0.4) * rect.size.x, randf_range(-0.4, 0.4) * rect.size.y), 22.0, 3.0 + randf() * 3.0, Vector2(randf_range(-6, 10), randf_range(-14, -4)))
		for i in 8 + quality * 3:
			var a := randf() * TAU
			_add("debris", c, 0.8 + randf() * 0.6, 2.5 + randf() * 2.5, {"vel": Vector2.from_angle(a) * (40.0 + randf() * 110.0)})


# ---------------------------------------------------------------- обновление

func advance(dt: float) -> void:
	_clock += dt
	_update_view_rect()
	var limit: int = MAX_BY_QUALITY[clampi(quality, 0, 3)]

	var i := 0
	while i < _fx.size():
		var e: Dictionary = _fx[i]
		e["t"] = float(e["t"]) + dt
		if str(e["kind"]) in FLY_KINDS and not bool(e["arrived"]):
			var d := float(e["speed"]) * float(e["t"])
			if d >= float(e["dist"]):
				e["arrived"] = true
				impact(e["to"], str(e["weapon"]))
		if float(e["t"]) >= float(e["life"]):
			_fx.remove_at(i)
		else:
			i += 1

	var j := 0
	while j < _emitters.size():
		var em: Dictionary = _emitters[j]
		em["left"] = float(em["left"]) - dt
		em["timer"] = float(em["timer"]) - dt
		if float(em["timer"]) <= 0.0:
			em["timer"] = 0.35
			if enabled and _visible(em["pos"]):
				smoke(em["pos"] + Vector2(randf_range(-3, 3), 0), 11.0, 2.6, Vector2(randf_range(2, 9), randf_range(-16, -8)))
		if float(em["left"]) <= 0.0:
			_emitters.remove_at(j)
		else:
			j += 1

	while _fx.size() > limit:
		var cut := 0
		for k in _fx.size():
			var kk := str(_fx[k]["kind"])
			if kk == "smoke" or kk == "dust" or kk == "spark" or kk == "debris":
				cut = k
				break
		_fx.remove_at(cut)

	if not _fx.is_empty() or not _emitters.is_empty():
		queue_redraw()


func _update_view_rect() -> void:
	if battle == null or battle.camera == null:
		return
	var cam: Camera2D = battle.camera
	var half := get_viewport_rect().size / cam.zoom * 0.5
	_view_rect = Rect2(cam.get_screen_center_position() - half, half * 2.0)


# ---------------------------------------------------------------- отрисовка

func _draw() -> void:
	for e in _fx:
		var k := clampf(float(e["t"]) / maxf(float(e["life"]), 0.001), 0.0, 1.0)
		var pos: Vector2 = e["pos"]
		match str(e["kind"]):
			"tracer", "shell":
				_draw_flight(e)
			"flash":
				var dir: Vector2 = e["dir"]
				var s: float = float(e["size"]) * (1.0 - 0.5 * k)
				draw_circle(pos + dir * s * 0.4, s * 0.55, Color(1.0, 0.9, 0.5, 0.9 * (1.0 - k)))
				draw_line(pos, pos + dir * s * 1.8, Color(1.0, 0.95, 0.7, 0.9 * (1.0 - k)), 2.0)
				var side := Vector2(-dir.y, dir.x)
				draw_line(pos, pos + (dir + side * 0.7).normalized() * s, Color(1.0, 0.8, 0.4, 0.7 * (1.0 - k)), 1.5)
				draw_line(pos, pos + (dir - side * 0.7).normalized() * s, Color(1.0, 0.8, 0.4, 0.7 * (1.0 - k)), 1.5)
			"spark":
				var n := 5
				for q in n:
					var a: float = float(e["seed"]) + float(q) * TAU / float(n)
					var seg: float = float(e["size"]) * (0.5 + 0.9 * k)
					var d := Vector2.from_angle(a)
					draw_line(pos + d * seg * 0.35, pos + d * seg, Color(1.0, 0.8, 0.3, 1.0 - k), 1.6)
			"dust":
				var r: float = float(e["size"]) * (0.45 + 0.9 * k)
				draw_circle(pos, r, Color(0.58, 0.52, 0.42, 0.42 * (1.0 - k)))
			"explosion":
				var s2: float = float(e["size"])
				var r2: float = s2 * (0.35 + 0.75 * sqrt(k))
				draw_circle(pos, r2, Color(1.0, 0.42, 0.08, 0.8 * (1.0 - k)))
				draw_circle(pos, r2 * 0.58, Color(1.0, 0.88, 0.5, 0.9 * (1.0 - k)))
				draw_arc(pos, s2 * (0.4 + 1.5 * k), 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.45 * (1.0 - k)), 2.0)
			"smoke":
				var v: Vector2 = e["vel"]
				var sp := pos + v * float(e["t"])
				var rs: float = float(e["size"]) * (0.6 + 1.3 * k)
				draw_circle(sp, rs, Color(0.17, 0.17, 0.18, 0.55 * (1.0 - k)))
			"debris":
				var vd: Vector2 = e["vel"]
				var dp := pos + vd * float(e["t"]) * (1.0 - 0.5 * k)
				var sz: float = float(e["size"])
				draw_rect(Rect2(dp - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), Color(0.28, 0.25, 0.22, 1.0 - k))
			"marker":
				var rr: float = float(e["size"])
				var pulse := 0.6 + 0.4 * sin(_clock * 6.0)
				draw_arc(pos, rr, 0.0, TAU, 40, Color(1.0, 0.35, 0.25, 0.85 * pulse), 2.5)
				draw_arc(pos, rr * 0.55, 0.0, TAU, 28, Color(1.0, 0.35, 0.25, 0.45 * pulse), 1.5)
				draw_line(pos + Vector2(-8, 0), pos + Vector2(8, 0), Color(1.0, 0.45, 0.3, 0.9), 2.0)
				draw_line(pos + Vector2(0, -8), pos + Vector2(0, 8), Color(1.0, 0.45, 0.3, 0.9), 2.0)
			"plane":
				var pd: Vector2 = e["dir"]
				var pp: Vector2 = Vector2(e["from"]) + pd * minf(float(e["speed"]) * float(e["t"]), float(e["dist"]))
				_draw_plane(pp + Vector2(10, 14), pd, Color(0, 0, 0, 0.25))
				_draw_plane(pp, pd, Color(0.55, 0.58, 0.6, 1.0))
			"crater":
				var sc: float = float(e["size"])
				var fade := 1.0 - k * k
				draw_circle(pos, sc, Color(0.06, 0.05, 0.04, 0.5 * fade))
				draw_arc(pos, sc, 0.0, TAU, 14, Color(0.25, 0.2, 0.14, 0.45 * fade), 2.0)

	for em in _emitters:
		var ep: Vector2 = em["pos"]
		var f := 0.5 + 0.5 * sin(_clock * 17.0 + ep.x)
		draw_circle(ep, 5.0 + 3.0 * f, Color(1.0, 0.45, 0.1, 0.7))
		draw_circle(ep + Vector2(0, -3), 3.0 + 2.0 * f, Color(1.0, 0.85, 0.4, 0.8))


func _draw_flight(e: Dictionary) -> void:
	var dist: float = float(e["dist"])
	var d: float = minf(float(e["speed"]) * float(e["t"]), dist)
	if d >= dist and bool(e["arrived"]):
		return
	var dir: Vector2 = e["dir"]
	var from: Vector2 = e["from"]
	var seg: float = float(e["len"])
	var tail: float = maxf(0.0, d - seg)
	var col: Color = e["color"]
	var w: float = float(e["width"])
	draw_line(from + dir * tail, from + dir * d, Color(col.r, col.g, col.b, 0.75), w)
	draw_line(from + dir * maxf(0.0, d - seg * 0.3), from + dir * d, Color(1.0, 1.0, 0.92, 1.0), w * 0.6)
	if str(e["kind"]) == "shell":
		draw_circle(from + dir * d, w * 0.9, Color(1.0, 0.95, 0.7, 0.95))


## Силуэт самолёта вид сверху: фюзеляж, крылья, хвостовое оперение.
func _draw_plane(p: Vector2, dir: Vector2, col: Color) -> void:
	var side := Vector2(-dir.y, dir.x)
	var body := PackedVector2Array([p + dir * 26.0, p + side * 4.0 + dir * 6.0, p + side * 4.0 - dir * 20.0, p - dir * 24.0, p - side * 4.0 - dir * 20.0, p - side * 4.0 + dir * 6.0])
	draw_colored_polygon(body, col)
	var wing := PackedVector2Array([p + dir * 6.0 + side * 3.0, p - dir * 8.0 + side * 32.0, p - dir * 14.0 + side * 32.0, p - dir * 8.0 + side * 3.0])
	draw_colored_polygon(wing, col)
	var wing2 := PackedVector2Array([p + dir * 6.0 - side * 3.0, p - dir * 8.0 - side * 32.0, p - dir * 14.0 - side * 32.0, p - dir * 8.0 - side * 3.0])
	draw_colored_polygon(wing2, col)
	var tail := PackedVector2Array([p - dir * 18.0 + side * 2.0, p - dir * 24.0 + side * 12.0, p - dir * 28.0 + side * 12.0, p - dir * 26.0])
	draw_colored_polygon(tail, col)
	var tail2 := PackedVector2Array([p - dir * 18.0 - side * 2.0, p - dir * 24.0 - side * 12.0, p - dir * 28.0 - side * 12.0, p - dir * 26.0])
	draw_colored_polygon(tail2, col)
