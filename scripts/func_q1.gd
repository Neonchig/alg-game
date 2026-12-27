extends Control

var status_label: Label
var formula_label: Label
var back_button: Button
var next_button: Button

var main_theme: Theme = preload("res://themes/main.tres")
var custom_font: Font = preload("res://static/FeatureMono-Regular.ttf")

# 20 базовых и сдвинутых функций для разминки
var bank = [
	{"text": "y = x", "fn": func(x): return x},
	{"text": "y = -x", "fn": func(x): return -x},
	{"text": "y = x + 2", "fn": func(x): return x + 2.0},
	{"text": "y = -x + 2", "fn": func(x): return -x + 2.0},
	{"text": "y = 2x - 1", "fn": func(x): return 2.0 * x - 1.0},
	{"text": "y = -2x + 1", "fn": func(x): return -2.0 * x + 1.0},
	{"text": "y = 0.5x + 1", "fn": func(x): return 0.5 * x + 1.0},
	{"text": "y = -0.5x - 1", "fn": func(x): return -0.5 * x - 1.0},
	{"text": "y = x²", "fn": func(x): return x * x},
	{"text": "y = -x²", "fn": func(x): return -x * x},
	{"text": "y = x² - 2", "fn": func(x): return x * x - 2.0},
	{"text": "y = -x² + 3", "fn": func(x): return -x * x + 3.0},
	{"text": "y = (x - 2)²", "fn": func(x): return pow(x - 2.0, 2)},
	{"text": "y = (x + 2)² - 1", "fn": func(x): return pow(x + 2.0, 2) - 1.0},
	{"text": "y = |x|", "fn": func(x): return abs(x)},
	{"text": "y = |x| - 2", "fn": func(x): return abs(x) - 2.0},
	{"text": "y = -|x| + 3", "fn": func(x): return -abs(x) + 3.0},
	{"text": "y = |x - 2|", "fn": func(x): return abs(x - 2.0)},
	{"text": "y = √x", "fn": func(x): return sqrt(x) if x >= 0.0 else NAN},
	{"text": "y = √(x + 2) - 1", "fn": func(x): return sqrt(x + 2.0) - 1.0 if x >= -2.0 else NAN}
]

var deck = []
var current_item = {}
var drawn_points: PackedVector2Array = []
var is_drawing = false
var is_scored = false

var graph_center := Vector2.ZERO
var grid_scale = 48.0
var half_w = 384.0
var half_h = 264.0

func _ready() -> void:
	var screen_size = get_viewport_rect().size
	var cx = screen_size.x / 2.0
	graph_center = Vector2(cx, 480.0)
	
	back_button = Button.new()
	back_button.theme = main_theme
	back_button.text = "<- Назад"
	back_button.position = Vector2(32, 32)
	back_button.size = Vector2(180, 56)
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/select.tscn"))
	add_child(back_button)
	
	status_label = Label.new()
	status_label.theme = main_theme
	status_label.add_theme_font_size_override("font_size", 30)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.position = Vector2(240, 32)
	status_label.size = Vector2(screen_size.x - 480, 56)
	add_child(status_label)
	
	formula_label = Label.new()
	formula_label.theme = main_theme
	formula_label.add_theme_font_size_override("font_size", 46)
	formula_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	formula_label.position = Vector2(200, 110)
	formula_label.size = Vector2(screen_size.x - 400, 65)
	add_child(formula_label)
	
	next_button = Button.new()
	next_button.theme = main_theme
	next_button.text = "Следующий график ->"
	next_button.position = Vector2(cx - 165, 810)
	next_button.size = Vector2(330, 60)
	next_button.visible = false
	next_button.pressed.connect(_next_round)
	add_child(next_button)
	
	_next_round()

func _next_round() -> void:
	drawn_points.clear()
	is_drawing = false
	is_scored = false
	next_button.visible = false
	
	if deck.is_empty():
		deck = bank.duplicate()
		deck.shuffle()
	current_item = deck.pop_back()
	
	formula_label.text = current_item["text"]
	status_label.text = "Зажми ЛКМ и нарисуй график этой функции на сетке"
	queue_redraw()

