extends Node

# Ссылки на другие системы
var _item_database: Node = null

# Статические переменные для глобальных флагов
static var show_ids: bool = false
static var debug_tooltips: bool = false

# UI элементы
var _line_edit: LineEdit = null
var _output_label: RichTextLabel = null
var _panel: Panel = null
var _canvas_layer: CanvasLayer = null

# Состояние
var _console_visible: bool = false
var _command_history: Array[String] = []
var _history_index: int = -1

func _ready():
	_item_database = get_node_or_null("/root/ItemDatabase")
	call_deferred("_add_ui")

func _add_ui():
	_canvas_layer = CanvasLayer.new()
	_canvas_layer.layer = 128
	get_tree().root.add_child(_canvas_layer)
	
	_panel = Panel.new()
	_panel.visible = false
	_panel.anchor_left = 0.0
	_panel.anchor_top = 0.0
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 0.4
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.0, 0.0, 0.0, 0.85)
	panel_style.border_width_left = 1
	panel_style.border_width_right = 1
	panel_style.border_width_bottom = 1
	panel_style.border_color = Color(0.3, 0.7, 1.0)
	_panel.add_theme_stylebox_override("panel", panel_style)
	
	_canvas_layer.add_child(_panel)
	
	var vbox = VBoxContainer.new()
	vbox.anchor_left = 0.0
	vbox.anchor_top = 0.0
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	_panel.add_child(vbox)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	
	_output_label = RichTextLabel.new()
	_output_label.bbcode_enabled = true
	_output_label.fit_content = true
	_output_label.scroll_active = false
	_output_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_output_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(_output_label)
	
	_line_edit = LineEdit.new()
	_line_edit.placeholder_text = "Введите команду..."
	_line_edit.add_theme_font_size_override("font_size", 14)
	_line_edit.add_theme_color_override("font_color", Color(0.3, 0.7, 1.0))
	_line_edit.text_submitted.connect(_on_command_entered)
	vbox.add_child(_line_edit)
	
	_print("[Система]: Консоль разработчика готова.", Color.GREEN)

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and event.keycode == KEY_QUOTELEFT:
		_console_visible = !_console_visible
		_panel.visible = _console_visible
		if _console_visible:
			_line_edit.grab_focus()
		get_viewport().set_input_as_handled()
		return
	
	if not _console_visible:
		return
	
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_UP:
			_history_index = clampi(_history_index + 1, -1, _command_history.size() - 1)
			if _history_index >= 0 and _history_index < _command_history.size():
				_line_edit.text = _command_history[_command_history.size() - 1 - _history_index]
				_line_edit.caret_column = _line_edit.text.length()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_DOWN:
			_history_index = clampi(_history_index - 1, -1, _command_history.size() - 1)
			if _history_index >= 0 and _history_index < _command_history.size():
				_line_edit.text = _command_history[_command_history.size() - 1 - _history_index]
				_line_edit.caret_column = _line_edit.text.length()
			else:
				_line_edit.text = ""
			get_viewport().set_input_as_handled()

func _on_command_entered(command: String):
	command = command.strip_edges()
	if command == "":
		return
	
	_command_history.append(command)
	_history_index = -1
	
	_print("> " + command, Color(0.7, 0.85, 1.0))
	
	var parts = command.split(" ", false)
	var cmd = parts[0].to_lower()
	
	match cmd:
		"help":
			_print_help()
		"show_ids":
			_cmd_show_ids(parts)
		"debugtooltip":
			_cmd_debug_tooltip(parts)
		"list_items":
			_cmd_list_items()
		"create_npc":
			_cmd_create_npc(parts)
		"clear":
			_output_label.clear()
		_:
			_print("[Ошибка]: Неизвестная команда. Введите 'help' для списка.", Color.RED)
	
	_line_edit.clear()

func _print_help():
	_print("=== КОМАНДЫ КОНСОЛИ ===", Color.YELLOW)
	_print("  help             - показать эту справку", Color.WHITE)
	_print("  show_ids on/off  - показать/скрыть ID предметов в тултипах", Color.WHITE)
	_print("  debugtooltip on/off - показать/скрыть отладочную информацию в тултипах", Color.WHITE)
	_print("  list_items       - вывести список всех предметов в ItemDatabase", Color.WHITE)
	_print("  create_npc <rank>- создать NPC указанного ранга (например: create_npc 9)", Color.WHITE)
	_print("  clear            - очистить консоль", Color.WHITE)

