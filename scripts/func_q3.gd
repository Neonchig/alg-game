extends Node2D

@onready var player: CollisionShape2D = %Player
@onready var intersections: Area2D = %Intersections
@onready var expressionLabel: Label = %ExpressionLabel
@onready var bgDotted: Panel = %BgDotted
@onready var funcs: Panel = %Funcs
@onready var ui: Panel = %UI

var center: Vector2

var radius: float

var fire_pressed_counter = 0

var stop_rolling_player = false
var collided = false
var circles_created: bool

var colliders = []
var expr_len = [] # Длина каждого выражения, например 1 для +, 4 для cos(, 7 для arccos(

var expression = "" # Собственно, выражение

func create_phys_circle():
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
		colliders.append([center, radius])
		return true
	else:
		return false

func evaluate(expr: String):
	var e := Expression.new()
	if e.parse(expr, ["x"]) != OK:
		return # TODO: сделать чтобы показывало сообщение об ошибке в выражении

	# доделать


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
			created = create_phys_circle()
		created = false

	circles_created = true

	if circles_created:
		var pos = Vector2(randf_range(0, 960) + 320.0, randf_range(0, 800) + 140)

		while not(is_spawn_free(player.shape, pos)):
			pos = Vector2(randf_range(0, 1600) + 160.0, randf_range(0, 800) + 140)

		stop_rolling_player = true
		player.get_parent().global_position = pos

		var r1 = funcs.get_global_rect()
		bgDotted.material.set_shader_parameter("hole",
			Vector4(r1.position.x, r1.position.y, r1.size.x, r1.size.y)
		)


func _draw():
	if stop_rolling_player:
		draw_circle(player.global_position, 10, Color.BLACK)
	if circles_created:
		for circ in colliders:
			draw_circle(circ[0], circ[1], Color.html("11EDDD8F"))

func _fire_pressed():
	collided = false
	fire_pressed_counter += 1
	var line = Line2D.new()

	queue_redraw()

	line.width = 4.0
	line.default_color = Color.BLACK
	line.z_index = 0
	line.antialiased = true


	var x = player.global_position.x
	var y = player.global_position.y

	var acc_mul = 4.0 # Множитель точности, позволяет отрисовывать графики с плавными переходами корректнее, с большим разрешением (?)

	add_child(line)
	var rule = func(x_f: float):
		if x_f != -0.3:
			return -( 1 / (x_f + 0.3) ) # TODO: заменить на реальное взаимодействие
		else:
			return 0

	# # суффикс _rel означает относительно игрока, такие значения измеряется в условных единицах (64 пикс.)
	# # Не используется для отрисовки, только для рассчета координаты y в условных единицах
	var x_rel = 0
	var y_rel = 0
	var point_pos: Vector2
	var first_y = rule.call(0) * 64.0 # в пикселях


	for i in range((1920 - x) * acc_mul - 1):
		x_rel = (i / acc_mul) / 64.0
		y_rel = rule.call(x_rel)
		point_pos = Vector2(
			(x + (x_rel * 64)),
			(y - (y_rel * 64) + first_y)
		)
		if collided:
			break
		line.add_point(point_pos)
		intersections.position = point_pos
		if i % int(acc_mul) == 0:
			await get_tree().create_timer(0.001).timeout

func _collided_with_obstacle(body: Node2D):
	if body is CharacterBody2D:
		return
	print(body)
	collided = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float):
	pass


func _sin() -> void:
	pass # Replace with function body.


func _cos() -> void:
	pass # Replace with function body.


func _tan() -> void:
	pass # Replace with function body.


func _cot() -> void:
	pass # Replace with function body.


func _arcsin() -> void:
	pass # Replace with function body.


func _arcos() -> void:
	pass # Replace with function body.


func _arctan() -> void:
	pass # Replace with function body.


func _arccot() -> void:
	pass # Replace with function body.


func _sqr() -> void:
	pass # Replace with function body.


func _qub() -> void:
	pass # Replace with function body.


func _ypow() -> void:
	pass # Replace with function body.


func _sqrt() -> void:
	pass # Replace with function body.


func _qrt() -> void:
	pass # Replace with function body.


func _yrt() -> void:
	pass # Replace with function body.


func _0() -> void:
	pass # Replace with function body.


func _1() -> void:
	pass # Replace with function body.


func _2() -> void:
	pass # Replace with function body.


func _3() -> void:
	pass # Replace with function body.


func _4() -> void:
	pass # Replace with function body.


func _5() -> void:
	pass # Replace with function body.


func _6() -> void:
	pass # Replace with function body.


func _7() -> void:
	pass # Replace with function body.


func _8() -> void:
	pass # Replace with function body.


func _9() -> void:
	pass # Replace with function body.


func _add() -> void:
	pass # Replace with function body.


func _sub() -> void:
	pass # Replace with function body.


func _mul() -> void:
	pass # Replace with function body.


func _div() -> void:
	pass # Replace with function body.


func _dot() -> void:
	pass # Replace with function body.


func _backspace() -> void:
	pass # Replace with function body.
