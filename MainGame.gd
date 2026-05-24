extends Node2D

# =============================================================================
# УЗЛЫ СЦЕНЫ
# =============================================================================
var _loot_ui_open: bool = false
@onready var hex_map_layer: TileMapLayer = $HexMapLayer
@onready var camera: Camera2D = $Camera2D
@onready var hex_highlight: Sprite2D = $HexHighlight
var camera_offset: Vector2 = Vector2.ZERO
var wasd_input: Vector2 = Vector2.ZERO
const CAMERA_SPEED: float = 500.0
const CAMERA_RETURN_SPEED: float = 5.0

# =============================================================================
# ПЕРЕМЕННЫЕ ИГРОВОГО СОСТОЯНИЯ
# =============================================================================
var player_state: PlayerState
var player_node: Node2D
var enemy_node: NpcBase
var target_dummy: TargetDummy = null
var _container_states: Dictionary = {}   # id контейнера -> Array[ItemData]

var player_grid_pos: Vector2i = Vector2i(5, 5)
var enemy_grid_pos: Vector2i = Vector2i(7, 5)

var player_turn: bool = true
var in_combat: bool = false
var is_moving: bool = false

var aiming_mode: bool = false
var occupied_hexes: Array[Vector2i] = []

# Планшет
var tablet_ui: Control = null
var _test_items_added: bool = false

# Режим огня
enum FireMethod { HIP, AIMED, SOKOL }
var current_fire_method: int = FireMethod.HIP

var hud: HUD = null
var weapon_jammed: bool = false
const JAM_CLEAR_AP_COST = 2
var combat_engaged: bool = false   # Бой фактически начат (была атака)

# =============================================================================
# ИНИЦИАЛИЗАЦИЯ
# =============================================================================

func _ready():
	player_state = PlayerManager.get_my_state()
	
	# Создаём CanvasLayer для планшета
	if not has_node("TabletLayer"):
		var tablet_layer := CanvasLayer.new()
		tablet_layer.name = "TabletLayer"
		add_child(tablet_layer)
	
	_add_test_items()
	
	# Болванчик
	var dummy_scene = load("res://scenes/TargetDummy.tscn")
	target_dummy = dummy_scene.instantiate()
	add_child(target_dummy)
	target_dummy.position = hex_map_layer.map_to_local(Vector2i(10, 5))
	
	# Авто-экипировка первого оружия
	if not player_state.equipped_weapon_main:
		for item in player_state.inventory.items:
			if item is WeaponData and item.weapon_type != "melee" and item.weapon_type != "unarmed":
				player_state.equip_weapon(item, "main")
				print("Авто-экипировано оружие: ", item.display_name)
				break
	
	# Загружаем игрока
	var player_scene = load("res://scenes/Player.tscn")
	player_node = player_scene.instantiate()
	add_child(player_node)
	player_node.position = hex_map_layer.map_to_local(player_grid_pos)
	
	# Камера
	for c in get_tree().get_nodes_in_group("cameras"):
		c.enabled = false
	$Camera2D.enabled = true
	$Camera2D.player = player_node
	
	# NPC
	var npc_scene = load("res://scenes/NPC.tscn")
	enemy_node = npc_scene.instantiate()
	add_child(enemy_node)
	enemy_node.current_hp = 60
	enemy_node.grid_position = enemy_grid_pos
	enemy_node.position = hex_map_layer.map_to_local(enemy_grid_pos)
	
	# Планшет
	var tablet_scene = load("res://scenes/TabletUI.tscn")
	if tablet_scene:
		tablet_ui = tablet_scene.instantiate()
		tablet_ui.visible = false
		$TabletLayer.add_child(tablet_ui)
		print("MainGame: Планшет готов (CanvasLayer) и скрыт.")
	else:
		printerr("MainGame: Не удалось загрузить TabletUI.tscn!")
	
	start_player_turn()

# =============================================================================
# ПЛАНШЕТ
# =============================================================================
func toggle_tablet():
	if tablet_ui:
		if in_combat and player_state.action_points < 3:
			if hud: hud.add_log_message("Недостаточно ОД для открытия планшета!", Color.RED)
			return
		tablet_ui.visible = !tablet_ui.visible
		if tablet_ui.visible and in_combat:
			player_state.action_points -= 3
			if player_state.action_points <= 0:
				end_player_turn()

