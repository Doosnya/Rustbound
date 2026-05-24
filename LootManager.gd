extends Node

# Ссылка на генератор
var _npc_generator: Node = null

# Хранилище лута: ключ — уникальный ID контейнера, значение — массив ItemData
var _container_loot: Dictionary = {}

func _ready():
	_npc_generator = get_node_or_null("/root/NpcGenerator")

# ------------------------------------------------------------
# ГЕНЕРАЦИЯ ЛУТА ДЛЯ КОНТЕЙНЕРА (ЯЩИК, СЕЙФ)
# ------------------------------------------------------------
func generate_container_loot(region_level: int, faction_tag: String = "") -> Array[ItemData]:
	if not _npc_generator:
		print("[LootManager] NpcGenerator не найден!")
		return []
	
	var loot: Array[ItemData] = []
	
	# Случайное количество предметов (от 1 до 4)
	var item_count = randi() % 4 + 1
	
	for i in range(item_count):
		# Случайно выбираем тип предмета
		var pool_key = _npc_generator._get_pool_key(region_level)
		var item = null
		
		var roll = randf()
		if roll < 0.4 and _npc_generator.weapon_pools.has(pool_key):
			item = _npc_generator.weapon_pools[pool_key].get_weighted_item(faction_tag)
		elif roll < 0.7 and _npc_generator.armor_pools.has(pool_key):
			item = _npc_generator.armor_pools[pool_key].get_weighted_item(faction_tag)
		elif roll < 0.9 and _npc_generator.consumable_pools.has(pool_key):
			item = _npc_generator.consumable_pools[pool_key].get_weighted_item(faction_tag)
		elif _npc_generator.junk_pools.has(pool_key):
			item = _npc_generator.junk_pools[pool_key].get_weighted_item(faction_tag)
		
		if item:
			loot.append(item)
	
	return loot

# ------------------------------------------------------------
# СОХРАНЕНИЕ ЛУТА С УБИТОГО НПС
# ------------------------------------------------------------
func store_npc_loot(npc_id: String, npc_data: Dictionary):
	var loot: Array[ItemData] = []
	
	# Сохраняем оружие
	if npc_data.has("weapon") and npc_data.weapon:
		loot.append(npc_data.weapon)
	
	# Сохраняем броню
	if npc_data.has("armor"):
		for armor in npc_data.armor:
			loot.append(armor)
	
	# Сохраняем расходники
	if npc_data.has("consumables"):
		for cons in npc_data.consumables:
			loot.append(cons)
	
	# Сохраняем хлам
	if npc_data.has("junk"):
		for j in npc_data.junk:
			loot.append(j)
	
	_container_loot[npc_id] = loot
	print("[LootManager] Сохранён лут для NPC: ", npc_id, ". Предметов: ", loot.size())

# ------------------------------------------------------------
# ПОЛУЧЕНИЕ ЛУТА ПРИ ОБЫСКЕ ТРУПА
# ------------------------------------------------------------
func get_npc_loot(npc_id: String) -> Array[ItemData]:
	if _container_loot.has(npc_id):
		var loot = _container_loot[npc_id]
		_container_loot.erase(npc_id)  # Удаляем, чтобы нельзя было забрать дважды
		return loot
	return []
