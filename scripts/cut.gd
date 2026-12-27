extends Control

var status_label: Label
var back_button: Button
var next_button: Button

var main_theme: Theme = preload("res://themes/main.tres")
var polygon: PackedVector2Array = []
var sample_points: PackedVector2Array = []
var line_start := Vector2.ZERO
var line_end := Vector2.ZERO
var is_dragging = false
var has_cut = false

func _ready() -> void:
	var screen_size = get_viewport_rect().size
	
	status_label = Label.new()
	status_label.theme = main_theme
	status_label.add_theme_font_size_override("font_size", 30)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.position = Vector2(240, 32)
	status_label.size = Vector2(screen_size.x - 480, 60)
	add_child(status_label)
	
	back_button = Button.new()
	back_button.theme = main_theme
	back_button.text = "<- Назад"
	back_button.position = Vector2(32, 32)
	back_button.size = Vector2(180, 56)
	back_button.pressed.connect(_on_back_pressed)
	add_child(back_button)
	
	next_button = Button.new()
	next_button.theme = main_theme
	next_button.text = "Дальше ->"
	next_button.position = Vector2(screen_size.x / 2.0 - 100, screen_size.y - 96)
	next_button.size = Vector2(200, 56)
	next_button.visible = false
	next_button.pressed.connect(generate_new_shape)
	add_child(next_button)
	
	generate_new_shape()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/select.tscn")

func _get_reaction(diff: float) -> String:
	if diff <= 0.5:
		return "Да ты ювелир! Лазерная точность!"
	elif diff <= 2.0:
		return "Идеально! Почти ровно пополам!"
	elif diff <= 5.0:
		return "Неплохо, глазомер работает!"
	elif diff <= 12.0:
		return "Кривовато, старайся лучше!"
	elif diff <= 22.0:
		return "Ой-ой, один кусок явно больше..."
	else:
		return "Ужасно! Это вообще не пополам!"

func generate_new_shape() -> void:
	polygon.clear()
	sample_points.clear()
	has_cut = false
	next_button.visible = false
	status_label.text = "Проведи линию, чтобы разрезать фигуру пополам (50% / 50%)"
	
	var center = get_viewport_rect().size / 2.0
	var vertices_count = randi_range(6, 9)
	for i in range(vertices_count):
		var angle = (TAU / vertices_count) * i + randf_range(-0.2, 0.2)
		var r = randf_range(140.0, 290.0)
		polygon.append(center + Vector2(cos(angle), sin(angle)) * r)
	
	for x in range(int(center.x - 320), int(center.x + 320), 10):
		for y in range(int(center.y - 320), int(center.y + 320), 10):
			var p = Vector2(x, y)
			if Geometry2D.is_point_in_polygon(p, polygon):
				sample_points.append(p)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_on_back_pressed()
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if back_button.get_global_rect().has_point(event.position):
				return
			if next_button.visible and next_button.get_global_rect().has_point(event.position):
				return
			line_start = event.position
			line_end = event.position
			is_dragging = true
			has_cut = false
			next_button.visible = false
		else:
			if is_dragging:
				is_dragging = false
				if line_start.distance_to(line_end) > 50.0:
					calculate_cut()
		queue_redraw()
		
	elif event is InputEventMouseMotion and is_dragging:
		line_end = event.position
		queue_redraw()

func calculate_cut() -> void:
	if sample_points.is_empty(): return
	var left_count = 0
	var dir = line_end - line_start
	for p in sample_points:
		if dir.cross(p - line_start) > 0:
			left_count += 1
			
	var p1 = (float(left_count) / sample_points.size()) * 100.0
	var p2 = 100.0 - p1
	
	if p1 < 1.0 or p2 < 1.0:
		status_label.text = "Линия прошла мимо фигуры! Попробуй ещё раз"
		return
		
	has_cut = true
	next_button.visible = true
	var diff = abs(50.0 - p1)
	var comment = _get_reaction(diff)
	status_label.text = "%s (%.1f%% / %.1f%%)" % [comment, p1, p2]

func _draw() -> void:
	if polygon.size() >= 3:
		draw_colored_polygon(polygon, Color.html("11EDDD8F"))
		var outline = polygon.duplicate()
		outline.append(polygon[0])
		draw_polyline(outline, Color.BLACK, 4.0, true)

	if is_dragging or has_cut:
		draw_line(line_start, line_end, Color.CRIMSON, 4.0, true)
		draw_circle(line_start, 6.0, Color.CRIMSON)
		draw_circle(line_end, 6.0, Color.CRIMSON)
