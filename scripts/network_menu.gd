extends CenterContainer

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 360
	column.add_theme_constant_override("separation", 10)
	add_child(column)
	var title := Label.new()
	title.text = "Лес • Совместная игра"
	title.add_theme_font_size_override("font_size", 28)
	column.add_child(title)
	var host := Button.new()
	host.text = "Создать игру LAN"
	column.add_child(host)
	var address := LineEdit.new()
	address.placeholder_text = "IP-адрес хоста"
	column.add_child(address)
	var join := Button.new()
	join.text = "Подключиться"
	column.add_child(join)
	var solo := Button.new()
	solo.text = "Обычное лобби"
	column.add_child(solo)
	var status := Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var ips := PackedStringArray()
	for ip in IP.get_local_addresses():
		if "." in ip and ":" not in ip and not ip.begins_with("127."):
			ips.append(ip)
	status.text = ForestSession.notice if ForestSession.notice else "Ваш IP: " + ", ".join(ips)
	ForestSession.notice = ""
	column.add_child(status)
	var controls := Label.new()
	controls.text = "L — выйти из матча"
	column.add_child(controls)
	host.pressed.connect(func():
		if ForestSession.host_game() != OK:
			status.text = "Не удалось создать игру на порту 7089."
	)
	join.pressed.connect(func():
		if not address.text.strip_edges().is_valid_ip_address():
			status.text = "Введите IP-адрес компьютера хоста."
			return
		if ForestSession.join_game(address.text) == OK:
			host.disabled = true
			join.disabled = true
			solo.disabled = true
			address.release_focus()
			status.text = "Подключение…"
		else:
			status.text = "Не удалось подключиться."
	)
	solo.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/lobby/lobby.tscn"))
