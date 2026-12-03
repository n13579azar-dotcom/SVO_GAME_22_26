extends Node2D

const UnitModels := preload("res://scripts/units/unit_models.gd")
## Масштаб камеры, с которого вместо условного знака рисуется модель
const MODEL_LOD_ZOOM := 0.5
## Подразделение: движение, бой, посадка в транспорт и отрисовка условным знаком.
## Симуляция вызывается из battle.gd через sim_step(dt) — это позволяет
## ставить игру на паузу и ускорять время, не трогая Engine.time_scale.

signal died(unit: Node2D)

enum Mode { IDLE, MOVE, RUN, ATTACK_MOVE, BOARD }

const ARRIVE_DIST := 5.0
const BOARD_DIST := 34.0
const FLASH_TIME := 0.15
const SCAN_INTERVAL := 0.3
const TERRAIN_INTERVAL := 0.3

var battle: Node = null
var uid: int = 0
var type_id: String = ""
var type_data: Dictionary = {}
var faction_id: String = ""
var faction_color: Color = Color.WHITE
var is_player: bool = false

var max_hp: float = 100.0
var hp: float = 100.0
var radius: float = 14.0
var speed: float = 50.0
var run_speed: float = 90.0
var accel: float = 5.0
var attack_dps: float = 5.0
var attack_range: float = 120.0
var vision: float = 250.0
var capacity: int = 0
var category: String = "infantry"
var dmg_vs_infantry: float = 1.0
var dmg_vs_vehicle: float = 1.0

## Параметры из data/balance.json.
var damage_scale: float = 1.0
var range_falloff: float = 0.0
var fortify_time: float = 3.0
var fortify_defense: float = 0.6

var terrain_kind: String = "open"
var terrain_speed: float = 1.0
var terrain_defense: float = 1.0
var _terrain_timer: float = 0.0

var alive: bool = true
var selected: bool = false
var mode: int = Mode.IDLE
var destination: Vector2 = Vector2.ZERO
var velocity_vec: Vector2 = Vector2.ZERO
var facing: float = 0.0

var carried_by: Node2D = null
var passengers: Array = []
var board_target: Node2D = null

var holding: bool = false
var fortify_pending: bool = false
var fortify_timer: float = 0.0
var dug_in: bool = false

var target_enemy: Node2D = null
var _scan_timer: float = 0.0
var _flash_timer: float = 0.0
var _flash_to: Vector2 = Vector2.ZERO

## Служебные данные ИИ: {"kind": String, "pos": Vector2}
var ai_task: Dictionary = {}

## Формация, к которой относится подразделение (scripts/units/formation.gd), или null.
var formation: RefCounted = null
## Модель вида сверху (scripts/units/unit_models.gd); башня поворачивается к цели
var turret_angle: float = 0.0
var _model_seed: int = 0
## Вид оружия для эффектов: rifle, mg, autocannon, cannon (data/equipment/unit_types.json)
var weapon: String = "rifle"
var _shot_timer: float = 0.0
## Раненый (здоровье упало ниже порога): медленнее и слабее стреляет; может быть эвакуирован санитарным БТР
var wounded: bool = false
const WOUNDED_FRACTION := 0.35
const WOUNDED_FACTOR := 0.6
var _style: Dictionary = {}
## Анимации: отдача оружия, пройденный путь (гусеницы), вспышка при попадании, пыль за техникой
var _recoil_anim: float = 0.0
var _odo: float = 0.0
var _hit_flash: float = 0.0
var _dust_timer: float = 0.0
## Боекомплект (0 у max_ammo — не ограничен) и груз грузовика снабжения
var ammo: float = 0.0
var max_ammo: float = 0.0
var ammo_rate: float = 0.0
var cargo: float = 0.0
var max_cargo: float = 0.0


