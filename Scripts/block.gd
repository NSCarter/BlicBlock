class_name Block extends Node2D

var blue = preload("res://Assets/Images/BlueBlock.png")
var green = preload("res://Assets/Images/GreenBlock.png")
var pink = preload("res://Assets/Images/PinkBlock.png")
var yellow = preload("res://Assets/Images/YellowBlock.png")
var orange = preload("res://Assets/Images/OrangeBlock.png")
var red = preload("res://Assets/Images/RedBlock.png")
var white = preload("res://Assets/Images/WhiteBlock.png")
var purple = preload("res://Assets/Images/PurpleBlock.png")

var colour_textures = {
	"blue": blue,
	"green": green,
	"pink": pink,
	"yellow": yellow,
	"orange": orange,
	"red": red,
	"white": white,
	"purple": purple
}

var colour

func _init(c) -> void:
	self.colour = c
	
	var texture_rect = TextureRect.new()
	texture_rect.texture = colour_textures[colour]
	add_child(texture_rect)
