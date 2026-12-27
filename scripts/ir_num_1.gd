extends Control

var status_label: Label
var stats_label: Label
var expr_label: Label
var explain_label: Label
var back_button: Button
var rat_btn: Button
var irrat_btn: Button

var main_theme: Theme = preload("res://themes/main.tres")

var questions = [
	{"expr": "√12 / √3", "is_rat": true, "why": "√12 / √3 = √(12/3) = √4 = 2 — рациональное число"},
	{"expr": "(√5 - 1)(√5 + 1)", "is_rat": true, "why": "По формуле разности квадратов: 5 - 1 = 4 — рациональное"},
	{"expr": "0.(3)", "is_rat": true, "why": "Любая бесконечная периодическая дробь равна обыкновенной (1/3)"},
	{"expr": "sin 30°", "is_rat": true, "why": "sin 30° = 0.5 — рациональное число"},
	{"expr": "sin 45°", "is_rat": false, "why": "sin 45° = √2 / 2 — содержит неустранимый корень"},
	{"expr": "(√2 + √8)²", "is_rat": true, "why": "(√2 + 2√2)² = (3√2)² = 18 — рациональное число"},
	{"expr": "π - 3.14", "is_rat": false, "why": "π — бесконечная непериодическая дробь, вычитание 3.14 не делает её конечной"},
	{"expr": "√0.04", "is_rat": true, "why": "√0.04 = 0.2 — рациональное число"},
	{"expr": "√0.4", "is_rat": false, "why": "√0.4 = 2 / √10 — корень не извлекается нацело"},
	{"expr": "22 / 7", "is_rat": true, "why": "Это обыкновенная дробь (приближение π), любое отношение целых чисел рационально"},
	{"expr": "√3 · √27", "is_rat": true, "why": "√3 · √27 = √81 = 9 — рациональное число"},
	{"expr": "√2 + √3", "is_rat": false, "why": "Сумма двух разных квадратных корней иррациональна"},
	{"expr": "cos 60° + tg 45°", "is_rat": true, "why": "0.5 + 1 = 1.5 — рациональное число"},
	{"expr": "(1 + √3)² - 2√3", "is_rat": true, "why": "1 + 2√3 + 3 - 2√3 = 4 — корни взаимно уничтожаются!"},
	{"expr": "e²", "is_rat": false, "why": "Число Эйлера e трансцендентно, его квадрат также иррационален"},
	{"expr": "∛(-27)", "is_rat": true, "why": "Кубический корень из -27 равен -3 — рациональное число"}
]

var deck = []
var current_q = {}
var score = 0
var streak = 0
var time_left = 30.0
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
	stats_label.add_theme_font_size_override("font_size", 26)
	stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_label.position = Vector2(200, 105)
	stats_label.size = Vector2(screen_size.x - 400, 45)
	add_child(stats_label)
	
	expr_label = Label.new()
	expr_label.theme = main_theme
	expr_label.add_theme_font_size_override("font_size", 64)
	expr_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	expr_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	expr_label.position = Vector2(150, 190)
	expr_label.size = Vector2(screen_size.x - 300, 150)
	add_child(expr_label)
	
	explain_label = Label.new()
	explain_label.theme = main_theme
	explain_label.add_theme_font_size_override("font_size", 24)
	explain_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	explain_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explain_label.position = Vector2(200, 360)
	explain_label.size = Vector2(screen_size.x - 400, 80)
	add_child(explain_label)
	
	rat_btn = Button.new()
	rat_btn.theme = main_theme
	rat_btn.add_theme_font_size_override("font_size", 36)
	rat_btn.position = Vector2(cx - 460, 490)
	rat_btn.size = Vector2(410, 220)
	rat_btn.pressed.connect(func(): _answer(true))
	add_child(rat_btn)
	
	irrat_btn = Button.new()
	irrat_btn.theme = main_theme
	irrat_btn.add_theme_font_size_override("font_size", 36)
	irrat_btn.position = Vector2(cx + 50, 490)
	irrat_btn.size = Vector2(410, 220)
	irrat_btn.pressed.connect(func(): _answer(false))
	add_child(irrat_btn)
	
	_start_game()

func _start_game() -> void:
	score = 0
	streak = 0
	time_left = 30.0
	is_playing = true
	explain_label.text = "Набери максимум очков"
	rat_btn.text = "Рациональное\n( Q )"
	irrat_btn.text = "Иррациональное\n( I )"
	_next_question()

func _next_question() -> void:
	if deck.is_empty():
		deck = questions.duplicate()
		deck.shuffle()
	current_q = deck.pop_back()
	expr_label.text = current_q["expr"]
	status_label.text = "Какое это число?"

func _process(delta: float) -> void:
	if not is_playing:
		return
	time_left -= delta
	if time_left <= 0:
		time_left = 0
		is_playing = false
		status_label.text = "Время вышло! Итоговый счёт: %d" % score
		expr_label.text = "Конец раунда"
		rat_btn.text = "Сыграть\nещё раз"
		irrat_btn.text = "Сыграть\nещё раз"
	stats_label.text = "Время: %.1f с   |   Очки: %d   |   Серия: %d" % [time_left, score, streak]

func _answer(chose_rat: bool) -> void:
	if not is_playing:
		_start_game()
		return
		
	if chose_rat == current_q["is_rat"]:
		score += 10 + streak * 5
		streak += 1
		explain_label.text = "Верно! " + current_q["why"]
	else:
		streak = 0
		score = max(0, score - 5)
		explain_label.text = "Ошибка (-5 очков)! " + current_q["why"]
	_next_question()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_tree().change_scene_to_file("res://scenes/select.tscn")
		elif event.keycode == KEY_LEFT:
			_answer(true)
		elif event.keycode == KEY_RIGHT:
			_answer(false)
