extends Node

# Словари пулов: ключ диапазона -> ItemPoolData
var weapon_pools: Dictionary = {}
var armor_pools: Dictionary = {}
var consumable_pools: Dictionary = {}
var junk_pools: Dictionary = {}
var mod_pools: Dictionary = {}
var magazine_pools: Dictionary = {}

func _ready():
	_load_pools()

func _load_pools():
	weapon_pools["1_3"] = load("res://pools/WeaponPool_Rank_1_3.tres")
	weapon_pools["4_6"] = load("res://pools/WeaponPool_Rank_4_6.tres")
	weapon_pools["7_9"] = load("res://pools/WeaponPool_Rank_7_9.tres")
	weapon_pools["10"] = load("res://pools/WeaponPool_Rank_10.tres")
	
	armor_pools["1_3"] = load("res://pools/ArmorPool_Rank_1_3.tres")
	armor_pools["4_6"] = load("res://pools/ArmorPool_Rank_4_6.tres")
	armor_pools["7_9"] = load("res://pools/ArmorPool_Rank_7_9.tres")
	armor_pools["10"] = load("res://pools/ArmorPool_Rank_10.tres")
	
	consumable_pools["1_3"] = load("res://pools/ConsumablePool_Rank_1_3.tres")
	consumable_pools["4_6"] = load("res://pools/ConsumablePool_Rank_4_6.tres")
	consumable_pools["7_9"] = load("res://pools/ConsumablePool_Rank_7_9.tres")
	consumable_pools["10"] = load("res://pools/ConsumablePool_Rank_10.tres")
	
	junk_pools["1_3"] = load("res://pools/JunkPool_Rank_1_3.tres")
	junk_pools["4_6"] = load("res://pools/JunkPool_Rank_4_6.tres")
	junk_pools["7_9"] = load("res://pools/JunkPool_Rank_7_9.tres")
	junk_pools["10"] = load("res://pools/JunkPool_Rank_10.tres")
	
	magazine_pools["1_3"] = load("res://pools/MagazinePool_Rank_1_3.tres")
	magazine_pools["4_6"] = load("res://pools/MagazinePool_Rank_4_6.tres")
	magazine_pools["7_9"] = load("res://pools/MagazinePool_Rank_7_9.tres")
	magazine_pools["10"] = load("res://pools/MagazinePool_Rank_10.tres")
	
	mod_pools["1_3"] = load("res://pools/ModPool_Rank_1_3.tres")
	mod_pools["4_6"] = load("res://pools/ModPool_Rank_4_6.tres")
	mod_pools["7_9"] = load("res://pools/ModPool_Rank_7_9.tres")
	mod_pools["10"] = load("res://pools/ModPool_Rank_10.tres")

func _get_pool_key(region_level: int) -> String:
	if region_level <= 3:
		return "1_3"
	elif region_level <= 6:
		return "4_6"
	elif region_level <= 9:
		return "7_9"
	else:
		return "10"

