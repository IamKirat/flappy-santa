extends Node2D

enum Mode { MENU, FLIGHT, RESULTS }

const VILLAGE_SCENE := preload("res://scene/winter_village.tscn")
const SLEIGH_SCENE := preload("res://scene/santa_sleigh.tscn")
const GATE_SCENE := preload("res://scene/chimney_gate.tscn")
const Gate := preload("res://scene/chimney_gate.gd")
const PRESENT_SCENE := preload("res://scene/rush_present.tscn")
const MENU_SCENE := preload("res://scene/flight_menu.tscn")
const HUD_SCENE := preload("res://scene/flight_hud.tscn")
const RESULTS_SCENE := preload("res://scene/flight_results.tscn")
const SIZE := Vector2(800, 450)
const GROUND := 416.0
const SANTA_X := 184.0
const GOLD := Color("#ffd782")
const RED := Color("#db3c59")
const INK := Color("#09142d")
const TEAL := Color("#52dcc0")
const SAVE_PATH := "user://sleigh-record.cfg"

class Spark:
	var position: Vector2
	var velocity: Vector2
	var life: float
	var color: Color

var sparks: Array[Spark] = []
var gifts := 0
var shield_time := 0.0
var flash := 0.0
var shake := 0.0

var mode := Mode.MENU
var spawn_timer := Timer.new()
var interface := CanvasLayer.new()
@onready var menu_screen = MENU_SCENE.instantiate()
@onready var result_screen = RESULTS_SCENE.instantiate()
@onready var hud = HUD_SCENE.instantiate()
var gates: Array[Gate] = []
@onready var village = VILLAGE_SCENE.instantiate()
@onready var santa = SLEIGH_SCENE.instantiate()
var time := 0.0
var distance := 0.0
var previous_center := 220.0
var score := 0
var best := 0
var record := false
var entered := 0.0
var effects: Dictionary = {}
var music: AudioStreamPlayer
var muted := false

func _ready() -> void:
	get_window().title = "Flappy Santa"
	village.z_index = -2
	santa.z_index = -1
	add_child(village)
	add_child(santa)
	spawn_timer.one_shot = true
	spawn_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	add_child(spawn_timer)
	spawn_timer.timeout.connect(spawn_gate)
	add_child(interface)
	interface.add_child(menu_screen)
	interface.add_child(result_screen)
	interface.add_child(hud)
	menu_screen.play_requested.connect(start_run)
	result_screen.play_requested.connect(start_run)
	result_screen.menu_requested.connect(return_to_menu)
	hud.sound_requested.connect(toggle_audio)
	result_screen.hide()
	prepare_audio()
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		best = maxi(0, int(save.get_value("flight", "best", 0)))

func _input(event: InputEvent) -> void:
	# UI buttons can keep focus after a click. Space still belongs to flight.
	if mode == Mode.FLIGHT and event is InputEventKey and event.physical_keycode == KEY_SPACE:
		if event.pressed and not event.echo:
			flap()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_M:
			toggle_audio()
			return
		if event.physical_keycode == KEY_ESCAPE:
			return_to_menu()
			return
		if not event.is_action_pressed("ui_accept"):
			return
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if mode != Mode.FLIGHT:
			return
	elif event is InputEventScreenTouch and event.pressed:
		if mode != Mode.FLIGHT or Rect2(690, 18, 90, 30).has_point((event.position - board_origin()) / board_scale()):
			return
	else:
		return
	if mode == Mode.FLIGHT:
		flap()
	else:
		start_run()

func flap() -> void:
	santa.flap()
	sound("flap")

func return_to_menu() -> void:
	mode = Mode.MENU
	entered = time
	spawn_timer.stop()

func start_run() -> void:
	if mode == Mode.FLIGHT or (mode == Mode.RESULTS and time - entered < 0.35):
		return
	for gate in gates:
		gate.hide()
		gate.queue_free()
	gates.clear()
	sparks.clear()
	gifts = 0
	shield_time = 0.0
	flash = 0.0
	shake = 0.0
	santa.reset_flight()
	spawn_timer.start(0.20)
	previous_center = 220.0
	score = 0
	record = false
	mode = Mode.FLIGHT
	entered = time
	flap()

func finish_run() -> void:
	shake = 0.24
	sound("crash")
	burst(Vector2(SANTA_X, santa.altitude), RED, 18)
	spawn_timer.stop()
	mode = Mode.RESULTS
	entered = time
	if score > best:
		best = score
		record = true
		var save := ConfigFile.new()
		save.set_value("flight", "best", best)
		if save.save(SAVE_PATH) != OK:
			push_warning("The sleigh record could not be saved.")

