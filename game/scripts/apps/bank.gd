extends AppScreen
## Сберегай: счёт, копилка, вклады, слитки и кредит с рейтингом.

func _init() -> void:
	app_id = "bank"
	title_text = "Сберегай"
	subtitle_text = "Основной счёт · копилка · кредит"
	tone = Ui.GREEN


func build() -> void:
	add(_balance_card())
	add(_quick_actions())
	add(_cards_block())
	add(_deposits_block())
	add(_metals_block())
	add(_credit_block())
	_footer()


func _balance_card() -> Control:
	var box := Ui.card(20, Ui.CARD, 16)
	var stack := Ui.col(2)
	box.add_child(stack)
	stack.add_child(Ui.label("Основной счёт", 12, Ui.MUTED, "semi"))
	stack.add_child(Ui.label(Ui.money(State.money()), 34, Ui.TEXT, "bold"))
	var foot := Ui.row(8)
	foot.add_child(Ui.label("Копилка " + Ui.money_short(int(State.profile.get("piggy", 0))), 12, Ui.DIM))
	foot.add_child(Ui.flex())
	foot.add_child(Ui.label("карт 2", 12, Ui.DIM))
	stack.add_child(foot)
	stack.add_child(Ui.spacer(6))
	stack.add_child(Ui.progress(float(State.money()) / 20000000.0, Ui.GREEN, 5))
	return box


func _quick_actions() -> Control:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)

	var to_piggy := Ui.button("В копилку", "ghost", 40)
	to_piggy.add_theme_font_size_override("font_size", 12)
	to_piggy.pressed.connect(func() -> void:
		var amount := maxi(1000, int(State.money() / 10.0))
		if State.bank_deposit(amount):
			State.toast.emit("В копилку: " + Ui.money(amount), Ui.GREEN)
		refresh())
	grid.add_child(to_piggy)

	var from_piggy := Ui.button("Из копилки", "ghost", 40)
	from_piggy.add_theme_font_size_override("font_size", 12)
	from_piggy.pressed.connect(func() -> void:
		if State.bank_withdraw(int(State.profile.get("piggy", 0))):
			State.toast.emit("Снято с копилки", Ui.GREEN)
		refresh())
	grid.add_child(from_piggy)

	var cash_out := Ui.button("В наличные", "ghost", 40)
	cash_out.add_theme_font_size_override("font_size", 12)
	cash_out.pressed.connect(func() -> void:
		var amount := maxi(1000, int(State.money() / 4.0))
		if State.cash_out(amount):
			State.toast.emit("Наличные: " + Ui.money(int(State.profile.get("cash", 0))), Ui.AMBER)
		refresh())
	grid.add_child(cash_out)
	return grid


func _cards_block() -> Control:
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Мои карты", 12, Ui.DIM, "semi"))
	var card_one := Ui.card(16, Ui.CARD, 14)
	var row_one := Ui.row(12)
	row_one.add_child(Ui.tinted(Ui.GREEN, "С", 40))
	var text_one := Ui.col(2)
	text_one.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_one.add_child(Ui.label("СберКарта · · · · 4032", 14, Ui.TEXT, "semi"))
	text_one.add_child(Ui.label("Дебетовая · кешбэк 1 %", 11, Ui.DIM))
	row_one.add_child(text_one)
	row_one.add_child(Ui.label(Ui.money_short(State.money()), 13, Ui.GREEN, "semi"))
	card_one.add_child(row_one)
	stack.add_child(card_one)

	var card_two := Ui.card(16, Ui.CARD, 14)
	var row_two := Ui.row(12)
	row_two.add_child(Ui.tinted(Ui.MUTED, "П", 40))
	var text_two := Ui.col(2)
	text_two.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_two.add_child(Ui.label("СберПремьер · · · · 9418", 14, Ui.TEXT, "semi"))
	text_two.add_child(Ui.label("Кредитная · лимит 1,29 млн ₽", 11, Ui.DIM))
	row_two.add_child(text_two)
	row_two.add_child(Ui.pill("Премьер", Ui.AMBER))
	card_two.add_child(row_two)
	stack.add_child(card_two)
	return stack


