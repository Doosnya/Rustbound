extends ItemData
class_name TradeResourceData

# === РЕГИОН ===
@export var origin_region: String = ""          # Где производится
@export var regional_price_modifier: float = 1.0 # Базовый множитель цены

# === КРАФТ ===
@export var is_base_resource: bool = true       # Является ли базовым ресурсом
@export var can_be_scrapped: bool = false       # Можно ли разобрать
@export var scrap_materials: Dictionary = {}    # Если разбирается, то на что

# === НАЦЕНКА ЗА РАССТОЯНИЕ ===
# Формула: цена = базовая_цена * (1 + расстояние_км * множитель_наценки / 100)
# где множитель наценки может меняться в зависимости от товара
@export var distance_price_multiplier: float = 0.02 # 2% за каждые 100 км (настраивается)