# =============================================================================
# ТЕСТОВЫЕ ПРЕДМЕТЫ
# =============================================================================
func _add_test_items():
	# Проверяем, есть ли уже корд в инвентаре
	if player_state.inventory.has_item_with_id("a61_kord"):
		return
	
	var weapon = load("res://resources/itemsdata/weapons/a61_kord.tres").duplicate()
	var magazine = load("res://resources/itemsdata/weaponmod/a61_40rd_mag.tres").duplicate()
	var ammo = load("res://resources/itemsdata/ammo/6.5x39_ap.tres").duplicate()
	
	_add_item_to_inventory(weapon)
	_add_item_to_inventory(magazine)
	_add_item_to_inventory(ammo, 60)
	
	print("Тестовые предметы добавлены в инвентарь")

func _add_item_to_inventory(item: ItemData, stack_size: int = 1) -> void:
	if item.instance_id == "":
		item.instance_id = str(Time.get_unix_time_from_system()) + "_" + str(randi())
	
	if item.stackable and item.max_stack_size > 1:
		for existing in player_state.inventory.items:
			if existing.item_id == item.item_id and existing.instance_id != item.instance_id:
				if existing.stack_count + stack_size <= existing.max_stack_size:
					existing.stack_count += stack_size
					return
				else:
					var can_add = existing.max_stack_size - existing.stack_count
					existing.stack_count = existing.max_stack_size
					stack_size -= can_add
					if stack_size <= 0:
						return
		item.stack_count = stack_size
	
	player_state.inventory.add_item(item)

# =============================================================================
# КАМЕРА
# =============================================================================
func _setup_camera_limits():
	var tile_size = Vector2(64, 55)
	var map_width = 15 * tile_size.x
	var map_height = 15 * tile_size.y
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(map_width)
	camera.limit_bottom = int(map_height)
	camera.zoom = Vector2(1.0, 1.0)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0

func _center_camera_on_player(delta):
	var target_pos = player_node.global_position + camera_offset
	camera.global_position = camera.global_position.lerp(target_pos, 5 * delta)

# =============================================================================
# УПРАВЛЕНИЕ ХОДАМИ
# =============================================================================
func start_player_turn():
	if in_combat and enemy_node:
		var dist = _hex_distance(player_grid_pos, enemy_node.grid_position)
		if dist > 10:
			in_combat = false
			combat_engaged = false
			if hud: hud.add_log_message("Вы вышли из боя.", Color.GREEN)
	player_turn = true
	if in_combat:
		player_state.action_points = Formulas.action_points(player_state.get_dexterity())
	else:
		player_state.action_points = 99999
	print("Ход игрока. AP: ", player_state.action_points)

func toggle_combat_mode():
	if in_combat:
		in_combat = false
		combat_engaged = false
		start_player_turn()
		if hud: hud.add_log_message("Боевой режим выключен.", Color.WHITE)
	else:
		in_combat = true
		combat_engaged = false
		start_player_turn()
		if hud: hud.add_log_message("Боевой режим включён!", Color.RED)

func end_player_turn():
	player_turn = false
	if not in_combat:
		start_player_turn()
		return

	if not combat_engaged:
		in_combat = false
		start_player_turn()
		if hud: hud.add_log_message("Бой окончен.", Color.WHITE)
		return

	enemy_turn()

func enemy_turn():
	if not enemy_node:
		start_player_turn()
		return
	
	var dist = _hex_distance(enemy_node.grid_position, player_grid_pos)
	if dist > 1:
		var neighbors = _get_hex_neighbors(enemy_node.grid_position)
		var best_pos = enemy_node.grid_position
		var best_dist = dist
		for n in neighbors:
			var d = _hex_distance(n, player_grid_pos)
			if d < best_dist:
				best_pos = n
				best_dist = d
		enemy_node.grid_position = best_pos
		enemy_node.position = hex_map_layer.map_to_local(best_pos)
		print("Враг переместился на ", best_pos)
	else:
		var dmg = randi() % 10 + 5
		combat_engaged = true
		player_state.current_hp -= dmg
		print("Враг наносит ", dmg, " урона! HP игрока: ", player_state.current_hp)
		if player_state.current_hp <= 0:
			print("Игрок погиб!")
	
	# Пауза, чтобы было видно действие врага
	await get_tree().create_timer(0.8).timeout
	start_player_turn()

func _hex_distance(a: Vector2i, b: Vector2i) -> int:
	var dq = abs(a.x - b.x)
	var dr = abs(a.y - b.y)
	var ds = abs((-a.x - a.y) - (-b.x - b.y))
	return (dq + dr + ds) / 2

func _get_hex_neighbors(axial: Vector2i) -> Array[Vector2i]:
	var dirs = [
		Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1),
		Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, 1)
	]
	var neighbors: Array[Vector2i] = []
	for d in dirs:
		neighbors.append(axial + d)
	return neighbors

