extends AppScreen
## Азарт: 777, колесо и апгрейдер. Ставки — игровые рубли.

var mode := "slots"
var bet := 1000
var history: Array = []


func _init() -> void:
	app_id = "azart"
	title_text = "Азарт"
	subtitle_text = "777 · колесо · апгрейдер"
	tone = Color("e2574c")


func build() -> void:
	add(_hero())
	add(_mode_tabs())
	add(_bet_row())
	if mode == "slots":
		add(_slots_block())
	elif mode == "wheel":
		add(_wheel_block())
	else:
		add(_upgrade_block())
	if not history.is_empty():
		add(_history_block())
	add(note("Это симулятор: здесь проигрывают так же, как в жизни. Деньги только игровые."))
	_footer()


func _hero() -> Control:
	var box := Ui.card(18, Color("1c1214"), 16)
	var stack := Ui.col(4)
	stack.add_child(Ui.label("Азарт", 22, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Ставка списывается мгновенно, выигрыш — сразу в кассу", 12, Ui.MUTED))
	stack.add_child(Ui.stat(Ui.money_short(State.money()), "на счету", Ui.GREEN))
	box.add_child(stack)
	return box


func _mode_tabs() -> Control:
	var row_tabs := Ui.row(8)
	row_tabs.add_child(_tab("777", "slots"))
	row_tabs.add_child(_tab("Колесо", "wheel"))
	row_tabs.add_child(_tab("Upgrader", "upgrade"))
	return row_tabs


func _tab(text_value: String, key: String) -> Control:
	var node := Ui.button(text_value, "primary" if mode == key else "ghost", 38)
	node.add_theme_font_size_override("font_size", 12)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.pressed.connect(func() -> void:
		mode = key
		refresh())
	return node


func _bet_row() -> Control:
	var row_bets := Ui.row(8)
	for value in [1000, 10000, 100000]:
		var node := Ui.button(Ui.money_short(value), "primary" if bet == value else "ghost", 36)
		node.add_theme_font_size_override("font_size", 12)
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		node.pressed.connect(func() -> void:
			bet = value
			refresh())
		row_bets.add_child(node)
	return row_bets


func _slots_block() -> Control:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(10)
	var reels := Ui.row(8)
	var letters: Array = []
	for symbol in ["7", "BAR", "A"]:
		var cell := Ui.card(12, Ui.CARD_HI, 14)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var letter := Ui.label(symbol, 26, Ui.AMBER, "bold")
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(letter)
		letters.append(letter)
		reels.add_child(cell)
	stack.add_child(reels)
	var spin := Ui.button("Крутить за " + Ui.money_short(bet), "primary", 44)
	spin.pressed.connect(func() -> void:
		if spin.disabled:
			return
		spin.disabled = true
		Anim.roll_symbols(letters, ["7", "BAR", "A", "★", "♦", "🍒"], func() -> void:
			State.spin_slots(bet)
			history.push_front("777: ставка " + Ui.money_short(bet))
			if history.size() > 5:
				history = history.slice(0, 5)
			refresh()))
	stack.add_child(spin)
	box.add_child(stack)
	return box


func _wheel_block() -> Control:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(10)
	var segments := Ui.row(4)
	for segment in Data.WHEEL:
		var tone := Color(str(segment["tone"]))
		var cell := Ui.card(10, Color(tone.r, tone.g, tone.b, 0.18), 6)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var text_value := Ui.label(str(segment["title"]), 10, tone, "semi")
		text_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(text_value)
		segments.add_child(cell)
	stack.add_child(segments)
	var spin := Ui.button("Крутить за " + Ui.money_short(bet), "primary", 44)
	spin.pressed.connect(func() -> void:
		if spin.disabled:
			return
		spin.disabled = true
		var pull := func() -> void:
			State.spin_wheel(bet)
			history.push_front("Колесо: ставка " + Ui.money_short(bet))
			if history.size() > 5:
				history = history.slice(0, 5)
			refresh()
		Anim.spin_wheel(segments, 2, 1.0, pull))
	stack.add_child(spin)
	box.add_child(stack)
	return box


func _upgrade_block() -> Control:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(10)
	stack.add_child(Ui.label("Шанс удвоения: 42 %", 16, Ui.TEXT, "bold"))
	stack.add_child(Ui.progress(0.42, Ui.AMBER, 6))
	stack.add_child(Ui.label("Не повезло — ставка сгорает. Это самая злая кнопка в игре.", 11, Ui.DIM))
	var up := Ui.button("Апгрейд на " + Ui.money_short(bet), "primary", 44)
	up.pressed.connect(func() -> void:
		State.upgrade_bet(bet)
		history.push_front("Upgrader: ставка " + Ui.money_short(bet))
		if history.size() > 5:
			history = history.slice(0, 5)
		refresh())
	stack.add_child(up)
	box.add_child(stack)
	return box


func _history_block() -> Control:
	var box := Ui.card(16, Ui.CARD, 12)
	var stack := Ui.col(4)
	stack.add_child(Ui.label("Последние ставки", 12, Ui.DIM, "semi"))
	for line in history:
		stack.add_child(Ui.label(str(line), 11, Ui.MUTED))
	box.add_child(stack)
	return box


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var bank := Ui.button("В банк", "ghost", 46)
	bank.pressed.connect(func() -> void:
		Router.open("bank"))
	actions.add_child(bank)
	set_footer([actions])
