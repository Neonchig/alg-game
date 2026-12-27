extends Control

var status_label: Label
var back_button: Button

var main_theme: Theme = preload("res://themes/main.tres")
var points: PackedVector2Array = []
var is_drawing = false
var center_point: Vector2
var best_score = 0.0

func _ready() -> void:
	var screen_size = get_viewport_rect().size
	center_point = screen_size / 2.0
	
	status_label = Label.new()
	status_label.theme = main_theme
	status_label.add_theme_font_size_override("font_size", 30)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.position = Vector2(240, 32)
	status_label.size = Vector2(screen_size.x - 480, 60)
	status_label.text = "Зажми ЛКМ и нарисуй круг вокруг точки"
	add_child(status_label)
	
	back_button = Button.new()
	back_button.theme = main_theme
	back_button.text = "<- Назад"
	back_button.position = Vector2(32, 32)
	back_button.size = Vector2(180, 56)
	back_button.pressed.connect(_on_back_pressed)
	add_child(back_button)
	
	queue_redraw()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/select.tscn")

func _get_reaction(acc: float) -> String:
	if acc >= 96.0:
		return "Да ты циркуль во плоти!"
	elif acc >= 90.0:
		return "Огонь! Почти шедевр!"
	elif acc >= 80.0:
		return "Очень неплохо, глаз-алмаз!"
	elif acc >= 65.0:
		return "Сойдёт, но рука дрогнула. Старайся!"
	elif acc >= 45.0:
		return "Больше похоже на картошку..."
	else:
		return "Ужасно! Это вообще что за амеба?!"

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_on_back_pressed()
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if back_button.get_global_rect().has_point(event.position):
				return
			points.clear()
			is_drawing = true
			status_label.text = "Рисуй..."
			points.append(event.position)
		else:
			if is_drawing:
				is_drawing = false
				calculate_score()
		queue_redraw()
		
	elif event is InputEventMouseMotion and is_drawing:
		points.append(event.position)
		queue_redraw()

func calculate_score() -> void:
	if points.size() < 20:
		status_label.text = "Слишком короткая линия! Попробуй ещё раз"
		return

	var sum_r = 0.0
	for p in points:
		sum_r += p.distance_to(center_point)
	var avg_r = sum_r / points.size()

	if avg_r < 40.0:
		status_label.text = "Слишком маленький круг! Не мельчи"
		return

	var error_sum = 0.0
	for p in points:
		error_sum += abs(p.distance_to(center_point) - avg_r)
	var avg_error = error_sum / points.size()

	var gap = points[0].distance_to(points[points.size() - 1])
	var gap_penalty = max(0.0, (gap - 25.0) / avg_r) * 40.0

	var total_angle = 0.0
	for i in range(1, points.size()):
		var v1 = points[i - 1] - center_point
		var v2 = points[i] - center_point
		total_angle += v1.angle_to(v2)
	var angle_penalty = abs(TAU - abs(total_angle)) * 15.0

	var accuracy = 100.0 - (avg_error / avg_r) * 120.0 - gap_penalty - angle_penalty
	accuracy = clamp(accuracy, 0.0, 99.9)
	
	if accuracy > best_score:
		best_score = accuracy
	
	var comment = _get_reaction(accuracy)
	status_label.text = "%s (%.1f%% | Рекорд: %.1f%%)" % [comment, accuracy, best_score]

func _draw() -> void:
	draw_circle(center_point, 8.0, Color.BLACK)
	
	if not is_drawing and points.size() >= 20:
		var sum_r = 0.0
		for p in points: sum_r += p.distance_to(center_point)
		draw_arc(center_point, sum_r / points.size(), 0, TAU, 64, Color(0.1, 0.7, 0.3, 0.35), 3.0)

	if points.size() > 1:
		draw_polyline(points, Color.BLACK, 4.0, true)
