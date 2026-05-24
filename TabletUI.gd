extends Control
var _equip_lock: bool = false
var tooltip_popup: Control = null
# =============================================================================
# ССЫЛКИ НА УЗЛЫ
# =============================================================================
@onready var player_data: PlayerState = PlayerManager.get_my_state()
@onready var inventory_grid: InventoryGrid = $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/InventoryGrid
@onready var equip_slots: Dictionary = {
	"head": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/HeadSlot,
	"torso": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/TorsoSlot,
	"tail": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/TailSlot,
	"left_shoulder": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/LeftShoulderSlot,
	"left_forearm": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/LeftForearmSlot,
	"left_hand": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/LeftHandSlot,
	"right_shoulder": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/RightShoulderSlot,
	"right_forearm": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/RightForearmSlot,
	"right_hand": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/RightHandSlot,
	"left_thigh": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/LeftThighSlot,
	"left_shin": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/LeftShinSlot,
	"left_foot": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/LeftFootSlot,
	"right_thigh": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/RightThighSlot,
	"right_shin": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/RightShinSlot,
	"right_foot": $ScreenMask/Screen/ModeContainers/InventoryPanel/RucksackPanel/EquipSlots/RightFootSlot
}
@onready var mode_containers: Dictionary = {
	"backpack": $ScreenMask/Screen/ModeContainers/InventoryPanel,
	"health": $ScreenMask/Screen/ModeContainers/HealthPanel,
	"quests": $ScreenMask/Screen/ModeContainers/QuestPanel,
	"map": $ScreenMask/Screen/ModeContainers/MapPanel,
	"stats": $ScreenMask/Screen/ModeContainers/StatsPanel
}
@onready var info_panel: Control = $ScreenMask/Screen/InfoPanel
@onready var info_text: RichTextLabel = $ScreenMask/Screen/InfoPanel/ScrollContainer/InfoText
@onready var player_model_display: TextureRect = $ScreenMask/Screen/PlayerModelDisplay
@onready var mode_buttons: HBoxContainer = $ScreenMask/Screen/ModeButtons
@onready var layer_buttons: Array[Button] = [
	$ScreenMask/Screen/ModeContainers/InventoryPanel/LayerButtons/Layer1,
	$ScreenMask/Screen/ModeContainers/InventoryPanel/LayerButtons/Layer2,
	$ScreenMask/Screen/ModeContainers/InventoryPanel/LayerButtons/Layer3,
	$ScreenMask/Screen/ModeContainers/InventoryPanel/LayerButtons/Layer4
]
@onready var hp_box: HBoxContainer = $ScreenMask/Screen/ModeContainers/HealthPanel/HPBox
@onready var rad_box: HBoxContainer = $ScreenMask/Screen/ModeContainers/HealthPanel/RadiationBox
@onready var toxin_box: HBoxContainer = $ScreenMask/Screen/ModeContainers/HealthPanel/ToxinBox
@onready var hunger_box: HBoxContainer = $ScreenMask/Screen/ModeContainers/HealthPanel/HungerBox
@onready var thirst_box: HBoxContainer = $ScreenMask/Screen/ModeContainers/HealthPanel/ThirstBox
@onready var rest_box: HBoxContainer = $ScreenMask/Screen/ModeContainers/HealthPanel/RestBox
@onready var status_list: VBoxContainer = $ScreenMask/Screen/ModeContainers/HealthPanel/StatusPanel/StatusEffectsList
@onready var skills_list: VBoxContainer = $ScreenMask/Screen/ModeContainers/StatsPanel/SkillsList
@onready var traits_list: VBoxContainer = $ScreenMask/Screen/ModeContainers/StatsPanel/TraitsList
@onready var perks_list: VBoxContainer = $ScreenMask/Screen/ModeContainers/StatsPanel/PerksList
@onready var remaining_points_label: Label = $ScreenMask/Screen/ModeContainers/StatsPanel/RemainingPointsLabel
@onready var confirm_button: Button = $ScreenMask/Screen/ModeContainers/StatsPanel/ConfirmButton
@onready var select_perk_btn: Button = $ScreenMask/Screen/ModeContainers/StatsPanel/SelectPerkBtn
@onready var name_label: Label = $ScreenMask/Screen/ModeContainers/StatsPanel/PlayerInfoHeader/NameLabel
@onready var level_label: Label = $ScreenMask/Screen/ModeContainers/StatsPanel/PlayerInfoHeader/LevelLabel
@onready var exp_label: Label = $ScreenMask/Screen/ModeContainers/StatsPanel/PlayerInfoHeader/ExperienceLabel
@onready var weapon_slot_main: Panel = $ScreenMask/Screen/ModeContainers/InventoryPanel/WeaponSlots/WeaponSlotMain
@onready var weapon_slot_holster: Panel = $ScreenMask/Screen/ModeContainers/InventoryPanel/WeaponSlots/WeaponSlotHolster
@onready var available_perks_panel: Control = $ScreenMask/Screen/ModeContainers/StatsPanel/AvailablePerksPanel
@onready var perks_grid: GridContainer = $ScreenMask/Screen/ModeContainers/StatsPanel/AvailablePerksPanel/PerksGrid

func _prepare_context_menu() -> void:
	var menu = $ContextMenu
	if menu.id_pressed.is_connected(_on_context_menu_action):
		menu.id_pressed.disconnect(_on_context_menu_action)
	if menu.id_pressed.is_connected(_on_equipped_menu_action):
		menu.id_pressed.disconnect(_on_equipped_menu_action)
	if menu.id_pressed.is_connected(_on_armor_menu_action):
		menu.id_pressed.disconnect(_on_armor_menu_action)

