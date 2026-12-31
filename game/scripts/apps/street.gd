extends AppScreen
## Улица: чёрный рынок, бойцовский клуб и «темки».

var mode := "blackmarket"
var bet := 5000
var fights := 0


func _init() -> void:
	app_id = "street"
	title_text = "Улица"
	subtitle_text = "Чёрный рынок · клуб · темки"
	tone = Ui.MUTED


func build() -> void:
	add(_tabs())
	if mode == "blackmarket":
		_black_market()
	elif mode == "fight":
		_fight_block()
	else:
		_temki_block()
	_footer()


func _tabs() -> Control:
	var row_tabs := Ui.row(8)
	row_tabs.add_child(_tab("Чёрный рынок", "blackmarket"))
	row_tabs.add_child(_tab("Клуб", "fight"))
	row_tabs.add_child(_tab("Темки", "temki"))
	return row_tabs


func _tab(text_value: String, key: String) -> Control:
	var node := Ui.button(text_value, "primary" if mode == key else "ghost", 38)
	node.add_theme_font_size_override("font_size", 11)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.pressed.connect(func() -> void:
		mode = key
		refresh())
	return node


func _black_market() -> void:
	add(note("Гарантий нет. Чем дешевле лот, тем выше шанс, что машину перехватит МВД."))
	for i in range(Data.BLACK_MARKET.size()):
		var lot: Dictionary = Data.BLACK_MARKET[i]
		var box := Ui.card(16, Color("171414"), 14)
		var stack := Ui.col(6)
		var head := Ui.row(8)
		head.add_child(Ui.pill("риск " + str(int(lot["risk"])) + " %", Ui.RED))
		head.add_child(Ui.flex())
		head.add_child(Ui.label("выхлоп " + Ui.money_short(int(lot["value"])), 11, Ui.GREEN, "semi"))
		stack.add_child(head)
		stack.add_child(Ui.label(str(lot["title"]), 15, Ui.TEXT, "semi"))
		stack.add_child(Ui.key_value("Отдаёшь", Ui.money(int(lot["price"])), Ui.AMBER))
		var buy := Ui.button("Взять", "danger", 38)
		buy.add_theme_font_size_override("font_size", 12)
		buy.pressed.connect(func() -> void:
			State.buy_black_market(i)
			refresh())
		stack.add_child(buy)
		box.add_child(stack)
		add(box)


func _fight_block() -> void:
	var box := Ui.card(18, Color("1a1414"), 16)
	var stack := Ui.col(10)
	stack.add_child(Ui.label("Бойцовский клуб", 20, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Ставка на себя. Выигрыш ×1,9, проигрыш — ставка уходит клубу.", 12, Ui.MUTED))
	stack.add_child(Ui.key_value("Боёв проведено", str(fights)))
	var bets := Ui.row(8)
	for value in [5000, 20000, 100000]:
		var node := Ui.button(Ui.money_short(value), "primary" if bet == value else "ghost", 36)
		node.add_theme_font_size_override("font_size", 12)
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		node.pressed.connect(func() -> void:
			bet = value
			refresh())
		bets.add_child(node)
	stack.add_child(bets)
	var go := Ui.button("Выйти на ринг", "danger", 44)
	go.pressed.connect(func() -> void:
		if not State.pay(bet):
			return
		fights += 1
		if randf() < 0.5:
			State.earn(int(bet * 1.9))
			State.add_xp(12)
			State.toast.emit("Победа: +" + Ui.money(int(bet * 1.9)), Ui.GREEN)
		else:
			State.toast.emit("Нокаут. Ставка ушла клубу", Ui.RED)
		refresh())
	stack.add_child(go)
	box.add_child(stack)
	add(box)


func _temki_block() -> void:
	var themes := [
		{"title": "Перегон из Казахстана", "reward": "дешёвые машины без пробега", "price": 120000},
		{"title": "Свои люди на таможне", "reward": "−20 % к растаможке", "price": 250000},
		{"title": "Крыша в МВД", "reward": "риск чёрного рынка −20 %", "price": 400000},
	]
	for theme in themes:
		var box := Ui.card(16, Ui.CARD, 14)
		var stack := Ui.col(6)
		stack.add_child(Ui.label(str(theme["title"]), 15, Ui.TEXT, "semi"))
		stack.add_child(Ui.label(str(theme["reward"]), 11, Ui.MUTED))
		var buy := Ui.button("Договориться · " + Ui.money_short(int(theme["price"])), "ghost", 38)
		buy.add_theme_font_size_override("font_size", 12)
		buy.pressed.connect(func() -> void:
			if State.pay(int(theme["price"])):
				State.add_xp(45)
				State.toast.emit("Тема закрыта: " + str(theme["title"]), Ui.AMBER)
			refresh())
		stack.add_child(buy)
		box.add_child(stack)
		add(box)


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	set_footer([actions])