func spawn_gate() -> void:
	var gate: Gate = GATE_SCENE.instantiate()
	gate.x = SIZE.x + 40.0 if not gates.is_empty() else 535.0
	# Limit adjacent center changes so later gaps remain reachable.
	gate.center = clampf(previous_center + randf_range(-76.0, 76.0), 121.0, 318.0)
	gate.half_gap = maxf(60.0, 89.0 - float(score) * 1.25)
	if gates.is_empty() or randf() < 0.72:
		gate.gift = PRESENT_SCENE.instantiate()
		gate.gift.position = Vector2(0, gate.center)
		gate.add_child(gate.gift)
	previous_center = gate.center
	gate.z_index = -1
	add_child(gate)
	gates.append(gate)
	spawn_timer.start(0.1 if gates.size() == 1 else 277.0 / scroll_speed())

func _physics_process(delta: float) -> void:
	time += delta
	flash = maxf(0, flash - delta)
	shake = maxf(0, shake - delta)
	for i in range(sparks.size() - 1, -1, -1):
		var spark := sparks[i]
		spark.life -= delta
		if spark.life <= 0.0:
			sparks.remove_at(i)
		else:
			spark.position += spark.velocity * delta
			spark.velocity.y += 95 * delta
	if mode == Mode.FLIGHT:
		step_flight(delta)
	elif mode == Mode.MENU:
		distance += 38.0 * delta
	var zoom := board_scale()
	var origin := board_origin() + world_shake(zoom)
	village.update_scroll(time, distance, origin, zoom)
	santa.position = origin + sleigh_position() * zoom
	santa.rotation = -0.12 if mode == Mode.MENU else santa.tilt
	santa.scale = Vector2.ONE * zoom
	for gate in gates:
		gate.visible = mode != Mode.MENU
		gate.position = origin + Vector2(gate.x, 0) * zoom
		gate.scale = Vector2.ONE * zoom
	update_interface(zoom)
	queue_redraw()

func update_interface(zoom: float) -> void:
	interface.offset = board_origin()
	interface.scale = Vector2.ONE * zoom
	var lift := 10.0 * pow(1.0 - clampf((time - entered) / 0.25, 0, 1), 3.0)
	menu_screen.position.y = lift
	result_screen.position.y = lift
	menu_screen.visible = mode == Mode.MENU
	result_screen.visible = mode == Mode.RESULTS
	menu_screen.best = best
	result_screen.best = best
	result_screen.score = score
	result_screen.record = record
	hud.in_flight = mode == Mode.FLIGHT
	hud.score = score
	hud.best = best
	hud.gifts = gifts
	hud.shield_seconds = shield_time
	hud.sound_button.text = "Muted" if muted else "Sound"
	menu_screen.queue_redraw()
	result_screen.queue_redraw()
	hud.queue_redraw()

func sleigh_position() -> Vector2:
	if mode == Mode.MENU:
		return Vector2(176, 204 + sin(time * 3.0) * 7.0)
	return Vector2(SANTA_X, santa.altitude)

func world_shake(zoom: float) -> Vector2:
	return Vector2(sin(time * 139), cos(time * 110)) * shake * zoom * 29.0

func scroll_speed() -> float:
	return minf(300.0, 184.0 + float(score) * 4.0)

func step_flight(delta: float) -> void:
	shield_time = maxf(0, shield_time - delta)
	var speed := scroll_speed()
	distance += speed * delta
	santa.step_flight(delta)
	if santa.altitude < 15.0 or santa.altitude > GROUND - 12.0:
		finish_run()
		return
	for gate in gates:
		gate.x -= speed * delta
		var intersects: bool = santa.overlaps_gate(gate.x - SANTA_X, gate.center, gate.half_gap)
		if is_instance_valid(gate.gift) and absf(gate.x - SANTA_X) < 30.0 and absf(santa.altitude - gate.center) < 24.0:
			gate.gift.hide()
			gate.gift.queue_free()
			gate.gift = null
			sound("gift")
			burst(Vector2(gate.x, gate.center), GOLD, 12)
			if shield_time <= 0.0:
				gifts += 1
				if gifts == 5:
					gifts = 0
					shield_time = 12.0
					sound("shield")
					flash = 0.6
					burst(Vector2(SANTA_X, santa.altitude), TEAL, 27)
		if intersects and not gate.shielded:
			if shield_time > 0.0:
				# Allow Santa to clear this gate after consuming the shield.
				gate.shielded = true
				shield_time = 0.0
				shake = 0.14
				sound("break")
				flash = 0.35
				burst(Vector2(SANTA_X, santa.altitude), TEAL, 23)
			else:
				finish_run()
				return
		if not gate.passed and gate.x + 27.0 < SANTA_X - 18.0:
			gate.passed = true
			score += 1
			sound("score")
	if not gates.is_empty() and gates[0].x < -36.0:
		var expired: Gate = gates.pop_front()
		expired.queue_free()

