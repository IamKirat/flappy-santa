extends Node2D

const SIZE := Vector2(800, 450)
const GROUND := 416.0

var time := 0.0
var distance := 0.0

func _process(delta: float) -> void:
	# Make the scene runnable on its own for checking the animation.
	if get_tree().current_scene == self:
		time += delta
		distance += delta * 38.0
		scale = Vector2.ONE * minf(get_viewport_rect().size.x / SIZE.x, get_viewport_rect().size.y / SIZE.y)
		queue_redraw()

func update_scroll(elapsed: float, scroll_distance: float, origin: Vector2, zoom: float) -> void:
	time = elapsed
	distance = scroll_distance
	position = origin
	scale = Vector2.ONE * zoom
	queue_redraw()

func block(x: float, y: float, width: float, height: float, color: Color) -> void:
	draw_rect(Rect2(x, y, width, height), color)

func _draw() -> void:
	for band in range(30):
		var color := Color("#101b40").lerp(Color("#345a79"), float(band) / 29.0)
		block(0, band * 15, SIZE.x, 15, color)
	var moon := Vector2(643, 117)
	for halo in [64.0, 55.0, 47.0]:
		draw_circle(moon, halo, Color(1, 0.86, 0.61, 0.034))
	draw_circle(moon, 36, Color("#ffe5a4"))
	draw_circle(moon + Vector2(11, -11), 5, Color("#edce91"))
	draw_circle(moon + Vector2(-14, 12), 7, Color("#f3d89d"))
	for i in range(49):
		var x := float((i * 139 + 36) % 800)
		var y := float((i * 73 + 13) % 276)
		var alpha := 0.25 + 0.31 * (1 + sin(time * 1.8 + i))
		block(x, y, 2, 2, Color(0.82, 0.91, 1, alpha))
		if i % 11 == 0:
			block(x - 2, y + 1, 6, 1, Color(0.94, 0.9, 0.75, alpha))
	for i in range(11):
		var x := fposmod(i * 91.0 - distance * 0.10, 1001.0) - 92
		var h := float(48 + (i * 37) % 64)
		tree(x, 353, h, Color("#213e60"), Color("#385d7a"))
	for i in range(9):
		var x := fposmod(i * 112.0 - distance * 0.30, 1008.0) - 56
		var y := float(360 - (i * 29) % 44)
		if i % 3 == 0:
			tree(x, 410, 86, Color("#154b51"), Color("#3e8191"))
			continue
		block(x - 29, y, 58, 100, Color("#202f54"))
		block(x + 13, y - 25, 13, 29, Color("#563c58"))
		block(x + 10, y - 29, 19, 5, Color("#a7cbdc"))
		for step in range(8):
			block(x - 4 - step * 5, y - 27 + step * 4, 8 + step * 10, 5, Color("#abcddd"))
		for window_x in [x - 18, x + 7]:
			block(window_x, y + 13, 11, 15, Color("#ffba70"))
			block(window_x + 5, y + 13, 1, 15, Color("#854f5e"))
			block(window_x, y + 19, 11, 1, Color("#854f5e"))
	block(0, GROUND, SIZE.x, 34, Color("#9fc4db"))
	block(0, GROUND, SIZE.x, 7, Color("#e1f1f6"))
	for i in range(17):
		var x := fposmod(i * 51.0 - distance * 0.65, 867.0) - 28
		block(x, 430 + i % 3 * 4, 23, 2, Color("#bad8e7"))
	for i in range(57):
		var layer := 1.0 + i % 3
		var x := fposmod(i * 113.0 + sin(time + i) * 8.0 - time * (9 + 5 * layer), 800.0)
		var y := fposmod(i * 47.0 + time * (17 + 11 * layer), GROUND)
		block(floorf(x), floorf(y), layer, layer, Color(0.82, 0.93, 1, 0.23 + layer * 0.11))

func tree(x: float, y: float, h: float, color: Color, edge: Color) -> void:
	block(x - 3, y - 15, 6, 15, Color("#35364d"))
	for i in range(3):
		var w := h * (0.15 + i * 0.08)
		var tip := y - h + i * h * 0.21
		for step in range(5):
			var half_width := w * (step + 1) / 5.0
			block(x - half_width, tip + step * h * 0.08, half_width * 2, h * 0.083, edge if step == 4 else color)
