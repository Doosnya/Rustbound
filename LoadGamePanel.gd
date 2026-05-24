extends Control

signal back_to_menu

@onready var back_button: Button = $Panel/VBoxContainer/BackButton

func _ready():
	back_button.pressed.connect(_on_back)

func _on_back():
	back_to_menu.emit()
	visible = false
