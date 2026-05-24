extends StaticBody2D
class_name NpcBase
signal clicked(npc: NpcBase)
signal died

@export var npc_data: NpcData
@export var immortal: bool = false

var current_hp: int
var grid_position: Vector2i
var is_dead: bool = false
var loot_items: Array[ItemData] = []
var loot_generated: bool = false

func _ready():
	if npc_data:
		current_hp = npc_data.max_hp
		$Sprite.texture = npc_data.sprite
	else:
		current_hp = 40
		$Sprite.texture = null
	input_pickable = true
	if not input_event.is_connected(_on_input_event):
		input_event.connect(_on_input_event)
	if is_dead and npc_data and npc_data.loot_table and not loot_generated:
		_generate_loot()

func take_damage(amount: int, _type: String = "physical"):
	if immortal and current_hp <= 1:
		current_hp = 1
		return
	current_hp -= amount
	if current_hp <= 0:
		current_hp = 0
		die()

func apply_damage(amount: int, damage_type: String = "physical") -> void:
	if is_dead:
		return
	current_hp -= amount
	print("NPC получил ", amount, " урона. Осталось HP: ", current_hp)
	if current_hp <= 0:
		current_hp = 0
		die()

func die():
	if immortal:
		current_hp = 1
		return
	if is_dead:
		return
	is_dead = true
	if npc_data and npc_data.loot_table and not loot_generated:
		_generate_loot()
	died.emit()
	if npc_data and npc_data.has("generated_loot"):
		LootManager.store_npc_loot(name, npc_data["generated_loot"])
	
	queue_free()
func get_facing() -> int:
	return 0

func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		if is_dead:
			emit_signal("clicked", self)

func _generate_loot():
	if not npc_data or not npc_data.loot_table:
		return
	var generated = npc_data.loot_table.generate()
	for item in generated:
		loot_items.append(item)
	loot_generated = true

func clear_loot():
	loot_items.clear()
	loot_generated = false
