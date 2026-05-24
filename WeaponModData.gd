extends ItemData
class_name WeaponModData

@export var slot: String = ""                   # sight, muzzle, body, underbarrel
@export var compatible_weapons: Array[String] = [] # ID оружий, к которым подходит

# === МОДИФИКАТОРЫ ===
@export var accuracy_mod: int = 0               # Бонус к точности (%)
@export var damage_mod_percent: int = 0         # Бонус к урону (%)
@export var crit_chance_mod: int = 0
@export var spread_mod: int = 0                 # Уменьшение разброса (отрицательное = лучше)
@export var ap_cost_mod: int = 0                # Изменение ОД на выстрел
@export var stealth_mod: int = 0                # Влияние на скрытность (%)
@export var durability_decay_mod: float = 1.0   # Множитель износа
# === РЕЖИМ "СОКОЛ" ===
@export var sokol_accuracy_mod: int = 0         # +% к точности от обвеса
@export var sokol_ap_cost_mod: int = 0          # Снижение ОД выстрела в "Соколе" (ед.)
