extends CharacterBody2D
class_name Player

signal reached_target

const SPEED: float = 300.0

var target_hex: Vector2i = Vector2i.ZERO
var is_moving: bool = false
var hex_grid: TileMapLayer

func _ready():
	collision_layer = 1
	collision_mask = 2
	var main = get_tree().current_scene
	if main:
		hex_grid = main.get_node_or_null("HexMapLayer")

func move_to_hex(hex: Vector2i):
	target_hex = hex
	is_moving = true

func _physics_process(_delta):
	if not is_moving:
		return

	var target_pos = hex_grid.map_to_local(target_hex) if hex_grid else Vector2.ZERO
	var direction = global_position.direction_to(target_pos)
	velocity = direction * SPEED

	move_and_slide()

	if global_position.distance_to(target_pos) < 4.0:
		global_position = target_pos
		velocity = Vector2.ZERO
		is_moving = false
		reached_target.emit()
