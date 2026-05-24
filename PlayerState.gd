extends Resource
class_name PlayerState

# =============================================================================
# СЕТЕВОЙ ИДЕНТИФИКАТОР
# =============================================================================
var peer_id: int = 0   # Уникальный сетевой ID игрока (присваивается сервером)

# =============================================================================
# БАЗОВЫЕ АТРИБУТЫ (НЕ МЕНЕЕ 8)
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
# ПЕРСОНАЛЬНЫЕ ДАННЫЕ
# =============================================================================
var age: int = 25
var gender: String = "male"
var trans_status: String = ""
var orientation: String = "hetero"
var character_name: String = ""

# =============================================================================
# РАСА
# =============================================================================
var current_race: RaceData = null

# =============================================================================
# ПЕРКИ, ЧЕРТЫ, МУТАЦИИ
# =============================================================================
var traits: Array = []      # Array[PerkData]
var perks: Array = []
var mutations: Array = []

# =============================================================================
# ПРОГРЕССИЯ
# =============================================================================
var level: int = 1
var experience: int = 0
var unspent_skill_points: int = 0
var unspent_perk_points: int = 0

# Вложенные очки навыков: skill_id (String) -> очки (int)
var skill_points_spent: Dictionary = {}
var tag_skills: Array = []   # выбранные ключевые навыки

# =============================================================================
# ТЕКУЩИЕ ЗНАЧЕНИЯ (РАССЧИТЫВАЮТСЯ АВТОМАТИЧЕСКИ)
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
var radiation_level: int = 0

# =============================================================================
# ВЫЖИВАНИЕ
# =============================================================================
var hunger: int = 2500
var thirst: int = 1000
var rest: int = 1000

# =============================================================================
# ЭКИПИРОВКА
# =============================================================================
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

var equipped_weapon_main: WeaponData = null
var equipped_weapon_holster: WeaponData = null

# Инвентарь (рюкзак) – массив ItemData
var inventory: InventoryState = InventoryState.new()

# =============================================================================
# СОСТОЯНИЕ ОКРУЖЕНИЯ
# =============================================================================
var current_time_of_day: String = "day"
var current_weather_type: String = "clear"
var current_weather_rank: int = 0
var has_night_vision: bool = false

# =============================================================================
# АКТИВНЫЕ ДЕБАФФЫ
# =============================================================================
var active_debuffs: Dictionary = {}   # debuff_id -> оставшееся время

# =============================================================================
# НАПРАВЛЕНИЕ ПЕРСОНАЖА (0-7 по часовой стрелке)
# =============================================================================
var facing: int = 0

# =============================================================================
# ФУНКЦИИ РАСЧЁТА (СКОПИРОВАНЫ ИЗ PlayerData, НО БЕЗ ЗАВИСИМОСТИ ОТ СИНГЛТОНА)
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
	return int(max(1, total))
# Заглушка для расчёта штрафов точности от погоды/времени суток (пока не реализовано)
func get_environment_accuracy_penalty() -> int:
	return 0

func get_facing() -> int:
	return facing
	
