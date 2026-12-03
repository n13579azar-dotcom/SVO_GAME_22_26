extends RefCounted
## Эвакуация раненых: санитарный БТР вызывается за ресурсы (EVAC_COST), приезжает к раненым бойцам
## стороны игрока, принимает их (до вместимости) и вывозит к стартовой точке. Эвакуированные покидают бой живыми
## и не считаются потерями; для собственной бригады они остаются в составе. Машина не вооружена и уязвима.

const EVAC_COST := 300
const DELAY := 10.0
const MAX_VEHICLES := 2
const STEP := 0.5
const HOME_RADIUS := 120.0
const TYPE_ID := "apc_evac"

var battle: Node = null
var vehicles: Array = []
var pending: Array = []
var evacuated_total: int = 0
## Эвакуированные из собственной бригады по типам (для сохранения состава)
var saved_custom: Dictionary = {}
var _acc: float = 0.0


func setup(p_battle: Node) -> void:
	battle = p_battle


## Раненые подразделения стороны игрока, не погруженные и не закреплённые за машиной.
func wounded_list() -> Array:
	var out: Array = []
	for u in battle.units:
		if is_instance_valid(u) and u.alive and u.faction_id == battle.player_faction and u.wounded and u.carried_by == null:
			out.append(u)
	return out


func active_count() -> int:
	var n := 0
	for v in vehicles:
		if is_instance_valid(v) and v.alive:
			n += 1
	return n + pending.size()


func request() -> String:
	if wounded_list().is_empty():
		return "Нет раненых для эвакуации"
	if active_count() >= MAX_VEHICLES:
		return "Санитарные машины уже вызваны (максимум %d)" % MAX_VEHICLES
	if not Economy.spend(EVAC_COST, "Эвакуация раненых"):
		return "Недостаточно ресурсов"
	pending.append({"eta": battle.clock.elapsed + DELAY})
	battle.hud.toast("Санитарный БТР вызван, прибудет через %d с" % int(DELAY))
	return ""


func tick(dt: float) -> void:
	_acc += dt
	if _acc < STEP:
		return
	_acc = 0.0
	var i := 0
	while i < pending.size():
		if float(pending[i]["eta"]) <= battle.clock.elapsed:
			pending.remove_at(i)
			_spawn_vehicle()
		else:
			i += 1
	var j := 0
	while j < vehicles.size():
		var v: Node2D = vehicles[j]
		if not is_instance_valid(v) or not v.alive:
			vehicles.remove_at(j)
			continue
		_drive(v)
		j += 1


func _spawn_vehicle() -> void:
	var td: Dictionary = DataLoader.get_unit_type(TYPE_ID)
	if td.is_empty():
		return
	var home: Vector2 = battle.side_homes.get(battle.player_faction, Vector2(200, 200))
	var pos: Vector2 = battle.clamp_to_map(home + Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0)), 24.0)
	var side := {"faction": battle.player_faction, "formations": [{"id": "evac", "name": "Эвакуация"}]}
	var form: RefCounted = battle.formations.formation_for(side, {"formation": "evac", "type": TYPE_ID}, 0, home)
	var u: Node2D = battle._create_unit(td, battle.player_faction, pos)
	form.add_unit(u)
	vehicles.append(u)
	battle.hud.toast("Санитарный БТР прибыл")


func _nearest_wounded(v: Node2D) -> Node2D:
	var best: Node2D = null
	var best_d := INF
	for w in wounded_list():
		var d: float = v.position.distance_to(w.position)
		if d < best_d:
			best_d = d
			best = w
	return best


func _drive(v: Node2D) -> void:
	var home: Vector2 = battle.side_homes.get(battle.player_faction, Vector2(200, 200))
	var target := _nearest_wounded(v)
	var full: bool = v.passengers.size() >= v.capacity
	var go_home: bool = full or (target == null and not v.passengers.is_empty())
	if go_home:
		if v.position.distance_to(home) <= HOME_RADIUS:
			_unload(v)
		elif v.destination.distance_to(home) > 30.0 or int(v.mode) == 0:
			v.order_move(home, true)
		return
	if target != null:
		v.order_move(target.position, true)
		target.order_board(v)
	elif v.position.distance_to(home) > HOME_RADIUS and int(v.mode) == 0:
		v.order_move(home, true)


## Выгрузка у базы: бойцы считаются спасёнными и выходят из боя.
func _unload(v: Node2D) -> void:
	for p in v.passengers.duplicate():
		if not is_instance_valid(p):
			continue
		evacuated_total += 1
		if p.formation != null and p.formation == battle.custom_formation:
			var k := str(p.type_data.get("id", ""))
			saved_custom[k] = int(saved_custom.get(k, 0)) + 1
		if p.formation != null:
			p.formation.units.erase(p)
		battle.units.erase(p)
		p.carried_by = null
		p.queue_free()
	v.passengers.clear()
	battle.hud.toast("Раненые эвакуированы: %d" % evacuated_total)