# =============================================================================
# ВВОД И УПРАВЛЕНИЕ ПЕРСОНАЖЕМ
# =============================================================================
func _process(_delta):
	if _loot_ui_open:
		return
	
	var move_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_dir.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_dir.x += 1.0
	
	if move_dir.length_squared() > 0.01:
		camera_offset += move_dir.normalized() * CAMERA_SPEED * _delta
		camera_offset = camera_offset.limit_length(500.0)
	else:
		camera_offset = camera_offset.move_toward(Vector2.ZERO, CAMERA_RETURN_SPEED * _delta * 100.0)
	
	var target_pos := player_node.global_position + camera_offset
	if camera.limit_right > 0:
		camera.global_position = target_pos.clamp(
			Vector2(camera.limit_left, camera.limit_top),
			Vector2(camera.limit_right, camera.limit_bottom)
		)
	else:
		camera.global_position = target_pos
	
	var mouse_pos := camera.get_global_mouse_position()
	var hex := hex_map_layer.local_to_map(mouse_pos)
	hex_highlight.position = hex_map_layer.map_to_local(hex)
	
	if player_state.equipped_weapon_main and aiming_mode:
		var weapon = player_state.equipped_weapon_main
		var enemy_hex = enemy_node.grid_position if enemy_node else (hex_map_layer.local_to_map(target_dummy.global_position) if target_dummy else Vector2i(-999999, -999999))
		if hex == enemy_hex:
			var dist = max(1, _hex_distance(player_grid_pos, enemy_hex))
			var base_ap = weapon.ap_cost_single
			var ap_mult = 1.0
			if current_fire_method == FireMethod.AIMED:
				ap_mult = 1.2
			elif current_fire_method == FireMethod.SOKOL:
				ap_mult = weapon.sokol_ap_cost_mult
			var ap = int(base_ap * ap_mult)
			if hud: hud.show_ap_preview(ap)
		else:
			if hud: hud.hide_ap_preview()
	else:
		if hud: hud.hide_ap_preview()

func set_fire_method(method: int) -> void:
	current_fire_method = method
	if hud:
		hud.update_fire_method_display(method)

func cancel_aiming():
	aiming_mode = false
	Input.set_custom_mouse_cursor(null)

func _unhandled_input(event: InputEvent) -> void:
	if is_moving or not player_turn:
		return
	
	if event.is_action_pressed("reload"):
		reload_weapon()
		return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var world_pos: Vector2 = camera.get_global_mouse_position()
		var hex: Vector2i = hex_map_layer.local_to_map(world_pos)
		
		if aiming_mode:
			var target = _get_attack_target(hex)
			if target:
				var weapon = player_state.equipped_weapon_main
				if weapon:
					_fire_burst(weapon, target)
			cancel_aiming()
			return
		
		if enemy_node and hex == enemy_node.grid_position:
			_move_next_to_target()
		else:
			_move_player_along_path(hex)

# =============================================================================
# УНИВЕРСАЛЬНАЯ ЦЕЛЬ
# =============================================================================
func _get_attack_target(hex: Vector2i) -> Node:
	if target_dummy and hex == hex_map_layer.local_to_map(target_dummy.global_position):
		return target_dummy
	if enemy_node and hex == enemy_node.grid_position:
		return enemy_node
	return null

# =============================================================================
# ПЕРЕМЕЩЕНИЕ
# =============================================================================

func _is_hex_occupied(hex: Vector2i) -> bool:
	if enemy_node and enemy_node.grid_position == hex:
		return true
	if target_dummy and hex_map_layer.local_to_map(target_dummy.global_position) == hex:
		return true
	return false

func _move_player_along_path(target: Vector2i):
	is_moving = true
	var current = player_grid_pos
	if in_combat and player_state.action_points <= 0:
		end_player_turn()
		return
	while current != target:
		var neighbors = _get_hex_neighbors(current)
		var best = current
		var best_dist = 9999
		for n in neighbors:
			if _is_hex_occupied(n) and n != target:
				continue
			var d = _hex_distance(n, target)
			if d < best_dist:
				best_dist = d
				best = n
		if best == current:
			break
		current = best
		player_grid_pos = current
		var target_pos = hex_map_layer.map_to_local(current)
		if player_node is Player:
			player_node.move_to_hex(current)
			await player_node.reached_target
		if in_combat:
			player_state.action_points -= 1
			if player_state.action_points <= 0:
				end_player_turn()
				is_moving = false
				return

	is_moving = false