func _cmd_show_ids(parts: Array):
	if parts.size() > 1:
		var arg = parts[1].to_lower()
		if arg == "on":
			show_ids = true
		elif arg == "off":
			show_ids = false
		else:
			_print("[Ошибка]: Используйте 'show_ids on' или 'show_ids off'", Color.RED)
			return
	else:
		show_ids = !show_ids
	_print("[Система]: show_ids = " + str(show_ids), Color.GREEN)

func _cmd_debug_tooltip(parts: Array):
	if parts.size() > 1:
		var arg = parts[1].to_lower()
		if arg == "on":
			debug_tooltips = true
		elif arg == "off":
			debug_tooltips = false
		else:
			_print("[Ошибка]: Используйте 'debugtooltip on' или 'debugtooltip off'", Color.RED)
			return
	else:
		debug_tooltips = !debug_tooltips
	_print("[Система]: debug_tooltips = " + str(debug_tooltips), Color.GREEN)

func _cmd_list_items():
	if not _item_database:
		_print("[Ошибка]: ItemDatabase не найден!", Color.RED)
		return
	_print("=== ЗАГРУЖЕНО ПРЕДМЕТОВ ===", Color.YELLOW)
	for key in _item_database._items:
		var item = _item_database._items[key]
		_print("  " + key + " → " + item.display_name, Color.WHITE)
	_print("===========================", Color.YELLOW)

func _cmd_create_npc(parts: Array):
	if parts.size() < 2:
		_print("[Ошибка]: Укажите ранг. Пример: create_npc 9", Color.RED)
		return
	
	var rank_str = parts[1]
	if not rank_str.is_valid_int():
		_print("[Ошибка]: Ранг должен быть числом.", Color.RED)
		return
	var rank = int(rank_str)
	
	var faction = ""
	if parts.size() >= 3:
		faction = parts[2]
		if not FactionTags.is_valid(faction):
			_print("[Ошибка]: Фракция '" + faction + "' не найдена в справочнике FactionTags.", Color.RED)
			_print("  Допустимые фракции: " + ", ".join(FactionTags.get_all()), Color.RED)
			return
	else:
		faction = FactionTags.get_all()[randi() % FactionTags.get_all().size()]
		_print("[Инфо]: Фракция не указана, выбрана случайная: " + faction, Color.CYAN)
	
	var gen = get_node_or_null("/root/NpcGenerator")
	if not gen:
		_print("[Ошибка]: NpcGenerator не найден!", Color.RED)
		return
	
	var npc = gen.generate_npc(rank, faction)
	_print("[Генератор]: Создан NPC ранга " + str(rank) + " (фракция: " + faction + ")", Color.GREEN)
	_print("   Уровень: " + str(npc.level), Color.WHITE)
	_print("   --- АТРИБУТЫ ---", Color.YELLOW)
	for attr in npc.attributes:
		_print("      " + attr + ": " + str(npc.attributes[attr]), Color.WHITE)
	_print("   --- НАВЫКИ ---", Color.YELLOW)
	for skill in npc.skills:
		_print("      " + skill + ": " + str(npc.skills[skill]) + "%", Color.WHITE)
	if npc.perks.size() > 0:
		_print("   Перки: " + ", ".join(npc.perks), Color.WHITE)
	else:
		_print("   Перки: нет", Color.WHITE)
	if npc.traits.size() > 0:
		_print("   Особенности: " + ", ".join(npc.traits), Color.WHITE)
	else:
		_print("   Особенности: нет", Color.WHITE)
	_print("   --- ЭКИПИРОВКА ---", Color.YELLOW)
	_print("   Оружие: " + (npc.weapon.display_name if npc.weapon else "Нет"), Color.WHITE)
	_print("   Броня: " + str(npc.armor.size()) + " предметов", Color.WHITE)
	for a in npc.armor:
		_print("      - " + a.display_name, Color.WHITE)
	_print("   Расходники: " + str(npc.consumables.size()) + " предметов", Color.WHITE)
	_print("   Хлам: " + str(npc.junk.size()) + " предметов", Color.WHITE)

func _print(text: String, color: Color = Color.WHITE):
	if not _output_label:
		return
	_output_label.append_text("[color=#" + color.to_html() + "]" + text + "[/color]\n")
	if _output_label.get_parent() is ScrollContainer:
		var scroll = _output_label.get_parent() as ScrollContainer
		await get_tree().process_frame
		scroll.scroll_vertical = scroll.get_v_scroll_bar().max_value
