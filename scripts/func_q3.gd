extends Node2D

@onready var player: CollisionShape2D = %Player
@onready var intersections: Area2D = %Intersections
@onready var expressionLabel: HBoxContainer = %ExpressionLabel
@onready var bgDotted: Panel = %BgDotted
@onready var funcs: Panel = %Funcs
@onready var ui: Panel = %UI
@onready var direction: CheckButton = %Direction
var main_theme = preload("res://themes/main.tres")
var center: Vector2
var pos: Vector2

var radius: float

var fire_pressed_counter = 0
var collected = 0
var time_mod = 1.0

var collectables_number = 3

var stop_rolling_player = false
var collided = false
var obstacles_created: bool
var collectables_created: bool

var axis_lines = []

var collectables = {}
var colliders = []
var expr_len = [] # Длина каждого выражения, например 1 для +, 4 для cos(, 7 для arccos(

var expression = "" # Собственно, выражение

func acot(x: float): return (PI / 2.0) - atan(x)

func create_phys_circle(color, collectable: bool = false):
	if center.x - radius < 0 or center.x + radius > 1616 or center.y - radius < 0 or center.y + radius > 1016:
		return false
	var body = StaticBody2D.new()

	var shape = CircleShape2D.new()
	shape.radius = radius
	var collider = CollisionShape2D.new()
	collider.shape = shape
	body.add_child(collider)
	body.global_position = center
	body.collision_layer = 1
	if is_spawn_free(shape, center):
		add_child(body)
		if not(collectable): colliders.append([center, radius, color])
		if collectable:
			body.add_to_group("collectables")
			collectables[body] = [center, radius, color, true]
		return true
	else:
		return false

func evaluate(expr: String):
	var e := Expression.new()
	if e.parse(expr, ["x"]) != OK:
		return {"ok": false}# TODO: сделать чтобы показывало сообщение об ошибке в выражении

	return {"ok": true, "func": func(x: float): return e.execute([x], self)}


func is_spawn_free(shape: Shape2D, pos: Vector2):
	var space_state = get_world_2d().direct_space_state
	var params := PhysicsShapeQueryParameters2D.new()

	params.shape = shape
	params.collide_with_bodies = true
	params.collide_with_areas = true
	var parent: CharacterBody2D = player.get_parent()
	params.exclude = [parent.get_rid()]

	params.transform = Transform2D(0.0, pos)
	return space_state.intersect_shape(params).is_empty()



# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	var created = false
	for i in range(10):
		while not(created):
			center = Vector2(randf_range(0, 1920), randf_range(0, 1080))
			radius = randf_range(10.0, 250.0)
			created = create_phys_circle(Color.html("11EDDD8F"))
		created = false

	obstacles_created = true

	for i in range(collectables_number):
		while not(created):
			center = Vector2(randf_range(0, 1920), randf_range(0, 1080))
			radius = 25.0
			created = create_phys_circle(Color.GOLD, true)
		created = false

	collectables_created = true

	while not created:
		pos = Vector2(randf_range(0, 1600) + 160.0, randf_range(0, 800) + 140)
		created = is_spawn_free(player.shape, pos)

	stop_rolling_player = true
	player.get_parent().global_position = pos
	print(pos)
	player.z_index = 1

	var r1 = funcs.get_global_rect()
	bgDotted.material.set_shader_parameter("hole",
		Vector4(r1.position.x, r1.position.y, r1.size.x, r1.size.y)
	)


func _draw():
	if stop_rolling_player:
		draw_circle(player.global_position, 10, Color.BLACK)
	if obstacles_created:
		for circ in colliders:
			draw_circle(circ[0], circ[1], circ[2])
	if collectables_created:
		for i in collectables:
			print(collectables[i])
			var col = collectables[i]
			if col[3]:
				draw_circle(col[0], col[1], col[2])


