extends Node

# =============================================================================
# === БАЗОВЫЕ АТРИБУТЫ (НЕ МЕНЕЕ 8) ===
# =============================================================================
var base_strength: int = 8
var base_dexterity: int = 8
var base_endurance: int = 8
var base_perception: int = 8
var base_charisma: int = 8
var base_intelligence: int = 8
var base_wisdom: int = 8
var base_luck: int = 8

# =============================================================================
# === ПЕРСОНАЛЬНЫЕ ДАННЫЕ ===
# =============================================================================
var age: int = 25
var gender: String = "male"   # "male", "female"
var trans_status: String = "" # "full_trans_female", "partial_trans_male", etc.
var orientation: String = "hetero"

# =============================================================================
# === РАСА ===
# =============================================================================
var current_race: RaceData = null

# =============================================================================
# === ПЕРКИ, ЧЕРТЫ, МУТАЦИИ ===
# =============================================================================
var traits: Array = []      # Array[PerkData] с is_trait = true
var perks: Array = []       # Array[PerkData] с is_trait = false
var mutations: Array = []   # Array[PerkData] с is_mutation = true

# =============================================================================
# === ПРОГРЕССИЯ ===
# =============================================================================
var level: int = 1
var experience: int = 0
var unspent_skill_points: int = 0

# Вложенные очки навыков: ключ – skill_id (String), значение – int (очков вложено)
var skill_points_spent: Dictionary = {}
# НОВОЕ: Выбранные ключевые навыки (теги)
var tag_skills: Array[String] = []   # максимум 3 элемента

# =============================================================================
# === ТЕКУЩИЕ ЗНАЧЕНИЯ (РАССЧИТЫВАЮТСЯ АВТОМАТИЧЕСКИ) ===
# =============================================================================
var max_hp: int = 0
var current_hp: int = 0
var action_points: int = 0
var dodge: int = 0
var armor_class: float = 0.0
var carry_weight: int = 0
var reaction: int = 0
var light_step: int = 0
var melee_bonus: int = 0
var heal_rate: int = 0
var crit_chance: float = 0.0
var turn_order: int = 0
var radiation_resist: int = 0
var toxin_resist: int = 0
var heat_resist_base: int = 0
var cold_resist_base: int = 0
var companion_limit: int = 0
var xp_multiplier: float = 1.0
var radiation_level: int = 0          # Текущий уровень радиации (мкЗв)

# === ВЫЖИВАНИЕ ===
var hunger: int = 2500                # Текущая сытость (0..2500, может уходить в минус)
var thirst: int = 1000                # Текущая гидрация (0..1000, может уходить в минус)
var rest: int = 1000                  # Выспанность (0..1000, может уходить в минус)

# === ЭКИПИРОВКА ===
# Структура: equipped[zone_key][layer] = ItemData (или null)
# zone_key: "head", "torso", "tail",
#           "left_shoulder", "left_forearm", "left_hand",
#           "right_shoulder", "right_forearm", "right_hand",
#           "left_thigh", "left_shin", "left_foot",
#           "right_thigh", "right_shin", "right_foot"
# layer: 1 (Броня), 2, 3, 4 (Одежда)
var equipped: Dictionary = {
	"head":             {1: null, 2: null, 3: null, 4: null},
	"torso":            {1: null, 2: null, 3: null, 4: null},
	"tail":             {1: null, 2: null, 3: null, 4: null},
	"left_shoulder":    {1: null, 2: null, 3: null, 4: null},
	"left_forearm":     {1: null, 2: null, 3: null, 4: null},
	"left_hand":        {1: null, 2: null, 3: null, 4: null},
	"right_shoulder":   {1: null, 2: null, 3: null, 4: null},
	"right_forearm":    {1: null, 2: null, 3: null, 4: null},
	"right_hand":       {1: null, 2: null, 3: null, 4: null},
	"left_thigh":       {1: null, 2: null, 3: null, 4: null},
	"left_shin":        {1: null, 2: null, 3: null, 4: null},
	"left_foot":        {1: null, 2: null, 3: null, 4: null},
	"right_thigh":      {1: null, 2: null, 3: null, 4: null},
	"right_shin":       {1: null, 2: null, 3: null, 4: null},
	"right_foot":       {1: null, 2: null, 3: null, 4: null}
}
# Инвентарь (рюкзак)
var backpack: Array = []   # массив ItemData (или наследников)
# === ВНЕШНИЕ БОНУСЫ ОТ ЭКИПИРОВКИ (СБРАСЫВАЮТСЯ ПРИ ПЕРЕСЧЁТЕ) ===
var equip_strength_bonus: int = 0
var equip_dexterity_bonus: int = 0
var equip_endurance_bonus: int = 0
var equip_perception_bonus: int = 0
var equip_charisma_bonus: int = 0
var equip_intelligence_bonus: int = 0
var equip_wisdom_bonus: int = 0
var equip_luck_bonus: int = 0

