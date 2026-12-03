extends Node
## Экономика: общий баланс игровой валюты, история операций, стоимость покупок.
## Валюта — «ресурсы» (р.), абстрактная игровая единица; все цены и награды — в data и балансируются отдельно.
## Валюту дают: итоги сценариев, контроль точек в бою; тратится на подкрепления, поддержку, боекомплект,
## создание и пополнение собственных бригад. Баланс хранится в user://svo_economy.json.

signal balance_changed(new_balance: int)

const SAVE_PATH := "user://svo_economy.json"
const START_BALANCE := 5000
const MAX_HISTORY := 200
const CURRENCY := "р."

var balance: int = START_BALANCE
## Записи: {"t": unix, "amount": int (+/-), "reason": String, "balance": int}
var history: Array = []
## Режим тестирования (мод-меню, этап 10): покупки бесплатны. В обычной игре всегда false.
var free_purchases: bool = false


func _ready() -> void:
	load_state()


func can_afford(cost: int) -> bool:
	return free_purchases or balance >= cost


## Списывает сумму. Возвращает false, если денег не хватает.
func spend(cost: int, reason: String) -> bool:
	if cost <= 0 or free_purchases:
		return true
	if balance < cost:
		return false
	balance -= cost
	_log(-cost, reason)
	return true


func earn(amount: int, reason: String) -> void:
	if amount <= 0:
		return
	balance += amount
	_log(amount, reason)


func reset() -> void:
	balance = START_BALANCE
	history.clear()
	save_state()
	balance_changed.emit(balance)


func format_amount(v: int) -> String:
	return "%d %s" % [v, CURRENCY]


func _log(amount: int, reason: String) -> void:
	history.append({"t": int(Time.get_unix_time_from_system()), "amount": amount, "reason": reason, "balance": balance})
	while history.size() > MAX_HISTORY:
		history.pop_front()
	save_state()
	balance_changed.emit(balance)


func save_state() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("Economy: не удалось сохранить баланс")
		return
	f.store_string(JSON.stringify({"version": 1, "balance": balance, "history": history}))


func load_state() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	balance = int(parsed.get("balance", START_BALANCE))
	var h: Variant = parsed.get("history", [])
	if typeof(h) == TYPE_ARRAY:
		history = h
