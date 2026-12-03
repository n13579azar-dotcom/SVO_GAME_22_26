extends RefCounted
## Снабжение боекомплектом (БК): подразделения пополняют боезапас рядом с источниками —
## своей базой (точка начала), контролируемыми своей стороной объектами и своими грузовиками снабжения.
## Пополнение на базе/объектах стоит игровой валюты (для стороны игрока); грузовик тратит собственный груз
## и сам пополняет груз на базе/объектах. Значения — игровые и настраиваются в data/equipment/unit_types.json.

const HOME_RADIUS := 150.0
const POINT_RADIUS := 120.0
const TRUCK_RADIUS := 95.0
const RATE := 32.0
const COST_PER_AMMO := 0.08
const STEP := 0.5

var battle: Node = null
var _acc: float = 0.0
var _cost_acc: float = 0.0
## Суммарно израсходовано валюты на БК в этом бою (для итогов)
var spent_total: int = 0


func setup(p_battle: Node) -> void:
	battle = p_battle


func tick(dt: float) -> void:
	_acc += dt
	if _acc < STEP:
		return
	var step := _acc
	_acc = 0.0
	var bases := _bases_by_faction()
	for u in battle.units:
		if not is_instance_valid(u) or not u.alive or u.carried_by != null:
			continue
		if u.max_ammo > 0.0 and u.ammo < u.max_ammo:
			_resupply_ammo(u, bases, step)
		elif u.max_cargo > 0.0 and u.cargo < u.max_cargo:
			_refill_truck(u, bases, step)
	_flush_cost()


func _bases_by_faction() -> Dictionary:
	var out: Dictionary = {}
	for f in battle.side_homes.keys():
		out[str(f)] = [{"pos": battle.side_homes[f], "r": HOME_RADIUS}]
	for p in battle.points:
		var o := str(p.owner_id)
		if o == "" or not out.has(o):
			continue
		(out[o] as Array).append({"pos": p.position, "r": POINT_RADIUS})
	return out


func _near_base(u: Node2D, bases: Dictionary) -> bool:
	for b in bases.get(u.faction_id, []):
		if u.position.distance_to(b["pos"]) <= float(b["r"]):
			return true
	return false


func _resupply_ammo(u: Node2D, bases: Dictionary, step: float) -> void:
	var need := u.max_ammo - u.ammo
	# 1) свой грузовик рядом
	for t in battle.units:
		if t == u or not is_instance_valid(t) or not t.alive or t.carried_by != null:
			continue
		if t.faction_id == u.faction_id and t.max_cargo > 0.0 and t.cargo > 0.0 and t.position.distance_to(u.position) <= TRUCK_RADIUS:
			var give := minf(minf(RATE * step, need), t.cargo)
			t.cargo -= give
			u.ammo += give
			t.queue_redraw()
			u.queue_redraw()
			return
	# 2) база / контролируемый объект
	if _near_base(u, bases):
		var give2 := minf(RATE * step, need)
		if u.faction_id == battle.player_faction:
			give2 = _pay(give2)
		u.ammo += give2
		u.queue_redraw()


func _refill_truck(u: Node2D, bases: Dictionary, step: float) -> void:
	if not _near_base(u, bases):
		return
	var give := minf(RATE * 1.5 * step, u.max_cargo - u.cargo)
	if u.faction_id == battle.player_faction:
		give = _pay(give)
	u.cargo += give
	u.queue_redraw()


## Оплата БК валютой: возвращает, сколько единиц можно выдать (если денег мало — меньше).
func _pay(amount: float) -> float:
	if Economy.free_purchases:
		return amount
	var cost := amount * COST_PER_AMMO
	var affordable := minf(cost, float(Economy.balance) - _cost_acc)
	if affordable <= 0.0:
		return 0.0
	_cost_acc += affordable
	return affordable / COST_PER_AMMO


func _flush_cost() -> void:
	if _cost_acc >= 1.0:
		var whole := int(_cost_acc)
		if Economy.spend(whole, "Боекомплект (бой)"):
			spent_total += whole
		_cost_acc -= float(whole)