# =============================================================================
# СОСТОЯНИЕ
# =============================================================================
var current_mode: String = "backpack"
var current_layer: int = 4
var selected_item: ItemData = null
var pending_skill_points: int = 0
var skill_point_changes: Dictionary = {}

# =============================================================================
# ИНИЦИАЛИЗАЦИЯ
# =============================================================================
func _ready() -> void:
	if not player_data:
		printerr("TabletUI: PlayerState не найден!")
		return
# ТЕСТОВАЯ ЗАБИВКА ДЛЯ ОТЛАДКИ
	if player_data:
		player_data.unspent_skill_points = 15
		player_data.skill_points_spent["pistols"] = 50
		player_data.skill_points_spent["melee"] = 20
		player_data.karma = 150
		var sample_trait = load("res://resources/traits/juggernaut.tres")
		if sample_trait:
			player_data.traits.append(sample_trait)
	var sample_perk = load("res://resources/perks/toughness.tres")
	if sample_perk:
		player_data.perks.append(sample_perk)
	_update_stats_panel()

	# Подключаем кнопки режимов
	for btn in mode_buttons.get_children():
		if btn is Button:
			var mode = btn.name.replace("Btn", "").to_lower()
			btn.pressed.connect(_switch_mode.bind(mode))

	# Слои одежды
	for i in range(4):
		layer_buttons[i].pressed.connect(_on_layer_pressed.bind(i + 1))

	# Клики по слотам экипировки (только для брони/одежды)
	for zone_key in equip_slots.keys():
		var slot = equip_slots[zone_key]
		slot.gui_input.connect(_on_slot_click.bind(zone_key))

	# Клики по оружейным слотам (только правый клик для меню)
	weapon_slot_main.gui_input.connect(_on_equipped_weapon_click.bind("main"))
	weapon_slot_holster.gui_input.connect(_on_equipped_weapon_click.bind("holster"))

	# Сигналы от инвентаря
	if inventory_grid:
		inventory_grid.item_left_clicked.connect(_on_inventory_item_clicked)
		inventory_grid.item_right_clicked.connect(_on_inventory_item_right_clicked)

	# Кнопка подтверждения прокачки
	confirm_button.pressed.connect(_on_confirm_stats)
	confirm_button.visible = false

	# Кнопка выбора перка
	select_perk_btn.pressed.connect(_on_select_perk_pressed)

	# Таймер обновления здоровья/статусов
	var health_timer = Timer.new()
	health_timer.wait_time = 1.0
	health_timer.timeout.connect(_update_health_and_status)
	add_child(health_timer)
	health_timer.start()

	# Обновление рюкзака
	_refresh_backpack()

	# -----------------------------------------------------------------
	# Подключение кастомного тултипа (следит за мышью) – ТОЛЬКО ОДИН РАЗ
	# -----------------------------------------------------------------
	var tooltip_scene = load("res://scenes/TooltipPopup.tscn")
	var tooltip = tooltip_scene.instantiate()
	add_child(tooltip)
	tooltip_popup = tooltip   # Сохраняем, чтобы использовать в других функциях
	if inventory_grid:
		inventory_grid.set_tooltip_popup(tooltip)
	else:
		printerr("TabletUI: inventory_grid не найден, тултип не подключён!")
	# -----------------------------------------------------------------

	_highlight_layer_button(current_layer)
	_switch_mode("backpack")
	_update_equip_slots(current_layer)
	_update_weapon_slots()
	_update_player_model()
	_update_stats_panel()

	# Кнопка закрытия
	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.flat = true
	close_btn.add_theme_font_size_override("font_size", 24)
	close_btn.add_theme_color_override("font_color", Color.RED)
	close_btn.size = Vector2(40, 40)
	close_btn.position = Vector2(get_viewport_rect().size.x - 50, 10)
	close_btn.pressed.connect(func(): visible = false)
	add_child(close_btn)
	print("Планшет готов.")

# =============================================================================
# ПЕРЕКЛЮЧЕНИЕ РЕЖИМОВ
# =============================================================================
func _switch_mode(mode: String) -> void:
	current_mode = mode
	for key in mode_containers:
		mode_containers[key].visible = (key == mode)

	if player_model_display:
		player_model_display.visible = mode in ["backpack", "health", "stats"]

	if info_panel:
		if mode == "map":
			info_panel.hide()
		else:
			info_panel.show()

	if mode == "stats":
		_update_stats_panel()
	if mode == "backpack":
		_update_weapon_slots()

# =============================================================================
# СЛОИ ЭКИПИРОВКИ
# =============================================================================
func _on_layer_pressed(layer: int) -> void:
	current_layer = layer
	_update_equip_slots(layer)
	_highlight_layer_button(layer)

func _update_equip_slots(layer: int) -> void:
	if not player_data:
		return
	for zone in equip_slots.keys():
		var item = player_data.equipped[zone].get(layer, null)
		var slot = equip_slots[zone]
		_update_slot_visual(slot, item)

