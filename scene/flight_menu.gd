extends Control

signal play_requested

const GOLD := Color("#ffd782")
const SNOW := Color("#f5fbff")
const TEAL := Color("#52dcc0")
const RED := Color("#db3c59")
const PANEL := Color("#101f3b")
var best := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	make_button(Rect2(300, 263, 200, 43), "PLAY", RED).pressed.connect(play_requested.emit)

func _draw() -> void:
	panel()
	title("FLAPPY SANTA", 400, 167, 36)
	title("Space / Click / Tap to flap", 400, 205, 17)
	title("BEST  %02d" % best, 400, 236, 17, GOLD)
	title("5 gifts earn a one-hit shield", 400, 337, 15, TEAL)

func panel() -> void:
	draw_rect(Rect2(253, 94, 294, 284), Color(0.03, 0.06, 0.14, 0.52))
	draw_rect(Rect2(255, 89, 290, 284), PANEL)
	draw_rect(Rect2(255, 89, 290, 284), Color("#476481"), false, 1)
	draw_rect(Rect2(342, 89, 116, 2), GOLD)
	title("CHRISTMAS EVE", 400, 125, 13, GOLD)

func title(value: String, x: float, y: float, font_size: int, color: Color = SNOW) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2(x - width * 0.5, y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func make_button(bounds: Rect2, caption: String, color: Color, font_size: int = 18) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = bounds.position
	button.size = bounds.size
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_stylebox_override("normal", button_style(color))
	button.add_theme_stylebox_override("hover", button_style(color.lightened(0.18)))
	button.add_theme_stylebox_override("pressed", button_style(color.darkened(0.12)))
	add_child(button)
	return button

func button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_border_width_all(1)
	style.border_color = color.lightened(0.24)
	style.shadow_color = Color("#080e22")
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 3)
	return style
