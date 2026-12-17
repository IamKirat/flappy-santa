extends "res://scene/flight_menu.gd"

signal sound_requested
var score := 0
var gifts := 0
var shield_seconds := 0.0
var in_flight := false
var sound_button: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	sound_button = make_button(Rect2(690, 18, 90, 30), "Sound", Color("#243d5b"), 16)
	sound_button.pressed.connect(sound_requested.emit)

func _draw() -> void:
	if not in_flight:
		return
	var plate := Color(0.045, 0.09, 0.20, 0.92)
	draw_rect(Rect2(360, 18, 80, 65), plate)
	title(str(score), 400, 69, 45)
	draw_rect(Rect2(19, 17, 151, 54), plate)
	title("BEST  %02d" % maxi(best, score), 94, 39, 16, GOLD)
	draw_rect(Rect2(29, 50, 18, 14), RED)
	draw_rect(Rect2(36, 50, 4, 14), GOLD)
	draw_rect(Rect2(32, 46, 5, 3), GOLD)
	draw_rect(Rect2(39, 46, 5, 3), GOLD)
	title("GIFTS  %d / 5" % gifts, 101, 61, 14)
	if shield_seconds > 0.0:
		draw_rect(Rect2(289, 89, 222, 31), Color("#143d4f"))
		title("CHRISTMAS MAGIC   %ds" % ceili(shield_seconds), 400, 110, 15, TEAL)
		draw_rect(Rect2(294, 116, 212 * shield_seconds / 12.0, 2), TEAL)