func setup(p_battle: Node, p_type_data: Dictionary, p_faction: String, p_pos: Vector2, p_uid: int, p_is_player: bool) -> void:
	battle = p_battle
	type_data = p_type_data
	type_id = str(p_type_data.get("id", ""))
	faction_id = p_faction
	faction_color = DataLoader.get_faction_color(p_faction)
	is_player = p_is_player
	uid = p_uid
	position = p_pos
	destination = p_pos

	max_hp = float(p_type_data.get("max_hp", 100))
	hp = max_hp
	radius = float(p_type_data.get("radius", 14))
	var speed_scale := float(DataLoader.balance_value("movement", "speed_scale", 1.0))
	speed = float(p_type_data.get("speed", 50)) * speed_scale
	run_speed = float(p_type_data.get("run_speed", float(p_type_data.get("speed", 50)) * 1.6)) * speed_scale
	accel = float(p_type_data.get("accel", 5.0))
	attack_dps = float(p_type_data.get("attack", 5))
	attack_range = float(p_type_data.get("attack_range", 120))
	vision = float(p_type_data.get("vision", 250))
	capacity = int(p_type_data.get("capacity", 0))
	category = str(p_type_data.get("category", "infantry"))
	dmg_vs_infantry = float(p_type_data.get("dmg_vs_infantry", 1.0))
	dmg_vs_vehicle = float(p_type_data.get("dmg_vs_vehicle", 1.0))
	weapon = str(p_type_data.get("weapon", "rifle" if category == "infantry" else "autocannon"))
	_model_seed = p_uid * 7919 + 13
	_style = (DataLoader.get_faction(p_faction).get("style", {}) as Dictionary).duplicate()
	_style["medical"] = bool(p_type_data.get("medical", false))
	turret_angle = facing
	_shot_timer = randf() * 0.5
	max_ammo = float(p_type_data.get("max_ammo", 0.0))
	ammo = max_ammo
	ammo_rate = float(p_type_data.get("ammo_rate", 0.0))
	max_cargo = float(p_type_data.get("cargo", 0.0))
	cargo = max_cargo
	damage_scale = float(DataLoader.balance_value("combat", "damage_scale", 1.0))
	range_falloff = float(DataLoader.balance_value("combat", "range_falloff", 0.0))
	fortify_time = float(DataLoader.balance_value("fortify", "time", 3.0))
	fortify_defense = float(DataLoader.balance_value("fortify", "defense", 0.6))
	_scan_timer = randf() * SCAN_INTERVAL
	_terrain_timer = randf() * TERRAIN_INTERVAL
	queue_redraw()


# ---------------------------------------------------------------- приказы

func order_move(pos: Vector2, run: bool = false) -> void:
	_begin_order()
	destination = pos
	mode = Mode.RUN if run else Mode.MOVE


func order_attack_move(pos: Vector2) -> void:
	_begin_order()
	destination = pos
	mode = Mode.ATTACK_MOVE


func order_hold() -> void:
	_begin_order()
	mode = Mode.IDLE
	holding = true


func order_fortify() -> void:
	_begin_order()
	mode = Mode.IDLE
	holding = true
	fortify_pending = true
	fortify_timer = 0.0


func order_board(transport: Node2D) -> void:
	_begin_order()
	board_target = transport
	destination = transport.position
	mode = Mode.BOARD


func order_unboard() -> void:
	unload_all()


func _begin_order() -> void:
	if formation != null:
		formation.on_unit_order()
	holding = false
	fortify_pending = false
	fortify_timer = 0.0
	dug_in = false
	board_target = null
	queue_redraw()


# ---------------------------------------------------------------- симуляция

func sim_step(dt: float) -> void:
	if not alive:
		return
	if carried_by != null:
		return
	_update_terrain(dt)
	_update_movement(dt)
	_update_fortify(dt)
	_update_combat(dt)
	_update_turret(dt)
	_update_animation(dt)
	_update_passengers()
	if _flash_timer > 0.0:
		_flash_timer -= dt
	if selected or _flash_timer > 0.0 or velocity_vec.length_squared() > 1.0:
		queue_redraw()


## Башня плавно поворачивается к цели (или вперёд по ходу движения).
func _update_turret(dt: float) -> void:
	if str(type_data.get("model", "")) == "":
		return
	var has_target := _has_valid_target()
	var want := facing
	if has_target:
		want = (target_enemy.position - position).angle()
	turret_angle = lerp_angle(turret_angle, want, clampf(4.0 * dt, 0.0, 1.0))
	if has_target and model_visible():
		queue_redraw()