func get_dexterity() -> int:
	var total: float = base_dexterity
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	elif age >= 41:
		total *= (1.0 - Formulas.age_physical_penalty_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "dexterity_bonus" in perk:
			total += perk.dexterity_bonus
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
	return int(max(1, total))

func get_charisma() -> int:
	var total: float = base_charisma
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "charisma_bonus" in perk:
			total += perk.charisma_bonus
	return int(max(1, total))

func get_intelligence() -> int:
	var total: float = base_intelligence
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "intelligence_bonus" in perk:
			total += perk.intelligence_bonus
	return int(max(1, total))

func get_wisdom() -> int:
	var total: float = base_wisdom
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "wisdom_bonus" in perk:
			total += perk.wisdom_bonus
	return int(max(1, total))

func get_luck() -> int:
	var total: float = base_luck
	if age >= 26 and age <= 40:
		total *= (1.0 + Formulas.age_attribute_bonus_percent(age) / 100.0)
	for perk in traits + perks + mutations:
		if perk != null and "luck_bonus" in perk:
			total += perk.luck_bonus
	return int(max(1, total))

func get_attribute(attr_id: String) -> int:
	match attr_id:
		"strength": return get_strength()
		"dexterity": return get_dexterity()
		"endurance": return get_endurance()
		"perception": return get_perception()
		"charisma": return get_charisma()
		"intelligence": return get_intelligence()
		"wisdom": return get_wisdom()
		"luck": return get_luck()
		_: return 0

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
	light_step = Formulas.light_step(d, 0.0)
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
	current_hp = min(current_hp, max_hp)

func get_skill_value(skill_id: String) -> int:
	var skill_data: SkillData = load("res://resources/skills/" + skill_id + ".tres")
	if not skill_data:
		return 0
	var primary_val: int = get_attribute(skill_data.primary_attribute)
	var secondary_val: int = get_attribute(skill_data.secondary_attribute)
	var base: int = int((primary_val + secondary_val) * skill_data.multiplier)
	var spent: int = skill_points_spent.get(skill_id, 0)
	var total: int = base + spent
	if skill_id in tag_skills:
		total = int(base * 1.2) + spent * 2
	if age >= 16 and age <= 25:
		var penalty: int = Formulas.age_skill_penalty_percent(age)
		total = int(total * (1.0 - penalty / 100.0))
	total = min(total, skill_data.max_value)
	return total

# логика экипировки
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

	# 1. Все занимаемые зоны должны быть свободны на целевом слое
	for zone in zones_to_occupy:
		if not equipped.has(zone):
			return false
		if equipped[zone][layer] != null:
			return false

	# 2. Проверяем, не блокирует ли новый предмет уже занятые слоты (его blocks_slots)
	if item is ArmorData or item is ClothingData:
		if "blocks_slots" in item:
			for block in item.blocks_slots:
				var blocked_zone = block.get("zone", "")
				var blocked_layer = block.get("layer", 0)
				if equipped.has(blocked_zone) and blocked_layer >= 1 and blocked_layer <= 4:
					if equipped[blocked_zone][blocked_layer] != null:
						return false

	# 3. Проверяем, не блокирует ли уже надетый предмет (особенно слой 4) новый предмет
	if layer != 4:
		for zone in zones_to_occupy:
			if equipped.has(zone):
				var armor_here = equipped[zone].get(4, null)
				if armor_here is ArmorData and "blocks_slots" in armor_here:
					for block in armor_here.blocks_slots:
						var blocked_zone_check = block.get("zone", "")
						var blocked_layer_check = block.get("layer", 0)
						if blocked_zone_check == zone and blocked_layer_check == layer:
							return false

	return true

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

func unequip_item(zone: String, layer: int) -> void:
	var item = equipped[zone][layer]
	if item == null:
		return
	
	var zones_to_clear: Array = []
	if item.has_meta("equipped_zones"):
		zones_to_clear = item.get_meta("equipped_zones")
	else:
		zones_to_clear = [zone]
	
	for z in zones_to_clear:
		if equipped.has(z) and equipped[z][layer] == item:
			equipped[z][layer] = null
	
	item.remove_meta("equipped_zones")
	recalculate_all_stats()

func get_zone_dt(zone: String) -> int:
	var total_dt: int = 0
	for layer in range(1, 5):
		var item = equipped[zone][layer]
		if item != null and (item is ArmorData or item is ClothingData):
			total_dt += item.armor_class
	return total_dt

func get_zone_resist(zone: String, damage_type: String) -> float:
	var resists: Array = []
	for layer in range(1, 5):
		var item = equipped[zone][layer]
		if item != null and (item is ArmorData or item is ClothingData):
			var resist_value: int = 0
			match damage_type:
				"energy": resist_value = item.energy_resist
				"fire": resist_value = item.fire_resist
				"toxic": resist_value = item.toxic_resist
				"radiation": resist_value = item.radiation_resist
				"electric": resist_value = item.electric_resist
				"psychic": resist_value = item.psychic_resist
			if resist_value > 0:
				resists.append(resist_value / 100.0)
	return Formulas.calculate_diminishing_resist(resists)

# Простейший метод для обработки использования расходников (заглушка)
func consume_item(consumable: ConsumableData) -> void:
	hunger = min(2500, hunger + consumable.calories)
	thirst = min(1000, thirst + consumable.hydration)
	if consumable.heal_hp > 0:
		current_hp = min(max_hp, current_hp + consumable.heal_hp)
	if consumable.radiation_dose > 0:
		add_radiation(consumable.radiation_dose)
	if consumable.radiation_heal > 0:
		heal_radiation(consumable.radiation_heal)

func add_radiation(dose_mksv: int) -> void:
	var resist: int = Formulas.radiation_resistance(get_endurance())
	var mult: float = 1.0 - (resist / 100.0)
	radiation_level += int(round(dose_mksv * mult))

func heal_radiation(amount_mksv: int) -> void:
	radiation_level = max(0, radiation_level - amount_mksv)

func get_radiation_display() -> String:
	if radiation_level < 1000:
		return str(radiation_level) + " мкЗв"
	elif radiation_level < 1000000:
		return "%.1f мЗв" % (radiation_level / 1000.0)
	else:
		return "%.2f Зв" % (radiation_level / 1000000.0)
func equip_weapon(weapon: WeaponData, slot: String) -> bool:
	if slot == "main":
		if equipped_weapon_main == null:
			equipped_weapon_main = weapon
			return true
	elif slot == "holster":
		if equipped_weapon_holster == null:
			equipped_weapon_holster = weapon
			return true
	return false
func set_tag_skills(new_tags: Array[String]) -> void:
	tag_skills = new_tags.duplicate()
var karma: int = 0   # Карма персонажа (положительная — добро, отрицательная — зло)
# Вызывается WeatherManager при смене погоды или времени суток
func update_environment(p_time_of_day: String, p_weather_type: String, p_weather_rank: int) -> void:
	current_time_of_day = p_time_of_day
	current_weather_type = p_weather_type
	current_weather_rank = p_weather_rank
	# Здесь позже будем пересчитывать штрафы к точности, скрытности и т.д.
	pass

# Вызывается TimeManager каждый игровой час для обновления показателей выживания
func process_hourly_survival(activity_level: String) -> void:
	# Пока заглушка: позднее будут расходоваться голод, жажда, усталость, накапливаться радиация и т.д.
	pass