var equip_dexterity_penalty: int = 0
var equip_stealth_penalty: int = 0
var equip_movement_ap_penalty: int = 0

var equip_heat_mod: int = 0
var equip_cold_mod: int = 0
var equip_carry_bonus: int = 0
# =============================================================================
# === ИНИЦИАЛИЗАЦИЯ ===
# =============================================================================
func _ready():
	recalculate_all_stats()
	current_hp = max_hp

# =============================================================================
# === ПОЛУЧЕНИЕ ИТОГОВЫХ АТРИБУТОВ С УЧЁТОМ ВСЕХ БОНУСОВ ===
# =============================================================================

func get_strength() -> int:
	var total: float = base_strength
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	elif age >= 41:
		total *= (1.0 - Formulas.age_physical_penalty_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "strength_bonus" in perk:
			total += perk.strength_bonus
	total += equip_strength_bonus
	return int(max(1, total))

func get_dexterity() -> int:
	var total: float = base_dexterity
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	elif age >= 41:
		total *= (1.0 - Formulas.age_physical_penalty_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "dexterity_bonus" in perk:
			total += perk.dexterity_bonus
	total += equip_dexterity_bonus
	total -= equip_dexterity_penalty
	return int(max(1, total))

func get_endurance() -> int:
	var total: float = base_endurance
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	elif age >= 41:
		total *= (1.0 - Formulas.age_physical_penalty_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "endurance_bonus" in perk:
			total += perk.endurance_bonus
	total += equip_endurance_bonus
	return int(max(1, total))

func get_perception() -> int:
	var total: float = base_perception
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	elif age >= 41:
		total *= (1.0 - Formulas.age_physical_penalty_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "perception_bonus" in perk:
			total += perk.perception_bonus
	total += equip_perception_bonus
	return int(max(1, total))

func get_charisma() -> int:
	var total: float = base_charisma
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "charisma_bonus" in perk:
			total += perk.charisma_bonus
	total += equip_charisma_bonus
	return int(max(1, total))

func get_intelligence() -> int:
	var total: float = base_intelligence
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "intelligence_bonus" in perk:
			total += perk.intelligence_bonus
	total += equip_intelligence_bonus
	return int(max(1, total))

func get_wisdom() -> int:
	var total: float = base_wisdom
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "wisdom_bonus" in perk:
			total += perk.wisdom_bonus
	total += equip_wisdom_bonus
	return int(max(1, total))

func get_luck() -> int:
	var total: float = base_luck
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "luck_bonus" in perk:
			total += perk.luck_bonus
	total += equip_luck_bonus
	return int(max(1, total))

# =============================================================================
# === ОБНОВЛЕНИЕ ВСЕХ ПРОИЗВОДНЫХ ХАРАКТЕРИСТИК ===
# =============================================================================
func recalculate_all_stats():
	var s = get_strength()
	var d = get_dexterity()
	var e = get_endurance()
	var p = get_perception()
	var c = get_charisma()
	var i = get_intelligence()
	var w = get_wisdom()
	var l = get_luck()
	
	max_hp = Formulas.max_hp(s, e, level)
	action_points = Formulas.action_points(d)
	dodge = Formulas.dodge_chance(d, p)
	armor_class = Formulas.armor_class(s, e)
	carry_weight = Formulas.carry_weight(s)
	reaction = Formulas.reaction(p)
	light_step = Formulas.light_step(d, 0.0)  # вес инвентаря будем передавать позже
	melee_bonus = Formulas.melee_damage_bonus(s)
	heal_rate = Formulas.heal_rate(e)
	crit_chance = Formulas.crit_chance(l)
	turn_order = Formulas.turn_order(p)
	radiation_resist = Formulas.radiation_resistance(e)
	toxin_resist = Formulas.toxin_resistance(e)
	heat_resist_base = Formulas.heat_resistance_base(e)
	cold_resist_base = Formulas.cold_resistance_base(e)
	companion_limit = Formulas.companion_limit(c)
	xp_multiplier = Formulas.xp_multiplier(w)
		# Применяем бонусы от экипировки
	apply_equipment_stats()
	
	# Ограничиваем текущее HP, если вдруг max_hp уменьшился
	current_hp = min(current_hp, max_hp)

# =============================================================================
# === РАДИАЦИЯ ===
# =============================================================================

# Возвращает строку с уровнем радиации для интерфейса
func get_radiation_display() -> String:
	if radiation_level < 1000:
		return str(radiation_level) + " мкЗв"
	elif radiation_level < 1000000:
		var mzv: float = radiation_level / 1000.0
		return "%.1f мЗв" % mzv
	else:
		var zv: float = radiation_level / 1000000.0
		return "%.2f Зв" % zv

# Добавляет дозу радиации с учётом сопротивления
func add_radiation(dose_mksv: int) -> void:
	var e: int = get_endurance()
	var resist_percent: int = Formulas.radiation_resistance(e)
	var resist_mult: float = 1.0 - (resist_percent / 100.0)
	var actual_dose: int = int(round(dose_mksv * resist_mult))
	radiation_level += actual_dose

# Уменьшает уровень радиации (но не ниже 0)
func heal_radiation(amount_mksv: int) -> void:
	radiation_level = max(0, radiation_level - amount_mksv)

# Вызывается раз в сутки (при сне или смене даты)
func process_daily_radiation_decay(extra_water_liters: float) -> void:
	var decay: int = Formulas.radiation_decay_per_day(radiation_level, extra_water_liters)
	radiation_level = max(0, radiation_level - decay)

# Проверяет уровень радиации и применяет/снимает дебаффы (заглушка)
func update_radiation_symptoms() -> void:
	# TODO: реализовать apply_debuff / remove_debuff
	if radiation_level < 100000:
		# снять все радиационные дебаффы
		pass
	elif radiation_level < 500000:
		# лёгкое недомогание
		pass
	elif radiation_level < 1000000:
		# средняя степень
		pass
	else:
		# тяжёлое отравление
		pass

# =============================================================================
# === НЕЙРОИНТЕРФЕЙС "СОКОЛ" ===
# =============================================================================
var has_sokol_implant: bool = false          # Установлен ли имплант
var has_sokol_module: bool = false           # Установлен ли модуль в КПК
var sokol_energy: float = 100.0              # Текущая энергия
var sokol_max_energy: float = 100.0          # Максимальная энергия

# =============================================================================
# === СОСТОЯНИЕ ОКРУЖЕНИЯ (временные, обновляются извне) ===
# =============================================================================
var current_time_of_day: String = "day"      # "day", "evening", "night"
var current_weather_type: String = "clear"   # "clear", "rain", "fog", "sandstorm", "radstorm"
var current_weather_rank: int = 0            # 0 = нет, 1-3 = сила
var has_night_vision: bool = false           # обновляется при смене экипировки/перков

# =============================================================================
# === ОКРУЖАЮЩАЯ СРЕДА ===
# =============================================================================

# Вызывается при смене времени суток или погоды
func update_environment(time_of_day: String, weather_type: String, weather_rank: int) -> void:
	current_time_of_day = time_of_day
	current_weather_type = weather_type
	current_weather_rank = weather_rank
	# Пересчитываем производные, зависящие от окружения (если есть)
	recalculate_all_stats()

# Возвращает итоговый штраф к точности от окружения
func get_environment_accuracy_penalty() -> int:
	var penalty: int = 0
	penalty += Formulas.get_time_of_day_accuracy_penalty(current_time_of_day, has_night_vision)
	var weather_mods: Dictionary = Formulas.get_weather_modifiers(current_weather_type, current_weather_rank)
	penalty += weather_mods.accuracy_penalty
	return penalty

# Возвращает итоговый бонус к скрытности от погоды
func get_environment_stealth_bonus() -> int:
	var weather_mods: Dictionary = Formulas.get_weather_modifiers(current_weather_type, current_weather_rank)
	return weather_mods.stealth_bonus

# Применяет эффекты окружения в начале каждого хода (если нужно)
func apply_environment_turn_effects() -> void:
	if current_weather_type == "sandstorm" and current_weather_rank >= 2:
		var damage: int = Formulas.get_sandstorm_damage(current_weather_rank, heat_resist_base)
		current_hp = max(0, current_hp - damage)
	if current_weather_type == "radstorm":
		var dose: int = Formulas.get_radstorm_dose(current_weather_rank)
		add_radiation(dose)

# =============================================================================
# === ГОЛОД, ЖАЖДА, СОН ===
# =============================================================================

const MAX_HUNGER: int = 2500
const MAX_THIRST: int = 1000
const MAX_REST: int = 1000

# Вызывается каждый игровой час из TimeManager
func process_hourly_survival(activity_level: String = "idle") -> void:
	# Множители активности
	var food_mult: float = 1.0
	var water_mult: float = 1.0
	var rest_decay: int = 20
	
	match activity_level:
		"sleep":
			food_mult = 0.5
			water_mult = 0.3
			rest_decay = -50  # восстановление
		"idle":
			food_mult = 1.0
			water_mult = 1.0
			rest_decay = 20
		"active":
			food_mult = 1.5
			water_mult = 1.5
			rest_decay = 30
		"combat":
			food_mult = 2.0
			water_mult = 2.0
			rest_decay = 40
	
	# Модификаторы погоды
	var weather_mods: Dictionary = Formulas.get_weather_modifiers(current_weather_type, current_weather_rank)
	food_mult *= weather_mods.food_mult
	water_mult *= weather_mods.water_mult
	
	# Модификаторы температуры (если сопротивления низкие)
	if cold_resist_base < 30:
		food_mult *= 1.5
	if heat_resist_base < 30:
		water_mult *= 1.5
	
	# Базовый расход
	var food_spent: int = int(100.0 * food_mult)
	var water_spent: int = int(42.0 * water_mult)
	
	hunger = max(-10000, hunger - food_spent)
	thirst = max(-3000, thirst - water_spent)
	rest = max(-3000, rest - rest_decay)
	
	_update_hunger_debuffs()
	_update_thirst_debuffs()
	_update_rest_debuffs()

# Применяет дебаффы от голода (вызывается при изменении hunger)
func _update_hunger_debuffs() -> void:
	# Удаляем старые дебаффы голода
	_remove_hunger_debuffs()
	
	if hunger > 0:
		return
	
	var abs_hunger: int = -hunger
	if abs_hunger <= 2500:
		_apply_debuff("hunger_light")      # -1 ST, -1 EN, -20% heal rate
	elif abs_hunger <= 5000:
		_apply_debuff("hunger_medium")     # -2 ST, -2 EN, -1 DE, -50% heal rate
	elif abs_hunger <= 7500:
		_apply_debuff("hunger_heavy")      # -3 ST, -3 EN, -2 DE, -1 PE, -80% heal rate
	elif abs_hunger <= 9000:
		_apply_debuff("hunger_critical")   # -4 ST, -4 EN, -3 DE, -2 PE, -100% heal rate
	else:
		# Смертельное истощение: прогрессирующий урон
		var damage: int = int((abs_hunger - 9000) / 100) + 1
		current_hp = max(0, current_hp - damage)

func _remove_hunger_debuffs() -> void:
	_remove_debuff("hunger_light")
	_remove_debuff("hunger_medium")
	_remove_debuff("hunger_heavy")
	_remove_debuff("hunger_critical")

# Применяет дебаффы от жажды
func _update_thirst_debuffs() -> void:
	_remove_thirst_debuffs()
	
	if thirst > 0:
		return
	
	var abs_thirst: int = -thirst
	if abs_thirst <= 1000:
		_apply_debuff("thirst_light")       # -1 EN, -1 PE, -10% AP regen
	elif abs_thirst <= 2000:
		_apply_debuff("thirst_medium")      # -2 EN, -2 PE, -1 DE, -30% AP regen, 2% faint chance
	elif abs_thirst <= 3000:
		_apply_debuff("thirst_heavy")       # -3 EN, -3 PE, -2 DE, -60% AP regen, 10% faint chance
	else:
		# Критическое обезвоживание: быстрый урон
		var damage: int = int((abs_thirst - 3000) / 50) + 5
		current_hp = max(0, current_hp - damage)

func _remove_thirst_debuffs() -> void:
	_remove_debuff("thirst_light")
	_remove_debuff("thirst_medium")
	_remove_debuff("thirst_heavy")

# Применяет дебаффы от недосыпа
func _update_rest_debuffs() -> void:
	_remove_rest_debuffs()
	
	if rest >= 300:
		if rest >= 800:
			_apply_debuff("rest_well")       # +2% точность, +1% крит, +5% AP regen
		return
	
	if rest <= 0:
		var abs_rest: int = -rest
		if abs_rest <= 1000:
			_apply_debuff("rest_tired")      # -1 PE, -1 DE
		elif abs_rest <= 2000:
			_apply_debuff("rest_exhausted")  # -2 PE, -2 DE, -1 ST, -1 EN, двойной расход еды/воды
		else:
			# Коллапс: обморок на 20 часов, шанс смерти 20%
			if randi() % 100 < 20:
				current_hp = 0  # смерть
			else:
				rest = 300
				_apply_debuff("rest_crash")   # -1 ко всем SPECIAL на 24 часа
	else:
		# 1-299: бафф пропадает, лёгкий штраф
		_apply_debuff("rest_tired")

func _remove_rest_debuffs() -> void:
	_remove_debuff("rest_well")
	_remove_debuff("rest_tired")
	_remove_debuff("rest_exhausted")
	_remove_debuff("rest_crash")

# Потребление еды/воды из предметов (вызывается при использовании ConsumableData)
func consume_item(consumable: ConsumableData) -> void:
	hunger = min(MAX_HUNGER, hunger + consumable.calories)
	thirst = min(MAX_THIRST, thirst + consumable.hydration)
	if consumable.heal_hp > 0:
		current_hp = min(max_hp, current_hp + consumable.heal_hp)
	if consumable.radiation_dose > 0:
		add_radiation(consumable.radiation_dose)
	if consumable.radiation_heal > 0:
		heal_radiation(consumable.radiation_heal)
	# Баффы/дебаффы применяются отдельной системой эффектов
	
	_update_hunger_debuffs()
	_update_thirst_debuffs()
# =============================================================================
# === ЭКИПИРОВКА ===
# =============================================================================

# Проверяет, можно ли надеть предмет в указанную основную зону
func can_equip(item: ItemData, primary_zone: String) -> bool:
	if not (item is ArmorData) and not (item is ClothingData):
		return false

	if not equipped.has(primary_zone):
		return false

	var layer: int = item.clothing_layer
	var zones_to_occupy: Array = [primary_zone]
	
	if item is ArmorData:
		zones_to_occupy.append_array(item.additional_zones)
	elif item is ClothingData:
		zones_to_occupy.append_array(item.additional_zones)

	# 1. Свободны ли все занимаемые зоны на НУЖНОМ слое?
	for zone in zones_to_occupy:
		if not equipped.has(zone):
			return false
		if equipped[zone][layer] != null:
			return false

	# 2. Проверка блокировок ОТ нового предмета (он не должен блокировать уже занятые слоты)
	if item is ArmorData and "blocks_slots" in item:
		for block in item.blocks_slots:
			var blocked_zone = block.get("zone", "")
			var blocked_layer = block.get("layer", 0)
			if equipped.has(blocked_zone) and blocked_layer >= 1 and blocked_layer <= 4:
				if equipped[blocked_zone][blocked_layer] != null:
					return false

	# 3. НОВОЕ: Проверка, не БЛОКИРУЕТ ли уже надетый предмет (слой 4) новый предмет.
	if layer != 4:
		for zone in zones_to_occupy:
			if equipped.has(zone):
				var armor_here = equipped[zone].get(4, null)
				if armor_here is ArmorData and "blocks_slots" in armor_here:
					for block in armor_here.blocks_slots:
						var blocked_zone = block.get("zone", "")
						var blocked_layer = block.get("layer", 0)
						if blocked_zone == zone and blocked_layer == layer:
							return false   # Эта зона заблокирована бронёй

	return true
# Слоты оружия
var equipped_weapon_main: WeaponData = null
var equipped_weapon_holster: WeaponData = null

# Функция экипировки оружия
func equip_weapon(weapon: WeaponData, slot: String) -> bool:
	if slot == "main":
		if equipped_weapon_main != null:
			return false   # слот занят
		equipped_weapon_main = weapon
		return true
	elif slot == "holster":
		if equipped_weapon_holster != null:
			return false
		equipped_weapon_holster = weapon
		return true
	return false
# Надевает предмет в указанную основную зону
# Возвращает true, если успешно
# Надевает предмет в указанную основную зону
# Возвращает true, если успешно
func equip_item(item: ItemData, primary_zone: String) -> bool:
	if not can_equip(item, primary_zone):
		return false
	
	var layer: int = item.clothing_layer
	var zones_to_occupy: Array = [primary_zone]
	
	if item is ArmorData:
		zones_to_occupy.append_array(item.additional_zones)
	elif item is ClothingData:
		zones_to_occupy.append_array(item.additional_zones)
	
	# Сохраняем список занятых зон прямо в предмете (временное поле)
	item.set_meta("equipped_zones", zones_to_occupy)
	
	# Записываем предмет во все занимаемые зоны
	for zone in zones_to_occupy:
		equipped[zone][layer] = item
	
	recalculate_all_stats()
	return true

# Снимает предмет с указанной зоны и слоя
func unequip_item(zone: String, layer: int) -> void:
	var item = equipped[zone][layer]
	if item == null:
		return
	
	# Получаем сохранённый список зон, где был надет предмет
	var zones_to_clear: Array = []
	if item.has_meta("equipped_zones"):
		zones_to_clear = item.get_meta("equipped_zones")
	else:
		# На всякий случай, fallback
		zones_to_clear = [zone] # было : [item.body_zone] — я заменил на текущую зону
	
	for z in zones_to_clear:
		if equipped.has(z) and equipped[z][layer] == item:
			equipped[z][layer] = null
	
	# Удаляем мету, чтобы не мусорить
	item.remove_meta("equipped_zones")
	
	recalculate_all_stats()

# Возвращает суммарный DT (зелёную броню) для указанной зоны
func get_zone_dt(zone: String) -> int:
	if not equipped.has(zone):
		return 0
	var total_dt: int = 0
	for layer in range(1, 5):
		var item = equipped[zone][layer]
		if item != null and (item is ArmorData or item is ClothingData):
			total_dt += item.armor_class
	return total_dt

# Возвращает итоговый резист (0.0 до 0.67) для указанной зоны и типа урона
func get_zone_resist(zone: String, damage_type: String) -> float:
	if not equipped.has(zone):
		return 0.0
	var resists: Array = []
	for layer in range(1, 5):
		var item = equipped[zone][layer]
		if item != null and (item is ArmorData or item is ClothingData):
			var resist_value: int = 0
			match damage_type:
				"energy":   resist_value = item.energy_resist
				"fire":     resist_value = item.fire_resist
				"toxic":    resist_value = item.toxic_resist
				"radiation":resist_value = item.radiation_resist
				"electric": resist_value = item.electric_resist
				"psychic":  resist_value = item.psychic_resist
			if resist_value > 0:
				resists.append(resist_value / 100.0)
	return Formulas.calculate_diminishing_resist(resists)

# Применяет бонусы/штрафы от надетой экипировки (вызывается в recalculate_all_stats)
func apply_equipment_stats() -> void:
	# Сбрасываем все бонусы в ноль
	equip_strength_bonus = 0
	equip_dexterity_bonus = 0
	equip_endurance_bonus = 0
	equip_perception_bonus = 0
	equip_charisma_bonus = 0
	equip_intelligence_bonus = 0
	equip_wisdom_bonus = 0
	equip_luck_bonus = 0
	
	equip_dexterity_penalty = 0
	equip_stealth_penalty = 0
	equip_movement_ap_penalty = 0
	
	equip_heat_mod = 0
	equip_cold_mod = 0
	equip_carry_bonus = 0
	
	var processed_items = {}  # Чтобы не учитывать мультизонные предметы дважды
	
	for zone in equipped.keys():
		for layer in range(1, 5):
			var item = equipped[zone][layer]
			if item == null:
				continue
			if processed_items.has(item):
				continue
			processed_items[item] = true
			
			if item is ArmorData or item is ClothingData:
				# МЁРТВЫЙ РАБОЧИЙ КОД!!! Бонусы к SPECIAL (если добавлены в ClothingData/ArmorData)
				# Данная механика не реализована и не будет заложена в оригинальную игру
				# Вы можете ей воспользоваться, расширив скрипты баз данных брони и одежды. 
				if item.has_method("strength_bonus"):
					equip_strength_bonus += item.strength_bonus
				if item.has_method("dexterity_bonus"):
					equip_dexterity_bonus += item.dexterity_bonus
				if item.has_method("endurance_bonus"):
					equip_endurance_bonus += item.endurance_bonus
				if item.has_method("perception_bonus"):
					equip_perception_bonus += item.perception_bonus
				if item.has_method("charisma_bonus"):
					equip_charisma_bonus += item.charisma_bonus
				if item.has_method("intelligence_bonus"):
					equip_intelligence_bonus += item.intelligence_bonus
				if item.has_method("wisdom_bonus"):
					equip_wisdom_bonus += item.wisdom_bonus
				if item.has_method("luck_bonus"):
					equip_luck_bonus += item.luck_bonus
				
				# Штрафы
				equip_dexterity_penalty += item.dexterity_penalty
				equip_stealth_penalty += item.stealth_penalty
				equip_movement_ap_penalty += item.movement_ap_penalty
				
				# Климатические модификаторы и переносимый вес
				equip_heat_mod += item.heat_resist_mod
				equip_cold_mod += item.cold_resist_mod
				equip_carry_bonus += item.carry_weight_bonus
# =============================================================================
# === ДЕБАФФЫ ===
# =============================================================================

var active_debuffs: Dictionary = {}   # debuff_id -> оставшееся время (в ходах или часах, -1 = постоянно)

func _apply_debuff(debuff_id: String, duration: int = -1) -> void:
	active_debuffs[debuff_id] = duration

func _remove_debuff(debuff_id: String) -> void:
	active_debuffs.erase(debuff_id)

func has_debuff(debuff_id: String) -> bool:
	return active_debuffs.has(debuff_id)
	# Направление персонажа (0-7 по часовой стрелке, 0 = север)
var facing: int = 0

func set_facing(new_facing: int) -> void:
	facing = new_facing % 8

func get_facing() -> int:
	return facing
#Правка по скилдате
func get_skill_value(skill_id: String) -> int:
	# Загружаем данные о навыке
	var skill_data: SkillData = load("res://resources/skills/" + skill_id + ".tres")
	if not skill_data:
		return 0

	# Берём значения двух атрибутов
	var primary_val: int = get_attribute(skill_data.primary_attribute)
	var secondary_val: int = get_attribute(skill_data.secondary_attribute)

	# Базовое значение = сумма атрибутов × множитель
	var base: int = int((primary_val + secondary_val) * skill_data.multiplier)

	# Добавляем очки, вложенные игроком (с учётом Tag бонуса)
	var spent: int = skill_points_spent.get(skill_id, 0)
	var total: int = base + spent
	
	# Бонус Tag Skills: +20% к базе и удвоение вложенных очков
	if skill_id in tag_skills:
		total = int(base * 1.2) + spent * 2   # +20% базы, каждое очко даёт +2

	# Возрастной штраф (16–25 лет)
	if age >= 16 and age <= 25:
		var penalty: int = Formulas.age_skill_penalty_percent(age)
		total = int(total * (1.0 - penalty / 100.0))

	# Ограничиваем максимальным значением
	total = min(total, skill_data.max_value)

	return total
func get_attribute(attr_id: String) -> int:
	match attr_id:
		"strength":
			return get_strength()
		"dexterity":
			return get_dexterity()
		"endurance":
			return get_endurance()
		"perception":
			return get_perception()
		"charisma":
			return get_charisma()
		"intelligence":
			return get_intelligence()
		"wisdom":
			return get_wisdom()
		"luck":
			return get_luck()
		_:
			return 0

# Возвращает массив PerkData, доступных для выбора
func get_available_perks() -> Array[PerkData]:
	var available: Array[PerkData] = []
	var all_perks = _load_all_perks()
	for perk in all_perks:
		if _has_perk(perk.perk_id):
			continue
		if _meets_requirements(perk):
			available.append(perk)
	return available

func _load_all_perks() -> Array[PerkData]:
	var perks: Array[PerkData] = []
	var dir = DirAccess.open("res://resources/perks/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".tres"):
				var res = load("res://resources/perks/" + file_name)
				if res is PerkData:
					perks.append(res)
			file_name = dir.get_next()
		dir.list_dir_end()
	return perks

func _has_perk(perk_id: String) -> bool:
	for arr in [traits, perks, mutations]:
		for p in arr:
			if p.perk_id == perk_id:
				return true
	return false

func _meets_requirements(perk: PerkData) -> bool:
	if level < perk.required_level:
		return false
	if get_strength() < perk.required_strength: return false
	if get_dexterity() < perk.required_dexterity: return false
	if get_endurance() < perk.required_endurance: return false
	if get_perception() < perk.required_perception: return false
	if get_charisma() < perk.required_charisma: return false
	if get_intelligence() < perk.required_intelligence: return false
	if get_wisdom() < perk.required_wisdom: return false
	if get_luck() < perk.required_luck: return false
	# Проверки навыков
	if perk.required_persuasion > 0 and get_skill_value("persuasion") < perk.required_persuasion: return false
	if perk.required_intimidation > 0 and get_skill_value("intimidation") < perk.required_intimidation: return false
	if perk.required_unarmed > 0 and get_skill_value("unarmed") < perk.required_unarmed: return false
	if perk.required_melee > 0 and get_skill_value("melee") < perk.required_melee: return false
	if perk.required_small_guns > 0 and get_skill_value("pistols") < perk.required_small_guns: return false
	if perk.required_big_guns > 0 and get_skill_value("heavy_weapons") < perk.required_big_guns: return false
	if perk.required_energy > 0 and get_skill_value("energy") < perk.required_energy: return false
	if perk.required_stealth > 0 and get_skill_value("stealth") < perk.required_stealth: return false
	if perk.required_lockpick > 0 and get_skill_value("lockpick") < perk.required_lockpick: return false
	if perk.required_medicine > 0 and get_skill_value("medicine") < perk.required_medicine: return false
	if perk.required_repair > 0 and get_skill_value("repair") < perk.required_repair: return false
	if perk.required_survival > 0 and get_skill_value("survival") < perk.required_survival: return false
	if perk.required_barter > 0 and get_skill_value("barter") < perk.required_barter: return false
	if perk.required_sexuality > 0 and get_skill_value("sexuality") < perk.required_sexuality: return false
	if perk.required_explosives > 0 and get_skill_value("explosives") < perk.required_explosives: return false
	if perk.required_piloting > 0 and get_skill_value("piloting") < perk.required_piloting: return false
	if perk.required_wasteland_lore > 0 and get_skill_value("wasteland_lore") < perk.required_wasteland_lore: return false
	if perk.required_leadership > 0 and get_skill_value("leadership") < perk.required_leadership: return false
	# Особое текстовое условие (пока пропускаем, можно добавить позже)
	return true
# === ОЧКИ НАВЫКОВ И СВОБОДНЫЕ ПЕРКИ ===
var unspent_perk_points: int = 0    # Сколько раз можно выбрать перк (обычно прибавляется с уровнем)
