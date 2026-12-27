extends Control

func _ready() -> void:
	# --- 1. ФУНКЦИИ И ИХ ГРАФИКИ ---
	$TextureRect/TextureButton/Label.text = "Нарисуй\nграфик"
	$TextureRect/TextureButton2/Label.text = "Сдвинь\nграфик"
	$TextureRect/TextureButton3/Label.text = "Огонь!"

	$TextureRect/TextureButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/func_q1.tscn"))
	$TextureRect/TextureButton2.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/func_q2.tscn"))
	$TextureRect/TextureButton3.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/func_q3.tscn"))


	# --- 2. ИРРАЦИОНАЛЬНЫЕ ЧИСЛА ---
	$TextureRect2/TextureButton/Label.text = "Рац. или\nИррац.?"
	$TextureRect2/TextureButton2/Label.text = "Где на\nпрямой?"
	$TextureRect2/TextureButton3/Label.text = "Кто\nбольше?"

	$TextureRect2/TextureButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ir_num1.tscn"))
	$TextureRect2/TextureButton2.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ir_num2.tscn"))
	$TextureRect2/TextureButton3.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ir_num3.tscn"))

	# --- 3. ПРОЧЕЕ ---
	$TextureRect3/TextureButton/Label.text = "Идеальный\nкруг"
	$TextureRect3/TextureButton2/Label.text = "Разрежь\nпополам"
	$TextureRect3/TextureButton3/Label.text = "Рискни\nи умножь"

	$TextureRect3/TextureButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/cirlce.tscn"))
	$TextureRect3/TextureButton2.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/cut.tscn"))
	$TextureRect3/TextureButton3.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/kazik.tscn"))