func on_player_reached_hex():
	if player_node is Player:
		player_grid_pos = hex_map_layer.local_to_map(player_node.global_position)
		is_moving = false
		if in_combat:
			player_state.action_points -= 1
			if player_state.action_points <= 0:
				end_player_turn()

func _move_next_to_target():
	var neighbors = _get_hex_neighbors(enemy_node.grid_position)
	var best = player_grid_pos
	var best_dist = 9999
	for n in neighbors:
		if n == player_grid_pos:
			continue
		var d = _hex_distance(player_grid_pos, n)
		if d < best_dist:
			best_dist = d
			best = n
	if best != player_grid_pos:
		_move_player_along_path(best)

# =============================================================================
# СТРЕЛЬБА
# =============================================================================
func _can_fire(weapon: WeaponData) -> bool:
	var mag = weapon.current_magazine
	if not mag or mag.ammo_stack.is_empty():
		return false
	if weapon.force_duplex:
		return mag.ammo_stack.size() >= 2
	return true

func _pop_ammo(weapon: WeaponData) -> AmmoData:
	var mag = weapon.current_magazine
	if not mag or mag.ammo_stack.is_empty():
		return null
	var ammo_id = mag.ammo_stack.pop_back()
	var ammo = load("res://resources/itemsdata/ammo/" + ammo_id + ".tres")
	if ammo is AmmoData:
		return ammo
	return null

func _fire_burst(weapon: WeaponData, target: Node) -> void:
	print("=== _fire_burst START, AP before:", player_state.action_points)
	var mag = weapon.current_magazine
	var total_damage = 0

	var accuracy_bonus = 0
	var ap_cost_mult = 1.0
	if current_fire_method == FireMethod.AIMED:
		accuracy_bonus = 15
		ap_cost_mult = 1.2
	elif current_fire_method == FireMethod.SOKOL:
		if weapon.sokol_accuracy_bonus <= 0:
			if hud: hud.add_log_message("Модуль Сокол не установлен!", Color.RED)
			return
		accuracy_bonus = weapon.sokol_accuracy_bonus
		ap_cost_mult = weapon.sokol_ap_cost_mult

	var base_ap = weapon.ap_cost_single
	var final_ap = int(base_ap * ap_cost_mult)
	if in_combat and player_state.action_points < final_ap:
		if hud: hud.add_log_message("Недостаточно ОД для атаки!", Color.RED)
		return

	if hud: hud.add_log_message("[b]Огонь из %s![/b]" % weapon.display_name, Color.WHITE)

	if not in_combat:
		in_combat = true
		start_player_turn()
	combat_engaged = true

	var rounds_to_fire = 1
	if weapon.fire_modes.has("auto"):
		rounds_to_fire = 5
	elif weapon.fire_modes.has("burst"):
		rounds_to_fire = 3

	for i in range(rounds_to_fire):
		var shots_this_cycle = 2 if weapon.force_duplex else 1
		if mag.ammo_stack.size() < shots_this_cycle:
			if hud: hud.add_log_message("Недостаточно патронов.", Color.RED)
			break

		var cycle_damage = 0
		var cycle_info = "  Очередь %d: " % (i+1) if weapon.force_duplex else "  Выстрел %d: " % (i+1)

		for s in range(shots_this_cycle):
			if mag.ammo_stack.is_empty():
				break
			var ammo = _pop_ammo(weapon)
			if ammo == null:
				continue

			var dist = _hex_shooting_distance(player_grid_pos, target.grid_position if target is NpcBase else hex_map_layer.local_to_map(target.global_position))

			var result = CombatManager.perform_ranged_attack(
				player_state, weapon, ammo, target, "torso", dist,
				accuracy_bonus, current_fire_method
			)

			var damage = 0
			var crit_str = ""
			if result.hit:
				damage = result.damage
				cycle_damage += damage
				total_damage += damage
				# Наносим урон цели
				if target.has_method("apply_damage"):
					target.apply_damage(damage, weapon.damage_type)
				if result.crit:
					crit_str = " (Крит)"

			var res_str = "[color=green]Поп.[/color]" if result.hit else "[color=red]Пром.[/color]"
			cycle_info += "%s %s (%d) " % [ammo.item_id.right(6), res_str, damage]

			var final_chance = result.get("final_chance", 0.0)
			var final_roll = result.get("roll", 0.0)
			var detail = "    %s | Шанс: %.1f%% | Бросок: %.1f | %s | Урон: %d%s" % [
				ammo.item_id.right(6), final_chance, final_roll, res_str, damage, crit_str
			]
			if hud: hud.add_log_message(detail, Color.WHITE)

		if hud: hud.add_log_message(cycle_info + " | Урон: %d" % cycle_damage, Color.WHITE)

		if mag.ammo_stack.is_empty():
			if hud: hud.add_log_message("Магазин пуст.", Color.RED)
			break

	if total_damage > 0:
		if hud: hud.add_log_message("Всего урона: %d" % total_damage, Color.YELLOW)

	print("=== _fire_burst END, AP before spend:", player_state.action_points, " final_ap:", final_ap)
	if in_combat:
		player_state.action_points -= final_ap
		print("=== _fire_burst END, AP after spend:", player_state.action_points)
		if player_state.action_points <= 0:
			end_player_turn()

