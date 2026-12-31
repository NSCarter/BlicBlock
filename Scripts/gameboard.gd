extends Node2D

signal game_over_signal

var colours = ["blue", "green", "pink", "yellow"]
const block_length = 69
var falling_block: Block
var falling_timer: Timer
var falling_time = 1.0
var wait_timer: Timer
var falling_pos = 2
var blocks = [[], [], [], [], []]
var down_delay = false
var down_delay_timer: Timer
var level = 1
var score = 0
var drop_score = 0
var game_over = true
var next_colours = []
var animating_next_blocks = false
var next_blocks_movement = 0
var next_colour: String
var matches_counts = 0
var extra_colours = ["orange", "red", "white", "purple"]

func _ready() -> void:
	wait_timer = Timer.new()
	add_child(wait_timer)
	wait_timer.timeout.connect(_on_wait_timer_timeout)
	wait_timer.wait_time = 0.5
	wait_timer.one_shot = true
	
	down_delay_timer = Timer.new()
	down_delay_timer.wait_time = 0.05
	down_delay_timer.one_shot = true
	down_delay_timer.timeout.connect(_on_down_delay_timer_timeout)
	add_child(down_delay_timer)
	
	get_parent().start_game_signal.connect(_start_game)
	get_parent().restarting_signal.connect(_preload_blocks)
	
	next_colours = [colours.pick_random(), colours.pick_random(), colours.pick_random()]
	_refresh_next_blocks()
	animating_next_blocks = true
	next_colour = next_colours[0]
	
	extra_colours.shuffle()


func _process(_delta: float) -> void:
	if game_over:
		return
	
	if falling_block && _reached_bottom():
		falling_timer.stop()
		blocks[falling_pos].append(falling_block)
		falling_block = null
		_check_game_over()
		
		if not game_over:
			wait_timer.start()
			animating_next_blocks = true
			var check = true
			var matches = 0
			
			while check:
				check = check_for_tetrominos()
				
				if check:
					matches += 1
					
			if matches > 0:
				_update_score(matches)
				_update_level(matches)
				falling_time -= 0.01
	
	if Input.is_action_just_pressed("Left") and falling_pos != 0 and falling_block != null:
		falling_block.position.x -= block_length
		falling_pos -= 1
	if Input.is_action_just_pressed("Right") and falling_pos != 4 and falling_block != null:
		falling_block.position.x += block_length
		falling_pos += 1
	if Input.is_action_pressed("Down") and falling_block != null and not down_delay:
		down_delay = true
		falling_block.position.y = min(falling_block.position.y + block_length, _bottom_position())
		down_delay_timer.start()
		drop_score += 1
	
	if animating_next_blocks:
		_animate_next_blocks()
	
func create_block():
	var block = Block.new(next_colour)
	block.position.x = block_length * 2
	add_child(block)
	falling_block = block
	falling_timer = Timer.new()
	add_child(falling_timer)
	falling_timer.timeout.connect(_on_falling_timer_timeout)
	falling_timer.wait_time = falling_time
	falling_timer.start()


func _on_falling_timer_timeout():
	falling_block.position.y = min(falling_block.position.y + block_length, _bottom_position())


func _on_wait_timer_timeout():
	create_block()
	falling_pos = 2


func _on_down_delay_timer_timeout():
	down_delay = false


func _reached_bottom() -> bool:
	var bottom = _bottom_position()
	return bottom == falling_block.position.y


func _bottom_position() -> int:
	var stack_height = blocks[falling_pos].size() * block_length
	var board_height = block_length * 7
	return board_height - stack_height - block_length


func count(number, arr):
	return arr.size() + number


