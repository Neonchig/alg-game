extends Control

var status_label: Label
var formula_label: Label
var back_button: Button
var next_button: Button

var main_theme: Theme = preload("res://themes/main.tres")
var custom_font: Font = preload("res://static/FeatureMono-Regular.ttf")

var a_vals = [-2.0, -1.0, -0.5, 0.5, 1.0, 2.0]
var a_idx = 4
var h_val = 0
var k_val = 0

var targets: Array[Vector2] = []
var targets_hit: Array[bool] = [false, false, false]
var level_won = false

var current_level = 1
const MAX_LEVELS = 10

var graph_center := Vector2.ZERO
var grid_scale = 48.0

func _ready() -> void:
	var screen_size = get_viewport_rect().size
	var cx = screen_size.x / 2.0
	graph_center = Vector2(cx, 410.0)
	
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
	formula_label.add_theme_font_size_override("font_size", 38)
	formula_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	formula_label.position = Vector2(200, 92)
	formula_label.size = Vector2(screen_size.x - 400, 50)
	add_child(formula_label)
	
	_create_param_control("Коэф. a", cx - 420, 715, func(): _change_a(-1), func(): _change_a(1))
	_create_param_control("Сдвиг X (h)", cx - 120, 715, func(): _change_h(-1), func(): _change_h(1))
	_create_param_control("Сдвиг Y (k)", cx + 180, 715, func(): _change_k(-1), func(): _change_k(1))
	
	next_button = Button.new()
	next_button.theme = main_theme
	next_button.position = Vector2(cx - 180, 860)
	next_button.size = Vector2(360, 60)
	next_button.visible = false
	next_button.pressed.connect(_on_next_pressed)
	add_child(next_button)
	
	current_level = 1
	_generate_level()

func _create_param_control(title: String, x_pos: float, y_pos: float, on_minus: Callable, on_plus: Callable) -> void:
	var lbl = Label.new()
	lbl.theme = main_theme
	lbl.text = title
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.position = Vector2(x_pos, y_pos)
	lbl.size = Vector2(240, 35)
	add_child(lbl)
	
	var btn_minus = Button.new()
	btn_minus.theme = main_theme
	btn_minus.text = "-"
	btn_minus.add_theme_font_size_override("font_size", 34)
	btn_minus.position = Vector2(x_pos + 25, y_pos + 42)
	btn_minus.size = Vector2(85, 65)
	btn_minus.pressed.connect(on_minus)
	add_child(btn_minus)
	
	var btn_plus = Button.new()
	btn_plus.theme = main_theme
	btn_plus.text = "+"
	btn_plus.add_theme_font_size_override("font_size", 34)
	btn_plus.position = Vector2(x_pos + 130, y_pos + 42)
	btn_plus.size = Vector2(85, 65)
	btn_plus.pressed.connect(on_plus)
	add_child(btn_plus)

func _on_next_pressed() -> void:
	if current_level >= MAX_LEVELS:
		current_level = 1
	else:
		current_level += 1
	_generate_level()

func _generate_level() -> void:
	level_won = false
	next_button.visible = false
	
	var target_a = a_vals[randi() % a_vals.size()]
	var target_h = randi_range(-4, 4)
	var target_k = randi_range(-3, 3)
	
	targets.clear()
	var xs = [-2, 0, 2]
	for dx in xs:
		var tx = clamp(target_h + dx, -6, 6)
		var ty = target_a * pow(tx - target_h, 2) + target_k
		if abs(ty) > 4.5:
			tx = target_h + (1 if dx > 0 else -1)
			ty = target_a * pow(tx - target_h, 2) + target_k
		targets.append(Vector2(tx, ty))
		
	a_idx = 4
	h_val = 0
	k_val = 0
	if target_a == 1.0 and target_h == 0 and target_k == 0:
		h_val = 2
		
	_update_graph()

func _change_a(delta: int) -> void:
	if level_won: return
	a_idx = clamp(a_idx + delta, 0, a_vals.size() - 1)
	_update_graph()

func _change_h(delta: int) -> void:
	if level_won: return
	h_val = clamp(h_val + delta, -6, 6)
	_update_graph()