func _update_slot_visual(slot: Control, item: ItemData) -> void:
	# Удаляем старые иконки и отключаем сигналы
	for child in slot.get_children():
		child.queue_free()
	if slot.has_signal("mouse_entered") and slot.is_connected("mouse_entered", _on_slot_mouse_entered):
		slot.mouse_entered.disconnect(_on_slot_mouse_entered)
		slot.mouse_exited.disconnect(_on_slot_mouse_exited)

	if item:
		# Рисуем иконку предмета (как и раньше)
		var tex = TextureRect.new()
		tex.texture = item.icon if item.icon else null
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.size = slot.size
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(tex)

		# ⚡ ВОТ ЭТО ГЛАВНОЕ: подключаем тултип к этому слоту
		slot.mouse_entered.connect(_on_slot_mouse_entered.bind(item))
		slot.mouse_exited.connect(_on_slot_mouse_exited)
	else:
		# Если слот пустой – просто пустой прямоугольник
		var frame = ColorRect.new()
		frame.color = Color(0.5, 0.5, 0.5, 0.3)
		frame.size = slot.size
		slot.add_child(frame)

# =============================================================================
# ИНВЕНТАРЬ (ТЕТРИС)
# =============================================================================
func _refresh_backpack() -> void:
	if not inventory_grid or not player_data:
		return
	
	# Очищаем сетку
	inventory_grid.occupied_cells.clear()
	for child in inventory_grid.item_container.get_children():
		child.queue_free()
	
	# Заполняем из InventoryState
	for item in player_data.inventory.items:
		if item == null:
			continue
		if item.inventory_width <= 0 or item.inventory_height <= 0:
			print("ОШИБКА: предмет ", item.display_name, " имеет нулевой размер")
			continue
		
		var placed = false
		for y in range(inventory_grid.grid_rows - item.inventory_height + 1):
			for x in range(inventory_grid.grid_columns - item.inventory_width + 1):
				if inventory_grid.add_item_at(item, Vector2i(x, y)):
					placed = true
					break
			if placed:
				break
		if not placed:
			print("ПРЕДУПРЕЖДЕНИЕ: не нашлось места для ", item.display_name)

# =============================================================================
# ОБРАБОТЧИКИ КЛИКОВ И КОНТЕКСТНОЕ МЕНЮ
# =============================================================================
func _on_inventory_item_clicked(item: ItemData, _grid_index: int) -> void:
	print("КЛИК ПО ПРЕДМЕТУ В ИНВЕНТАРЕ: ", item.display_name)
	selected_item = item
	_show_info(item)

func _on_inventory_item_right_clicked(item: ItemData, _grid_index: int):
	var menu = $ContextMenu
	menu.clear()
	menu.add_item("Осмотреть")
	if item is WeaponData:
	# Экипированное оружие можно снять
		if player_data.equipped_weapon_main and player_data.equipped_weapon_main.instance_id == item.instance_id:
			menu.add_item("Снять (основной слот)")
		elif player_data.equipped_weapon_holster and player_data.equipped_weapon_holster.instance_id == item.instance_id:
			menu.add_item("Снять (кобура)")
		else:
			menu.add_item("Экипировать в основной слот")
			menu.add_item("Экипировать в кобуру")
	# Работа с магазином – работает для любого оружия (в руках или в рюкзаке)
		if item.current_magazine:
			menu.add_item("Вынуть магазин")
		else:
			menu.add_item("Вставить магазин")
	elif item is ArmorData or item is ClothingData:
		menu.add_item("Надеть")
	elif item is ConsumableData:
		menu.add_item("Использовать")
	elif item is MagazineData:
		menu.add_item("Зарядить")
		menu.add_item("Разрядить")
		menu.add_item("Вставить в оружие")
	menu.add_item("Выбросить")

	menu.position = get_viewport().get_mouse_position()
	_prepare_context_menu()
	menu.id_pressed.connect(_on_context_menu_action)
	menu.popup()
	menu.set_meta("current_item", item)

# =============================================================================
# ЗАРЯДКА / РАЗРЯДКА МАГАЗИНА
# =============================================================================
func _show_magazine_charge_dialog(mag: MagazineData, is_charge: bool):
	var dialog = Window.new()
	dialog.title = "Зарядить магазин" if is_charge else "Разрядить магазин"
	dialog.size = Vector2(300, 150)
	add_child(dialog)
	
	var vbox = VBoxContainer.new()
	dialog.add_child(vbox)
	
	var max_amount = mag.capacity - mag.ammo_stack.size() if is_charge else mag.ammo_stack.size()
	var label = Label.new()
	label.text = "Макс: %d патронов" % max_amount
	vbox.add_child(label)
	
	var spin = SpinBox.new()
	spin.min_value = 0
	spin.max_value = max_amount
	spin.value = max_amount
	vbox.add_child(spin)
	
	var btn_ok = Button.new()
	btn_ok.text = "ОК"
	btn_ok.pressed.connect(_on_magazine_charge_confirm.bind(dialog, mag, spin, is_charge))
	vbox.add_child(btn_ok)
	
	dialog.show()

