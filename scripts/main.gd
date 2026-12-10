extends Node2D

var coins = 0
var is_event_active = false
var viewers = 0.0
var viewer_income = 2.0
var time_since_last_tap = 0.0

# Прокачка клика
var click_power = 1.0
var cost_booster = 50

# Цены апгрейдов
var cost_webcam = 10
var cost_mic = 50
var cost_eye = 150

# Тут ты пишешь свои ники (каждый в кавычках, через запятую)
var chat_nicks = ["misha_deev", "katya_kisa", "buster", "ivan_zolo2007", "patrik"]

# Тут ты пишешь свои сообщения
var chat_messages = ["айда!", "пэтрик капусточка", "ну кринж", "миша деев привет!", "+100 ауры", "потерянное поколение", "это эй ай", "люблю тебя"]

func _ready():
	load_game()
	update_ui()
	
	var chat_timer = Timer.new()
	chat_timer.wait_time = 3.0
	chat_timer.autostart = true
	chat_timer.timeout.connect(_on_chat_timer_timeout)
	add_child(chat_timer)
	
	var event_timer = Timer.new()
	event_timer.wait_time = 12.0
	event_timer.autostart = true
	event_timer.timeout.connect(_on_event_timer_timeout)
	add_child(event_timer)

func _process(delta):
	time_since_last_tap += delta
	
	if time_since_last_tap < 3.0:
		viewers += viewer_income * delta
	else:
		viewers -= (viewer_income * 0.5) * delta
		
	if viewers < 0:
		viewers = 0
		
	update_ui()

func _on_button_pressed():
	time_since_last_tap = 0.0
	coins += click_power # Тут используется сила клика!
	update_ui()
	
	var tween = create_tween()
	tween.tween_property($Cat, "scale", Vector2(0.38, 0.38), 0.05)
	tween.tween_property($Cat, "scale", Vector2(0.4, 0.4), 0.1)
	
	var coin = TextureRect.new()
	coin.texture = load("res://assets/coin.png")
	coin.scale = Vector2(0.05, 0.05)
	coin.position = get_global_mouse_position()
	coin.size = Vector2(100, 100)
	add_child(coin)
	
	var coin_tween = create_tween()
	coin_tween.set_parallel(true)
	coin_tween.tween_property(coin, "position:y", coin.position.y - 150, 0.5)
	coin_tween.tween_property(coin, "modulate:a", 0.0, 0.5)
	coin_tween.chain().tween_callback(coin.queue_free)

# --- ПОКУПКА АПГРЕЙДОВ ---

func _on_btn_webcam_pressed():
	if coins >= cost_webcam:
		time_since_last_tap = 0.0
		coins -= cost_webcam
		viewer_income += 2.0
		cost_webcam = int(cost_webcam * 1.5)
		$Shop/BtnWebcam.text = "Вебка (" + str(cost_webcam) + ")"
		$WebcamSprite.visible = true
		update_ui()

func _on_btn_mic_pressed():
	if coins >= cost_mic:
		time_since_last_tap = 0.0
		coins -= cost_mic
		viewer_income += 10.0
		cost_mic = int(cost_mic * 1.5)
		$Shop/BtnMic.text = "Микрофон (" + str(cost_mic) + ")"
		$MicSprite.visible = true
		update_ui()

func _on_btn_eye_pressed():
	if coins >= cost_eye:
		time_since_last_tap = 0.0
		coins -= cost_eye
		viewer_income += 50.0
		cost_eye = int(cost_eye * 1.5)
		$Shop/BtnEye.text = "Зрители (" + str(cost_eye) + ")"
		update_ui()
		save_game()

func _on_btn_booster_pressed():
	if coins >= cost_booster:
		time_since_last_tap = 0.0
		coins -= cost_booster
		click_power += 5.0 # +5 к каждому клику навсегда
		cost_booster = int(cost_booster * 1.8) # Цена растет
		$Shop/BtnBooster.text = "Бустер (" + str(cost_booster) + ")"
		update_ui()
		save_game()

# --- ИНТЕРФЕЙС И СОБЫТИЯ ---

func update_ui():
	$CoinLabel.text = "Монеты: " + format_number(coins)
	if not is_event_active:
		$ViewerLabel.text = "Зрители: " + format_number(int(viewers))

