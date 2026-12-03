extends RefCounted
## Собственные бригады игрока: хранение (user://svo_custom_brigades.json), создание, потери и пополнение.
## Бригаду можно взять в любой сценарий: её подразделения появляются у стартовой точки отдельной формацией;
## уцелевшие сохраняются, потери пополняются за ресурсы.

const SAVE_PATH := "user://svo_custom_brigades.json"
const MAX_NAME := 32
const MAX_TOTAL_UNITS := 40
const MAX_PER_TYPE := 10
const RANKS := ["Лейтенант", "Капитан", "Майор", "Подполковник", "Полковник"]
## Черты командира и их эффект в бою (множители организации формации).
const TRAITS := {
	"organizer": {"name": "Организатор", "org_recover": 1.35, "org_loss": 1.0},
	"cautious": {"name": "Осторожный", "org_recover": 1.0, "org_loss": 0.8},
	"steady": {"name": "Стойкий", "org_recover": 1.15, "org_loss": 0.9},
}
const FACTIONS := ["ua_af", "dpr_groups", "lpr_groups", "side_a", "side_b"]


static func load_all() -> Array:
	if not FileAccess.file_exists(SAVE_PATH):
		return []
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return []
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return []
	var arr: Variant = (parsed as Dictionary).get("brigades", [])
	return arr if typeof(arr) == TYPE_ARRAY else []


static func save_all(arr: Array) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("CustomBrigades: не удалось сохранить")
		return
	f.store_string(JSON.stringify({"version": 1, "brigades": arr}))


static func get_brigade(id: String) -> Dictionary:
	for b in load_all():
		if str(b.get("id", "")) == id:
			return b
	return {}


static func total_units(units: Dictionary) -> int:
	var n := 0
	for k in units.keys():
		n += int(units[k])
	return n


static func cost_of(units: Dictionary) -> int:
	var c := 0
	for k in units.keys():
		c += int(DataLoader.get_unit_type(str(k)).get("cost", 0)) * int(units[k])
	return c


## Проверка параметров новой бригады. Возвращает "" или текст ошибки.
static func validate(spec: Dictionary) -> String:
	var nm := str(spec.get("name", "")).strip_edges()
	if nm.length() < 2:
		return "Название слишком короткое"
	if nm.length() > MAX_NAME:
		return "Название слишком длинное"
	var units: Dictionary = spec.get("units", {})
	var total := total_units(units)
	if total < 1:
		return "Добавьте хотя бы одно подразделение"
	if total > MAX_TOTAL_UNITS:
		return "Слишком много подразделений (максимум %d)" % MAX_TOTAL_UNITS
	for k in units.keys():
		if DataLoader.get_unit_type(str(k)).is_empty():
			return "Неизвестный тип: %s" % str(k)
		if int(units[k]) > MAX_PER_TYPE:
			return "Не больше %d подразделений одного типа" % MAX_PER_TYPE
	return ""


## Создаёт бригаду и списывает стоимость. Возвращает "" или текст ошибки.
static func create(spec: Dictionary) -> String:
	var err := validate(spec)
	if err != "":
		return err
	var units: Dictionary = (spec["units"] as Dictionary).duplicate()
	var cost := cost_of(units)
	if not Economy.spend(cost, "Создание бригады: %s" % str(spec["name"])):
		return "Недостаточно ресурсов (нужно %d)" % cost
	var arr := load_all()
	var b: Dictionary = spec.duplicate(true)
	b["id"] = "cb_%d" % int(Time.get_unix_time_from_system() * 1000.0)
	b["units"] = units.duplicate()
	b["full"] = units.duplicate()
	b["battles"] = 0
	arr.append(b)
	save_all(arr)
	return ""


static func delete(id: String) -> void:
	var arr := load_all()
	for i in arr.size():
		if str(arr[i].get("id", "")) == id:
			arr.remove_at(i)
			break
	save_all(arr)


## После боя: оставшийся состав = уцелевшие подразделения по типам.
static func apply_survivors(id: String, survivors: Dictionary) -> void:
	var arr := load_all()
	for b in arr:
		if str(b.get("id", "")) == id:
			var left: Dictionary = {}
			for k in (b["full"] as Dictionary).keys():
				left[k] = mini(int(survivors.get(k, 0)), int(b["full"][k]))
			b["units"] = left
			b["battles"] = int(b.get("battles", 0)) + 1
	save_all(arr)


## Стоимость пополнения до полного состава.
static func replenish_cost(b: Dictionary) -> int:
	var c := 0
	var full: Dictionary = b.get("full", {})
	var cur: Dictionary = b.get("units", {})
	for k in full.keys():
		var missing := int(full[k]) - int(cur.get(k, 0))
		if missing > 0:
			c += missing * int(DataLoader.get_unit_type(str(k)).get("cost", 0))
	return c


static func replenish(id: String) -> String:
	var arr := load_all()
	for b in arr:
		if str(b.get("id", "")) == id:
			var cost := replenish_cost(b)
			if cost <= 0:
				return "Бригада в полном составе"
			if not Economy.spend(cost, "Пополнение бригады: %s" % str(b.get("name", ""))):
				return "Недостаточно ресурсов (нужно %d)" % cost
			b["units"] = (b["full"] as Dictionary).duplicate()
			save_all(arr)
			return ""
	return "Бригада не найдена"
