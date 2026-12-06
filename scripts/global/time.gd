extends Node

var current: float
var seconds: int
var minutes: int
var day_time: float

func _process(delta: float) -> void:
	current += delta
	if current >= 1:
		seconds += 1
		current -= 1
	if seconds >= 60:
		minutes += 1
		seconds -= 60
	
	day_time = clamp(cos((TimeSystem.seconds + TimeSystem.current) / 95.5) * 6, 0, 1)
	
	Sun.energy = lerp(0.0, 1.0, day_time)
