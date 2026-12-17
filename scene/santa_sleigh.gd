extends CharacterBody2D

const GOLD := Color("#ffd782")
const SNOW := Color("#f5fbff")
const RED := Color("#db3c59")
const INK := Color("#09142d")
const TEAL := Color("#52dcc0")

@export var gravity := 890.0
@export var flap_speed := 320.0
@export var terminal_speed := 515.0

var altitude := 220.0
var tilt := 0.0
var hitbox := RectangleShape2D.new()

func _ready() -> void:
	hitbox.size = Vector2(36, 26)
	var collider := CollisionShape2D.new()
	collider.shape = hitbox
	add_child(collider)
	if get_tree().current_scene == self:
		position = get_viewport_rect().size * 0.5
		scale = Vector2.ONE * 3.0

func reset_flight() -> void:
	altitude = 220.0
	velocity = Vector2.ZERO
	tilt = 0.0

func flap() -> void:
	velocity.y = -flap_speed

func step_flight(delta: float) -> void:
	velocity.y = minf(terminal_speed, velocity.y + gravity * delta)
	altitude += velocity.y * delta
	tilt = lerpf(tilt, clampf(velocity.y / 760.0, -0.4, 0.55), minf(1.0, delta * 12.0))

func overlaps_gate(horizontal_offset: float, gap_center: float, half_gap: float) -> bool:
	var half_size := hitbox.size * 0.5
	return absf(horizontal_offset) < 27.0 + half_size.x and absf(altitude - gap_center) + half_size.y > half_gap

func block(x: float, y: float, width: float, height: float, color: Color) -> void:
	draw_rect(Rect2(x, y, width, height), color)

func _draw() -> void:
	block(-24, 0, 46, 14, Color("#8d294c"))
	block(-23, 1, 45, 7, RED)
	block(20, -5, 6, 14, RED)
	block(19, -6, 7, 3, GOLD)
	block(-19, 12, 3, 6, GOLD)
	block(13, 12, 3, 6, GOLD)
	block(-23, 17, 44, 3, GOLD)
	block(21, 13, 5, 5, GOLD)
	block(-16, -11, 13, 13, Color("#257f78"))
	block(-14, -13, 8, 3, TEAL)
	block(-2, -12, 13, 15, RED)
	block(0, -17, 12, 10, Color("#ffc399"))
	block(1, -12, 12, 6, SNOW)
	block(5, -6, 6, 4, SNOW)
	block(10, -16, 2, 2, INK)
	block(-3, -22, 14, 5, RED)
	block(-6, -25, 11, 4, RED)
	block(-9, -25, 4, 4, SNOW)
	block(-3, -18, 16, 3, SNOW)
	block(1, -1, 14, 3, INK)
	block(6, -1, 4, 3, GOLD)
