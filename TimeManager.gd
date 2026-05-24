extends Node

# =============================================================================
# === ИГРОВОЕ ВРЕМЯ ===
# =============================================================================
var hour: int = 8          # 0-23
var day: int = 1
var month: int = 1
var year: int = 2197

# =============================================================================
# === СИГНАЛЫ ===
# =============================================================================
signal hour_passed(hour: int, day: int)
signal day_passed(day: int)

# =============================================================================
# === ПРОДВИЖЕНИЕ ВРЕМЕНИ ===
# =============================================================================

# Вызывается для продвижения времени (например, из кнопки "Ждать")
func advance_time(hours: int, activity_level: String = "idle") -> void:
	for _i in range(hours):
		hour += 1
		if hour >= 24:
			hour = 0
			day += 1
			day_passed.emit(day)
		
		# Обновляем время суток в WeatherManager
		var wm = get_node_or_null("/root/WeatherManager")
		if wm and wm.has_method("update_time_of_day"):
			wm.update_time_of_day(hour)
		
		# Обрабатываем почасовые нужды персонажа
		var state = PlayerManager.get_my_state()
		if state and state.has_method("process_hourly_survival"):
			state.process_hourly_survival(activity_level)
		
		hour_passed.emit(hour, day)