func _change_k(delta: int) -> void:
	if level_won: return
	k_val = clamp(k_val + delta, -4, 4)
	_update_graph()

func _update_graph() -> void:
	var a = a_vals[a_idx]
	var h_str = "x" if h_val == 0 else ("(x - %d)" % h_val if h_val > 0 else "(x + %d)" % abs(h_val))
	var k_str = "" if k_val == 0 else (" + %d" % k_val if k_val > 0 else " - %d" % abs(k_val))
	var a_str = "" if a == 1.0 else ("-" if a == -1.0 else str(a))
	formula_label.text = "y = %s%s²%s" % [a_str, h_str, k_str]
	
	var hit_count = 0
	for i in range(targets.size()):
		var t = targets[i]
		var curve_y = a * pow(t.x - h_val, 2) + k_val
		targets_hit[i] = abs(curve_y - t.y) < 0.15
		if targets_hit[i]:
			hit_count += 1
			
	if hit_count == targets.size() and not level_won:
		level_won = true
		next_button.visible = true
		if current_level >= MAX_LEVELS:
			status_label.text = "ПОБЕДА! Все 10 уровней пройдены!"
			next_button.text = "Пройти заново (1/10)"
		else:
			status_label.text = "Уровень %d/10 пройден! Отлично!" % current_level
			next_button.text = "Следующий (%d/10) ->" % (current_level + 1)
	elif not level_won:
		status_label.text = "Уровень %d из %d  |  Попаданий: %d из 3" % [current_level, MAX_LEVELS, hit_count]
		
	queue_redraw()

func _draw() -> void:
	var half_w = 384.0
	var half_h = 240.0
	var rect = Rect2(graph_center.x - half_w, graph_center.y - half_h, half_w * 2, half_h * 2)
	
	draw_rect(rect, Color.WHITE, true)
	draw_rect(rect, Color.BLACK, false, 3.0)
	
	for gx in range(-7, 8):
		var px = graph_center.x + gx * grid_scale
		draw_line(Vector2(px, rect.position.y), Vector2(px, rect.end.y), Color(0, 0, 0, 0.12), 1.0)
		if gx != 0 and gx % 2 == 0:
			draw_string(custom_font, Vector2(px - 8, graph_center.y + 22), str(gx), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.BLACK)
	for gy in range(-4, 5):
		var py = graph_center.y - gy * grid_scale
		draw_line(Vector2(rect.position.x, py), Vector2(rect.end.x, py), Color(0, 0, 0, 0.12), 1.0)
		if gy != 0 and gy % 2 == 0:
			draw_string(custom_font, Vector2(graph_center.x + 8, py + 6), str(gy), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.BLACK)

	draw_line(Vector2(rect.position.x, graph_center.y), Vector2(rect.end.x, graph_center.y), Color.BLACK, 2.5)
	draw_line(Vector2(graph_center.x, rect.position.y), Vector2(graph_center.x, rect.end.y), Color.BLACK, 2.5)
	
	var a = a_vals[a_idx]
	var seg := PackedVector2Array()
	var x = -7.8
	while x <= 7.8:
		var y = a * pow(x - h_val, 2) + k_val
		if abs(y) <= 4.9:
			seg.append(Vector2(graph_center.x + x * grid_scale, graph_center.y - y * grid_scale))
		else:
			if seg.size() > 1:
				draw_polyline(seg, Color.ROYAL_BLUE, 4.5, true)
			seg.clear()
		x += 0.05
	if seg.size() > 1:
		draw_polyline(seg, Color.ROYAL_BLUE, 4.5, true)
		
	for i in range(targets.size()):
		var t = targets[i]
		var screen_pt = Vector2(graph_center.x + t.x * grid_scale, graph_center.y - t.y * grid_scale)
		var col = Color.FOREST_GREEN if targets_hit[i] else Color.DARK_ORANGE
		draw_circle(screen_pt, 12.0, col)
		draw_circle(screen_pt, 12.0, Color.BLACK, false, 2.5)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/select.tscn")