func burst(point: Vector2, color: Color, count: int) -> void:
	for i in range(count):
		var spark := Spark.new()
		spark.position = point
		spark.velocity = Vector2.RIGHT.rotated(TAU * i / count) * randf_range(35, 115)
		spark.color = color
		spark.life = randf_range(0.24, 0.6)
		sparks.append(spark)

func prepare_audio() -> void:
	var melodies := {
		"flap": [76, 78],
		"score": [79, 83],
		"gift": [76, 83, 88],
		"shield": [72, 76, 79, 84, 88],
		"break": [84, 81, 73],
		"crash": [53, 44, 35],
	}
	for cue: String in melodies:
		var player := AudioStreamPlayer.new()
		player.stream = bell_track(melodies[cue], 0.065 if cue != "crash" else 0.09)
		player.volume_db = -12 if cue == "flap" else -8
		add_child(player)
		effects[cue] = player
	music = AudioStreamPlayer.new()
	# An original bell melody with short rests between phrases.
	music.stream = bell_track([
		72, 76, 79, 83, 81, 79, 76, -1, 74, 77, 81, 84, 83, 81, 77, -1,
		69, 72, 76, 79, 77, 76, 72, -1, 71, 74, 77, 79, 76, 74, 72, -1
	], 0.31)
	music.volume_db = -23
	add_child(music)
	music.finished.connect(loop_music)
	loop_music()

func loop_music() -> void:
	if not muted:
		music.play()

func sound(cue: String) -> void:
	if not muted:
		var player: AudioStreamPlayer = effects[cue]
		player.play()

func toggle_audio() -> void:
	muted = not muted
	if muted:
		music.stop()
		for player: AudioStreamPlayer in effects.values():
			player.stop()
	else:
		loop_music()

func bell_track(notes: Array, seconds_per_note: float) -> AudioStreamWAV:
	const RATE := 22050
	var samples_per_note := roundi(seconds_per_note * RATE)
	var pcm := PackedByteArray()
	pcm.resize(notes.size() * samples_per_note * 2)
	for index in range(notes.size()):
		var note: int = notes[index]
		if note < 0:
			continue
		var hz := 440.0 * pow(2.0, (note - 69) / 12.0)
		for sample in range(samples_per_note):
			var t := float(sample) / RATE
			var progress := t / seconds_per_note
			var envelope := minf(t * 220.0, 1.0) * pow(1.0 - progress, 2.4)
			var phase := TAU * hz * t
			var wave := sin(phase) * 0.71 + sin(phase * 2.01) * 0.19 + sin(phase * 3.01) * 0.10
			pcm.encode_s16(2 * (index * samples_per_note + sample), roundi(wave * envelope * 14000))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = pcm
	return stream

func board_scale() -> float:
	var viewport_size := get_viewport_rect().size
	return minf(viewport_size.x / SIZE.x, viewport_size.y / SIZE.y)

func board_origin() -> Vector2:
	return (get_viewport_rect().size - SIZE * board_scale()) * 0.5

func block(x: float, y: float, width: float, height: float, color: Color) -> void:
	draw_rect(Rect2(x, y, width, height), color)

func _draw() -> void:
	var zoom := board_scale()
	var origin := board_origin()
	var scene_origin := origin + world_shake(zoom)
	draw_set_transform(scene_origin, 0, Vector2.ONE * zoom)
	for spark in sparks:
		block(roundf(spark.position.x), roundf(spark.position.y), 3, 3, Color(spark.color, spark.life * 1.6))
	var sleigh := sleigh_position()
	if shield_time > 0.0 or flash > 0.0:
		var glow := 0.16 + flash * 0.28
		draw_circle(sleigh, 34.0 + sin(time * 7.0) * 2.0, Color(0.35, 1, 0.78, glow))
		draw_arc(sleigh, 31.0 + sin(time * 7.0) * 2.0, 0, TAU, 32, Color(0.53, 1, 0.86, 0.7), 2, true)
	draw_set_transform(origin, 0, Vector2.ONE * zoom)
	# Clip the scrolling world to the logical playfield when the window resizes.
	draw_set_transform(Vector2.ZERO)
	var view := get_viewport_rect().size
	block(0, 0, origin.x, view.y, INK)
	block(view.x - origin.x, 0, origin.x, view.y, INK)
	block(0, 0, view.x, origin.y, INK)
	block(0, view.y - origin.y, view.x, origin.y, INK)