# Основной метод генерации NPC
func generate_npc(region_level: int, faction_tag: String = "") -> Dictionary:
	# Загружаем конфиг фракции
	var config: NpcStatsConfig = null
	if faction_tag != "":
		var config_path = "res://resources/npc_data/" + faction_tag + "_config.tres"
		config = load(config_path)
	
	# Если конфиг не найден, используем default
	if not config:
		if faction_tag != "":
			print("[NpcGenerator] Конфиг для фракции '" + faction_tag + "' не найден. Использую default_config.tres")
		config = load("res://resources/npc_data/default_config.tres")
	
	# Уровень
	var level = config.base_level + (region_level - 1) * config.level_per_rank
	
	# Атрибуты – кидаем кубики в диапазонах
	var attrs = {
		"strength": randi_range(config.strength_min, config.strength_max),
		"dexterity": randi_range(config.dexterity_min, config.dexterity_max),
		"endurance": randi_range(config.endurance_min, config.endurance_max),
		"perception": randi_range(config.perception_min, config.perception_max),
		"charisma": randi_range(config.charisma_min, config.charisma_max),
		"intelligence": randi_range(config.intelligence_min, config.intelligence_max),
		"wisdom": randi_range(config.wisdom_min, config.wisdom_max),
		"luck": randi_range(config.luck_min, config.luck_max)
	}
	# Применяем бонусы за ранг
	attrs["strength"] += (region_level - 1) * config.bonus_strength_per_rank
	attrs["dexterity"] += (region_level - 1) * config.bonus_dexterity_per_rank
	attrs["endurance"] += (region_level - 1) * config.bonus_endurance_per_rank
	attrs["perception"] += (region_level - 1) * config.bonus_perception_per_rank
	attrs["charisma"] += (region_level - 1) * config.bonus_charisma_per_rank
	attrs["intelligence"] += (region_level - 1) * config.bonus_intelligence_per_rank
	attrs["wisdom"] += (region_level - 1) * config.bonus_wisdom_per_rank
	attrs["luck"] += (region_level - 1) * config.bonus_luck_per_rank
	# Кап
	for key in attrs:
		attrs[key] = clampi(attrs[key], 8, 50)
	
	# Навыки – кидаем кубики в диапазонах
	var skills = {
		"explosives": randi_range(config.skill_explosives_min, config.skill_explosives_max),
		"heavy_weapons": randi_range(config.skill_heavy_weapons_min, config.skill_heavy_weapons_max),
		"marksman": randi_range(config.skill_marksman_min, config.skill_marksman_max),
		"melee": randi_range(config.skill_melee_min, config.skill_melee_max),
		"pistols": randi_range(config.skill_pistols_min, config.skill_pistols_max),
		"rifles": randi_range(config.skill_rifles_min, config.skill_rifles_max),
		"shotguns": randi_range(config.skill_shotguns_min, config.skill_shotguns_max),
		"smg": randi_range(config.skill_smg_min, config.skill_smg_max),
		"throwing": randi_range(config.skill_throwing_min, config.skill_throwing_max),
		"unarmed": randi_range(config.skill_unarmed_min, config.skill_unarmed_max)
	}
	# Бонус за ранг
	for key in skills:
		skills[key] += (region_level - 1) * config.bonus_skill_per_rank
	
	# Перки
	var perks = []
	var max_perks = int(region_level / 2) + 1
	for i in range(max_perks):
		if randf() < config.perk_chance and not config.available_perks.is_empty():
			perks.append(config.available_perks[randi() % config.available_perks.size()])
	
	# Особенности
	var traits = []
	if randf() < config.trait_chance and not config.available_traits.is_empty():
		traits.append(config.available_traits[randi() % config.available_traits.size()])
	
	# Экипировка
	var pool_key = _get_pool_key(region_level)
	
	var weapon = null
	if weapon_pools.has(pool_key) and weapon_pools[pool_key] != null:
		weapon = weapon_pools[pool_key].get_weighted_item(faction_tag, config.priority_gear_ids, config.priority_gear_multiplier)
	else:
		print("[NpcGenerator] Оружейный пул для ключа " + pool_key + " не найден!")
	
	var armor = []
	if armor_pools.has(pool_key) and armor_pools[pool_key] != null:
		for i in range(randi() % 2 + 1):
			var a = armor_pools[pool_key].get_weighted_item(faction_tag, config.priority_gear_ids, config.priority_gear_multiplier)
			if a:
				armor.append(a)
	else:
		print("[NpcGenerator] Броневой пул для ключа " + pool_key + " не найден!")
	
	var consumables = []
	if consumable_pools.has(pool_key) and consumable_pools[pool_key] != null:
		var c = consumable_pools[pool_key].get_weighted_item(faction_tag, config.priority_gear_ids, config.priority_gear_multiplier)
		if c:
			consumables.append(c)
	else:
		print("[NpcGenerator] Расходниковый пул для ключа " + pool_key + " не найден!")
	
	var junk = []
	if junk_pools.has(pool_key) and junk_pools[pool_key] != null:
		var j = junk_pools[pool_key].get_weighted_item(faction_tag, config.priority_gear_ids, config.priority_gear_multiplier)
		if j:
			junk.append(j)
	else:
		print("[NpcGenerator] Хламовый пул для ключа " + pool_key + " не найден!")
	
	return {
		"level": level,
		"attributes": attrs,
		"skills": skills,
		"perks": perks,
		"traits": traits,
		"weapon": weapon,
		"armor": armor,
		"consumables": consumables,
		"junk": junk
	}
