extends Control

var status_label: Label
var timer_label: Label
var expr_label: Label
var back_button: Button
var next_button: Button

var main_theme: Theme = preload("res://themes/main.tres")
var custom_font: Font = preload("res://static/FeatureMono-Regular.ttf")

var tasks = [
	{"text": "√2", "val": sqrt(2.0)},
	{"text": "√3", "val": sqrt(3.0)},
	{"text": "√5", "val": sqrt(5.0)},
	{"text": "√7", "val": sqrt(7.0)},
	{"text": "√10", "val": sqrt(10.0)},
	{"text": "√15", "val": sqrt(15.0)},
	{"text": "√21", "val": sqrt(21.0)},
	{"text": "π", "val": PI},
	{"text": "π + 1", "val": PI + 1.0},
	{"text": "e", "val": exp(1.0)},
	{"text": "2√2", "val": 2.0 * sqrt(2.0)},
	{"text": "√18", "val": sqrt(18.0)},
	{"text": "(√5 + 1) / 2", "val": (sqrt(5.0) + 1.0) / 2.0}
]

var line_start_x = 260.0
var line_end_x = 1660.0
var line_y = 580.0
var min_val = 1.0
var max_val = 5.0

var current_task = {}
var guess_x = 0.0
var has_guessed = false
var timed_out = false
var time_left = 30.0

func _ready() -> void:
	var screen_size = get_viewport_rect().size
	var cx = screen_size.x / 2.0
	line_start_x = 240.0
	line_end_x = screen_size.x - 240.0
	
	back_button = Button.new()
	back_button.theme = main_theme
	back_button.text = "<- Назад"
	back_button.position = Vector2(32, 32)
	back_button.size = Vector2(180, 56)
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/select.tscn"))
	add_child(back_button)
	
	status_label = Label.new()
	status_label.theme = main_theme
	status_label.add_theme_font_size_override("font_size", 32)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.position = Vector2(240, 32)
	status_label.size = Vector2(screen_size.x - 480, 60)
	add_child(status_label)
	
	timer_label = Label.new()
	timer_label.theme = main_theme
	timer_label.add_theme_font_size_override("font_size", 28)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.position = Vector2(200, 105)
	timer_label.size = Vector2(screen_size.x - 400, 45)
	add_child(timer_label)
	
	expr_label = Label.new()
	expr_label.theme = main_theme
	expr_label.add_theme_font_size_override("font_size", 64)
	expr_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	expr_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	expr_label.position = Vector2(200, 190)
	expr_label.size = Vector2(screen_size.x - 400, 140)
	add_child(expr_label)
	
	next_button = Button.new()
	next_button.theme = main_theme
	next_button.text = "Дальше ->"
	next_button.position = Vector2(cx - 110, 760)
	next_button.size = Vector2(220, 60)
	next_button.visible = false
	next_button.pressed.connect(_start_round)
	add_child(next_button)
	
	_start_round()

func _start_round() -> void:
	has_guessed = false
	timed_out = false
	time_left = 30.0
	next_button.visible = false
	
	var variant = randi_range(0, 2)
	
	if variant == 0:
		var a = randi_range(4, 16)
		var b = randi_range(1, 4)
		var c = randi_range(2, 3)
		current_task = {
			"text": "(√%d + %d) / %d" % [a, b, c],
			"val": (sqrt(a) + b) / c
		}
	elif variant == 1:
		var a = randf_range(1, 1.5)
		var b = randf_range(1, 2.14)
		current_task = {
			"text": "%.1fπ - %d" % [a, b],
			"val": (a * PI - b)
		}
	elif variant == 2:
		var a = randi_range(1, 2)
		var b = randf_range(0.7, 1.7)
		current_task = {
			"text": "%de - %.1f" % [a, b],
			"val": a * exp(1.0) - b
		}
	status_label.text = "Кликни на координатную прямую там, где находится число"
	expr_label.text = current_task["text"]
	queue_redraw()

func _process(delta: float) -> void:
	if has_guessed:
		return
	time_left -= delta
	if time_left <= 0:
		time_left = 0
		has_guessed = true
		timed_out = true
		next_button.visible = true
		status_label.text = "Время вышло! Точное значение: %.3f" % current_task["val"]
		queue_redraw()
	timer_label.text = "Осталось времени: %.1f с" % time_left

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/select.tscn")
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if back_button.get_global_rect().has_point(event.position):
			return
		if next_button.visible and next_button.get_global_rect().has_point(event.position):
			return
		if not has_guessed and abs(event.position.y - line_y) < 120.0:
			guess_x = clamp(event.position.x, line_start_x, line_end_x)
			has_guessed = true
			next_button.visible = true
			
			var guessed_val = min_val + ((guess_x - line_start_x) / (line_end_x - line_start_x)) * (max_val - min_val)
			var true_val = current_task["val"]
			var err = abs(guessed_val - true_val)
			var accuracy = clamp(100.0 - (err / 2.0) * 100.0, 0.0, 100.0)
			status_label.text = "Точность: %.1f%%  (Твой ответ: %.2f | Точно: %.3f)" % [accuracy, guessed_val, true_val]
			queue_redraw()

func _draw() -> void:
	draw_line(Vector2(line_start_x - 30, line_y), Vector2(line_end_x + 40, line_y), Color.BLACK, 4.0)
	draw_line(Vector2(line_end_x + 40, line_y), Vector2(line_end_x + 20, line_y - 12), Color.BLACK, 4.0)
	draw_line(Vector2(line_end_x + 40, line_y), Vector2(line_end_x + 20, line_y + 12), Color.BLACK, 4.0)
	
	for step in range(9):
		var frac = float(step) / 8.0
		var x = lerp(line_start_x, line_end_x, frac)
		var is_whole = (step % 2 == 0)
		var tick_h = 20.0 if is_whole else 10.0
		draw_line(Vector2(x, line_y - tick_h), Vector2(x, line_y + tick_h), Color.BLACK, 3.0 if is_whole else 2.0)
		if is_whole:
			var num = int(min_val + step / 2)
			draw_string(custom_font, Vector2(x - 10, line_y + 52), str(num), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.BLACK)

	if has_guessed:
		var true_val = current_task["val"]
		var true_x = lerp(line_start_x, line_end_x, (true_val - min_val) / (max_val - min_val))
		
		if not timed_out:
			draw_line(Vector2(guess_x, line_y), Vector2(true_x, line_y), Color.CRIMSON, 6.0)
			draw_circle(Vector2(guess_x, line_y), 10.0, Color.CRIMSON)
		draw_circle(Vector2(true_x, line_y), 10.0, Color.FOREST_GREEN)
