extends RefCounted
## Поддержка игрока: артиллерийский огонь и воздушная поддержка — абстрактные игровые запросы
## (без реальных процедур и расчётов): выбрать область на карте, оплатить, подождать задержку,
## запас и перезарядка ограничены. Огонь по области задевает и свои подразделения — осторожнее.
## Значения — в TYPES, балансируются отдельно.

const TYPES := {
	"arty": {"name": "Артиллерийская поддержка", "cost": 200, "cooldown": 45.0, "delay": 6.0, "stock": 6,
		"radius": 95.0, "shells": 10, "duration": 6.0, "dmg": 38.0, "blast": 42.0},
	"air": {"name": "Воздушная поддержка", "cost": 350, "cooldown": 90.0, "delay": 9.0, "stock": 2,
		"radius": 75.0, "passes": 2, "dmg": 55.0, "blast": 48.0, "speed": 560.0},
}

var battle: Node = null
var stock: Dictionary = {}
var cooldown: Dictionary = {}
var active: Array = []


func setup(p_battle: Node) -> void:
	battle = p_battle
	for k in TYPES.keys():
		stock[k] = int(TYPES[k]["stock"])
		cooldown[k] = 0.0


## Проверка и оформление запроса. Возвращает "" при успехе или текст причины отказа.
func request(kind: String, pos: Vector2) -> String:
	if not TYPES.has(kind):
		return "Неизвестный вид поддержки"
	var t: Dictionary = TYPES[kind]
	if int(stock.get(kind, 0)) <= 0:
		return "Запас исчерпан"
	if float(cooldown.get(kind, 0.0)) > 0.0:
		return "Перезарядка: %d с" % int(ceil(float(cooldown[kind])))
	if not Economy.spend(int(t["cost"]), "Поддержка: %s" % str(t["name"])):
		return "Недостаточно ресурсов"
	stock[kind] = int(stock[kind]) - 1
	cooldown[kind] = float(t["cooldown"])
	var e: Dictionary = {"kind": kind, "pos": pos, "t": 0.0, "fired": 0, "next": 0.0}
	if kind == "air":
		var home: Vector2 = battle.side_homes.get(battle.player_faction, pos + Vector2(-1000, 0))
		var dir := (pos - home).normalized()
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT
		e["dir"] = dir
		e["launched"] = false
	active.append(e)
	if battle.fx != null:
		battle.fx.marker(pos, float(t["radius"]), float(t["delay"]) + 3.0)
	return ""


func tick(dt: float) -> void:
	for k in cooldown.keys():
		cooldown[k] = maxf(0.0, float(cooldown[k]) - dt)
	var i := 0
	while i < active.size():
		var e: Dictionary = active[i]
		e["t"] = float(e["t"]) + dt
		var done := false
		if str(e["kind"]) == "arty":
			done = _tick_arty(e)
		else:
			done = _tick_air(e)
		if done:
			active.remove_at(i)
		else:
			i += 1


func _tick_arty(e: Dictionary) -> bool:
	var t: Dictionary = TYPES["arty"]
	var start := float(t["delay"])
	var elapsed := float(e["t"]) - start
	if elapsed < 0.0:
		return false
	var shells := int(t["shells"])
	var interval := float(t["duration"]) / float(shells)
	while int(e["fired"]) < shells and elapsed >= float(int(e["fired"])) * interval:
		var p: Vector2 = e["pos"] + Vector2.from_angle(randf() * TAU) * float(t["radius"]) * sqrt(randf())
		battle.area_damage(p, float(t["blast"]), float(t["dmg"]))
		if battle.fx != null:
			battle.fx.explosion(p, 1.1)
		e["fired"] = int(e["fired"]) + 1
	return int(e["fired"]) >= shells


func _tick_air(e: Dictionary) -> bool:
	var t: Dictionary = TYPES["air"]
	var start := float(t["delay"])
	var speed := float(t["speed"])
	var reach := 1100.0
	var dir: Vector2 = e["dir"]
	var target: Vector2 = e["pos"]
	if not bool(e["launched"]) and float(e["t"]) >= start - reach / speed:
		e["launched"] = true
		if battle.fx != null:
			battle.fx.plane(target - dir * reach, target + dir * reach, speed)
	var elapsed := float(e["t"]) - start
	if elapsed < 0.0:
		return false
	var passes := int(t["passes"])
	# удары вдоль линии пролёта вблизи цели
	while int(e["fired"]) < passes * 3 and elapsed >= float(int(e["fired"])) * 0.18:
		var k := int(e["fired"])
		var along := (float(k % 3) - 1.0) * float(t["radius"]) * 0.8
		var side := (float(k / 3) - 0.5) * 30.0
		var p: Vector2 = target + dir * along + Vector2(-dir.y, dir.x) * side
		battle.area_damage(p, float(t["blast"]), float(t["dmg"]))
		if battle.fx != null:
			battle.fx.explosion(p, 1.0)
		e["fired"] = int(e["fired"]) + 1
	return int(e["fired"]) >= passes * 3
