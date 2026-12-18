extends Label

var target_y = 350
var speed = 500

func _process(delta: float) -> void:
	if position.y < target_y:
		position.y += speed * delta