func check_for_tetrominos() -> bool:
	if blocks.reduce(count, 0) < 4:
		return false
		
	# straight vertical
	for col in blocks:
		if col.size() > 3:
			var colour = ""
			var matches = []
			for block in col:
				if block.colour != colour:
					matches = [block]
					colour = block.colour
				else:
					matches.append(block)
					
				if matches.size() == 4:
					var col_index = blocks.find(col)
					for b in matches:
						var block_index = blocks[col_index].find(b)
						_remove_block(col_index, block_index)
						
					return true
						
	# straight horizontal
	for col in 2:
		for row in blocks[col].size():
			var colour = blocks[col][row].colour
			if blocks[col + 1].size() > row and blocks[col + 2].size() > row and blocks[col + 3].size() > row:
				if blocks[col + 1][row].colour == colour and blocks[col + 2][row].colour == colour and blocks[col + 3][row].colour == colour:
					for i in 4:
						_remove_block(col + i, row)
						
					return true
					
	for col in 4:
		for row in blocks[col].size() -1:
			var colour = blocks[col][row].colour
			
			# square
			if blocks[col + 1].size() > row + 1:
				if blocks[col][row + 1].colour == colour and blocks[col + 1][row].colour == colour and blocks[col + 1][row + 1].colour == colour:
					_remove_block(col, row, 2)
					_remove_block(col + 1, row, 2)
					return true
			
			#  0
			# 00
			# 0
			if blocks[col].size() > row + 1 and blocks[col + 1].size() > row + 2:
				if blocks[col][row + 1].colour == colour and blocks[col + 1][row + 1].colour == colour and blocks[col + 1][row + 2].colour == colour:
					_remove_block(col, row, 2)
					_remove_block(col + 1, row + 1, 2)
					return true
		
		for row in blocks[col].size() - 2:
			var colour = blocks[col][row].colour
			
			# T pointing right
			if blocks[col].size() > row + 2 and blocks[col + 1].size() > row + 1:
				if blocks[col][row + 1].colour == colour and blocks[col][row + 2].colour == colour and blocks[col + 1][row + 1].colour == colour:
					_remove_block(col, row, 3)
					_remove_block(col + 1, row + 1)
					return true
			
			# L
			if blocks[col].size() > row + 2 and blocks[col + 1].size() > row:
				if blocks[col][row + 1].colour == colour and blocks[col][row + 2].colour == colour and blocks[col + 1][row].colour == colour:
					_remove_block(col, row, 3)
					_remove_block(col + 1, row)
					return true
			
			# 00
			# 0
			# 0
			if blocks[col].size() > row + 2 and blocks[col + 1].size() > row + 2:
				if blocks[col][row + 1].colour == colour and blocks[col][row + 2].colour == colour and blocks[col + 1][row + 2].colour == colour:
					_remove_block(col, row, 3)
					_remove_block(col + 1, row + 2)
					return true
		
		# J
		for row in blocks[col].size():
			var colour = blocks[col][row].colour
			if blocks[col + 1].size() > row + 2:
				if blocks[col + 1][row].colour == colour and blocks[col + 1][row + 1].colour == colour and blocks[col + 1][row + 2].colour == colour:
					_remove_block(col, row)
					_remove_block(col + 1, row, 3)
					return true
	
	for col in range(1,4):
		for row in blocks[col].size() -1:
			var colour = blocks[col][row].colour
			
			# T
			if blocks[col].size() > row + 1 and blocks[col - 1].size() > row + 1 and blocks[col + 1].size() > row + 1:
				if blocks[col][row + 1].colour == colour and blocks[col - 1][row + 1].colour == colour and blocks[col + 1][row + 1].colour == colour:
					_remove_block(col, row, 2)
					_remove_block(col - 1, row + 1)
					_remove_block(col + 1, row + 1)
					return true
			
			# Z
			if blocks[col].size() > row + 1 and blocks[col - 1].size() > row + 1 and blocks[col + 1].size() > row:
				if blocks[col][row + 1].colour == colour and blocks[col - 1][row + 1].colour == colour and blocks[col + 1][row].colour == colour:
					_remove_block(col, row, 2)
					_remove_block(col - 1, row + 1)
					_remove_block(col + 1, row)
					return true
	
	for col in range(1, 5):
		for row in blocks[col].size() - 2:
			var colour = blocks[col][row].colour
			
			# T pointing left
			if blocks[col].size() > row + 2 and blocks[col - 1].size() > row + 1:
				if blocks[col][row + 1].colour == colour and blocks[col][row + 2].colour == colour and blocks[col - 1][row + 1].colour == colour:
					_remove_block(col, row, 3)
					_remove_block(col - 1, row + 1)
					return true
			
			# 00
			#  0
			#  0
			if blocks[col].size() > row + 2 and blocks[col - 1].size() > row + 2:
				if blocks[col][row + 1].colour == colour and blocks[col][row + 2].colour == colour and blocks[col - 1][row + 2].colour == colour:
					_remove_block(col, row, 3)
					_remove_block(col - 1, row + 2)
					return true
		
		# 0
		# 00
		#  0
		for row in blocks[col].size() - 1:
			var colour = blocks[col][row].colour
			if blocks[col].size() > row + 1 and blocks[col - 1].size() > row + 2:
				if blocks[col][row + 1].colour == colour and blocks[col - 1][row + 1].colour == colour and blocks[col - 1][row + 2].colour == colour:
					_remove_block(col, row, 2)
					_remove_block(col - 1, row + 1, 2)
					return true
	
	for col in 3:
		for row in blocks[col].size():
			var colour = blocks[col][row].colour
			
			# T pointing up
			if blocks[col + 1].size() > row + 1 and blocks[col + 2].size() > row:
				if blocks[col + 1][row].colour == colour and blocks[col + 1][row + 1].colour == colour and blocks[col + 2][row].colour == colour:
					_remove_block(col, row)
					_remove_block(col + 1, row, 2)
					_remove_block(col + 2, row)
					return true
			
			#   0
			# 000
			if blocks[col + 1].size() > row and blocks[col + 2].size() > row + 1:
				if blocks[col + 1][row].colour == colour and blocks[col + 2][row].colour == colour and blocks[col + 2][row + 1].colour == colour:
					_remove_block(col, row)
					_remove_block(col + 1, row)
					_remove_block(col + 2, row, 2)
					return true
			
			# S
			if blocks[col + 1].size() > row + 1 and blocks[col + 2].size() > row + 1:
				if blocks[col + 1][row].colour == colour and blocks[col + 1][row + 1].colour == colour and blocks[col + 2][row + 1].colour == colour:
					_remove_block(col, row)
					_remove_block(col + 1, row, 2)
					_remove_block(col + 2, row + 1)
					return true
	
		for row in blocks[col].size() - 1:
			var colour = blocks[col][row].colour
			
			# 000
			# 0
			if blocks[col].size() > row + 1 and blocks[col + 1].size() > row + 1 and blocks[col + 2].size() > row + 1:
				if blocks[col][row + 1].colour == colour and blocks[col + 1][row + 1].colour == colour and blocks[col + 2][row + 1].colour == colour:
					_remove_block(col, row, 2)
					_remove_block(col + 1, row + 1)
					_remove_block(col + 2, row + 1)
					return true
		
			# 0
			# 000
			if blocks[col].size() > row + 1 and blocks[col + 1].size() > row and blocks[col + 2].size() > row:
				if blocks[col][row + 1].colour == colour and blocks[col + 1][row].colour == colour and blocks[col + 2][row].colour == colour:
					_remove_block(col, row, 2)
					_remove_block(col + 1, row)
					_remove_block(col + 2, row)
					return true
	
	# 000
	#   0
	for col in range(2, 5):
		for row in blocks[col].size() - 1:
			var colour = blocks[col][row].colour
			if blocks[col].size() > row + 1 and blocks[col - 1].size() > row + 1 and blocks[col - 2].size() > row + 1:
				if blocks[col][row + 1].colour == colour and blocks[col - 1][row + 1].colour == colour and blocks[col - 2][row + 1].colour == colour:
					_remove_block(col, row, 2)
					_remove_block(col - 1, row + 1)
					_remove_block(col - 2, row + 1)
					return true
	
	return false


