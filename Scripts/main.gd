extends Node2D

signal start_game_signal
signal restarting_signal

var target_y = 350
var speed = 500
var opacity = 1
var game_over = false
var restarting = true
var holding = false
var held = false


func _ready() -> void:
	$GameOverOverlay.show()
	$Cover.show()
	$Gameboard.game_over_signal.connect(_on_game_over_signal)
	restarting_signal.emit()


func _process(delta: float) -> void:
	if holding:
		return
	
	if game_over:
		_game_over(delta)
	elif restarting:
		_get_ready(delta)


func _on_reset_timer_timeout() -> void:
	restarting = true
	restarting_signal.emit()


func _on_start_timer_timeout() -> void:
	$GetReadyText.position.y = -47
	$GameOverOverlay.hide()
	$Cover.hide()
	game_over = false
	restarting = false
	held = false
	start_game_signal.emit()


func _on_game_over_signal():
	game_over = true
	$GameOverOverlay.show()
	$Cover.show()


func _game_over(delta):
	if $GameOverText.position.y < target_y:
		$GameOverText.position.y += speed * delta
	else:
		if not held:
			holding = true
			$HoldingTimer.start()
		elif opacity >= 1 and $ResetTimer.is_stopped():
			$ResetTimer.start()
			game_over = false
			$GameOverText.position.y = -47
			get_tree().reload_current_scene()
		else:
			opacity += 0.01
			$Cover.color = Color(0, 0, 0, opacity)
			
func _get_ready(delta):
	if opacity <= 0:
		if $GetReadyText.position.y < target_y:
			$GetReadyText.position.y += speed * delta
		elif $StartTimer.is_stopped():
			$StartTimer.start()
			restarting = false
	else:
		opacity -= 0.01
		$Cover.color = Color(0, 0, 0, opacity)


func _on_holding_timer_timeout() -> void:
	holding = false
	held = true