func _on_magazine_charge_confirm(dialog: Window, mag: MagazineData, spin: SpinBox, is_charge: bool):
	var amount = int(spin.value)
	dialog.queue_free()
	if amount <= 0:
		return
	
	if is_charge:   # Заряжаем
		# Собираем ВСЕ патроны из рюкзака, которые подходят к этому магазину
		var compatible_ammo: Array[ItemData] = []
		for item in player_data.inventory.items:
			if item is AmmoData and item.item_id in mag.compatible_ammo_ids:
				compatible_ammo.append(item)
		
		if compatible_ammo.is_empty():
			_show_info_text("Нет подходящих патронов в рюкзаке!")
			return
		
		var remaining_to_charge = amount
		for ammo in compatible_ammo:
			if remaining_to_charge <= 0:
				break
			var can_take = min(ammo.stack_count, remaining_to_charge, mag.capacity - mag.ammo_stack.size())
			if can_take > 0:
				ammo.stack_count -= can_take
				remaining_to_charge -= can_take
				for _i in range(can_take):
					mag.ammo_stack.append(ammo.item_id)
				if ammo.stack_count <= 0:
					player_data.inventory.items.erase(ammo)
		
		if remaining_to_charge > 0:
			_show_info_text("Не хватило патронов для полной зарядки. Заряжено %d." % (amount - remaining_to_charge))
		else:
			_show_info_text("Заряжено %d патронов." % amount)
	else:   # Разряжаем
		var to_remove = min(amount, mag.ammo_stack.size())
		if to_remove <= 0:
			_show_info_text("Магазин пуст!")
			return
		
		# Собираем все вынимаемые патроны в словарь id -> количество
		var removed: Dictionary = {}
		for _i in range(to_remove):
			var ammo_id = mag.ammo_stack.pop_back()
			removed[ammo_id] = removed.get(ammo_id, 0) + 1
		
		# Теперь раскладываем патроны обратно в рюкзак (создаём новые стаки, если не влезли)
		for ammo_id in removed.keys():
			var count = removed[ammo_id]
			# Сначала пытаемся добавить в существующий неполный стак
			for item in player_data.inventory.items:
				if item is AmmoData and item.item_id == ammo_id and item.stack_count < item.max_stack_size:
					var space = item.max_stack_size - item.stack_count
					var to_add = min(count, space)
					item.stack_count += to_add
					count -= to_add
					if count == 0:
						break
			# Если осталось, создаём новый стак
			while count > 0:
				var new_ammo = load("res://resources/itemsdata/ammo/" + ammo_id + ".tres").duplicate()
				new_ammo.instance_id = ""   # чтобы был уникальный ID
				new_ammo.stack_count = min(count, new_ammo.max_stack_size)
				count -= new_ammo.stack_count
				player_data.inventory.items.append(new_ammo)
		
		_show_info_text("Разряжено %d патронов." % to_remove)
	
	_refresh_backpack()
	_update_weapon_slots()

func _on_context_menu_action(id: int):
	var menu = $ContextMenu
	var item = menu.get_meta("current_item") as ItemData
	var action = menu.get_item_text(id)

	match action:
		"Осмотреть":
			_show_info(item)

		"Экипировать в основной слот":
			if item is WeaponData:
				var weapon = item as WeaponData
				if player_data.equip_weapon(weapon, "main"):
					_remove_item_from_backpack(item)
					_update_weapon_slots()
					_show_info_text("Оружие экипировано в основной слот.")
				else:
					_show_info_text("Основной слот уже занят.")

		"Экипировать в кобуру":
			if item is WeaponData:
				var weapon = item as WeaponData
				if player_data.equip_weapon(weapon, "holster"):
					_remove_item_from_backpack(item)
					_update_weapon_slots()
					_show_info_text("Оружие экипировано в кобуру.")
				else:
					_show_info_text("Кобура уже занята.")

		"Снять (основной слот)":
			if item is WeaponData and player_data.equipped_weapon_main == item:
				player_data.equipped_weapon_main = null
				player_data.inventory.items.append(item)
				_refresh_backpack()
				_update_weapon_slots()
				_show_info_text("Оружие снято с основного слота.")

		"Снять (кобура)":
			if item is WeaponData and player_data.equipped_weapon_holster == item:
				player_data.equipped_weapon_holster = null
				player_data.inventory.items.append(item)
				_refresh_backpack()
				_update_weapon_slots()
				_show_info_text("Оружие снято с кобуры.")

		"Надеть":
			if item is ArmorData or item is ClothingData:
				var primary_zone = item.body_zone
				if player_data.can_equip(item, primary_zone):
					if player_data.equip_item(item, primary_zone):
						_remove_item_from_backpack(item)
						_update_equip_slots(current_layer)
						_show_info_text("Предмет надет.")
					else:
						_show_info_text("Ошибка при надевании.")
				else:
					_show_info_text("Невозможно надеть. Возможно, заняты блокируемые слоты (слой 2 или 3). Снимите мешающую одежду.")
			else:
				_show_info_text("Этот предмет нельзя надеть.")

		"Использовать":
			_show_info_text("Используем " + item.display_name)

		"Выбросить":
			_show_info_text("Выбросили " + item.display_name)

		"Зарядить":
			if item is MagazineData:
				_show_magazine_charge_dialog(item, true)
		"Разрядить":
			if item is MagazineData:
				_show_magazine_charge_dialog(item, false)
		"Вставить магазин":
			if item is WeaponData:
				_attach_magazine_to_weapon(item)
		"Вынуть магазин":
			if item is WeaponData:
				_detach_magazine_from_weapon(item)
		"Вставить в оружие":   # остаётся только для магазинов (из ПКМ магазина)
			if item is MagazineData:
				_insert_magazine_into_hands(item)

	menu.set_meta("current_item", null)

func _remove_item_from_backpack(item: ItemData):
	player_data.inventory.remove_item_by_instance_id(item.instance_id)
	_refresh_backpack()

