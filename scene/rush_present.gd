extends Node2D

const GOLD := Color("#ffd782")
var pulse := 0.0

func _ready() -> void:
	if get_tree().current_scene == self:
		position = get_viewport_rect().size * 0.5
		scale = Vector2.ONE * 3

func _process(delta: float) -> void:
	pulse += delta * 6.0
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 17 + sin(pulse) * 2, Color(1, 0.75, 0.35, 0.16))
	draw_rect(Rect2(-9, -6, 18, 14), Color("#a83c5a"))
	draw_rect(Rect2(-10, -6, 20, 4), Color("#db3c59"))
	draw_rect(Rect2(-2, -6, 4, 14), GOLD)
	draw_rect(Rect2(-6, -10, 5, 3), GOLD)
	draw_rect(Rect2(1, -10, 5, 3), GOLD)
