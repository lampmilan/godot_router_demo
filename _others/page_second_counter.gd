extends Label

var _elapsed_time: float = 0.0
var _current_time: int = 0

func _process(delta: float) -> void:
	_elapsed_time += delta
	
	var new_seconds := int(_elapsed_time)
	if new_seconds != _current_time:
		_current_time = new_seconds
		if _current_time == 1:
			text = "%d second old" % _current_time
		else:
			text = "%d seconds old" % _current_time