func _fire_pressed():
	collided = false
	fire_pressed_counter += 1
	var line = Line2D.new()

	queue_redraw()

	line.width = 4.0
	line.default_color = Color.BLACK
	line.z_index = -1
	line.antialiased = true


	var x = player.global_position.x
	var y = player.global_position.y

	var acc_mul = 4.0 # Множитель точности, позволяет отрисовывать графики с плавными переходами корректнее, с большим разрешением (?)

	add_child(line)
	var rule = evaluate(expression)
	if not(rule.get("ok")):
		return # Как-то сигнализировать юзеру?
	rule = rule.get("func")
	# # суффикс _rel означает относительно игрока, такие значения измеряется в условных единицах (64 пикс.)
	# # Не используется для отрисовки, только для рассчета координаты y в условных единицах
	var x_rel = 0
	var y_rel = 0
	var point_pos: Vector2
	var out = rule.call(0)
	print(expression)
	if not is_finite(out):
		out = player.position.y / 64.0
	var first_y = out * 64.0 # в пикселях

	for i in range((3840 - x) * acc_mul - 1):
		x_rel = (-1 + 2 * int(direction.button_pressed)) * (i / acc_mul) / 64.0
		y_rel = rule.call(x_rel)
		if not is_finite(y_rel):
			print("x_rel: ", x_rel, "\ny_rel: ", y_rel)
			continue
		point_pos = Vector2(
			(x + (x_rel * 64)),
			(y - (y_rel * 64) + first_y)
		)
		if collided:
			break
		line.add_point(point_pos)
		intersections.position = point_pos
		if i % int(acc_mul * time_mod) == 0:
			await get_tree().create_timer(0.001).timeout

	line.default_color = Color.DIM_GRAY

func _collided_with_obstacle(body: Node2D):
	if body is CharacterBody2D:
		return
	if body.is_in_group("collectables"):
		remove_child(body)
		collected += 1
		collectables[body][3] = false
		queue_redraw()
		if collected == collectables_number:
			stop_rolling_player = false
			obstacles_created = false
			collectables_created = false
			var label: Label = Label.new()
			label.theme = main_theme
			label.global_position = Vector2(500, 400)
			label.size = Vector2(600, 200)
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.text = """Молодец!
			Попыток: %d
			""" % [fire_pressed_counter]
			self.add_child(label)
		return
	collided = true

func _draw_axis(state: bool) -> void:

	if state:
		var axis_center = player.global_position

		var main_axis = Line2D.new()

		main_axis.default_color = Color.BLACK
		main_axis.width = 4.0

		self.add_child(main_axis)

		main_axis.add_point(Vector2(0, axis_center.y))
		main_axis.add_point(Vector2(1616, axis_center.y))
		axis_lines.append(main_axis)

		for i in range(axis_center.x, 1616, 64):
			main_axis = Line2D.new()
			self.add_child(main_axis)
			main_axis.width = 2.0
			main_axis.default_color = Color.BLACK
			main_axis.add_point(Vector2(i, axis_center.y + 16))
			main_axis.add_point(Vector2(i, axis_center.y - 16))
			axis_lines.append(main_axis)

		for i in range(axis_center.x, 0, -64):
			main_axis = Line2D.new()
			self.add_child(main_axis)
			main_axis.width = 2.0
			main_axis.default_color = Color.BLACK
			main_axis.add_point(Vector2(i, axis_center.y + 16))
			main_axis.add_point(Vector2(i, axis_center.y - 16))
			axis_lines.append(main_axis)

		main_axis = Line2D.new()

		main_axis.default_color = Color.BLACK
		main_axis.width = 4.0
		main_axis.z_index = -1

		self.add_child(main_axis)

		main_axis.add_point(Vector2(axis_center.x, 0))
		main_axis.add_point(Vector2(axis_center.x, 1016))
		axis_lines.append(main_axis)

		for i in range(axis_center.y, 1016, 64):
			main_axis = Line2D.new()
			self.add_child(main_axis)
			main_axis.width = 2.0
			main_axis.default_color = Color.BLACK
			main_axis.add_point(Vector2(axis_center.x + 16, i))
			main_axis.add_point(Vector2(axis_center.x - 16, i))
			axis_lines.append(main_axis)

		for i in range(axis_center.y, 0, -64):
			main_axis = Line2D.new()
			self.add_child(main_axis)
			main_axis.width = 2.0
			main_axis.default_color = Color.BLACK
			main_axis.add_point(Vector2(axis_center.x + 16, i))
			main_axis.add_point(Vector2(axis_center.x - 16, i))
			axis_lines.append(main_axis)
	else:
		for line in axis_lines:
			self.remove_child(line)

