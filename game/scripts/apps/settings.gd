extends AppScreen
## Настройки: профиль, связь с сервером, код доступа и сброс прогресса.

const CLUBS := [
	{"title": "S13 Garage", "city": "Ставрополь", "members": 248, "price": 15000},
	{"title": "Ночные гонки 26", "city": "Пятигорск", "members": 512, "price": 25000},
	{"title": "Дрифт Юг", "city": "Краснодар", "members": 891, "price": 40000},
	{"title": "Кузовной цех", "city": "Ставрополь", "members": 133, "price": 9000},
]

var joined: Array = []
var server_status := ""


func _init() -> void:
	app_id = "settings"
	title_text = "Настройки"
	subtitle_text = "Профиль · сервер · доступ"
	tone = Ui.MUTED


func build() -> void:
	add(_profile_card())
	add(_server_block())
	add(_code_block())
	add(_clubs_block())
	add(_danger_block())
	add(note("Код владельца — 5750. Владелец выдаёт админку другим игрокам по ID в админ-панели."))
	_footer()


func _profile_card() -> Control:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(8)
	var head := Ui.row(12)
	head.add_child(Ui.tinted(Ui.GREEN, str(State.profile.get("nickname", "П")).substr(0, 1), 46))
	var mid := Ui.col(1)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label(str(State.profile.get("nickname", "Перекуп")), 16, Ui.TEXT, "bold"))
	mid.add_child(Ui.label("ID " + str(int(State.profile.get("id", 0))), 11, Ui.DIM))
	head.add_child(mid)
	head.add_child(Ui.pill("ур. " + str(int(State.profile.get("level", 1))), Ui.AMBER))
	stack.add_child(head)
	stack.add_child(Ui.progress(float(int(State.profile.get("xp", 0))) / float(State.xp_need()), Ui.AMBER, 5))
	var name_field := Ui.field("Новое имя")
	name_field.text = str(State.profile.get("nickname", ""))
	stack.add_child(name_field)
	var save_name := Ui.button("Сохранить имя", "ghost", 40)
	save_name.add_theme_font_size_override("font_size", 12)
	save_name.pressed.connect(func() -> void:
		State.rename(name_field.text)
		refresh())
	stack.add_child(save_name)
	box.add_child(stack)
	return box


func _server_block() -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Сервер", 12, Ui.DIM, "semi"))
	var status := Ui.row(8)
	status.add_child(Ui.pill("онлайн" if Net.online else "офлайн", Ui.GREEN if Net.online else Ui.RED))
	status.add_child(Ui.label(server_status if server_status != "" else Net.last_error, 11, Ui.DIM))
	stack.add_child(status)
	var url_field := Ui.field("http://127.0.0.1:8080")
	url_field.text = Net.base_url
	stack.add_child(url_field)
	var actions := Ui.row(8)
	var apply_button := Ui.button("Сохранить адрес", "ghost", 40)
	apply_button.add_theme_font_size_override("font_size", 12)
	apply_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	apply_button.pressed.connect(func() -> void:
		Net.set_base_url(url_field.text)
		State.toast.emit("Адрес сервера: " + Net.base_url, Ui.MUTED))
	actions.add_child(apply_button)
	var check := Ui.button("Проверить", "primary", 40)
	check.add_theme_font_size_override("font_size", 12)
	check.pressed.connect(_check_server)
	actions.add_child(check)
	stack.add_child(actions)
	box.add_child(stack)
	return box


func _code_block() -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Код доступа", 12, Ui.DIM, "semi"))
	stack.add_child(Ui.label("Владелец: 5750. Админ: код, который выдал владелец.", 11, Ui.MUTED))
	var code_field := Ui.field("Код")
	stack.add_child(code_field)
	var enter := Ui.button("Войти по коду", "primary", 42)
	enter.pressed.connect(func() -> void:
		_apply_code(code_field.text))
	stack.add_child(enter)
	if bool(State.profile.get("is_owner", false)):
		stack.add_child(Ui.pill("режим владельца", Ui.AMBER))
	elif bool(State.profile.get("is_admin", false)):
		stack.add_child(Ui.pill("режим админа", Ui.AMBER))
	box.add_child(stack)
	return box


func _check_server() -> void:
	await Net.ping()
	server_status = "связь есть" if Net.online else "нет связи"
	refresh()


func _apply_code(code: String) -> void:
	var clean := code.strip_edges()
	var result := State.apply_role(clean)
	if bool(result.get("ok", false)):
		await Net.admin_login(clean)
	refresh()


func _clubs_block() -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(10)
	stack.add_child(Ui.label("Автоклубы", 12, Ui.DIM, "semi"))
	for club in CLUBS:
		var line := Ui.row(8)
		var mid := Ui.col(1)
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid.add_child(Ui.label(str(club["title"]), 13, Ui.TEXT, "semi"))
		mid.add_child(Ui.label(str(club["city"]) + " · " + str(club["members"]) + " участников", 11, Ui.DIM))
		line.add_child(mid)
		var join := Ui.button("Вступить", "ghost", 34)
		join.add_theme_font_size_override("font_size", 11)
		join.disabled = joined.has(str(club["title"]))
		join.pressed.connect(func() -> void:
			if State.pay(int(club["price"])):
				joined.append(str(club["title"]))
				State.add_xp(18)
				State.toast.emit("Вы в клубе «" + str(club["title"]) + "»", Ui.GREEN)
			refresh())
		line.add_child(join)
		stack.add_child(line)
	box.add_child(stack)
	return box


func _danger_block() -> Control:
	var box := Ui.card(16, Color("1e1414"), 14)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Опасная зона", 12, Ui.RED, "semi"))
	stack.add_child(Ui.label("Сброс обнуляет деньги, гараж и недвижимость.", 11, Ui.DIM))
	var reset := Ui.button("Сбросить прогресс", "danger", 42)
	reset.pressed.connect(func() -> void:
		State.reset_progress()
		refresh())
	stack.add_child(reset)
	box.add_child(stack)
	return box


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var admin := Ui.button("Админка", "ghost", 46)
	admin.pressed.connect(func() -> void:
		State.toast.emit("Админ-панель — на главном экране", Ui.MUTED))
	actions.add_child(admin)
	set_footer([actions])
