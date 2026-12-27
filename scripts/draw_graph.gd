extends Node

func linear(a, b, c, x):
	return a * x + b

func quadr(a, b, c, x):
	return a * x**2 + b * x + c

func frac(a, b, c, x):
	if b != 0:
		return ((a*x) / b) + c
	return 0

func sqrt(a, b, c, x):
	if (a * x + b * x + c) >= 0:
		return (a * x + b * x + c) ** 0.5
	return 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	while true:
		_draw()
		await get_tree().create_timer(4).timeout


func _draw():

	var line = Line2D.new()



	line.width = 4.0
	line.default_color = Color.from_rgba8(randi_range(0, 255), randi_range(0, 255), randi_range(0, 255))
	line.z_index = 0
	add_child(line)
	var a = randf_range(-2.5, 2.5)
	var b = randf_range(-10.0, 10.0)
	var c = randf_range(-10.0, 10.0)
	var x_offset = randf_range(5.0, 30.0)

	var accuracy = 16

	var cur_func = [linear, quadr, frac,][randi_range(0, 2)]

	for i in range((1920 + x_offset) * accuracy): #
		var x = (i / 16.0) - x_offset # в условных единицах для функции, для вывода умножить на 64
		var y = cur_func.call(a, b, c, x) # все еще в условных единицах
		line.add_point(Vector2(x * 64, 540 - y * 64))
		await get_tree().create_timer(0.00125).timeout





# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_button_pressed():
	get_tree().change_scene_to_file("res://scenes/select.tscn")