func _deposits_block() -> Control:
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Вклады и счета", 12, Ui.DIM, "semi"))
	var piggy := int(State.profile.get("piggy", 0))
	var box := Ui.card(16, Ui.CARD, 14)
	var stack_in := Ui.col(6)
	stack_in.add_child(Ui.key_value("Копилка", Ui.money(piggy), Ui.GREEN))
	stack_in.add_child(Ui.label("+0,02 % в день · снять можно в любой момент", 11, Ui.DIM))
	stack_in.add_child(Ui.progress(clampf(float(piggy) / 20000000.0, 0.0, 1.0), Ui.GREEN, 5))
	box.add_child(stack_in)
	stack.add_child(box)

	var deposit := Ui.card(16, Color("141a18"), 14)
	var deposit_in := Ui.col(6)
	deposit_in.add_child(Ui.key_value("Вклад «30 дней»", "до 14 %", Ui.GREEN))
	deposit_in.add_child(Ui.label("Деньги работают, пока идут игровые сутки", 11, Ui.DIM))
	var open_button := Ui.button("Открыть вклад", "ghost", 38)
	open_button.add_theme_font_size_override("font_size", 13)
	open_button.pressed.connect(func() -> void:
		if State.bank_deposit(maksi(1000, int(State.money() / 2.0))):
			State.toast.emit("Вклад открыт", Ui.GREEN)
		refresh())
	deposit_in.add_child(open_button)
	deposit.add_child(deposit_in)
	stack.add_child(deposit)
	return stack


func _metals_block() -> Control:
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Слитки", 12, Ui.DIM, "semi"))
	var row_metals := Ui.row(8)
	for stock in Data.stocks:
		if str(stock["id"]) != "gold" and str(stock["id"]) != "silver":
			continue
		var owned := int(State.portfolio.get(str(stock["id"]), 0))
		var box := Ui.card(16, Ui.CARD, 12)
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var inner := Ui.col(3)
		inner.add_child(Ui.label(str(stock["title"]), 12, Ui.MUTED, "semi"))
		inner.add_child(Ui.label(Ui.money(int(stock["price"])) + " / " + str(stock["unit"]), 16, Ui.TEXT, "bold"))
		var delta := float(stock["delta"])
		inner.add_child(Ui.label(("%+.1f" % delta) + " % за сутки", 11, Ui.GREEN if delta >= 0 else Ui.RED))
		inner.add_child(Ui.label("на руках: " + str(owned) + " " + str(stock["unit"]), 11, Ui.DIM))
		box.add_child(inner)
		Ui.on_tap(box, func() -> void:
			State.trade_stock(str(stock["id"]), 1, int(stock["price"]), true)
			State.toast.emit("Куплено 1 " + str(stock["unit"]), Ui.AMBER)
			refresh())
		row_metals.add_child(box)
	stack.add_child(row_metals)
	stack.add_child(Ui.label("Нажми на слиток, чтобы купить грамм. Курс обновляется каждые 10 минут.",
		11, Ui.DIM))
	return stack


func _credit_block() -> Control:
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Кредиты", 12, Ui.DIM, "semi"))
	var debt := int(State.profile.get("credit", 0))
	var box := Ui.card(16, Ui.CARD, 14)
	var inner := Ui.col(8)
	var head := Ui.row(8)
	head.add_child(Ui.tinted(Ui.AMBER, "₽", 40))
	var mid := Ui.col(2)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var limit_text := "Одобрено до " + Ui.money_short(int(State.profile.get("credit_limit", 0)))
	mid.add_child(Ui.label(limit_text, 13, Ui.TEXT, "semi"))
	mid.add_child(Ui.label("0,54 % в день · без залога", 11, Ui.DIM))
	head.add_child(mid)
	head.add_child(Ui.pill("Рейтинг " + str(int(State.profile.get("credit_rating", 0))), Ui.GREEN))
	inner.add_child(head)
	inner.add_child(Ui.key_value("Долг", Ui.money(debt), Ui.RED if debt > 0 else Ui.TEXT))

	var actions := Ui.row(8)
	var take := Ui.button("Взять 100 тыс", "ghost", 38)
	take.add_theme_font_size_override("font_size", 12)
	take.pressed.connect(func() -> void:
		State.take_credit(100000)
		refresh())
	actions.add_child(take)
	var repay := Ui.button("Погасить", "ghost", 38)
	repay.add_theme_font_size_override("font_size", 12)
	repay.pressed.connect(func() -> void:
		State.repay_credit(int(State.profile.get("credit", 0)))
		refresh())
	actions.add_child(repay)
	inner.add_child(actions)
	box.add_child(inner)
	stack.add_child(box)
	return stack


func _footer() -> void:
	var row_actions := Ui.row(8)
	var to_torg := Ui.button("На АвтоТорг", "primary", 46)
	to_torg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	to_torg.pressed.connect(func() -> void:
		State.toast.emit("АвтоТорг — на главном экране", Ui.MUTED))
	row_actions.add_child(to_torg)
	var close_button := Ui.button("Домой", "ghost", 46)
	close_button.pressed.connect(close)
	row_actions.add_child(close_button)
	set_footer([row_actions])
