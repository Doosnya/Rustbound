extends ItemData
class_name AmmoData

# === ТИП ПАТРОНОВ ===
@export var caliber: String = ""                # "7.62x39", "9x19", "12gauge", "fusion_cell"
@export var ammo_type: String = ""              # pistol, rifle, shotgun, energy, explosive

# === ХАРАКТЕРИСТИКИ ===
@export var damage_multiplier: float = 1.0      # Множитель урона (для особых патронов)
@export var armor_penetration_bonus: int = 0    # Доп. пробитие брони (%)
@export var is_explosive: bool = false          # Взрывные
@export var is_incendiary: bool = false         # Зажигательные
@export var is_tracer: bool = false             # Трассирующие (бонус к точности)
@export var accuracy_bonus: int = 0             # Бонус к точности (%)

# === ЭЛЕМЕНТАЛЬНЫЙ УРОН ===
@export var elemental_damage_type: String = ""  # radiation, electric, toxic, fire, cold
@export var elemental_damage_value: int = 0     # Доп. урон этого типа

# === НАДЁЖНОСТЬ ===
@export var jam_chance_modifier: int = 0        # Модификатор шанса клина (%)
@export var durability_damage_modifier: float = 1.0 # Множитель износа оружия
@export var is_factory: bool = true             # Заводские патроны (меньше шанс клина)
@export var radiation_from_inventory: int = 0   # Радиация при ношении в инвентаре (мкР/час)
@export var requires_special_container: bool = false # Требует спец. контейнер для безопасного ношения

# === ПЕРЕЗАРЯДКА ===
@export var is_reloading: bool = true           # Можно ли использовать для перезарядки магазинов
