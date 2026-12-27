extends HBoxContainer

var glyphs := {
	"0": [preload("res://textures/math-buttons-tex/basic/0.png"), 1],
	"1": [preload("res://textures/math-buttons-tex/basic/1.png"), 1],
	"2": [preload("res://textures/math-buttons-tex/basic/2.png"), 1],
	"3": [preload("res://textures/math-buttons-tex/basic/3.png"), 1],
	"4": [preload("res://textures/math-buttons-tex/basic/4.png"), 1],
	"5": [preload("res://textures/math-buttons-tex/basic/5.png"), 1],
	"6": [preload("res://textures/math-buttons-tex/basic/6.png"), 1],
	"7": [preload("res://textures/math-buttons-tex/basic/7.png"), 1],
	"8": [preload("res://textures/math-buttons-tex/basic/8.png"), 1],
	"9": [preload("res://textures/math-buttons-tex/basic/9.png"), 1],
	"+": [preload("res://textures/math-buttons-tex/basic/add.png"), 1.5],
	"-": [preload("res://textures/math-buttons-tex/basic/sub.png"), 1.5],
	"*": [preload("res://textures/math-buttons-tex/basic/mul.png"), 1.5],
	"/": [preload("res://textures/math-buttons-tex/basic/div.png"), 1.5],
	"s": [preload("res://textures/math-buttons-tex/sin.png"), 4],
	"S": [preload("res://textures/math-buttons-tex/arcsin-line.png"), 7],
	"c": [preload("res://textures/math-buttons-tex/cos.png"), 4],
	"C": [preload("res://textures/math-buttons-tex/arccos-line.png"), 7],
	"t": [preload("res://textures/math-buttons-tex/tan.png"), 4],
	"T": [preload("res://textures/math-buttons-tex/arctan-line.png"), 7],
	"g": [preload("res://textures/math-buttons-tex/cot.png"), 4],
	"G": [preload("res://textures/math-buttons-tex/arccot-line.png"), 7],
	"q": [preload("res://textures/math-buttons-tex/sqr-in.png"), 1],
	"r": [preload("res://textures/math-buttons-tex/sqrt-in.png"), 2],
	"Q": [preload("res://textures/math-buttons-tex/qub-in.png"), 1],
	"R": [preload("res://textures/math-buttons-tex/qrt-in.png"), 2],
	"p": [preload("res://textures/math-buttons-tex/pow.png"), 1],
	"(": [preload("res://textures/math-buttons-tex/brl.png"), 1],
	")": [preload("res://textures/math-buttons-tex/brr.png"), 1],
	"x": [preload("res://textures/math-buttons-tex/basic/x.png"), 1],
	".": [preload("res://textures/math-buttons-tex/basic/dot.png"), 0.5],
	"%": [preload("res://textures/math-buttons-tex/mod.png"), 3]
}

func set_text(text: String):
	for child in get_children():
		remove_child(child)
		child.queue_free()

	for ch in text:
		if ch == " ":
			var space := Control.new()
			space.custom_minimum_size.x = 16
			add_child(space)
		elif glyphs.has(ch):
			var rect = TextureRect.new()
			rect.texture = glyphs.get(ch)[0]
			rect.stretch_mode = TextureRect.STRETCH_SCALE
			rect.custom_maximum_size = Vector2(16 * glyphs.get(ch)[1], 48)
			add_child(rect)

func add_char(ch: String): # ОДИН СИМВОЛ ЗА РАЗ
	if ch == " ":
		var space := Control.new()
		space.custom_minimum_size.x = 16
		add_child(space)
	elif glyphs.has(ch):
		var rect = TextureRect.new()
		rect.texture = glyphs.get(ch)[0]
		rect.stretch_mode = TextureRect.STRETCH_SCALE
		rect.custom_maximum_size = Vector2(16 * glyphs.get(ch)[1], 48)
		add_child(rect)

func remove_char():
	var last_child = get_children()[-1]
	remove_child(last_child)
