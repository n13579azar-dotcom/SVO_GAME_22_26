extends RefCounted
## Формация (бригада / дивизия / группа) в бою — по мотивам Hearts of Iron IV.
##
## У формации есть:
##   * состав (подразделения) и сила — доля здоровья относительно начального состава;
##   * организация (ORG, 0..1): падает от полученного урона и потерь, восстанавливается вне боя;
##     от неё зависит боевая эффективность (0.6…1.0 от урона подразделений);
##   * план (приказ формации): «своё управление», «наступление», «оборона», «отход», «резерв»;
##   * связь с каталогом бригад (brigade_id) для истории и особенностей.
## Игрок отдаёт приказ один раз на всю формацию, а подразделения исполняют его сами.
## Ручной приказ любому подразделению переводит формацию в «своё управление».

const CommandExecutor := preload("res://scripts/commands/command_executor.gd")

const PLAN_MANUAL := "manual"
const PLAN_ATTACK := "attack"
const PLAN_DEFEND := "defend"
const PLAN_RETREAT := "retreat"
const PLAN_RESERVE := "reserve"

const PLAN_NAMES := {
	"manual": "Своё управление", "attack": "Наступление", "defend": "Оборона",
	"retreat": "Отход", "reserve": "Резерв",
}

const ORG_LOSS_PER_HP_SHARE := 1.8
const ORG_LOSS_PER_UNIT := 0.07
const ORG_RECOVER_PER_SEC := 0.025
const QUIET_BEFORE_RECOVER := 6.0
const BREAK_ORG := 0.12
const RALLY_ORG := 0.4
const MIN_EFFECTIVENESS := 0.6
const PLAN_INTERVAL := 3.0

var id: String = ""
var display_name: String = ""
var faction: String = ""
var brigade_id: String = ""
var color: Color = Color.WHITE
var is_player: bool = false
## Эмблема и привязка к собственной бригаде игрока (scripts/core/custom_brigades.gd)
var emblem: Dictionary = {}
var custom_id: String = ""
var org_loss_mult: float = 1.0
var org_recover_mult: float = 1.0
var home: Vector2 = Vector2.ZERO

var units: Array = []
var initial_count: int = 0
var initial_hp: float = 0.0

var plan: String = PLAN_MANUAL
var org: float = 1.0
var issuing: bool = false
var broken: bool = false

var battle: Node = null
var _quiet: float = 99.0
var _plan_timer: float = 0.0
var _plan_target: Vector2 = Vector2.ZERO
var _plan_has_target: bool = false


func setup(p_battle: Node, p_id: String, p_name: String, p_faction: String, p_color: Color, p_is_player: bool, p_home: Vector2, p_brigade: String = "") -> void:
	battle = p_battle
	id = p_id
	display_name = p_name
	faction = p_faction
	color = p_color
	is_player = p_is_player
	home = p_home
	brigade_id = p_brigade


func add_unit(u: Node2D) -> void:
	units.append(u)
	initial_count += 1
	initial_hp += u.max_hp
	u.formation = self


# ---------------------------------------------------------------- состояние

func alive_units() -> Array:
	var out: Array = []
	for u in units:
		if is_instance_valid(u) and u.alive:
			out.append(u)
	return out


func alive_count() -> int:
	return alive_units().size()


func is_destroyed() -> bool:
	return alive_count() == 0


## Сила: суммарное здоровье живых относительно начального.
func strength() -> float:
	if initial_hp <= 0.0:
		return 0.0
	var hp := 0.0
	for u in alive_units():
		hp += maxf(u.hp, 0.0)
	return clampf(hp / initial_hp, 0.0, 1.0)


func effectiveness() -> float:
	return MIN_EFFECTIVENESS + (1.0 - MIN_EFFECTIVENESS) * clampf(org, 0.0, 1.0)


func centroid() -> Vector2:
	var list := alive_units()
	if list.is_empty():
		return home
	var c := Vector2.ZERO
	for u in list:
		c += u.position
	return c / float(list.size())


# ---------------------------------------------------------------- события боя