## Отдача, звенья гусениц, вспышка попадания, пыль за движущейся техникой.
func _update_animation(dt: float) -> void:
	var speed_now := velocity_vec.length()
	_odo += speed_now * dt
	if _recoil_anim > 0.0:
		_recoil_anim = maxf(0.0, _recoil_anim - 7.0 * dt)
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - 5.0 * dt)
	if category == "vehicle" and speed_now > 12.0 and battle != null and battle.fx != null:
		_dust_timer -= dt
		if _dust_timer <= 0.0:
			_dust_timer = 0.22
			battle.fx.dust_trail(position - Vector2.from_angle(facing) * radius * 0.9)
	if (_recoil_anim > 0.0 or _hit_flash > 0.0) and model_visible():
		queue_redraw()


func model_visible() -> bool:
	return battle != null and battle.camera != null and battle.camera.zoom.x >= MODEL_LOD_ZOOM and str(type_data.get("model", "")) != ""


func _update_terrain(dt: float) -> void:
	_terrain_timer -= dt
	if _terrain_timer > 0.0 or battle == null:
		return
	_terrain_timer = TERRAIN_INTERVAL
	terrain_kind = battle.terrain_at(position)
	var params: Dictionary = DataLoader.terrain_params(terrain_kind)
	var speed_key := "vehicle_speed" if category == "vehicle" else "infantry_speed"
	terrain_speed = float(params.get(speed_key, 1.0))
	terrain_defense = float(params.get("defense", 1.0))


func _update_movement(dt: float) -> void:
	var desired := Vector2.ZERO
	var max_speed := speed * (WOUNDED_FACTOR if wounded else 1.0)

	match mode:
		Mode.MOVE, Mode.ATTACK_MOVE, Mode.RUN:
			if mode == Mode.RUN:
				max_speed = run_speed * (WOUNDED_FACTOR if wounded else 1.0)
			var engaged := mode == Mode.ATTACK_MOVE and _has_valid_target()
			var to := destination - position
			var dist := to.length()
			if dist <= ARRIVE_DIST:
				mode = Mode.IDLE
			elif not engaged:
				var s := minf(max_speed, dist * 3.0 + 8.0)
				desired = to / dist * s
		Mode.BOARD:
			if not is_instance_valid(board_target) or not board_target.alive:
				mode = Mode.IDLE
				board_target = null
			else:
				destination = board_target.position
				var to_t := destination - position
				var d := to_t.length()
				if d <= BOARD_DIST + board_target.radius:
					if board_target.can_take(self):
						board_target.take_passenger(self)
						return
					mode = Mode.IDLE
					board_target = null
				else:
					max_speed = run_speed
					desired = to_t / d * max_speed

	desired *= terrain_speed
	velocity_vec = velocity_vec.lerp(desired, clampf(accel * dt, 0.0, 1.0))
	if velocity_vec.length_squared() < 0.04 and desired == Vector2.ZERO:
		velocity_vec = Vector2.ZERO
	if velocity_vec != Vector2.ZERO:
		position += velocity_vec * dt
		facing = lerp_angle(facing, velocity_vec.angle(), clampf(10.0 * dt, 0.0, 1.0))
		if battle != null:
			position = battle.clamp_to_map(position, radius)


func _update_fortify(dt: float) -> void:
	if fortify_pending and velocity_vec == Vector2.ZERO:
		fortify_timer += dt
		if fortify_timer >= fortify_time:
			fortify_pending = false
			dug_in = true
			queue_redraw()


func _has_valid_target() -> bool:
	return is_instance_valid(target_enemy) and target_enemy.alive and target_enemy.carried_by == null \
		and position.distance_to(target_enemy.position) <= attack_range


func _update_combat(dt: float) -> void:
	if mode == Mode.RUN or mode == Mode.BOARD:
		target_enemy = null
		return
	_scan_timer -= dt
	if _scan_timer <= 0.0:
		_scan_timer = SCAN_INTERVAL
		target_enemy = _pick_target() if battle != null else null
	if _has_valid_target():
		var dist := position.distance_to(target_enemy.position)
		var falloff := 1.0 - range_falloff * clampf(dist / maxf(attack_range, 1.0), 0.0, 1.0)
		var eff := 1.0
		if formation != null:
			eff = formation.effectiveness()
		if wounded:
			eff *= WOUNDED_FACTOR
		if max_ammo > 0.0:
			ammo = maxf(0.0, ammo - ammo_rate * dt)
			if ammo <= 0.0:
				eff *= 0.12
		target_enemy.take_damage(attack_dps * damage_scale * damage_mult_against(target_enemy) * falloff * eff * dt, self)
		if velocity_vec.length_squared() < 4.0:
			facing = lerp_angle(facing, (target_enemy.position - position).angle(), clampf(8.0 * dt, 0.0, 1.0))
		_shot_timer -= dt
		if _shot_timer <= 0.0:
			_shot_timer = _shot_interval()
			if max_ammo <= 0.0 or ammo > 0.0:
				battle.on_shot(self, target_enemy)
				_recoil_anim = 1.0


