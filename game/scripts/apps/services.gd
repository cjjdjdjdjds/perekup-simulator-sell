extends AppScreen
## Сервисы: фонд, статистика, документы, нотариус, калькулятор и оракул.

var mode := "fund"


func _init() -> void:
	app_id = "services"
	title_text = "Сервисы"
	subtitle_text = "Фонд · документы · статистика"
	tone = Ui.VIOLET


func build() -> void:
	add(_tabs())
	if mode == "fund":
		_fund_block()
	elif mode == "statistics":
		_statistics_block()
	elif mode == "documents":
		_documents_block()
	elif mode == "notary":
		_notary_block()
	elif mode == "oracle":
		_oracle_block()
	elif mode == "safe":
		_safe_block()
	else:
		_calculator_block()
	_footer()


func _tabs() -> Control:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	for pair in [["Фонд", "fund"], ["Статистика", "statistics"], ["Документы", "documents"],
			["Нотариус", "notary"], ["Калькулятор", "calculator"], ["Оракул", "oracle"]]:
		var node := Ui.button(str(pair[0]), "primary" if mode == str(pair[1]) else "ghost", 36)
		node.add_theme_font_size_override("font_size", 11)
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		node.pressed.connect(func() -> void:
			mode = str(pair[1])
			refresh())
		grid.add_child(node)
	return grid


func _fund_block() -> void:
	add(note("Курс обновляется каждый игровой день. Золото и серебро — тихая гавань, акции — риск."))
	for stock in Data.stocks:
		var box := Ui.card(16, Ui.CARD, 14)
		var stack := Ui.col(6)
		var head := Ui.row(8)
		head.add_child(Ui.label(str(stock["title"]), 15, Ui.TEXT, "semi"))
		head.add_child(Ui.flex())
		var delta := float(stock["delta"])
		head.add_child(Ui.label(("%+.1f" % delta) + " %", 12, Ui.GREEN if delta >= 0 else Ui.RED, "semi"))
		stack.add_child(head)
		stack.add_child(Ui.key_value("Цена за " + str(stock["unit"]), Ui.money(int(stock["price"]))))
		var owned := int(State.portfolio.get(str(stock["id"]), 0))
		stack.add_child(Ui.key_value("На руках", str(owned) + " " + str(stock["unit"])))
		var actions := Ui.row(8)
		var buy := Ui.button("Купить 10", "primary", 36)
		buy.add_theme_font_size_override("font_size", 11)
		buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy.pressed.connect(func() -> void:
			if State.trade_stock(str(stock["id"]), 10, int(stock["price"]), true):
				State.toast.emit("Куплено 10 " + str(stock["unit"]), Ui.GREEN)
			refresh())
		actions.add_child(buy)
		var sell := Ui.button("Продать 10", "ghost", 36)
		sell.add_theme_font_size_override("font_size", 11)
		sell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sell.pressed.connect(func() -> void:
			if State.trade_stock(str(stock["id"]), 10, int(stock["price"]), false):
				State.toast.emit("Продано 10 " + str(stock["unit"]), Ui.GREEN)
			refresh())
		actions.add_child(sell)
		stack.add_child(actions)
		box.add_child(stack)
		add(box)


func _statistics_block() -> void:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Капитал", 12, Ui.DIM, "semi"))
	stack.add_child(Ui.label(Ui.money(State.net_worth()), 26, Ui.TEXT, "bold"))
	stack.add_child(Ui.key_value("На счету", Ui.money(State.money()), Ui.GREEN))
	stack.add_child(Ui.key_value("Копилка", Ui.money(int(State.profile.get("piggy", 0)))))
	stack.add_child(Ui.key_value("Наличные", Ui.money(int(State.profile.get("cash", 0)))))
	stack.add_child(Ui.key_value("Долг", Ui.money(int(State.profile.get("credit", 0))), Ui.RED))
	stack.add_child(Ui.key_value("Сделок", str(int(State.profile.get("deals", 0)))))
	stack.add_child(Ui.key_value("Кейсов открыто", str(int(State.profile.get("cases_opened", 0)))))
	box.add_child(stack)
	add(box)
	add(note("Игровой день " + str(State.day) + " · время " + Ui.clock_text(State.game_minutes)))


