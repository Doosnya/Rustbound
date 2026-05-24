extends Node

# Сигнал: рюкзак изменился (добавление/удаление)
signal inventory_changed
# Сигнал: предмет выброшен на пол (позиция, предмет)
signal item_dropped_on_ground(item: ItemData, position: Vector2)

# Ссылки на другие системы
var player_data

# Сцена всплывашки для экипировки
const EQUIP_POPUP_SCENE = preload("res://scenes/EquipPopup.tscn")

# Ссылка на панель осмотра (будет найдена в первом кадре)
var info_panel: InfoPanel = null

# Флаг инициализации
var _init_done: bool = false

func _ready():
	# Пытаемся получить стейт сразу
	_try_connect_to_state()
	# Если не вышло, возможно, PlayerManager ещё не создал игрока.
	# Подождём следующего кадра.
	if not player_data:
		set_process(true)

func _try_connect_to_state():
	player_data = PlayerManager.get_my_state()
	if player_data:
		# Успешно подключились
		pass

func _process(_delta):
	if player_data:
		# Всё ок, отключаем процесс
		set_process(false)
		# Заодно поищем InfoPanel (как у тебя было)
		_init_done = true
		info_panel = get_node_or_null("/root/MainGame/TabletUI/InfoPanel")
		if not info_panel:
			printerr("InventoryManager: InfoPanel не найдена по пути /root/MainGame/TabletUI/InfoPanel")
		return
	# Пытаемся снова
	_try_connect_to_state()
# =============================================================================
# ДОБАВЛЕНИЕ ПРЕДМЕТОВ В РЮКЗАК
# =============================================================================

# Добавляет предмет в рюкзак. Если есть переполнение по весу?? пока не проверяем,
# но возвращает true, если предмет поместился, false — если нет места (и тогда
# предмет может быть выброшен на пол).
func add_item(item: ItemData) -> bool:
	if not player_data:
		return false
	
	# Для стакаемых предметов пытаемся добавить в существующий стак
	if item.stackable and item.max_stack_size > 1:
		for existing in player_data.backpack:
			if existing.item_id == item.item_id and existing.stack_count < existing.max_stack_size:
				existing.stack_count += 1
				inventory_changed.emit()
				return true
	
	# Иначе кладём новый предмет. Пока не учитываем ограничения по весу/ячейкам,
	# потому что тетрис-сетка не готова. Позже добавим проверку.
	# ВАЖНО: даже если место кончилось, мы не удаляем предмет, а возвращаем false,
	# чтобы вызывающий код выбросил его на пол.
	player_data.backpack.append(item)
	inventory_changed.emit()
	return true

# =============================================================================
# УДАЛЕНИЕ ПРЕДМЕТОВ ИЗ РЮКЗАКА
# =============================================================================

# Удаляет предмет по индексу (например, из UI сетки) и возвращает его
func remove_item_by_index(index: int) -> ItemData:
	if not player_data or index < 0 or index >= player_data.backpack.size():
		return null
	var item = player_data.backpack[index]
	player_data.backpack.remove_at(index)
	inventory_changed.emit()
	return item

# Удаляет конкретный предмет (находит по ссылке) и возвращает true, если успешно
func remove_item(item: ItemData) -> bool:
	if not player_data:
		return false
	var idx = player_data.backpack.find(item)
	if idx == -1:
		return false
	player_data.backpack.remove_at(idx)
	inventory_changed.emit()
	return true

# =============================================================================
# ВЫБРОС ПРЕДМЕТОВ НА ПОЛ (без удаления)
# =============================================================================

# Выбрасывает предмет на землю. Предмет из рюкзака удаляется, но не уничтожается.
# Позицию можно указать (по умолчанию 0,0 — нужно будет заменить на позицию игрока).
func drop_item_on_ground(item: ItemData, position: Vector2 = Vector2.ZERO) -> void:
	if not player_data:
		return
	# Пытаемся убрать из рюкзака
	if remove_item(item):
		# Генерируем сигнал, чтобы система мира создала физический объект
		emit_signal("item_dropped_on_ground", item, position)

# Утилита для выброса предмета при переполнении инвентаря (когда add_item вернул false)
func handle_overflow(item: ItemData, position: Vector2) -> void:
	# Попробуем добавить; если не вышло – выбрасываем на пол
	if not add_item(item):
		drop_item_on_ground(item, position)

# =============================================================================
# ИСПОЛЬЗОВАНИЕ ПРЕДМЕТА (Для расходников)
# =============================================================================

# Использует расходник. from_hotbar: если true, тратятся ОД за быстрое использование
func use_item(item: ItemData, from_hotbar: bool = false) -> bool:
	if not player_data:
		return false
	if not item is ConsumableData:
		return false
	# Здесь можно добавить проверку ОД, если нужно
	player_data.consume_item(item)
	# Расходники тратятся сразу (если не стакаемые, удаляем; иначе уменьшаем стак)
	if item.stackable and item.stack_count > 0:
		item.stack_count -= 1
		if item.stack_count <= 0:
			remove_item(item)
	else:
		remove_item(item)
	inventory_changed.emit()
	return true

# =============================================================================
# ЭКИПИРОВКА
# =============================================================================

# Открывает всплывашку для выбора зоны/слоя и экипирует предмет
func equip_item(item: ItemData) -> void:
	if not player_data:
		return
	# Создаём временное окно выбора слота
	var popup = EQUIP_POPUP_SCENE.instantiate()
	popup.item_equipped.connect(_on_item_equipped)
	get_tree().current_scene.add_child(popup)
	popup.open_for(item)

# Callback после успешной экипировки: убираем предмет из рюкзака
func _on_item_equipped(item: ItemData, _zone: String, _layer: int) -> void:
	remove_item(item)

# =============================================================================
# ОСМОТР ПРЕДМЕТА
# =============================================================================

# Показывает детальную информацию о предмете в InfoPanel (правая панель)
func inspect_item(item: ItemData) -> void:
	if info_panel:
		info_panel.show_item(item)

# =============================================================================
# ОБРАБОТКА КОНТЕКСТНОГО МЕНЮ (сигнал из InventoryGrid)
# =============================================================================

func _on_item_context_action(action: String, item: ItemData) -> void:
	match action:
		"inspect":
			inspect_item(item)
		"use":
			use_item(item, false)
		"equip":
			equip_item(item)
		"discard":
			# Выбросить на землю (позиция пока заглушка)
			drop_item_on_ground(item, Vector2(0, 0))
