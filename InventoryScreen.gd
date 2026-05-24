extends Control

var player_data
var current_layer: int = 1

# ===== ИНФОПАНЕЛЬ =====
@onready var info_label: Label = $ScreenMask/Screen/InfoPanel/InfoText

# ===== ЗДОРОВЬЕ =====
@onready var health_bar: ProgressBar = $ScreenMask/Screen/HealthPanel/HealthPanel/ProgressBar
@onready var health_text: Label = $ScreenMask/Screen/HealthPanel/HealthPanel/Label

# ===== СЛОТЫ ЭКИПИРОВКИ =====
@onready var equip_slots = {
	"head":             $ScreenMask/Screen/InventoryPanel/EquipSlots/HeadSlot,
	"torso":            $ScreenMask/Screen/InventoryPanel/EquipSlots/TorsoSlot,
	"tail":             $ScreenMask/Screen/InventoryPanel/EquipSlots/TailSlot,
	"left_shoulder":    $ScreenMask/Screen/InventoryPanel/EquipSlots/LeftShoulderSlot,
	"left_forearm":     $ScreenMask/Screen/InventoryPanel/EquipSlots/LeftForearmSlot,
	"left_hand":        $ScreenMask/Screen/InventoryPanel/EquipSlots/LeftHandSlot,
	"right_shoulder":   $ScreenMask/Screen/InventoryPanel/EquipSlots/RightShoulderSlot,
	"right_forearm":    $ScreenMask/Screen/InventoryPanel/EquipSlots/RightForearmSlot,
	"right_hand":       $ScreenMask/Screen/InventoryPanel/EquipSlots/RightHandSlot,
	"left_thigh":       $ScreenMask/Screen/InventoryPanel/EquipSlots/LeftThighSlot,
	"left_shin":        $ScreenMask/Screen/InventoryPanel/EquipSlots/LeftShinSlot,
	"left_foot":        $ScreenMask/Screen/InventoryPanel/EquipSlots/LeftFootSlot,
	"right_thigh":      $ScreenMask/Screen/InventoryPanel/EquipSlots/RightThighSlot,
	"right_shin":       $ScreenMask/Screen/InventoryPanel/EquipSlots/RightShinSlot,
	"right_foot":       $ScreenMask/Screen/InventoryPanel/EquipSlots/RightFootSlot
}

# ===== ПАНЕЛИ РЕЖИМОВ =====
@onready var mode_panels = {
	"backpack": $ScreenMask/Screen/InventoryPanel,
	"health":   $ScreenMask/Screen/HealthPanel,
	"quests":   $ScreenMask/Screen/QuestPanel,
	"map":      $ScreenMask/Screen/MapPanel,
	"stats":    $ScreenMask/Screen/StatsPanel
}

func _ready():
	player_data = PlayerManager.get_my_state()
	#inventory_mgr = get_node_or_null("/root/InventoryManager")
	#if not player_data or not inventory_mgr:
	#	printerr("Менеджеры не найдены!")
	#	return

	# Сигнал на обновление рюкзака
	#inventory_mgr.inventory_changed.connect(_refresh_backpack)

	# Кнопки слоёв
	for i in range(1, 5):
		var btn = get_node_or_null("ScreenMask/Screen/CharacterPanel/LayerButtons/Layer" + str(i))
		if btn:
			btn.pressed.connect(_on_layer_pressed.bind(i))

	# Кнопки режимов
	$ScreenMask/Screen/ModeButtons/BtnBackpack.pressed.connect(_switch_mode.bind("backpack"))
	$ScreenMask/Screen/ModeButtons/BtnHealth.pressed.connect(_switch_mode.bind("health"))
	$ScreenMask/Screen/ModeButtons/BtnQuests.pressed.connect(_switch_mode.bind("quests"))
	$ScreenMask/Screen/ModeButtons/BtnMap.pressed.connect(_switch_mode.bind("map"))
	$ScreenMask/Screen/ModeButtons/BtnCharacter.pressed.connect(_switch_mode.bind("stats"))

	_switch_mode("backpack")
	_update_equip_slots(current_layer)
	_update_health()
	show_info("Планшет готов.")

# ===== ПЕРЕКЛЮЧЕНИЕ СЛОЁВ =====
func _on_layer_pressed(layer: int):
	current_layer = layer
	_update_equip_slots(layer)
	show_info("Слой " + ["I","II","III","IV"][layer-1])

# ===== ОБНОВЛЕНИЕ СЛОТОВ ЭКИПИРОВКИ =====
func _update_equip_slots(layer: int):
	for zone in equip_slots.keys():
		var btn = equip_slots[zone]
		if not player_data:
			btn.text = "пусто"
			continue
		var item = player_data.equipped[zone][layer]
		btn.text = item.display_name if item else "пусто"

# ===== ПЕРЕКЛЮЧЕНИЕ РЕЖИМОВ =====
func _switch_mode(mode: String):
	for panel in mode_panels.values():
		panel.hide()
	if mode_panels.has(mode):
		mode_panels[mode].show()
	show_info("Режим: " + mode)

# ===== ЗДОРОВЬЕ =====
func _update_health():
	if health_bar and health_text and player_data:
		health_bar.max_value = player_data.max_hp
		health_bar.value = player_data.current_hp
		health_text.text = "%d / %d" % [player_data.current_hp, player_data.max_hp]

# ===== ИНФОПАНЕЛЬ =====
func show_info(text: String):
	if info_label:
		info_label.text = text

# ===== ОТОБРАЖЕНИЕ РЮКЗАКА (РЕАЛЬНЫЕ ПРЕДМЕТЫ) =====
func _refresh_backpack():
	#if not inventory_mgr:
	#	return
	var grid = $ScreenMask/Screen/InventoryPanel/GridContainer
	# Очищаем сетку
	#for child in grid.get_children():
	#	child.queue_free()

	# Перебираем все предметы в рюкзаке
	for idx in range(player_data.backpack.size()):
		var item = player_data.backpack[idx]
		var cell = Button.new()
		cell.text = item.display_name
		cell.name = "Item_" + str(idx)
		cell.custom_minimum_size = Vector2(60, 60)
		# При клике показываем описание в InfoPanel
		#cell.pressed.connect(_on_item_clicked.bind(idx))
		# Позже добавим иконки: var icon = TextureRect.new() ...
		grid.add_child(cell)

#func _on_item_clicked(idx: int):
	#var item = inventory_mgr.get_item(idx)
	#if not item:
	#	return
	#show_info(item.description)
	# Здесь в будущем появится контекстное меню с кнопками "Экипировать", "Использовать", "Выбросить"