## Интервал между визуальными выстрелами; урон при этом считается непрерывно (баланс не меняется).
func _shot_interval() -> float:
	match weapon:
		"cannon":
			return randf_range(3.0, 4.2)
		"atgm":
			return randf_range(2.6, 3.6)
		"autocannon":
			return randf_range(0.16, 0.28)
		"mg":
			return randf_range(0.1, 0.18)
		_:
			return randf_range(0.3, 0.7)


## Множитель урона по классу цели (пехота / техника) из данных типа.
func damage_mult_against(target: Node2D) -> float:
	return dmg_vs_vehicle if target.category == "vehicle" else dmg_vs_infantry


## Выбор цели: ближайшие и раненые цели в приоритете, а также те,
## по которым оружие подразделения наиболее эффективно (фокусировка огня).
func _pick_target() -> Node2D:
	var best: Node2D = null
	var best_score := INF
	for e in battle.enemies_in_range(self, attack_range):
		var score: float = position.distance_to(e.position) / maxf(attack_range, 1.0)
		score += 0.35 * (e.hp / e.max_hp)
		score -= 0.3 * damage_mult_against(e)
		if e == target_enemy:
			score -= 0.1
		if score < best_score:
			best_score = score
			best = e
	return best


func _update_passengers() -> void:
	for p in passengers:
		if is_instance_valid(p):
			p.position = position


func take_damage(amount: float, _source: Node2D = null) -> void:
	if not alive:
		return
	var mult := terrain_defense * (fortify_defense if dug_in else 1.0)
	var dealt := amount * mult
	hp -= dealt
	if dealt > 0.5:
		_hit_flash = 1.0
	if category == "infantry" and not wounded and hp > 0.0 and hp <= max_hp * WOUNDED_FRACTION:
		wounded = true
	if formation != null:
		formation.on_damage(dealt)
	queue_redraw()
	if hp <= 0.0:
		die()


func die() -> void:
	if not alive:
		return
	alive = false
	selected = false
	unload_all(true)
	if carried_by != null and is_instance_valid(carried_by):
		carried_by.passengers.erase(self)
	carried_by = null
	if formation != null:
		formation.on_unit_lost(self)
	died.emit(self)
	queue_free()


# ---------------------------------------------------------------- транспорт

func can_take(u: Node2D) -> bool:
	return alive and capacity > 0 and passengers.size() < capacity \
		and u.faction_id == faction_id and bool(u.type_data.get("can_board", false))


func free_seats() -> int:
	return capacity - passengers.size()


func take_passenger(u: Node2D) -> void:
	passengers.append(u)
	u.carried_by = self
	u.visible = false
	u.selected = false
	u.mode = Mode.IDLE
	u.velocity_vec = Vector2.ZERO
	u.board_target = null
	u.position = position
	queue_redraw()


func unload_all(wounded: bool = false) -> void:
	var n := passengers.size()
	for i in n:
		var p: Node2D = passengers[i]
		if not is_instance_valid(p):
			continue
		var ang := facing + PI + TAU * float(i) / maxf(n, 1.0) * 0.6
		p.carried_by = null
		p.visible = true
		p.position = position + Vector2.from_angle(ang) * (radius + p.radius + 14.0)
		p.mode = Mode.IDLE
		p.destination = p.position
		if wounded:
			p.take_damage(p.max_hp * 0.3, self)
		p.queue_redraw()
	passengers.clear()
	queue_redraw()


# ---------------------------------------------------------------- выбор

func contains_point(world_pos: Vector2, pad: float = 0.0) -> bool:
	return position.distance_to(world_pos) <= radius + pad


func set_selected(value: bool) -> void:
	if selected == value:
		return
	selected = value
	queue_redraw()


# ---------------------------------------------------------------- отрисовка

