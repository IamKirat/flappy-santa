extends "res://scene/flight_menu.gd"

signal menu_requested
var score := 0
var record := false
var retry: Button
var menu: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	retry = make_button(Rect2(300, 263, 200, 43), "RESTART", RED)
	menu = make_button(Rect2(300, 315, 200, 37), "MAIN MENU", Color("#243d5b"))
	retry.pressed.connect(play_requested.emit)
	menu.pressed.connect(menu_requested.emit)

func _draw() -> void:
	panel()
	title("GAME OVER", 400, 165, 36)
	title("SCORE  %02d     BEST  %02d" % [score, best], 400, 217, 19, GOLD)
	if record:
		title("NEW HIGH SCORE", 400, 247, 15, TEAL)
