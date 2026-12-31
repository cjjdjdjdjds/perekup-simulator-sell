extends AppScreen
## Недвижимость: покупка, ипотека и аренда. Квартиры приносят деньги каждый игровой день.

var tab := "market"


func _init() -> void:
	app_id = "realty"
	title_text = "Недвижимость"
	subtitle_text = "Квартиры, ипотека, аренда"
	tone = Ui.BLUE


func build() -> void:
	add(_tabs())
	if tab == "market":
		_market_feed()
	else:
		_my_feed()
	_footer()


func _tabs() -> Control:
	var row_tabs := Ui.row(8)
	row_tabs.add_child(_tab_button("Рынок", "market"))
	row_tabs.add_child(_tab_button("У меня · " + str(State.realty.size()), "mine"))
	return row_tabs


func _tab_button(text_value: String, mode: String) -> Control:
	var node := Ui.button(text_value, "primary" if tab == mode else "ghost", 40)
	node.add_theme_font_size_override("font_size", 13)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.pressed.connect(func() -> void:
		tab = mode
		refresh())
	return node


func _market_feed() -> void:
	for flat in Data.FLATS:
		add(_flat_card(flat))
	add(note("Ипотека: взнос 10 %, остальное уходит в кредит под 0,54 % в день."))


func _flat_card(flat: Dictionary) -> Control:
	var box := Ui.card(18, Ui.CARD, 0)
	var stack := Ui.col(0)
	stack.add_child(Ui.photo(str(flat["photo"]), 120, 0.06))
	var inner := MarginContainer.new()
	inner.add_theme_constant_override("margin_left", 14)
	inner.add_theme_constant_override("margin_right", 14)
	inner.add_theme_constant_override("margin_top", 10)
	inner.add_theme_constant_override("margin_bottom", 12)
	var text_stack := Ui.col(6)
	inner.add_child(text_stack)
	text_stack.add_child(Ui.pill("ниже рынка на 8 %", Ui.GREEN))
	text_stack.add_child(Ui.label(str(flat["title"]), 16, Ui.TEXT, "bold"))
	text_stack.add_child(Ui.label(str(flat["address"]), 11, Ui.DIM))
	var specs := Ui.row(8)
	specs.add_child(Ui.stat(str(int(flat["area"])) + " м²", "площадь"))
	specs.add_child(Ui.stat(Ui.money_short(int(flat["per_m2"])), "за м²"))
	specs.add_child(Ui.stat(str(flat["rooms"]), "дом"))
	text_stack.add_child(specs)
	text_stack.add_child(Ui.key_value("Аренда", "≈ " + Ui.money(int(flat["rent"])) + " / день", Ui.GREEN))
	var buy := Ui.button("Купить · " + Ui.money_short(int(flat["price"])), "primary", 42)
	buy.add_theme_font_size_override("font_size", 13)
	buy.pressed.connect(func() -> void:
		if State.buy_flat(str(flat["id"])):
			refresh())
	text_stack.add_child(buy)
	var mortgage := Ui.button("В ипотеку · взнос " + Ui.money_short(int(int(flat["price"]) * 0.1)), "ghost", 38)
	mortgage.add_theme_font_size_override("font_size", 12)
	mortgage.pressed.connect(func() -> void:
		if State.buy_flat_mortgage(str(flat["id"])):
			refresh())
	text_stack.add_child(mortgage)
	stack.add_child(inner)
	box.add_child(stack)
	return box


func _my_feed() -> void:
	if State.realty.is_empty():
		add(empty_state("Пока ничего не куплено. Начни с однушки на Гагарина."))
		return
	var income := 0
	for item in State.realty:
		var flat := Data.flat_by_id(str(item["flat_id"]))
		income += int(item["rent"])
		var box := Ui.card(16, Ui.CARD, 14)
		var stack := Ui.col(6)
		stack.add_child(Ui.label(str(flat["title"]), 15, Ui.TEXT, "semi"))
		stack.add_child(Ui.label(str(flat["address"]), 11, Ui.DIM))
		stack.add_child(Ui.key_value("Аренда в день", Ui.money(int(item["rent"])), Ui.GREEN))
		if bool(item.get("mortgage", false)):
			stack.add_child(Ui.pill("в ипотеке", Ui.AMBER))
		var sell := Ui.button("Продать за " + Ui.money_short(int(flat["price"]) * 9 / 10), "ghost", 38)
		sell.add_theme_font_size_override("font_size", 12)
		sell.pressed.connect(func() -> void:
			if State.sell_flat(str(item["uid"])):
				refresh())
		stack.add_child(sell)
		box.add_child(stack)
		add(box)
	add(note("Итого аренда: " + Ui.money(income) + " каждый игровой день."))


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var list_button := Ui.button("Рынок", "ghost", 46)
	list_button.pressed.connect(func() -> void:
		tab = "market"
		refresh())
	actions.add_child(list_button)
	set_footer([actions])