func _documents_block() -> void:
	var licence := Ui.card(18, Color("1c2026"), 16)
	var stack := Ui.col(6)
	stack.add_child(Ui.pill("RUS", Ui.BLUE))
	stack.add_child(Ui.label("ВОДИТЕЛЬСКОЕ УДОСТОВЕРЕНИЕ", 11, Ui.DIM, "semi"))
	stack.add_child(Ui.label(str(State.profile.get("nickname", "Перекуп")), 16, Ui.TEXT, "bold"))
	stack.add_child(Ui.key_value("Категории", "B, B1, M"))
	stack.add_child(Ui.key_value("ГИБДД", "Ставропольский край"))
	licence.add_child(stack)
	add(licence)

	var id_card := Ui.card(18, Ui.CARD, 16)
	var id_stack := Ui.col(6)
	id_stack.add_child(Ui.label("ID " + str(int(State.profile.get("id", 0))), 16, Ui.TEXT, "bold"))
	id_stack.add_child(Ui.key_value("Прописка", "Ставрополь, ул. Гагарина"))
	id_stack.add_child(Ui.key_value("ЭП", "действует до 30.12.2027", Ui.GREEN))
	id_card.add_child(id_stack)
	add(id_card)

	if not State.garage.is_empty():
		var cars_box := Ui.card(18, Ui.CARD, 16)
		var cars_stack := Ui.col(6)
		cars_stack.add_child(Ui.label("Автомобили", 12, Ui.DIM, "semi"))
		for item in State.garage:
			var car := Data.car_by_id(str(item["car_id"]))
			cars_stack.add_child(Ui.key_value("%s %s" % [car["brand"], car["model"]],
				str(item.get("plate", "—"))))
		cars_box.add_child(cars_stack)
		add(cars_box)


func _notary_block() -> void:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Нотариус", 18, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Заверяет сделку: продавец не кинет, машина без залога.", 12, Ui.MUTED))
	stack.add_child(Ui.key_value("Услуга", Ui.money(5000), Ui.AMBER))
	var go := Ui.button("Заверить сделку", "primary", 44)
	go.pressed.connect(func() -> void:
		if State.pay(5000):
			State.add_xp(15)
			State.toast.emit("Сделка заверена", Ui.GREEN)
		refresh())
	stack.add_child(go)
	box.add_child(stack)
	add(box)


func _oracle_block() -> void:
	var box := Ui.card(18, Color("1b1a24"), 16)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Оракул", 18, Ui.TEXT, "bold"))
	var predictions := [
		"Золото просядет ещё на пару процентов — не покупай на всё.",
		"На АвтоТорге появится Aurus ниже рынка. Смотри утром.",
		"Кейс «Сакура» сегодня злой. Лучше подожди.",
		"Твой следующий аукцион выиграет тот, кто поставит последним.",
	]
	stack.add_child(Ui.label(predictions[randi() % predictions.size()], 13, Ui.MUTED))
	var go := Ui.button("Спросить ещё", "ghost", 40)
	go.pressed.connect(func() -> void:
		if State.pay(2000):
			refresh())
	stack.add_child(go)
	box.add_child(stack)
	add(box)


func _calculator_block() -> void:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Калькулятор перекупа", 18, Ui.TEXT, "bold"))
	var garage_value := 0
	for item in State.garage:
		garage_value += State.car_price_advice(str(item["car_id"]), int(item["wear"]))
	stack.add_child(Ui.key_value("Гараж", Ui.money(garage_value)))
	var realty_value := 0
	for item in State.realty:
		realty_value += int(Data.flat_by_id(str(item["flat_id"])).get("price", 0))
	stack.add_child(Ui.key_value("Недвижимость", Ui.money(realty_value)))
	stack.add_child(Ui.key_value("Капитал", Ui.money(State.net_worth()), Ui.GREEN))
	stack.add_child(Ui.label("Прибыль считается по рынку: износ и тюнинг меняют цену машины.", 11, Ui.DIM))
	box.add_child(stack)
	add(box)


func _safe_block() -> void:
	var box := Ui.card(18, Color("161a20"), 16)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Сейф", 18, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Деньги вне счёта: их не видно в банке и не спишут по кредиту.", 12, Ui.MUTED))
	stack.add_child(Ui.key_value("В сейфе", Ui.money(int(State.profile.get("piggy", 0))), Ui.GREEN))
	var actions := Ui.row(8)
	var put := Ui.button("Положить 100 тыс", "primary", 42)
	put.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	put.pressed.connect(func() -> void:
		if State.bank_deposit(100000):
			State.toast.emit("В сейф: 100 000 ₽", Ui.GREEN)
		refresh())
	actions.add_child(put)
	var take := Ui.button("Забрать всё", "ghost", 42)
	take.pressed.connect(func() -> void:
		State.bank_withdraw(int(State.profile.get("piggy", 0)))
		refresh())
	actions.add_child(take)
	stack.add_child(actions)
	box.add_child(stack)
	add(box)


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	set_footer([actions])
