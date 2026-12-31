extends AppScreen
## Телега: чаты перекупов, объявления и личка. Реплики живут в памяти экрана.

var open_chat := ""
var threads: Dictionary = {}
var draft := ""


func _init() -> void:
	app_id = "telega"
	title_text = "Телега"
	subtitle_text = "Мессенджер перекупов"
	tone = Ui.BLUE


func build() -> void:
	if open_chat == "":
		_chat_list()
	else:
		_chat_view()
	_footer()


func _chat_list() -> void:
	if threads.is_empty():
		add(note("Общий чат, доска происшествий и региональные темы — как в настоящем мессенджере."))
	for chat in Data.TELEGA_CHATS:
		add(_chat_row(chat))


func _chat_row(chat: Dictionary) -> Control:
	var box := Ui.card(16, Ui.CARD, 12)
	var row_inner := Ui.row(12)
	row_inner.add_child(Ui.tinted(Ui.BLUE, str(chat["title"]).substr(0, 1), 44))
	var mid := Ui.col(2)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label(str(chat["title"]), 14, Ui.TEXT, "semi"))
	mid.add_child(Ui.label(str(chat["preview"]), 11, Ui.DIM))
	row_inner.add_child(mid)
	var unread := int(chat["unread"])
	if unread > 0:
		row_inner.add_child(Ui.badge(str(unread)))
	box.add_child(row_inner)
	Ui.on_tap(box, func() -> void:
		open_chat = str(chat["id"])
		_seed_thread(open_chat, str(chat["title"]))
		refresh())
	return box


func _seed_thread(chat_id: String, title_text_value: String) -> void:
	if threads.has(chat_id):
		return
	var seed_messages: Array = []
	if chat_id == "general":
		seed_messages = [
			{"text": "Кто продаёт кузов S13? Пишите в личку", "mine": false},
			{"text": "Есть контейнер из Китая, распил на двоих", "mine": false},
			{"text": "Завтра аукцион, лоты жирные", "mine": false},
		]
	elif chat_id == "region":
		seed_messages = [
			{"text": "Ставрополь, кто на АвтоТорге сидит? Скину прайс", "mine": false},
			{"text": "Калину за 223 заберу сегодня", "mine": false},
		]
	elif chat_id == "admin":
		seed_messages = [
			{"text": "Удачи и приятной игры! Код владельца не спрашивай.", "mine": false},
		]
	else:
		seed_messages = [
			{"text": "Привет. " + title_text_value + " на связи.", "mine": false},
			{"text": "Есть тема, скину позже", "mine": false},
		]
	threads[chat_id] = seed_messages


func _chat_view() -> void:
	var head := Ui.row(8)
	var back := Ui.button("‹  Назад", "ghost", 34)
	back.add_theme_font_size_override("font_size", 12)
	back.pressed.connect(func() -> void:
		open_chat = ""
		refresh())
	head.add_child(back)
	add(head)

	var messages: Array = threads.get(open_chat, [])
	for message in messages:
		add(_bubble(message))

	var input := Ui.field("Сообщение")
	input.text = draft
	input.text_changed.connect(func(value: String) -> void:
		draft = value)
	var send := Ui.button("Отправить", "primary", 44)
	send.pressed.connect(func() -> void:
		_send(input.text)
		draft = "")
	input.text_submitted.connect(func(_value: String) -> void:
		_send(input.text)
		draft = "")
	add(input)
	add(send)


func _bubble(message: Dictionary) -> Control:
	var mine := bool(message.get("mine", false))
	var box := Ui.card(14, Color("1d2b3d") if mine else Ui.CARD, 10)
	box.size_flags_horizontal = Control.SIZE_SHRINK_END if mine else Control.SIZE_SHRINK_BEGIN
	var label_node := Ui.label(str(message["text"]), 13, Ui.TEXT)
	label_node.custom_minimum_size = Vector2(200, 0)
	box.add_child(label_node)
	return box


func _send(text_value: String) -> void:
	var clean := text_value.strip_edges()
	if clean == "":
		return
	var messages: Array = threads.get(open_chat, [])
	messages.append({"text": clean, "mine": true})
	threads[open_chat] = messages
	refresh()
	_reply_later()


func _reply_later() -> void:
	await get_tree().create_timer(1.4).timeout
	if not is_inside_tree():
		return
	var replies := [
		"Принял, гляну вечером",
		"Скинь фото и цену, подумаю",
		"Не, за такие деньги не возьму",
		"Есть покупатель, держи в резерве",
		"Сделку закрыл, спасибо",
	]
	var messages: Array = threads.get(open_chat, [])
	messages.append({"text": replies[randi() % replies.size()], "mine": false})
	threads[open_chat] = messages
	refresh()


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var list_button := Ui.button("К чатам", "ghost", 46)
	list_button.pressed.connect(func() -> void:
		open_chat = ""
		refresh())
	actions.add_child(list_button)
	set_footer([actions])
