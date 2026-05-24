extends Node2D

signal matrix_finished

var columns: int = 80
var font_size: int = 14
var screen_height: float = 0.0
var screen_width: float = 0.0

var matrix_data: Array[PackedByteArray] = []
var total_rows: int = 100
var scroll_offset: float = 0.0
var scroll_speed: float = 300.0

var update_timer: Timer
var fade_alpha: float = 1.0
var finished: bool = false

var secret_bytes: PackedByteArray = [
	0xC7, 0xE0, 0x20, 0xF6, 0xE0, 0xF0, 0xFF, 0x20, 0xE8, 0x20, 0xEE, 0xF2, 0xE5, 0xF7, 0xE5, 0xF1, 0xF2, 0xE2, 0xEE, 0x21,
	0xD1, 0xEA, 0xE0, 0xE9, 0x20, 0xF1, 0xEB, 0xE5, 0xE4, 0xE8, 0xF2, 0x20, 0xE7, 0xE0, 0x20, 0xF2, 0xEE, 0xE1, 0xEE, 0xE9, 0x2E,
	0xCC, 0xFB, 0x20, 0xED, 0xE5, 0x20, 0xEF, 0xF0, 0xEE, 0xE8, 0xE3, 0xF0, 0xE0, 0xEB, 0xE8, 0x2E
]

func _ready() -> void:
	# Получаем размеры родительского Control, чтобы не вылезать
	var parent = get_parent()
	if parent is Control:
		var rect = parent.get_rect()
		screen_width = rect.size.x
		screen_height = rect.size.y
	else:
		screen_width = get_viewport_rect().size.x
		screen_height = get_viewport_rect().size.y
	
	columns = int(screen_width / font_size) + 1
	
	matrix_data.clear()
	for row in total_rows:
		var row_bytes = PackedByteArray()
		for col in columns:
			var b: int
			if row % 5 == 0 and col >= 10 and col < 10 + secret_bytes.size():
				var idx = (col - 10) % secret_bytes.size()
				b = secret_bytes[idx]
			else:
				b = randi() % 256
			row_bytes.append(b)
		matrix_data.append(row_bytes)
	
	scroll_offset = -total_rows * font_size
	
	update_timer = Timer.new()
	update_timer.wait_time = 0.03
	update_timer.timeout.connect(_on_tick)
	add_child(update_timer)
	update_timer.start()

func stop_raining() -> void:
	pass

func _on_tick() -> void:
	if finished:
		return
	
	scroll_offset += scroll_speed * update_timer.wait_time
	
	if scroll_offset > screen_height:
		finished = true
		update_timer.stop()
		matrix_finished.emit()
	
	queue_redraw()

func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	
	var first_row := int((-scroll_offset) / font_size) - 1
	var last_row := int((screen_height - scroll_offset) / font_size) + 1
	first_row = clamp(first_row, 0, total_rows - 1)
	last_row = clamp(last_row, 0, total_rows - 1)
	
	for row in range(first_row, last_row + 1):
		var base_y = row * font_size + scroll_offset
		var row_bytes = matrix_data[row]
		for col in columns:
			var x = col * font_size
			# Не рисуем то, что уходит за правый край (уже учтено в columns)
			var b = row_bytes[col]
			var symbol = "%02X" % b
			
			var is_secret = (row % 5 == 0 and col >= 10 and col < 10 + secret_bytes.size())
			
			var color: Color
			if is_secret:
				color = Color(1.0, 0.0, 0.0, fade_alpha)
			else:
				color = Color(0.0, 1.0, 0.0, fade_alpha)
			
			draw_string(font, Vector2(x, base_y), symbol,
				HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size,
				color)