# =============================================================================
# СЛОТЫ БРОНИ (КЛИК-КЛИК)
# =============================================================================
func _on_slot_click(event: InputEvent, zone_key: String) -> void:
	if not event is InputEventMouseButton:
		return

	# --- ЛЕВЫЙ КЛИК – надевание выбранного предмета ---
	if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not selected_item:
			return
		if not _can_equip_to_zone(selected_item, zone_key):
			_show_info_text("Невозможно надеть этот предмет в эту зону.")
			return
		if player_data.equip_item(selected_item, zone_key):
			var idx = player_data.inventory.items.find(selected_item)
			if idx != -1:
				player_data.inventory.items.remove_at(idx)
			selected_item = null
			_refresh_backpack()
			_update_equip_slots(current_layer)
			_show_info_text("Экипировано.")
		else:
			_show_info_text("Ошибка экипировки.")
		return

	# --- ПРАВЫЙ КЛИК – меню для надетой вещи ---
	if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		var found_layer = -1
		var item = null
		for layer in range(1, 5):
			var candidate = player_data.equipped[zone_key][layer]
			if candidate != null:
				item = candidate
				found_layer = layer
				break

		if not item:
			return

		var menu = $ContextMenu
		menu.clear()
		menu.add_item("Осмотреть")
		menu.add_item("Снять")
		menu.position = get_viewport().get_mouse_position()
		_prepare_context_menu()
		menu.id_pressed.connect(_on_armor_menu_action)
		menu.popup()
		menu.set_meta("current_item", item)
		menu.set_meta("current_zone", zone_key)
		menu.set_meta("current_layer", found_layer)

func _on_armor_menu_action(id: int):
	var menu = $ContextMenu
	var item = menu.get_meta("current_item")
	var zone = menu.get_meta("current_zone")
	var layer = menu.get_meta("current_layer")
	var action = menu.get_item_text(id)

	match action:
		"Осмотреть":
			_show_info(item)
		"Снять":
			player_data.unequip_item(zone, layer)
			player_data.inventory.items.append(item)
			_refresh_backpack()
			_update_equip_slots(current_layer)
			_show_info_text("Предмет снят.")

func _can_equip_to_zone(item: ItemData, zone_key: String) -> bool:
	if not item is ArmorData and not item is ClothingData:
		return false
	var layer = item.clothing_layer
	if not player_data.equipped.has(zone_key):
		return false
	if player_data.equipped[zone_key][layer] != null:
		return false
	return player_data.can_equip(item, zone_key)

# =============================================================================
# СЛОТЫ ОРУЖИЯ (МЕНЮ ПО ПКМ)
# =============================================================================
func _on_equipped_weapon_click(event: InputEvent, slot: String) -> void:
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_RIGHT or not event.pressed:
		return

	var weapon: WeaponData
	if slot == "main":
		weapon = player_data.equipped_weapon_main
	elif slot == "holster":
		weapon = player_data.equipped_weapon_holster
	else:
		return

	if not weapon:
		return

	var menu = $ContextMenu
	menu.clear()
	menu.add_item("Осмотреть")
	# Добавляем работу с магазином
	if weapon.current_magazine:
		menu.add_item("Вынуть магазин")
	else:
		menu.add_item("Вставить магазин")
	menu.add_item("Снять")
	menu.position = get_viewport().get_mouse_position()
	_prepare_context_menu()
	menu.id_pressed.connect(_on_equipped_menu_action)
	menu.popup()
	menu.set_meta("current_item", weapon)
	menu.set_meta("current_slot", slot)

	if not menu.id_pressed.is_connected(_on_equipped_menu_action):
		menu.id_pressed.connect(_on_equipped_menu_action)

func _on_equipped_menu_action(id: int):
	var menu = $ContextMenu
	var item = menu.get_meta("current_item")
	var slot = menu.get_meta("current_slot")
	var action = menu.get_item_text(id)

	match action:
		"Осмотреть":
			_show_info(item)
		"Снять":
			if slot == "main":
				player_data.equipped_weapon_main = null
				player_data.inventory.items.append(item)
			elif slot == "holster":
				player_data.equipped_weapon_holster = null
				player_data.inventory.items.append(item)
			_refresh_backpack()
			_update_weapon_slots()
			_show_info_text("Предмет снят.")
		"Вынуть магазин":
			if slot == "main":
				_detach_magazine_from_weapon(player_data.equipped_weapon_main)
			elif slot == "holster":
				_detach_magazine_from_weapon(player_data.equipped_weapon_holster)
			_update_weapon_slots()
		"Вставить магазин":
			if slot == "main":
				_attach_magazine_to_weapon(player_data.equipped_weapon_main)
			elif slot == "holster":
				_attach_magazine_to_weapon(player_data.equipped_weapon_holster)
			_update_weapon_slots()
func _update_weapon_slots() -> void:
	if not player_data:
		return
	_apply_slot_style(weapon_slot_main, player_data.equipped_weapon_main)
	_apply_slot_style(weapon_slot_holster, player_data.equipped_weapon_holster)

func _apply_slot_style(slot: Control, item: ItemData) -> void:
	for child in slot.get_children():
		child.queue_free()
	if slot.has_signal("mouse_entered") and slot.is_connected("mouse_entered", _on_slot_mouse_entered):
		slot.mouse_entered.disconnect(_on_slot_mouse_entered)
		slot.mouse_exited.disconnect(_on_slot_mouse_exited)

	if not item:
		return

	var tex_rect = TextureRect.new()
	tex_rect.texture = item.icon
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.size = slot.size
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(tex_rect)
	
	# ... тут у тебя может быть label с названием оружия и рамка ...
	
	# ⚡ Подключаем тултип
	slot.mouse_entered.connect(_on_slot_mouse_entered.bind(item))
	slot.mouse_exited.connect(_on_slot_mouse_exited)