func on_damage(dealt: float) -> void:
	if initial_hp <= 0.0:
		return
	org = maxf(0.0, org - dealt / initial_hp * ORG_LOSS_PER_HP_SHARE * org_loss_mult)
	_quiet = 0.0


func on_unit_lost(_u: Node2D) -> void:
	org = maxf(0.0, org - ORG_LOSS_PER_UNIT * org_loss_mult)
	_quiet = 0.0


## Вызывается подразделением при любом приказе. Если приказ не от формации — переходим на ручное управление.
func on_unit_order() -> void:
	if issuing:
		return
	if plan == PLAN_ATTACK or plan == PLAN_DEFEND or plan == PLAN_RETREAT:
		plan = PLAN_MANUAL
		_plan_has_target = false


# ---------------------------------------------------------------- приказы формации

func set_plan(new_plan: String) -> void:
	if new_plan == plan and new_plan != PLAN_ATTACK:
		return
	plan = new_plan
	broken = false
	_plan_has_target = false
	_plan_timer = 0.0
	var group := _ready_group()
	if group.is_empty():
		return
	issuing = true
	match plan:
		PLAN_DEFEND:
			CommandExecutor.execute("fortify", group, centroid(), battle)
		PLAN_RESERVE:
			CommandExecutor.execute("wait", group, centroid(), battle)
		PLAN_RETREAT:
			CommandExecutor.execute("run", group, home, battle)
		PLAN_ATTACK:
			_issue_attack(group)
	issuing = false


func _ready_group() -> Array:
	var group: Array = []
	for u in alive_units():
		if u.carried_by == null:
			group.append(u)
	return group


func _issue_attack(group: Array) -> void:
	var target := _find_attack_target()
	_plan_target = target
	_plan_has_target = true
	CommandExecutor.execute("attack_move", group, target, battle)


## Цель наступления: ближайшая не наша контрольная точка, иначе центр масс противника, иначе дом противника.
func _find_attack_target() -> Vector2:
	var here := centroid()
	var best := Vector2.ZERO
	var best_d := INF
	for p in battle.points:
		if str(p.owner_id) != faction:
			var d := here.distance_to(p.position)
			if d < best_d:
				best_d = d
				best = p.position
	if best_d < INF:
		return best
	var enemy_c := Vector2.ZERO
	var n := 0
	for u in battle.units:
		if is_instance_valid(u) and u.alive and u.faction_id != faction:
			enemy_c += u.position
			n += 1
	if n > 0:
		return enemy_c / float(n)
	return here


# ---------------------------------------------------------------- такт

func tick(dt: float) -> void:
	if _quiet < 900.0:
		_quiet += dt
	var wait_needed := 1.0 if plan == PLAN_RESERVE else QUIET_BEFORE_RECOVER
	if _quiet >= wait_needed:
		org = minf(1.0, org + ORG_RECOVER_PER_SEC * org_recover_mult * dt)

	if is_destroyed():
		return

	# Сломленная формация игрока отходит сама; ИИ получает только штраф эффективности.
	if is_player:
		if not broken and org <= BREAK_ORG and plan != PLAN_RETREAT:
			broken = true
			set_plan(PLAN_RETREAT)
			if battle.hud != null:
				battle.hud.toast("%s: организация исчерпана, формация отходит" % display_name)
		elif broken and org >= RALLY_ORG:
			broken = false
			plan = PLAN_MANUAL
			if battle.hud != null:
				battle.hud.toast("%s: организация восстановлена" % display_name)

	_plan_timer -= dt
	if _plan_timer > 0.0:
		return
	_plan_timer = PLAN_INTERVAL
	if plan == PLAN_ATTACK:
		var group := _ready_group()
		if group.is_empty():
			return
		var idle := 0
		for u in group:
			if int(u.mode) == 0:
				idle += 1
		var new_target := _find_attack_target()
		if idle * 2 >= group.size() or not _plan_has_target or new_target.distance_to(_plan_target) > 160.0:
			issuing = true
			_plan_target = new_target
			_plan_has_target = true
			CommandExecutor.execute("attack_move", group, new_target, battle)
			issuing = false