func _get_graph_rect() -> Rect2:
	return Rect2(graph_center.x - half_w, graph_center.y - half_h, half_w * 2, half_h * 2)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/select.tscn")
		return

	var rect = _get_graph_rect()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if back_button.get_global_rect().has_point(event.position):
				return
			if next_button.visible and next_button.get_global_rect().has_point(event.position):
				return
			if rect.has_point(event.position):
				drawn_points.clear()
				is_drawing = true
				is_scored = false
				next_button.visible = false
				status_label.text = "Рисуй график..."
				drawn_points.append(event.position)
				queue_redraw()
		else:
			if is_drawing:
				is_drawing = false
				_evaluate_drawing()
				queue_redraw()
				
	elif event is InputEventMouseMotion and is_drawing:
		if rect.has_point(event.position):
			drawn_points.append(event.position)
			queue_redraw()

func _evaluate_drawing() -> void:
	if drawn_points.size() < 15:
		status_label.text = "Слишком короткая линия! Проведи график через всю сетку"
		return
		
	var fn: Callable = current_item["fn"]
	var total_err = 0.0
	var valid_samples = 0
	var min_gx = INF
	var max_gx = -INF
	
	for pt in drawn_points:
		var gx = (pt.x - graph_center.x) / grid_scale
		var gy = (graph_center.y - pt.y) / grid_scale
		var true_y = fn.call(gx)
		
		if not is_nan(true_y) and not is_inf(true_y):
			total_err += abs(gy - true_y)
			valid_samples += 1
			min_gx = min(min_gx, gx)
			max_gx = max(max_gx, gx)
			
	if valid_samples < 10:
		status_label.text = "График не существует в этой области! Попробуй ещё раз"
		return
		
	var span = max_gx - min_gx
	if span < 3.5:
		status_label.text = "Нарисуй график пошире (захвати больше значений X)!"
		return
		
	var avg_err = total_err / valid_samples
	var accuracy = clamp(100.0 - avg_err * 38.0, 0.0, 99.9)
	
	is_scored = true
	next_button.visible = true
	var grade = "Идеально!" if accuracy >= 88.0 else ("Отлично!" if accuracy >= 75.0 else "Неплохо!")
	status_label.text = "%s Точность: %.1f%% (зелёный — эталон)" % [grade, accuracy]

func _draw() -> void:
	var rect = _get_graph_rect()
	draw_rect(rect, Color.WHITE, true)
	draw_rect(rect, Color.BLACK, false, 3.0)
	
	for gx in range(-7, 8):
		var px = graph_center.x + gx * grid_scale
		draw_line(Vector2(px, rect.position.y), Vector2(px, rect.end.y), Color(0, 0, 0, 0.14), 1.0)
		if gx != 0:
			draw_string(custom_font, Vector2(px - 8, graph_center.y + 22), str(gx), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.BLACK)
	for gy in range(-5, 6):
		var py = graph_center.y - gy * grid_scale
		draw_line(Vector2(rect.position.x, py), Vector2(rect.end.x, py), Color(0, 0, 0, 0.14), 1.0)
		if gy != 0:
			draw_string(custom_font, Vector2(graph_center.x + 8, py + 6), str(gy), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.BLACK)

	draw_line(Vector2(rect.position.x, graph_center.y), Vector2(rect.end.x, graph_center.y), Color.BLACK, 2.5)
	draw_line(Vector2(graph_center.x, rect.position.y), Vector2(graph_center.x, rect.end.y), Color.BLACK, 2.5)
	
	if is_scored and not current_item.is_empty():
		var fn: Callable = current_item["fn"]
		var seg := PackedVector2Array()
		var x = -7.8
		while x <= 7.8:
			var y = fn.call(x)
			if not is_nan(y) and not is_inf(y) and abs(y) <= 5.4:
				seg.append(Vector2(graph_center.x + x * grid_scale, graph_center.y - y * grid_scale))
			else:
				if seg.size() > 1:
					draw_polyline(seg, Color(0.1, 0.7, 0.3, 0.75), 5.0, true)
				seg.clear()
			x += 0.05
		if seg.size() > 1:
			draw_polyline(seg, Color(0.1, 0.7, 0.3, 0.75), 5.0, true)
			
	if drawn_points.size() > 1:
		draw_polyline(drawn_points, Color.ROYAL_BLUE, 4.5, true)