func _draw() -> void:
	if not alive:
		return
	var col := faction_color
	var shape := str(type_data.get("shape", "circle"))

	if selected:
		draw_arc(Vector2.ZERO, radius + 7.0, 0.0, TAU, 32, Color(1, 1, 0.3), 3.0)
		if mode != Mode.IDLE:
			var local_dest := destination - position
			draw_dashed_line(Vector2.ZERO, local_dest, Color(1, 1, 1, 0.55), 2.0, 10.0)
			draw_circle(local_dest, 5.0, Color(1, 1, 1, 0.7))

	var use_model := model_visible()
	if use_model:
		var base_col := Color(0.34, 0.37, 0.26).lerp(col, 0.22)
		UnitModels.draw_model(self, str(type_data.get("model", "")), radius, facing, turret_angle, base_col, col, _model_seed,
			velocity_vec.length_squared() > 4.0, float(Time.get_ticks_msec()) * 0.001, _recoil_anim, _odo, _style)
		if _hit_flash > 0.0:
			draw_circle(Vector2.ZERO, radius * 1.05, Color(1, 1, 1, 0.35 * _hit_flash))
	else:
		if shape == "square":
			var r := Rect2(Vector2(-radius, -radius), Vector2(radius * 2.0, radius * 2.0))
			draw_rect(r, col)
			draw_rect(r, Color(0, 0, 0, 0.8), false, 2.0)
		else:
			draw_circle(Vector2.ZERO, radius, col)
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, Color(0, 0, 0, 0.8), 2.0)

		# Направление движения
		var tip := Vector2.from_angle(facing) * (radius + 6.0)
		draw_line(Vector2.ZERO, tip, Color(0, 0, 0, 0.8), 3.0)

		# Условный символ
		var sym := str(type_data.get("symbol", "?"))
		draw_string(ThemeDB.fallback_font, Vector2(-radius, 6.0), sym, HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, 16, Color.WHITE)

	var font := ThemeDB.fallback_font

	# Полоса здоровья
	var w := radius * 2.0
	var ratio := clampf(hp / max_hp, 0.0, 1.0)
	var y := -radius - 10.0
	draw_rect(Rect2(Vector2(-radius, y), Vector2(w, 4.0)), Color(0, 0, 0, 0.6))
	var hp_col := Color(0.3, 0.9, 0.3).lerp(Color(0.95, 0.2, 0.2), 1.0 - ratio)
	draw_rect(Rect2(Vector2(-radius, y), Vector2(w * ratio, 4.0)), hp_col)

	if wounded and alive:
		var wc := Vector2(radius * 0.9, -radius - 6.0)
		draw_rect(Rect2(wc - Vector2(6, 6), Vector2(12, 12)), Color(1, 1, 1, 0.95))
		draw_rect(Rect2(wc - Vector2(1.6, 5), Vector2(3.2, 10)), Color("#dc2626"))
		draw_rect(Rect2(wc - Vector2(5, 1.6), Vector2(10, 3.2)), Color("#dc2626"))
	if max_ammo > 0.0 and (selected or ammo < max_ammo * 0.5):
		var ar := clampf(ammo / max_ammo, 0.0, 1.0)
		draw_rect(Rect2(Vector2(-radius, y + 5.0), Vector2(w, 3.0)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(Vector2(-radius, y + 5.0), Vector2(w * ar, 3.0)), Color(0.35, 0.6, 1.0) if ar > 0.2 else Color(1.0, 0.55, 0.15))
	if max_cargo > 0.0:
		var cr := clampf(cargo / max_cargo, 0.0, 1.0)
		draw_rect(Rect2(Vector2(-radius, y + 5.0), Vector2(w, 3.0)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(Vector2(-radius, y + 5.0), Vector2(w * cr, 3.0)), Color(0.9, 0.8, 0.3))

	# Десант и окоп
	if capacity > 0:
		draw_string(font, Vector2(-radius, radius + 14.0), "%d/%d" % [passengers.size(), capacity], HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, 13, Color.WHITE)
	if dug_in:
		draw_rect(Rect2(Vector2(-radius - 4.0, -radius - 4.0), Vector2(radius * 2.0 + 8.0, radius * 2.0 + 8.0)), Color(0.9, 0.8, 0.5, 0.8), false, 2.0)
