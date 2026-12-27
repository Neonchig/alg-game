extends Label

@onready var speed: float = self.get_parent().value

func _ready():
	self.text = """Скорость
	линии
	Текущее значение: %.1f
	""" % [speed]

func _on_h_slider_value_changed(value: float) -> void:
	self.text = """Скорость
	линии
	Текущее значение: %.1f
	""" % [value]
