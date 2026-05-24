extends Control

# Ссылки на кнопки главного меню
@onready var btn_single: Button = $VBoxContainer/ButtonSingle
@onready var btn_multi: Button = $VBoxContainer/ButtonMulti
@onready var btn_load: Button = $VBoxContainer/ButtonLoad
@onready var btn_settings: Button = $VBoxContainer/ButtonSettings
@onready var btn_quit: Button = $VBoxContainer/ButtonQuit

# Панели-экраны
@onready var server_browser: Control = $ServerBrowserPanel
@onready var load_game_panel: Control = $LoadGamePanel
@onready var settings_panel: Control = $SettingsPanel

func _ready():
	# Подключаем кнопки
	btn_single.pressed.connect(_on_singleplayer)
	btn_multi.pressed.connect(_on_multiplayer)
	btn_load.pressed.connect(_on_load_game)
	btn_settings.pressed.connect(_on_settings)
	btn_quit.pressed.connect(_on_quit)
	
	# Подключаем сигналы "назад" от подпанелей
	server_browser.back_to_menu.connect(_hide_all_panels)
	load_game_panel.back_to_menu.connect(_hide_all_panels)
	# У настроек сигнал "назад" может быть уже реализован в твоём скрипте SettingsMenu,
	# но если его нет, добавим позже. Пока оставь.

	_hide_all_panels()

func _hide_all_panels():
	server_browser.visible = false
	load_game_panel.visible = false
	settings_panel.visible = false

# =========================================================================
# КНОПКИ
# =========================================================================
func _on_singleplayer():
	# Переход сразу к редактору персонажа
	get_tree().change_scene_to_file("res://scenes/CharacterEditor.tscn")

func _on_multiplayer():
	_hide_all_panels()
	server_browser.visible = true

func _on_load_game():
	_hide_all_panels()
	load_game_panel.visible = true

func _on_settings():
	settings_panel.visible = true

func _on_quit():
	get_tree().quit()