# =============================================================================
# ИНФОПАНЕЛЬ
# =============================================================================
func _show_info(item: ItemData) -> void:
	if not info_text:
		return
	var txt = "[b]" + item.display_name + "[/b]\n"
	txt += item.description + "\n\n"
	txt += "Вес: " + str(item.weight) + " кг\n"
	txt += "Ценность: " + str(item.base_value) + " гуртов\n"

	if item is WeaponData:
		var w = item as WeaponData
		txt += "Урон: " + str(w.damage_min) + " – " + str(w.damage_max) + "\n"
		txt += "Тип урона: " + w.damage_type + "\n"
		txt += "Бронепробитие: " + str(w.armor_penetration) + "%\n"
		txt += "Точность: " + str(w.base_accuracy) + "%\n"
		txt += "Крит. шанс: " + str(w.base_crit_chance) + "%\n"
		txt += "Режимы огня: " + ", ".join(w.fire_modes) + "\n"
		txt += "ОД на одиночный: " + str(w.ap_cost_single) + "\n"
		if w.ap_cost_auto > 0:
			txt += "ОД на авто: " + str(w.ap_cost_auto) + "\n"
		txt += "Требуемый навык: " + w.required_skill_id + " (" + str(w.required_skill_value) + ")\n"
		txt += "Требуемая сила: " + str(w.required_strength) + "\n"
		txt += "Размер магазина: " + str(w.magazine_size) + "\n"
	elif item is ArmorData:
		var a = item as ArmorData
		txt += "Слот: " + a.body_zone + " (слой " + str(a.clothing_layer) + ")\n"
		txt += "Класс брони (DT): " + str(a.armor_class) + "\n"
		txt += "Резисты:\n"
		txt += "  Энергия: " + str(a.energy_resist) + "%\n"
		txt += "  Огонь: " + str(a.fire_resist) + "%\n"
		txt += "  Токсины: " + str(a.toxic_resist) + "%\n"
		txt += "  Радиация: " + str(a.radiation_resist) + "%\n"
		txt += "  Электричество: " + str(a.electric_resist) + "%\n"
		txt += "  Псионика: " + str(a.psychic_resist) + "%\n"
		if a.dexterity_penalty != 0:
			txt += "Штраф к ловкости: " + str(a.dexterity_penalty) + "\n"
		if a.stealth_penalty != 0:
			txt += "Штраф к скрытности: " + str(a.stealth_penalty) + "%\n"
		if a.required_strength > 0:
			txt += "Требуемая сила: " + str(a.required_strength) + "\n"
		if a.required_endurance > 0:
			txt += "Требуемая выносливость: " + str(a.required_endurance) + "\n"
	elif item is ClothingData:
		var c = item as ClothingData
		txt += "Слот: " + c.body_zone + " (слой " + str(c.clothing_layer) + ")\n"
		if c.armor_class > 0:
			txt += "Броня (DT): " + str(c.armor_class) + "\n"
		if c.stealth_penalty != 0:
			txt += "Штраф к скрытности: " + str(c.stealth_penalty) + "%\n"
	elif item is ConsumableData:
		var c = item as ConsumableData
		if c.calories > 0:
			txt += "Сытость: +" + str(c.calories) + "\n"
		if c.hydration > 0:
			txt += "Жажда: +" + str(c.hydration) + "\n"
		if c.heal_hp > 0:
			txt += "Лечение: +" + str(c.heal_hp) + " HP\n"
		if c.radiation_dose > 0:
			txt += "Радиация: +" + str(c.radiation_dose) + " мкЗв\n"
		if c.radiation_heal > 0:
			txt += "Выводит радиацию: -" + str(c.radiation_heal) + " мкЗв\n"

	info_text.text = txt
	info_panel.show()

func _show_info_text(text: String) -> void:
	if info_text:
		info_text.text = text
		info_panel.show()

# =============================================================================
# ЗДОРОВЬЕ И СТАТУСЫ
# =============================================================================
func _update_health_and_status() -> void:
	if not player_data:
		return
	hp_box.get_node("CurrentHP").text = str(player_data.current_hp)
	hp_box.get_node("MaxHP").text = str(player_data.max_hp)

	var rad = player_data.radiation_level
	rad_box.get_node("RadValue").text = str(rad) + " мкЗв"
	var sickness = ""
	if rad > 1000000: sickness = "Лучевая болезнь III степени"
	elif rad > 500000: sickness = "Лучевая болезнь II степени"
	elif rad > 100000: sickness = "Лучевая болезнь I степени"
	rad_box.get_node("RadSicknessLabel").text = sickness

	var toxin_level = player_data.active_debuffs.get("toxin_level", 0)
	toxin_box.get_node("ToxinValue").text = str(toxin_level) + " ед."

	hunger_box.get_node("CurrentHunger").text = str(max(0, player_data.hunger))
	hunger_box.get_node("MaxHunger").text = str(2500)

	thirst_box.get_node("CurrentThirst").text = str(max(0, player_data.thirst))
	thirst_box.get_node("MaxThirst").text = str(1000)

	rest_box.get_node("CurrentRest").text = str(max(0, player_data.rest))
	rest_box.get_node("MaxRest").text = str(1000)

	_update_status_effects()

func _update_status_effects() -> void:
	for child in status_list.get_children():
		child.queue_free()
	if not player_data:
		return
	for debuff_id in player_data.active_debuffs:
		var row = HBoxContainer.new()
		var icon = TextureRect.new()
		icon.texture = null
		icon.size = Vector2(24, 24)
		row.add_child(icon)

		var label = Label.new()
		label.text = debuff_id
		row.add_child(label)

		status_list.add_child(row)

