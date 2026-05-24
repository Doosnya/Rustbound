extends ItemData

class_name ArmorData

# === СЛОТ И СЛОЙ ===
@export var body_zone: String = ""               # Основная зона: "head", "torso", "shoulders", "forearms", "hands", "thighs", "shins", "feet", "tail"
@export var clothing_layer: int = 4               # 1 = бельё, 2 = лёгкая, 3 = верхняя, 4 = броня

# === МУЛЬТИЗОННОСТЬ ===
@export var additional_zones: Array[String] = []  # Дополнительные зоны, которые занимает предмет

# === БЛОКИРОВКИ ===
@export var blocks_slots: Array[Dictionary] = []  # Слоты, которые предмет блокирует: [ { "zone": "torso", "layer": 2 }, ... ]

# === ХАРАКТЕРИСТИКИ ЗАЩИТЫ ===
@export var armor_class: int = 0                  # DT (зелёная броня)
@export var energy_resist: int = 0
@export var fire_resist: int = 0
@export var toxic_resist: int = 0
@export var radiation_resist: int = 0
@export var electric_resist: int = 0
@export var psychic_resist: int = 0

# === ВЛИЯНИЕ НА ПЕРСОНАЖА ===
@export var dexterity_penalty: int = 0
@export var stealth_penalty: int = 0
@export var movement_ap_penalty: int = 0
@export var heat_resist_mod: int = 0
@export var cold_resist_mod: int = 0
@export var carry_weight_bonus: int = 0

# === ТРЕБОВАНИЯ ===
@export var required_strength: int = 0
@export var required_endurance: int = 0
@export var required_skill_id: String = ""

# === ВСТРОЕННОЕ ОРУЖИЕ ===
@export var built_in_weapon: WeaponData = null
@export var special_attack_id: String = ""
@export var special_attack_ap_cost: int = 0
@export var special_attack_cooldown: int = 0
