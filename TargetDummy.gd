extends StaticBody2D
class_name TargetDummy

# =============================================================================
# СТАТЫ (настраиваются в редакторе)
# =============================================================================
@export var max_hp: int = 100
@export var current_hp: int = max_hp
@export var armor_class: int = 5              # DT, белая броня
@export var damage_resistance: float = 0.2    # DR, зелёная броня (0.2 = 20%)
@export var energy_resist: float = 0.1
@export var fire_resist: float = 0.1
@export var toxic_resist: float = 0.1
@export var radiation_resist: float = 0.1
@export var dodge_chance: float = 10.0        # шанс уклонения (%)
@export var level: int = 1
@export var head_armor: int = 2               # броня головы (если целиться в голову)
@export var body_armor: int = 5               # броня тела
# Можно добавить любые резисты по зонам, но пока для теста хватит

# =============================================================================
# ССЫЛКА НА HUD ДЛЯ ЛОГА
# =============================================================================
var hud: HUD = null

func _ready():
	collision_layer = 2   # obstacles
	collision_mask = 0    # ни с кем не сталкивается, он просто стена
	# Найдём HUD через группу или по пути
	var main = get_tree().current_scene
	if main:
		hud = main.get_node_or_null("HUD_Layer/HUD")
	if not hud:
		printerr("TargetDummy: HUD не найден, лог не будет работать!")
	current_hp = max_hp

# =============================================================================
# ПОЛУЧЕНИЕ УРОНА
# =============================================================================
func take_damage(attacker: PlayerState, weapon: WeaponData, ammo: AmmoData, body_part: String, distance: int):
	print(">>> TargetDummy.take_damage: начало. attacker=", attacker, " weapon=", weapon.display_name, " ammo=", ammo.display_name)
	if not hud:
		return

	var log_lines: Array[String] = []
	log_lines.append("[b]=== АТАКА ПО БОЛВАНЧИКУ ===[/b]")

	# 1. Базовые данные
	var skill_id = weapon.required_skill_id
	var skill_value = attacker.get_skill_value(skill_id) if attacker else 0
	log_lines.append("Оружие: %s (тип: %s)" % [weapon.display_name, weapon.weapon_type])
	log_lines.append("Патрон: %s (тип: %s)" % [ammo.display_name if ammo else "нет", ammo.ammo_type if ammo else "-"])
	log_lines.append("Навык атакующего: %d%%" % skill_value)

	# 2. Расчёт шанса попадания (используем CombatManager)
	var hit_chance = CombatManager.calculate_hit_chance(attacker, weapon, ammo, self, body_part, distance)
	log_lines.append("Шанс попадания: %.1f%%" % hit_chance)

	# 3. Бросок на попадание
	var roll = randf() * 100.0
	log_lines.append("Бросок: %.1f" % roll)
	if roll > hit_chance:
		log_lines.append("[color=red]ПРОМАХ![/color]")
		_print_log(log_lines)
		return

	log_lines.append("[color=green]ПОПАДАНИЕ![/color]")

	# 4. Проверка крита
	var crit_chance = attacker.crit_chance + weapon.base_crit_chance
	if ammo and ammo.is_tracer:
		crit_chance += 2.0
	log_lines.append("Шанс крита: %.1f%%" % crit_chance)
	var crit_roll = randf() * 100.0
	var is_crit = crit_roll <= crit_chance
	var crit_level = 0
	if is_crit:
		crit_level = Formulas.get_crit_level(crit_chance)
		log_lines.append("[color=yellow]КРИТ! (уровень %d)[/color]" % crit_level)
	else:
		log_lines.append("Обычное попадание")

	# 5. Расчёт урона
	var dmg = CombatManager.calculate_damage(weapon, ammo, self, body_part, is_crit, crit_level)
	log_lines.append("Итоговый урон: [b]%d[/b]" % dmg)

	# 6. Применение урона к себе
	current_hp -= dmg
	log_lines.append("HP болванчика: %d / %d" % [current_hp, max_hp])
	if current_hp <= 0:
		current_hp = max_hp  # воскресаем для тестов
		log_lines.append("[color=orange]Болванчик восстановлен (тестовый режим)[/color]")

	_print_log(log_lines)

# =============================================================================
# ВЫВОД ЛОГА В HUD
# =============================================================================
# Простой метод для прямого нанесения урона (вызывается из боевой системы)
func apply_damage(amount: int, damage_type: String = "physical") -> void:
	current_hp -= amount
	if current_hp <= 0:
		current_hp = max_hp   # реген для тестового манекена
	if hud:
		hud.add_log_message("Болванчик получил %d урона (HP: %d/%d)" % [amount, current_hp, max_hp], Color.RED)
func _print_log(lines: Array[String]):
	if not hud or not hud.has_method("add_log_message"):
		return
	for line in lines:
		hud.add_log_message(line, Color.WHITE)
# Заглушки для совместимости с CombatManager
func get_zone_dt(zone: String) -> int:
	match zone:
		"head": return head_armor
		_: return armor_class
	return armor_class

func get_zone_resist(zone: String, damage_type: String) -> float:
	match damage_type:
		"energy": return energy_resist
		"fire": return fire_resist
		"toxic": return toxic_resist
		"radiation": return radiation_resist
		_: return damage_resistance
	return damage_resistance

func get_facing() -> int:
	return 0

func is_dead() -> bool:
	return false  # бессмертный