# =============================================================================
# СТАТС-ПАНЕЛЬ И ПРОКАЧКА
# =============================================================================
func _update_stats_panel():
	if not player_data:
		return

	# --- ОСНОВНАЯ ИНФОРМАЦИЯ ---
	var char_name = player_data.character_name
	name_label.text = "Имя: " + (char_name if char_name != "" else "Неизвестный")
	level_label.text = "Уровень: " + str(player_data.level)
	exp_label.text = "Опыт: " + str(player_data.experience) + " / " + str(Formulas.xp_for_level(player_data.level + 1))
	
	# --- SPECIAL ---
	# Найдём или создадим контейнер для атрибутов (если его нет, добавим)
	var special_box = $ScreenMask/Screen/ModeContainers/StatsPanel/SpecialBox
	if not special_box:
		special_box = VBoxContainer.new()
		special_box.name = "SpecialBox"
		$ScreenMask/Screen/ModeContainers/StatsPanel.add_child(special_box)
		$ScreenMask/Screen/ModeContainers/StatsPanel.move_child(special_box, 0)  # в начало
	else:
		for child in special_box.get_children():
			child.queue_free()
	
	var specials = {
		"Сила": player_data.get_strength(),
		"Ловкость": player_data.get_dexterity(),
		"Выносливость": player_data.get_endurance(),
		"Восприятие": player_data.get_perception(),
		"Харизма": player_data.get_charisma(),
		"Интеллект": player_data.get_intelligence(),
		"Мудрость": player_data.get_wisdom(),
		"Удача": player_data.get_luck()
	}
	for stat_name in specials:
		var label = Label.new()
		label.text = stat_name + ": " + str(specials[stat_name])
		special_box.add_child(label)
	
	# --- КАРМА ---
	var karma_label = $ScreenMask/Screen/ModeContainers/StatsPanel/KarmaLabel
	if not karma_label:
		karma_label = Label.new()
		karma_label.name = "KarmaLabel"
		$ScreenMask/Screen/ModeContainers/StatsPanel.add_child(karma_label)
	karma_label.text = "Карма: " + str(player_data.karma)
	
	# --- ОЧКИ НАВЫКОВ ---
	remaining_points_label.text = "Очков навыков: " + str(player_data.unspent_skill_points)
	
	# --- СПИСОК НАВЫКОВ С ПРОКАЧКОЙ ---
	for child in skills_list.get_children():
		child.queue_free()
	for skill_id in player_data.skill_points_spent:   # только те, куда уже вложены очки
		var skill_data = load("res://resources/skills/" + skill_id + ".tres")
		if not skill_data:
			continue
		var row = HBoxContainer.new()
		var name_lbl = Label.new()
		name_lbl.text = skill_data.display_name
		row.add_child(name_lbl)
		var val_lbl = Label.new()
		val_lbl.text = str(player_data.get_skill_value(skill_id))
		row.add_child(val_lbl)
		if player_data.unspent_skill_points > 0:
			var add_btn = Button.new()
			add_btn.text = "+"
			add_btn.pressed.connect(_on_skill_increase.bind(skill_id, val_lbl))
			row.add_child(add_btn)
		skills_list.add_child(row)
	
	# --- ЧЕРТЫ ---
	for child in traits_list.get_children():
		child.queue_free()
	for t in player_data.traits:
		var lbl = Label.new()
		lbl.text = t.display_name
		traits_list.add_child(lbl)
	
	# --- ПЕРКИ ---
	for child in perks_list.get_children():
		child.queue_free()
	for p in player_data.perks + player_data.mutations:
		var lbl = Label.new()
		lbl.text = p.display_name
		perks_list.add_child(lbl)
	
	# Кнопку подтверждения пока скрываем, т.к. прокачка мгновенная
	confirm_button.visible = false

# Обработчик нажатия "+" – теперь сразу тратит очки и обновляет навык
func _on_skill_increase(skill_id: String, value_label: Label):
	if not player_data or player_data.unspent_skill_points <= 0:
		return
	
	# Тратим одно очко
	player_data.unspent_skill_points -= 1
	# Увеличиваем вложенные очки
	var current_spent = player_data.skill_points_spent.get(skill_id, 0)
	player_data.skill_points_spent[skill_id] = current_spent + 1
	
	# Сразу пересчитываем итоговое значение навыка и обновляем метку
	var new_val = player_data.get_skill_value(skill_id)
	value_label.text = str(new_val)
	
	# Обновляем счётчик очков в заголовке
	remaining_points_label.text = "Очков навыков: " + str(player_data.unspent_skill_points)
	
	# Обновляем весь список, чтобы скрыть кнопки "+" у навыков, если очки кончились
	_update_stats_panel()

func _on_confirm_stats() -> void:
	for skill_id in skill_point_changes:
		var added = skill_point_changes[skill_id]
		player_data.skill_points_spent[skill_id] = player_data.skill_points_spent.get(skill_id, 0) + added
	skill_point_changes.clear()
	pending_skill_points = 0
	_update_stats_panel()
	confirm_button.visible = false

# =============================================================================
# ВЫБОР ПЕРКОВ
# =============================================================================
func _on_select_perk_pressed() -> void:
	var available = _get_available_perks()
	for child in perks_grid.get_children():
		child.queue_free()
	for perk in available:
		var btn = Button.new()
		btn.text = perk.display_name
		btn.tooltip_text = perk.description
		btn.pressed.connect(_on_perk_chosen.bind(perk))
		perks_grid.add_child(btn)
	available_perks_panel.visible = true

func _on_perk_chosen(perk: PerkData) -> void:
	player_data.perks.append(perk)
	available_perks_panel.visible = false
	_update_stats_panel()
	player_data.recalculate_all_stats()

