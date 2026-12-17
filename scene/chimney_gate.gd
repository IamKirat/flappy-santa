extends Node2D

const GROUND := 416.0
const SNOW := Color("#f5fbff")

@export var center := 220.0
@export var half_gap := 89.0
var x := 0.0
var passed := false
var shielded := false
var gift: Node2D

func block(x_pos: float, y: float, width: float, height: float, color: Color) -> void:
	draw_rect(Rect2(x_pos, y, width, height), color)

func _ready() -> void:
	if get_tree().current_scene == self:
		position.x = get_viewport_rect().size.x * 0.5

func _draw() -> void:
	var top := center - half_gap
	var bottom := center + half_gap
	block(-22, 0, 44, top, Color("#963454"))
	block(-20, 0, 33, top, Color("#d24964"))
	for segment in range(ceili(top / 24.0)):
		for pixel in range(4):
			var y := float(segment * 24 + pixel * 3)
			if y < top - 8:
				block(-20 + pixel * 9, y, 9, minf(7, top - y), Color("#ffe3d8"))
	block(-27, top - 12, 54, 12, Color("#ad3652"))
	block(-27, top - 12, 54, 4, Color("#ffc1c2"))
	block(-23, bottom, 46, GROUND - bottom, Color("#763c54"))
	block(-20, bottom, 34, GROUND - bottom, Color("#ae5260"))
	for row in range(ceili((GROUND - bottom) / 14.0)):
		var y := bottom + row * 14.0
		block(-23, y, 46, 2, Color("#713d55"))
		block(0 if row % 2 == 0 else -10, y, 2, minf(14, GROUND - y), Color("#713d55"))
	block(-27, bottom, 54, 11, Color("#b2d5e6"))
	block(-28, bottom, 56, 5, SNOW)
