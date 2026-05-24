extends Node

# Предзагружаем класс PlayerState, чтобы Godot точно знал о нём
const PlayerStateClass = preload("res://resources/scripts_main/coop_scripts/PlayerState.gd")

var player_states: Dictionary = {}   # int peer_id -> PlayerState
var my_peer_id: int = 0

func _ready():
	# Пока для тестов – создадим локального игрока сразу
	create_local_player(1)

# Создать нового игрока с заданным peer_id
func create_local_player(peer_id: int) -> PlayerStateClass:
	var state := PlayerStateClass.new()
	state.peer_id = peer_id
	player_states[peer_id] = state
	my_peer_id = peer_id
	return state

# Получить состояние для данного peer_id
func get_state(peer_id: int) -> PlayerStateClass:
	if player_states.has(peer_id):
		return player_states[peer_id]
	return null

# Получить состояние локального игрока (для UI)
func get_my_state() -> PlayerStateClass:
	if my_peer_id == 0:
		return create_local_player(1)
	return get_state(my_peer_id)