func _get_available_perks() -> Array:
	# Временно возвращаем пустой массив, чтобы не падало
	return []

# =============================================================================
# МОДЕЛЬ ИГРОКА
# =============================================================================
func _update_player_model() -> void:
	if not player_data or not player_model_display:
		return
	var race = player_data.current_race
	if race and race.race_id != "":
		var texture = load("res://sprites/races/" + race.race_id + ".png")
		if texture:
			player_model_display.texture = texture
		else:
			player_model_display.texture = null

func _highlight_layer_button(active_layer: int) -> void:
	for i in range(4):
		var btn = layer_buttons[i]
		btn.self_modulate = Color(1, 1, 1, 1)
	if active_layer >= 1 and active_layer <= 4:
		layer_buttons[active_layer - 1].self_modulate = Color(0.3, 0.9, 0.3)
# Вставляет первый совместимый магазин из рюкзака в оружие
func _insert_magazine_from_backpack(mag: MagazineData):
	var target_weapon: WeaponData = null
	var target_slot: String = ""
	
	if player_data.equipped_weapon_main and player_data.equipped_weapon_main.item_id in mag.compatible_weapons:
		target_weapon = player_data.equipped_weapon_main
		target_slot = "main"
	elif player_data.equipped_weapon_holster and player_data.equipped_weapon_holster.item_id in mag.compatible_weapons:
		target_weapon = player_data.equipped_weapon_holster
		target_slot = "holster"
	
	if target_weapon == null:
		_show_info_text("Нет подходящего оружия в руках!")
		return
	
	if target_weapon.current_magazine != null:
		_show_info_text("В оружии уже есть магазин! Сначала выньте его.")
		return
	
	player_data.inventory.items.erase(mag)
	target_weapon.current_magazine = mag
	_refresh_backpack()
	_update_weapon_slots()
	_show_info_text("Магазин вставлен в " + target_weapon.display_name)

func _insert_magazine(weapon: WeaponData, slot: String):
	var found_mag: MagazineData = null
	for item in player_data.inventory.items:
		if item is MagazineData and item.item_id in weapon.compatible_magazines:
			found_mag = item
			break
	if not found_mag:
		_show_info_text("Нет подходящего магазина в рюкзаке!")
		return
	player_data.inventory.items.erase(found_mag)
	weapon.current_magazine = found_mag
	_refresh_backpack()
	_update_weapon_slots()
	_show_info_text("Магазин %s вставлен в %s" % [found_mag.display_name, weapon.display_name])

func _eject_magazine(slot: String):
	var weapon = player_data.equipped_weapon_main if slot == "main" else player_data.equipped_weapon_holster
	if not weapon or not weapon.current_magazine:
		_show_info_text("В оружии нет магазина!")
		return
	var mag = weapon.current_magazine
	weapon.current_magazine = null
	player_data.inventory.items.append(mag)
	_refresh_backpack()
	_update_weapon_slots()
	_show_info_text("Магазин вынут из оружия")
# Вставляет первый подходящий магазин из рюкзака в указанное оружие
func _attach_magazine_to_weapon(weapon: WeaponData):
	var found: MagazineData = null
	for item in player_data.inventory.items:
		if item is MagazineData and item.item_id in weapon.compatible_magazines:
			found = item
			break
	if not found:
		_show_info_text("Нет подходящего магазина в рюкзаке!")
		return
	if weapon.current_magazine != null:
		_show_info_text("В этом оружии уже есть магазин!")
		return
	
	player_data.inventory.items.erase(found)
	weapon.current_magazine = found
	_refresh_backpack()
	_update_weapon_slots()
	_show_info_text("Магазин %s вставлен в %s" % [found.display_name, weapon.display_name])

# Вынимает магазин из указанного оружия и кладёт в рюкзак
func _detach_magazine_from_weapon(weapon: WeaponData):
	if weapon.current_magazine == null:
		_show_info_text("В оружии нет магазина!")
		return
	var mag = weapon.current_magazine
	weapon.current_magazine = null
	player_data.inventory.items.append(mag)
	_refresh_backpack()
	_update_weapon_slots()
	_show_info_text("Магазин вынут из %s" % weapon.display_name)

# Вставляет магазин из ПКМ-меню магазина в любое экипированное оружие (по-прежнему только в руки)
func _insert_magazine_into_hands(mag: MagazineData):
	var target: WeaponData = null
	var slot_name: String = ""
	if player_data.equipped_weapon_main and player_data.equipped_weapon_main.item_id in mag.compatible_weapons:
		target = player_data.equipped_weapon_main
		slot_name = "основной слот"
	elif player_data.equipped_weapon_holster and player_data.equipped_weapon_holster.item_id in mag.compatible_weapons:
		target = player_data.equipped_weapon_holster
		slot_name = "кобуру"
	
	if target == null:
		_show_info_text("Нет подходящего оружия в руках!")
		return
	if target.current_magazine != null:
		_show_info_text("В оружии уже есть магазин! Сначала выньте его.")
		return
	
	player_data.inventory.items.erase(mag)
	target.current_magazine = mag
	_refresh_backpack()
	_update_weapon_slots()
	_show_info_text("Магазин вставлен в " + slot_name)
	
func _on_slot_mouse_entered(item: ItemData):
	if tooltip_popup:  # tooltip_popup – это твой кастомный тултип (мы его создаём в _ready)
		var text = TooltipGenerator.generate(item, player_data)
		tooltip_popup.show_tooltip(text)
	
func _on_slot_mouse_exited():
	if tooltip_popup:
		tooltip_popup.hide_tooltip()