func _on_chat_timer_timeout():
	# Выбираем случайный ник и сообщение из твоих списков
	var random_msg = chat_messages.pick_random()
	var random_nick = chat_nicks.pick_random()
	
	# Создаем контейнер для одной строчки (чтобы ник и текст стояли рядом)
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 5) # Расстояние между ником и текстом
	
	# 1. Создаем ник
	var nick_label = Label.new()
	nick_label.text = random_nick + ":"
	nick_label.add_theme_font_size_override("font_size", 20)
	
	# Выбираем случайный цвет для ника из палитры
	var colors = [
		Color(1.0, 0.4, 0.8), # Розовый
		Color(0.4, 0.8, 1.0), # Голубой
		Color(0.4, 1.0, 0.4), # Зеленый
		Color(1.0, 0.8, 0.2), # Желтый
		Color(0.8, 0.5, 1.0)  # Фиолетовый
	]
	nick_label.modulate = colors.pick_random()
	
	# 2. Создаем само сообщение (чисто белое)
	var msg_label = Label.new()
	msg_label.text = random_msg
	msg_label.add_theme_font_size_override("font_size", 20)
	msg_label.modulate = Color(1.0, 1.0, 1.0) # Белый цвет
	
	# Добавляем ник и текст в контейнер
	hbox.add_child(nick_label)
	hbox.add_child(msg_label)
	
	# Добавляем готовую строчку в наш чат
	$ChatBox.add_child(hbox)
	
	# Удаляем самое старое сообщение, если их стало больше 5
	if $ChatBox.get_child_count() > 5:
		$ChatBox.get_child(0).queue_free()
		
func _on_event_timer_timeout():
	is_event_active = true
	if randf() < 0.5:
		var bonus = max(10, viewers * 0.2)
		viewers += bonus
		coins += bonus * 0.1
		$ViewerLabel.text = "РЕЙД! +" + format_number(int(bonus))
		$ViewerLabel.modulate = Color(0.2, 1.0, 0.2)
	else:
		var loss = viewers * 0.1
		viewers = max(0, viewers - loss)
		$ViewerLabel.text = "СБОЙ! -" + format_number(int(loss))
		$ViewerLabel.modulate = Color(1.0, 0.2, 0.2)
		
	await get_tree().create_timer(3.0).timeout
	$ViewerLabel.modulate = Color(1.0, 1.0, 1.0)
	is_event_active = false
	update_ui()

# --- СОХРАНЕНИЕ ---

func save_game():
	var file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	var save_data = {
		"coins": coins,
		"viewers": viewers,
		"income": viewer_income,
		"click_power": click_power,
		"cost_booster": cost_booster,
		"cost_webcam": cost_webcam,
		"cost_mic": cost_mic,
		"cost_eye": cost_eye
	}
	file.store_var(save_data)
	file.close()

func load_game():
	if FileAccess.file_exists("user://savegame.save"):
		var file = FileAccess.open("user://savegame.save", FileAccess.READ)
		var save_data = file.get_var()
		coins = save_data["coins"]
		viewers = save_data["viewers"]
		viewer_income = save_data["income"]
		click_power = save_data.get("click_power", 1.0)
		cost_booster = save_data.get("cost_booster", 50)
		cost_webcam = save_data["cost_webcam"]
		cost_mic = save_data["cost_mic"]
		cost_eye = save_data["cost_eye"]
		file.close()
		
		$Shop/BtnWebcam.text = "Вебка (" + str(cost_webcam) + ")"
		$Shop/BtnMic.text = "Микрофон (" + str(cost_mic) + ")"
		$Shop/BtnEye.text = "Зрители (" + str(cost_eye) + ")"
		$Shop/BtnBooster.text = "Клик-бустер (" + str(cost_booster) + ")"
		update_ui()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

func format_number(num):
	if num >= 1000000000: return str(snapped(num / 1000000000.0, 0.1)) + "B"
	if num >= 1000000: return str(snapped(num / 1000000.0, 0.1)) + "M"
	if num >= 1000: return str(snapped(num / 1000.0, 0.1)) + "K"
	return str(num)

func _on_btn_reset_pressed():
	if FileAccess.file_exists("user://savegame.save"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://savegame.save"))
	
	coins = 0
	viewers = 0.0
	viewer_income = 2.0
	click_power = 1.0
	cost_booster = 50
	cost_webcam = 10
	cost_mic = 50
	cost_eye = 150
	
	$WebcamSprite.visible = false
	$MicSprite.visible = false
	
	$Shop/BtnWebcam.text = "Вебка (" + str(cost_webcam) + ")"
	$Shop/BtnMic.text = "Микрофон (" + str(cost_mic) + ")"
	$Shop/BtnEye.text = "Зрители (" + str(cost_eye) + ")"
	$Shop/BtnBooster.text = "Клик-бустер (" + str(cost_booster) + ")"
	
	update_ui()
