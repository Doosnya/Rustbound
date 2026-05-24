extends Resource
class_name SkillData

# === ОСНОВНАЯ ИНФОРМАЦИЯ ===
@export var skill_id: String = ""          # Например "persuasion"
@export var display_name: String = ""      # "Убеждение"
@export_multiline var description: String = ""

# === ФОРМУЛА РАСЧЁТА ===
# primary_attribute и secondary_attribute — это строковые ключи ("strength", "charisma" и т.д.)
@export var primary_attribute: String = ""
@export var secondary_attribute: String = ""
@export var multiplier: float = 2.0        # Множитель суммы атрибутов

# === ОГРАНИЧЕНИЯ ===
@export var max_value: int = 500           # Максимальное значение навыка (в процентах)

# === ПРОФЕССИЯ ===
@export var profession_bonus: int = 5      # Сколько очков даётся за 1 вложенное при выборе профессии
