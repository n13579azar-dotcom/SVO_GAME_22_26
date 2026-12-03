extends RefCounted
## Менеджер формаций боя: создаёт формации из сценария и тактует их.
##
## Сценарий может задать у стороны:
##   "formations": [{"id": "f1", "name": "1-я бригада", "brigade_id": "..."}]
## а у групп подразделений — "formation": "f1". Если формаций нет, для каждой группы
## подразделений создаётся автоматически своя формация.

const FormationScript := preload("res://scripts/units/formation.gd")
const CustomBrigades := preload("res://scripts/core/custom_brigades.gd")

var battle: Node = null
var formations: Array = []
var _by_key: Dictionary = {}


func setup(p_battle: Node) -> void:
	battle = p_battle
	formations.clear()
	_by_key.clear()


## Формация для группы подразделений (создаётся при первом обращении).
func formation_for(side: Dictionary, entry: Dictionary, entry_index: int, home: Vector2) -> RefCounted:
	var fid := str(side.get("faction", ""))
	var declared: Array = side.get("formations", [])
	var fkey := str(entry.get("formation", ""))
	var key := ""
	var fname := ""
	var brigade := ""
	if fkey != "":
		key = "%s/%s" % [fid, fkey]
		for d in declared:
			if str(d.get("id", "")) == fkey:
				fname = str(d.get("name", fkey))
				brigade = str(d.get("brigade_id", ""))
	else:
		key = "%s/auto%d" % [fid, entry_index]
		var t: Dictionary = DataLoader.get_unit_type(str(entry.get("type", "")))
		fname = "%s (группа %d)" % [str(t.get("name", entry.get("type", "?"))), entry_index + 1]
	if fname == "":
		fname = fkey
	if _by_key.has(key):
		return _by_key[key]
	var f := FormationScript.new()
	f.setup(battle, key, fname, fid, DataLoader.get_faction_color(fid), fid == battle.player_faction, home, brigade)
	formations.append(f)
	_by_key[key] = f
	return f


## Формация собственной бригады игрока (эмблема, черта командира).
func make_custom(faction: String, brigade: Dictionary, home: Vector2) -> RefCounted:
	var f := FormationScript.new()
	var key := "custom/%s" % str(brigade.get("id", ""))
	f.setup(battle, key, str(brigade.get("name", "Моя бригада")), faction, DataLoader.get_faction_color(faction), true, home, "")
	f.emblem = brigade.get("emblem", {})
	f.custom_id = str(brigade.get("id", ""))
	var cmd: Dictionary = brigade.get("commander", {})
	var tr: Dictionary = CustomBrigades.TRAITS.get(str(cmd.get("trait", "")), {})
	f.org_loss_mult = float(tr.get("org_loss", 1.0))
	f.org_recover_mult = float(tr.get("org_recover", 1.0))
	formations.append(f)
	_by_key[key] = f
	return f


func of_faction(faction: String) -> Array:
	var out: Array = []
	for f in formations:
		if f.faction == faction:
			out.append(f)
	return out


func tick(dt: float) -> void:
	for f in formations:
		f.tick(dt)