func _remove_block(col, row, block_count = 1):
	for i in block_count:
		remove_child(blocks[col][row])
		blocks[col].remove_at(row)
		
	for i in range(row, blocks[col].size()):
		blocks[col][i].position.y += block_length * block_count


func _update_score(matches):
	score += drop_score
	drop_score = 0
	
	if blocks.reduce(count, 0) == 0:
		if matches == 1:
			score += 800 * level
		elif matches == 2:
			score += 1200 * level
		elif matches == 3:
			score += 1800 * level
		else:
			score += 2000 * level
	else:
		if matches == 1:
			score += 100 * level
		elif matches == 2:
			score += 300 * level
		elif matches == 3:
			score += 500 * level
		else:
			score += 800 * level
	
	$"../Score".text = str(score)


func _update_level(matches):
	matches_counts += matches
	
	if matches_counts >= 10:
		level += 1
		matches_counts %= 10
		$"../Level".text = str(level)
		
		if not extra_colours.is_empty():
			colours.append(extra_colours.pop_front())


func _check_game_over():
	for col in blocks:
		if col.size() == 7:
			game_over = true
			game_over_signal.emit()


func _start_game():
	game_over = false
	create_block()


func _refresh_next_blocks():
	var block = Block.new(next_colours[0])
	$"../Next1".add_child(block)
	block = Block.new(next_colours[1])
	$"../Next2".add_child(block)
	block = Block.new(next_colours[2])
	$"../Next3".add_child(block)

func _animate_next_blocks():
	if next_blocks_movement >= block_length + 25:
		animating_next_blocks = false
		next_blocks_movement = 0
		next_colour = next_colours[0]
		next_colours.pop_front()
		next_colours.append(colours.pick_random())
		_refresh_next_blocks()
		$"../Next1".position.y = 138
		$"../Next2".position.y = 230
		$"../Next3".position.y = 322
	else:
		next_blocks_movement += 1.5
		$"../Next1".position.y -= 1.5
		$"../Next2".position.y -= 1.5
		$"../Next3".position.y -= 1.5

func _preload_blocks():
	_prefill_blocks()
	
	while check_for_tetrominos():
		blocks = [[], [], [], [], []]
		_prefill_blocks()
			
	for row in 2:
		for col in blocks.size():
			var block = blocks[col][row]
			block.position.x = block_length * col
			block.position.y = block_length * (6 - row)
			add_child(block)


func _prefill_blocks():
	for row in 2:
		for col in blocks.size():
			var block = Block.new(colours.pick_random())
			blocks[col].append(block)
