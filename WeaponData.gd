extends ItemData
class_name WeaponData

# === ТИП ОРУЖИЯ ===
@export var weapon_type: String = ""            # pistols, smg, rifles, shotguns, marksman, heavy_weapons, explosives, energy, throwing, melee, unarmed
@export var two_handed: bool = false

# === БАЗОВЫЕ ХАРАКТЕРИСТИКИ (СООТВЕТСТВУЮТ 3 РАНГУ) ===
@export var damage_min: int = 1
@export var damage_max: int = 1
@export var damage_type: String = "physical"    # physical, energy, fire, explosive, toxic, radiation, electric
@export var armor_penetration: int = 0
@export var crit_multiplier: float = 2.0
@export var base_accuracy: int = 0              # Базовый бонус к попаданию (%)
@export var base_crit_chance: int = 0           # Базовый шанс крита (%)

# === РЕЖИМЫ СТРЕЛЬБЫ ===
@export var fire_modes: Array[String] = []      # "semi", "burst", "auto", "safe"
@export var burst_rounds: int = 3                # Выстрелов в очереди (для burst)
@export var auto_rounds: int = 5
@export var ap_cost_single: int = 1
@export var ap_cost_burst: int = 2
@export var ap_cost_auto: int = 3

# === ТРЕБОВАНИЯ К ПЕРСОНАЖУ ===
@export var required_skill_id: String = ""      # Ключ навыка (pistols, rifles...)
@export var required_skill_value: int = 0       # Мин. значение навыка
@export var required_strength: int = 0          # Мин. сила для безопасной стрельбы
@export var recoil_damage_if_weak: String = ""  # ID дебаффа при недостатке силы (например, "wrist_sprain")
@export var min_rank_to_fire: int = 1           # Минимальный ранг, при котором оружие стреляет

# === БОЕПРИПАСЫ ===
@export var compatible_ammo_types: Array[String] = [] # ID патронов (например, ["7.62x39_fmj", "7.62x39_ap"])
@export var magazine_size: int = 30             # Размер штатного магазина (если встроенный)
@export var reload_ap_cost: int = 2             # ОД на перезарядку (смена магазина)

# === СОВМЕСТИМЫЕ МАГАЗИНЫ И МОДУЛИ ===
@export var compatible_magazines: Array[String] = [] # ID совместимых магазинов
@export var compatible_sights: Array[String] = []    # ID прицелов
@export var compatible_muzzles: Array[String] = []   # ID дульных устройств
@export var compatible_bodies: Array[String] = []    # ID корпусов/цевья
@export var compatible_underbarrels: Array[String] = [] # ID подствольников

# === ДОПОЛНИТЕЛЬНЫЕ ПАРАМЕТРЫ ===
@export var energy_per_shot: int = 0           # Расход энергии за выстрел (для рельсотронов)
@export var force_duplex: bool = false         # Всегда стреляет дуплексом (Корд)
@export var current_magazine: MagazineData = null   # магазин, вставленный в данное оружие (если есть)
@export var installed_mods: Array[WeaponModData] = []   # установленные обвесы (по instance_id)
# === ХАРАКТЕРИСТИКИ ПО РАНГАМ (МАССИВ ИЗ 5 ЭЛЕМЕНТОВ) ===
@export var rank_stats: Array[WeaponRankData] = []   # Индекс = ранг (0,1,2,3,4)
@export var current_rank: int = 0
# === ПРОЧНОСТЬ ===
@export var max_durability: int = 100            # Максимальная прочность (у 3 ранга)
@export var durability_loss_per_shot: float = 1.0 # Расход прочности за выстрел (базовый)
# === РЕЖИМ "СОКОЛ" ===
@export var sokol_accuracy_bonus: int = 0       # +% к шансу попадания в режиме "Сокол"
@export var sokol_ap_cost_mult: float = 1.0     # Множитель стоимости ОД выстрела в "Соколе"
