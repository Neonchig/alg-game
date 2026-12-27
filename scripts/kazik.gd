extends Control

var status_label: Label
var prob_label: Label
var bank_label: Label
var back_button: Button
var cashout_button: Button
var grid_buttons: Array[Button] = []

var main_theme: Theme = preload("res://themes/main.tres")

const TOTAL_CELLS = 25
const BOMBS_COUNT = 5

var max_score = 0
var is_bomb: Array[bool] = []
var is_opened: Array[bool] = []
var opened_safe = 0
var current_bank = 100
var total_score = 0
var game_active = false

func _ready() -> void:
	var screen_size = get_viewport_rect().size
	var cx = screen_size.x / 2.0

	# 1. Кнопка "Назад"
	back_button = Button.new()
	back_button.theme = main_theme
	back_button.text = "<- Назад"
	back_button.position = Vector2(32, 32)
	back_button.size = Vector2(180, 56)
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/select.tscn"))
	add_child(back_button)

	# 2. Заголовок
	status_label = Label.new()
	status_label.theme = main_theme
	status_label.add_theme_font_size_override("font_size", 32)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.position = Vector2(240, 32)
	status_label.size = Vector2(screen_size.x - 480, 56)
	add_child(status_label)

	# 3. Строка вероятности следующего хода
	prob_label = Label.new()
	prob_label.theme = main_theme
	prob_label.add_theme_font_size_override("font_size", 26)
	prob_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prob_label.position = Vector2(200, 100)
	prob_label.size = Vector2(screen_size.x - 400, 45)
	add_child(prob_label)

	# 4. Поле 5x5 из 25 кнопок по центру
	var btn_size = 115
	var gap = 15
	var start_x = cx - (5 * btn_size + 4 * gap) / 2.0
	var start_y = 175

	for i in range(TOTAL_CELLS):
		var btn = Button.new()
		btn.theme = main_theme
		btn.add_theme_font_size_override("font_size", 32)
		var col = i % 5
		var row = i / 5
		btn.position = Vector2(start_x + col * (btn_size + gap), start_y + row * (btn_size + gap))
		btn.size = Vector2(btn_size, btn_size)
		var idx = i
		btn.pressed.connect(func(): _on_cell_pressed(idx))
		add_child(btn)
		grid_buttons.append(btn)

	# 5. Табло банка и кнопка "Забрать" снизу
	bank_label = Label.new()
	bank_label.theme = main_theme
	bank_label.add_theme_font_size_override("font_size", 28)
	bank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bank_label.position = Vector2(200, 845)
	bank_label.size = Vector2(screen_size.x - 400, 45)
	add_child(bank_label)

	cashout_button = Button.new()
	cashout_button.theme = main_theme
	cashout_button.add_theme_font_size_override("font_size", 28)
	cashout_button.position = Vector2(cx - 170, 910)
	cashout_button.size = Vector2(340, 65)
	cashout_button.pressed.connect(_on_cashout_pressed)
	add_child(cashout_button)

	_start_round()

func _start_round() -> void:
	is_bomb.clear()
	is_opened.clear()
	opened_safe = 0
	current_bank = 100
	game_active = true

	# Генерируем 20 безопасных клеток и 5 бомб
	for i in range(TOTAL_CELLS):
		is_bomb.append(i < BOMBS_COUNT)
		is_opened.append(false)
	is_bomb.shuffle()

	for i in range(TOTAL_CELLS):
		grid_buttons[i].text = "?"
		grid_buttons[i].disabled = false

	status_label.text = "Открывай карточки! Спрятано %d бомб" % BOMBS_COUNT
	_update_ui()

func _on_cell_pressed(idx: int) -> void:
	if not game_active or is_opened[idx]:
		return

	is_opened[idx] = true
	grid_buttons[idx].disabled = true

	if is_bomb[idx]:
		# Попали на бомбу!
		game_active = false
		current_bank = 0
		grid_buttons[idx].text = "BOOOM"
		status_label.text = "БАБАХ! Весь текущий банк сгорел!"
		prob_label.text = "Риск не оправдался. Нажми кнопку ниже для новой попытки"
		_reveal_all()
		_update_ui()
	else:
		# Нашли монету!
		opened_safe += 1
		# Множитель растет пропорционально риску
		var remaining_cells = TOTAL_CELLS - (opened_safe - 1)
		var mult = float(remaining_cells) / float(remaining_cells - BOMBS_COUNT)
		current_bank = int(round(current_bank * mult))

		grid_buttons[idx].text = "+$"

		if opened_safe == TOTAL_CELLS - BOMBS_COUNT:
			game_active = false
			total_score += current_bank
			status_label.text = "АБСОЛЮТНАЯ ПОБЕДА! Открыты все 20 монет!"
			_reveal_all()
		else:
			status_label.text = "Монета! Открыто: %d из %d" % [opened_safe, TOTAL_CELLS - BOMBS_COUNT]
		_update_ui()

func _on_cashout_pressed() -> void:
	if game_active:
		if opened_safe == 0:
			return
		game_active = false
		max_score = current_bank if current_bank >= max_score else max_score
		status_label.text = "Банк забран (+%d очков)! Отличный расчёт!" % current_bank
		total_score = 100
		_reveal_all()
		_update_ui()
	else:
		_start_round()

func _reveal_all() -> void:
	for i in range(TOTAL_CELLS):
		grid_buttons[i].disabled = true
		if not is_opened[i]:
			grid_buttons[i].text = "BOMB" if is_bomb[i] else "·"

func _update_ui() -> void:
	bank_label.text = "Текущий банк: %d   |   Общий счёт: %d   |   Рекорд: %d" % [current_bank, total_score, max_score]

	if game_active:
		var closed = TOTAL_CELLS - opened_safe
		var bomb_chance = (float(BOMBS_COUNT) / float(closed)) * 100.0
		prob_label.text = "Вероятность бомбы на следующем ходу: %d / %d (%.1f%%)" % [BOMBS_COUNT, closed, bomb_chance]
		if opened_safe == 0:
			cashout_button.text = "Выбери первую карточку"
			cashout_button.disabled = true
		else:
			cashout_button.text = "Забрать %d очков" % current_bank
			cashout_button.disabled = false
	else:
		cashout_button.text = "Сыграть ещё раз ->"
		cashout_button.disabled = false

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/select.tscn")
