extends Resource
class_name NpcData

@export var npc_id: String = ""
@export var display_name: String = ""
@export var sprite_frames: SpriteFrames
@export var max_hp: int = 10
@export var base_armor: int = 0
@export var base_speed: int = 3
@export var faction_id: String = ""
@export var is_aggressive: bool = true
@export var loot_table: LootTableData = null
@export var dialogue_id: String = ""
@export var sprite: Texture2D   # текстура для Sprites