func _clear_axis() -> void:
	pass # Replace with function body.



func _sin() -> void:
	expression += "sin("
	expr_len.append(4)
	expressionLabel.add_char("s")


func _cos() -> void:
	expression += "cos("
	expr_len.append(4)
	expressionLabel.add_char("c")
	if expression == "88224646sin(cos(":
		get_tree().change_scene_to_file("res://scenes/func_q3.tscn")
	if expression == "88224645sin(cos(":
		collected = collectables_number - 1
		_collided_with_obstacle(collectables.keys()[0])


func _tan() -> void:
	expression += "tan("
	expr_len.append(4)
	expressionLabel.add_char("t")


func _cot() -> void:
	expression += "cot("
	expr_len.append(4)
	expressionLabel.add_char("g")


func _arcsin() -> void:
	expression += "asin("
	expr_len.append(5)
	expressionLabel.add_char("S")


func _arcos() -> void:
	expression += "acos("
	expr_len.append(5)
	expressionLabel.add_char("C")


func _arctan() -> void:
	expression += "atan("
	expr_len.append(5)
	expressionLabel.add_char("T")


func _arccot() -> void:
	expression += "acot("
	expr_len.append(5)
	expressionLabel.add_char("G")


func _sqr() -> void:
	expression += "**2"
	expr_len.append(3)
	expressionLabel.add_char("q")


func _qub() -> void:
	expression += "**3"
	expr_len.append(3)
	expressionLabel.add_char("Q")


func _ypow() -> void:
	expression += "**"
	expr_len.append(2)
	expressionLabel.add_char("p")


func _sqrt() -> void:
	expression += "**0.5"
	expr_len.append(5)
	expressionLabel.add_char("r")


func _qrt() -> void:
	expression += "**(1/3)"
	expr_len.append(7)
	expressionLabel.add_char("R")


func _0() -> void:
	expression += "0"
	expr_len.append(1)
	expressionLabel.add_char("0")


func _1() -> void:
	expression += "1"
	expr_len.append(1)
	expressionLabel.add_char("1")


func _2() -> void:
	expression += "2"
	expr_len.append(1)
	expressionLabel.add_char("2")

func _3() -> void:
	expression += "3"
	expr_len.append(1)
	expressionLabel.add_char("3")


func _4() -> void:
	expression += "4"
	expr_len.append(1)
	expressionLabel.add_char("4")


func _5() -> void:
	expression += "5"
	expr_len.append(1)
	expressionLabel.add_char("5")


func _6() -> void:
	expression += "6"
	expr_len.append(1)
	expressionLabel.add_char("6")


func _7() -> void:
	expression += "7"
	expr_len.append(1)
	expressionLabel.add_char("7")


func _8() -> void:
	expression += "8"
	expr_len.append(1)
	expressionLabel.add_char("8")


func _9() -> void:
	expression += "9"
	expr_len.append(1)
	expressionLabel.add_char("9")

func _add() -> void:
	expression += "+"
	expr_len.append(1)
	expressionLabel.add_char("+")


func _sub() -> void:
	expression += "-"
	expr_len.append(1)
	expressionLabel.add_char("-")


func _mul() -> void:
	expression += "*"
	expr_len.append(1)
	expressionLabel.add_char("*")


func _div() -> void:
	expression += "/"
	expr_len.append(1)
	expressionLabel.add_char("/")


func _dot() -> void:
	expression += "."
	expr_len.append(1)
	expressionLabel.add_char(".")


func _backspace() -> void:
	if len(expr_len) == 0 or len(expression) < expr_len[-1]:
		return
	expression = expression.substr(0, len(expression) - expr_len.pop_at(-1))
	expressionLabel.remove_char()
	print(expression)


func _brl() -> void:
	expression += "("
	expr_len.append(1)
	expressionLabel.add_char("(")


func _brr() -> void:
	expression += ")"
	expr_len.append(1)
	expressionLabel.add_char(")")


func _x() -> void:
	expression += "x"
	expr_len.append(1)
	expressionLabel.add_char("x")


func _mod() -> void:
	expression += "%"
	expr_len.append(1)
	expressionLabel.add_char("%")


func _on_h_slider_value_changed(value: float) -> void:
	time_mod = value
