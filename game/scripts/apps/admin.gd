extends AppScreen
## Админ-панель внутри игры. Код 5750 — владелец: все права, выдача админок по ID.
## Все изменения уходят на сервер; без сервера остаются только локальные возможности.

var users: Array = []
var log_lines: Array = []
var status_line := ""
var grant_code := ""
var target_id := ""


func _init() -> void:
	app_id = "admin"
	title_text = "Админ-панель"
	subtitle_text = "Владелец и модераторы"
	tone = Ui.AMBER


func build() -> void:
	if not bool(State.profile.get("is_admin", false)):
		add(_login_block())
		_footer()
		return
	add(_role_card())
	add(_grant_block())
	if bool(State.profile.get("is_owner", false)):
		add(_self_powers())
	add(_users_block())
	add(_logs_block())
	_footer()


func _login_block() -> Control:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(10)
	stack.add_child(Ui.label("Доступ только по коду", 16, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Код владельца — 5750. Он открывает все права и выдачу админок.", 12, Ui.MUTED))
	var code_field := Ui.field("Код доступа")
	stack.add_child(code_field)
	var enter := Ui.button("Войти", "primary", 44)
	enter.pressed.connect(func() -> void:
		_login(code_field.text))
	stack.add_child(enter)
	box.add_child(stack)
	return box


func _login(code: String) -> void:
	var result := State.apply_role(code.strip_edges())
	if bool(result.get("ok", false)):
		await Net.admin_login(code.strip_edges())
		status_line = "сервер: " + str(Net.role)
	refresh()


func _role_card() -> Control:
	var box := Ui.card(18, Color("1c1a12"), 16)
	var stack := Ui.col(6)
	var role_text := "Владелец" if bool(State.profile.get("is_owner", false)) else "Админ"
	stack.add_child(Ui.label(role_text, 20, Ui.AMBER, "bold"))
	var server_text := "онлайн" if Net.online else "офлайн"
	stack.add_child(Ui.label("ID " + str(int(State.profile.get("id", 0))) + " · сервер: " + server_text,
		12, Ui.MUTED))
	if status_line != "":
		stack.add_child(Ui.label(status_line, 11, Ui.DIM))
	box.add_child(stack)
	return box


func _grant_block() -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Выдать админку новому игроку", 13, Ui.TEXT, "semi"))
	stack.add_child(Ui.label("Введите ID игрока и код, который он будет вводить в настройках.", 11, Ui.DIM))
	var id_field := Ui.field("ID игрока")
	id_field.text = target_id
	id_field.text_changed.connect(func(value: String) -> void:
		target_id = value)
	stack.add_child(id_field)
	var code_field := Ui.field("Код для игрока")
	code_field.text = grant_code
	code_field.text_changed.connect(func(value: String) -> void:
		grant_code = value)
	stack.add_child(code_field)
	var actions := Ui.row(8)
	var grant := Ui.button("Выдать админку", "primary", 42)
	grant.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grant.pressed.connect(_do_grant)
	actions.add_child(grant)
	var set_code := Ui.button("Только код", "ghost", 42)
	set_code.pressed.connect(_do_set_code)
	actions.add_child(set_code)
	stack.add_child(actions)
	box.add_child(stack)
	return box


func _do_grant() -> void:
	var parsed := target_id.strip_edges().to_int()
	var clean_code := grant_code.strip_edges()
	if parsed <= 0 or clean_code == "":
		State.toast.emit("Нужны ID и код", Ui.RED)
		return
	await Net.admin_grant(parsed, clean_code)
	await _reload_users()


func _do_set_code() -> void:
	var parsed := target_id.strip_edges().to_int()
	var clean_code := grant_code.strip_edges()
	if parsed <= 0 or clean_code == "":
		State.toast.emit("Нужны ID и код", Ui.RED)
		return
	await Net.admin_set_code(parsed, clean_code)
	_show_status("Код обновлён для ID " + str(parsed))


func _show_status(text_value: String) -> void:
	status_line = text_value
	refresh()


func _reload_users() -> void:
	users = await Net.admin_users()
	refresh()


func _self_powers() -> Control:
	var box := Ui.card(16, Color("171b12"), 14)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Права владельца", 13, Ui.TEXT, "semi"))
	var actions := Ui.row(8)
	var cash := Ui.button("Начислить 1 млн", "ghost", 40)
	cash.add_theme_font_size_override("font_size", 12)
	cash.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cash.pressed.connect(func() -> void:
		State.admin_top_up(1000000)
		refresh())
	actions.add_child(cash)
	var level := Ui.button("Уровень +1", "ghost", 40)
	level.add_theme_font_size_override("font_size", 12)
	level.pressed.connect(func() -> void:
		State.profile["level"] = int(State.profile.get("level", 1)) + 1
		State.profile["car_slots"] = int(State.profile.get("car_slots", 4)) + 1
		State.nudge("admin")
		refresh())
	actions.add_child(level)
	stack.add_child(actions)
	box.add_child(stack)
	return box


func _users_block() -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(10)
	var head := Ui.row(8)
	head.add_child(Ui.label("Игроки на сервере", 13, Ui.TEXT, "semi"))
	head.add_child(Ui.flex())
	var reload_button := Ui.button("Обновить", "ghost", 32)
	reload_button.add_theme_font_size_override("font_size", 11)
	reload_button.pressed.connect(_reload_users)
	head.add_child(reload_button)
	stack.add_child(head)
	if users.is_empty():
		stack.add_child(Ui.label("Список пуст: сервер не отвечает или игроков ещё нет.", 11, Ui.DIM))
	for user in users:
		stack.add_child(_user_row(user))
	box.add_child(stack)
	return box


func _user_row(user: Dictionary) -> Control:
	var line := Ui.row(8)
	var mid := Ui.col(1)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var nickname := str(user.get("nickname", "игрок")) + " · ID " + str(user.get("id", 0))
	mid.add_child(Ui.label(nickname, 12, Ui.TEXT, "semi"))
	var money_value := Ui.money_short(int(user.get("money", 0)))
	mid.add_child(Ui.label(money_value + " · " + str(user.get("role", "player")), 10, Ui.DIM))
	line.add_child(mid)
	var user_id := int(user.get("id", 0))
	var plus := Ui.button("+", "ghost", 30)
	plus.add_theme_font_size_override("font_size", 13)
	plus.pressed.connect(func() -> void:
		_top_up_user(user_id))
	line.add_child(plus)
	var banned := bool(user.get("banned", false))
	var ban := Ui.button("разбан" if banned else "бан", "danger", 30)
	ban.add_theme_font_size_override("font_size", 11)
	ban.pressed.connect(func() -> void:
		_set_ban(user_id, not banned))
	line.add_child(ban)
	return line


func _top_up_user(user_id: int) -> void:
	await Net.admin_money(user_id, 100000)
	await _reload_users()


func _set_ban(user_id: int, banned: bool) -> void:
	await Net.admin_ban(user_id, banned)
	await _reload_users()


func _logs_block() -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(6)
	stack.add_child(Ui.label("Журнал действий", 13, Ui.TEXT, "semi"))
	if log_lines.is_empty():
		stack.add_child(Ui.label("Журнал подтянется с сервера.", 11, Ui.DIM))
		var load_logs := Ui.button("Загрузить журнал", "ghost", 34)
		load_logs.add_theme_font_size_override("font_size", 11)
		load_logs.pressed.connect(_load_logs)
		stack.add_child(load_logs)
	else:
		for line in log_lines:
			stack.add_child(Ui.label(str(line), 11, Ui.MUTED))
	box.add_child(stack)
	return box


func _load_logs() -> void:
	var fetched := await Net.admin_logs()
	log_lines.clear()
	for entry in fetched:
		log_lines.append(str(entry.get("text", entry)))
	refresh()


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var web := Ui.button("Веб-панель", "ghost", 46)
	web.pressed.connect(func() -> void:
		State.toast.emit("Веб-панель: " + Net.base_url + "/admin", Ui.MUTED))
	actions.add_child(web)
	set_footer([actions])