func _hex_shooting_distance(start: Vector2i, end: Vector2i) -> int:
	var distance = 0
	var current = start
	var dx = end.x - start.x
	var dy = end.y - start.y
	var steps = max(abs(dx), abs(dy))
	if steps == 0:
		return 1
	for i in range(steps + 1):
		var t = float(i) / steps
		var ix = start.x + round(dx * t)
		var iy = start.y + round(dy * t)
		var hex = Vector2i(int(ix), int(iy))
		if hex != current:
			distance += 1
			current = hex
	return distance

# =============================================================================
# ПЕРЕЗАРЯДКА
# =============================================================================
func reload_weapon():
	var weapon = player_state.equipped_weapon_main
	if not weapon:
		return
	
	if player_state.action_points < 2:
		print("Недостаточно ОД для перезарядки!")
		return
	
	var new_mag: MagazineData = null
	for item in player_state.backpack:
		if item is MagazineData and item.item_id in weapon.compatible_magazines:
			new_mag = item
			break
	
	if not new_mag:
		print("Нет подходящего магазина в рюкзаке!")
		return
	
	var old_mag = weapon.current_magazine
	player_state.backpack.erase(new_mag)
	weapon.current_magazine = new_mag
	if old_mag:
		player_state.backpack.append(old_mag)
	
	player_state.action_points -= 2
	
	if hud:
		hud.add_log_message("[b]Перезарядка![/b] Вставлен магазин с %d патронами." % new_mag.ammo_stack.size(), Color.GREEN)

# =============================================================================
# ПРОЧЕЕ
# =============================================================================
func toggle_grid():
	if hex_map_layer:
		hex_map_layer.visible = !hex_map_layer.visible

func swap_weapons():
	weapon_jammed = false
	var temp = player_state.equipped_weapon_main
	player_state.equipped_weapon_main = player_state.equipped_weapon_holster
	player_state.equipped_weapon_holster = temp

func zoom_in():
	camera.zoom += Vector2(0.1, 0.1)

func zoom_out():
	camera.zoom -= Vector2(0.1, 0.1)
	if camera.zoom.x < 0.5:
		camera.zoom = Vector2(0.5, 0.5)

func activate_aiming():
	if player_state.equipped_weapon_main:
		aiming_mode = true
		Input.set_custom_mouse_cursor(preload("res://resources/textures/crosshair.png"))
	else:
		print("Нет оружия в основном слоте!")

# =============================================================================
# ЛУТ
# =============================================================================
# Показывает окно лута для трупа или контейнера
func _on_loot_container(source_id: String, is_container: bool = false):
	var loot: Array[ItemData] = []
	
	# 1. Пытаемся достать сохранённое состояние
	if _container_states.has(source_id):
		loot = _container_states[source_id]
	else:
		# 2. Если нет сохранённого — генерируем или забираем у трупа
		if is_container:
			loot = LootManager.generate_container_loot(5)
		else:
			loot = LootManager.get_npc_loot(source_id)
		# 3. Сразу сохраняем, чтобы в будущем работать с этим состоянием
		_container_states[source_id] = loot
	
	# 4. Создаём окно лута
	var loot_ui_scene = load("res://scenes/LootUI.tscn")
	var ui = loot_ui_scene.instantiate()
	ui.player_state = player_state
	ui.setup(loot, source_id)
	ui.main_game = self
	$LootLayer.add_child(ui)
	
	# 5. Подключаем сигнал сохранения состояния
	ui.container_state_changed.connect(_on_container_state_changed)

func _on_container_state_changed(container_id: String, new_items: Array[ItemData]):
	_container_states[container_id] = new_items.duplicate()
	print("[Container] Состояние сохранено для ", container_id, ", предметов: ", new_items.size())

func show_hud():
	_loot_ui_open = false
	if hud:
		hud.visible = true

func _on_dead_npc_clicked(npc: NpcBase) -> void:
	print(">>> КЛИК ПО ТРУПУ: ", npc.name)
	_on_loot_container(npc.name, false)
