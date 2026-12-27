extends Control

var status_label: Label
var stats_label: Label
var back_button: Button
var left_btn: Button
var right_btn: Button

var main_theme: Theme = preload("res://themes/main.tres")

var pairs = [
	[{"t": "2√3", "v": 2 * sqrt(3)}, {"t": "√13", "v": sqrt(13)}],
	[{"t": "π", "v": PI}, {"t": "22 / 7", "v": 22.0 / 7.0}],
	[{"t": "3√2", "v": 3 * sqrt(2)}, {"t": "2√5", "v": 2 * sqrt(5)}],
	[{"t": "√7 + √3", "v": sqrt(7) + sqrt(3)}, {"t": "√10 + √2", "v": sqrt(10) + sqrt(2)}],
	[{"t": "e", "v": exp(1.0)}, {"t": "√7.5", "v": sqrt(7.5)}],
	[{"t": "5√2", "v": 5 * sqrt(2)}, {"t": "7", "v": 7.0}],
	[{"t": "√15 - 1", "v": sqrt(15) - 1.0}, {"t": "3", "v": 3.0}],
	[{"t": "2π", "v": 2 * PI}, {"t": "√40", "v": sqrt(40)}],
	[{"t": "4√3", "v": 4 * sqrt(3)}, {"t": "7", "v": 7.0}],
	[{"t": "√2 + √3", "v": sqrt(2) + sqrt(3)}, {"t": "π", "v": PI}]
]

var current_left = {}
var current_right = {}
var score = 0
var streak = 0
var timer = 30.0
var max_time = 30.0
var is_playing = false

func _ready() -> void:
	var screen_size = get_viewport_rect().size
	var cx = screen_size.x / 2.0
	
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
	
	stats_label = Label.new()
	stats_label.theme = main_theme
	stats_label.add_theme_font_size_override("font_size", 28)
	stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_label.position = Vector2(200, 120)
	stats_label.size = Vector2(screen_size.x - 400, 50)
	add_child(stats_label)
	
	left_btn = Button.new()
	left_btn.theme = main_theme
	left_btn.add_theme_font_size_override("font_size", 52)
	left_btn.position = Vector2(cx - 460, 280)
	left_btn.size = Vector2(400, 320)
	left_btn.pressed.connect(func(): _check_answer(true))
	add_child(left_btn)
	
	right_btn = Button.new()
	right_btn.theme = main_theme
	right_btn.add_theme_font_size_override("font_size", 52)
	right_btn.position = Vector2(cx + 60, 280)
	right_btn.size = Vector2(400, 320)
	right_btn.pressed.connect(func(): _check_answer(false))
	add_child(right_btn)
	
	_start_game()

func _start_game() -> void:
	score = 0
	streak = 0
	max_time = 30.0
	is_playing = true
	_next_pair()

func _next_pair() -> void:
	var pair = pairs[randi() % pairs.size()].duplicate()
	pair.shuffle()
	current_left = pair[0]
	current_right = pair[1]
	
	left_btn.text = current_left["t"]
	right_btn.text = current_right["t"]
	timer = max_time
	status_label.text = "Какое число БОЛЬШЕ? Выбирай!"

func _process(delta: float) -> void:
	if not is_playing:
		return
	timer -= delta
	if timer <= 0:
		timer = 0
		_game_over("Время вышло!")
	stats_label.text = "Осталось: %.1f с   |   Счёт: %d   |   Серия: %d" % [timer, score, streak]

func _format_diff(v1: float, v2: float) -> String:
	var s1 = "%.6f" % v1
	var s2 = "%.6f" % v2
	
	var dot_idx = s1.find(".")
	var diff_idx = 0
	for i in range(min(s1.length(), s2.length())):
		if s1[i] != s2[i]:
			diff_idx = i
			break
			
	var end_idx = max(dot_idx + 3, diff_idx + 2)
	end_idx = min(end_idx, min(s1.length(), s2.length()))
	
	var f1 = s1.substr(0, diff_idx) + "[" + s1[diff_idx] + "]" + s1.substr(diff_idx + 1, end_idx - diff_idx - 1)
	var f2 = s2.substr(0, diff_idx) + "[" + s2[diff_idx] + "]" + s2.substr(diff_idx + 1, end_idx - diff_idx - 1)
	
	if diff_idx < dot_idx:
		f1 = f1.rstrip("0").rstrip(".")
		f2 = f2.rstrip("0").rstrip(".")
		
	return "%s против %s" % [f1, f2]

func _check_answer(chose_left: bool) -> void:
	if not is_playing:
		_start_game()
		return
		
	var left_is_bigger = current_left["v"] > current_right["v"]
	if chose_left == left_is_bigger:
		score += 10 + streak * 2
		streak += 1
		_next_pair()
	else:
		_game_over("Ошибка! " + _format_diff(current_left["v"], current_right["v"]))

func _game_over(reason: String) -> void:
	is_playing = false
	status_label.text = "%s  |  Счёт: %d" % [reason, score]
	left_btn.text = "Играть\nснова"
	right_btn.text = "Играть\nснова"

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/select.tscn")
