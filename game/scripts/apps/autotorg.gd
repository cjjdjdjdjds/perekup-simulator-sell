extends AppScreen
## АвтоТорг: объявления живых продавцов, торг, покупка и продажа своего гаража.

var tab := "list"
var city := "all"
var sort_mode := "top"
var expanded := ""
var deals_done := 0


func _init() -> void:
	app_id = "autotorg"
	title_text = "АвтоТорг"
	subtitle_text = "Машины от живых людей"
	tone = Color("e8a33d")


func build() -> void:
	add(_hero())
	add(_tabs())
	if tab == "list":
		add(_filters())
		_list_feed()
	else:
		_garage()
	_footer()


func _hero() -> Control:
	var box := Ui.card(20, Color("141c26"), 16)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Рынок игроков · вся Россия", 11, Ui.DIM, "semi"))
	stack.add_child(Ui.label("АвтоТорг", 26, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Только живые продавцы: торг, личная цена, безопасная сделка.", 12, Ui.MUTED))
	var stats := Ui.row(8)
	stats.add_child(_stat_box(str(State.listings.size()), "объявлений"))
	stats.add_child(_stat_box(str(State.garage.size()), "в гараже"))
	stats.add_child(_stat_box("Ставрополь", "ваш город"))
	stack.add_child(stats)
	box.add_child(stack)
	return box


func _stat_box(value: String, caption_text: String) -> Control:
	var box := Ui.card(14, Color(1, 1, 1, 0.05), 10)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var stack := Ui.col(1)
	var head := Ui.label(value, 15, Ui.TEXT, "bold")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(head)
	var caption := Ui.label(caption_text, 10, Ui.DIM)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(caption)
	box.add_child(stack)
	return box


func _tabs() -> Control:
	var row_tabs := Ui.row(8)
	row_tabs.add_child(_tab_button("Объявления", "list"))
	row_tabs.add_child(_tab_button("Гараж · " + str(State.garage.size()), "garage"))
	return row_tabs


func _tab_button(text_value: String, mode: String) -> Control:
	var kind := "primary" if tab == mode else "ghost"
	var node := Ui.button(text_value, kind, 40)
	node.add_theme_font_size_override("font_size", 13)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.pressed.connect(func() -> void:
		tab = mode
		expanded = ""
		refresh())
	return node


func _filters() -> Control:
	var stack := Ui.col(8)
	var cities := Ui.row(8)
	cities.add_child(_chip("Вся Россия", city == "all", func() -> void:
		city = "all"
		refresh()))
	cities.add_child(_chip("Ставрополь", city == "stav", func() -> void:
		city = "stav"
		refresh()))
	stack.add_child(cities)
	var sorts := Ui.row(8)
	sorts.add_child(_chip("Топ", sort_mode == "top", func() -> void:
		sort_mode = "top"
		refresh()))
	sorts.add_child(_chip("Дешевле", sort_mode == "cheap", func() -> void:
		sort_mode = "cheap"
		refresh()))
	sorts.add_child(_chip("Дороже", sort_mode == "rich", func() -> void:
		sort_mode = "rich"
		refresh()))
	stack.add_child(sorts)
	return stack


func _chip(text_value: String, active: bool, callable: Callable) -> Control:
	var node := Ui.button(text_value, "primary" if active else "ghost", 34)
	node.add_theme_font_size_override("font_size", 12)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.pressed.connect(callable)
	return node


func _list_feed() -> void:
	var items: Array = State.listings.duplicate()
	if city == "stav":
		items = items.filter(func(item: Dictionary) -> bool:
			return str(item.get("city", "")) == "Ставрополь")
	if sort_mode == "cheap":
		items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a["price"]) < int(b["price"]))
	elif sort_mode == "rich":
		items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a["price"]) > int(b["price"]))
	var shown := 0
	for item in items:
		if shown >= 10:
			break
		add(_listing_card(item))
		shown += 1
	if shown == 0:
		add(empty_state("Пока пусто. Обнови рынок."))


func _listing_card(item: Dictionary) -> Control:
	var car := Data.car_by_id(str(item["car_id"]))
	if car.is_empty():
		return Ui.spacer(1)
	var box := Ui.card(18, Ui.CARD, 0)
	var stack := Ui.col(0)
	stack.add_child(Ui.photo(str(car["photo"]), 132, 0.06))
	var inner := MarginContainer.new()
	inner.add_theme_constant_override("margin_left", 14)
	inner.add_theme_constant_override("margin_right", 14)
	inner.add_theme_constant_override("margin_top", 10)
	inner.add_theme_constant_override("margin_bottom", 12)
	var text_stack := Ui.col(4)
	inner.add_child(text_stack)
	var head := Ui.row(8)
	head.add_child(Ui.pill(str(car["klass"]), Data.app_tone(app_id)))
	head.add_child(Ui.flex())
	head.add_child(Ui.label(str(item["city"]), 11, Ui.DIM))
	text_stack.add_child(head)
	text_stack.add_child(Ui.label(
		"%s %s, %d" % [car["brand"], car["model"], int(car["year"])], 17, Ui.TEXT, "bold"))
	var price_row := Ui.row(8)
	price_row.add_child(Ui.label(Ui.money(int(item["price"])), 19, Ui.TEXT, "bold"))
	price_row.add_child(Ui.flex())
	var wear_tone: Color = Ui.RED if int(item["wear"]) > 40 else Ui.GREEN
	price_row.add_child(Ui.pill("износ " + str(int(item["wear"])) + " %", wear_tone))
	text_stack.add_child(price_row)
	text_stack.add_child(Ui.label(
		"Продавец " + str(item["seller"]) + " · " + str(int(item["offers"])) + " предложений", 11, Ui.DIM))
	stack.add_child(inner)

	if expanded == str(item["id"]):
		stack.add_child(_details(item, car))
	else:
		var open = Ui.button("Подробнее и торг", "ghost", 38)
		open.add_theme_font_size_override("font_size", 12)
		open.pressed.connect(func() -> void:
			expanded = str(item["id"])
			refresh())
		var pad := MarginContainer.new()
		pad.add_theme_constant_override("margin_left", 14)
		pad.add_theme_constant_override("margin_right", 14)
		pad.add_theme_constant_override("margin_bottom", 12)
		pad.add_child(open)
		stack.add_child(pad)
	box.add_child(stack)
	return box


func _details(item: Dictionary, car: Dictionary) -> Control:
	var stack := Ui.col(8)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	var spec_grid := GridContainer.new()
	spec_grid.columns = 3
	spec_grid.add_theme_constant_override("h_separation", 8)
	spec_grid.add_theme_constant_override("v_separation", 10)
	spec_grid.add_child(Ui.stat(str(int(car["power"])) + " л.с.", "мощность"))
	spec_grid.add_child(Ui.stat("%.1f с" % float(car["accel"]), "до 100"))
	spec_grid.add_child(Ui.stat(str(int(car["speed"])) + " км/ч", "максимум"))
	stack.add_child(spec_grid)
	stack.add_child(Ui.key_value("Средняя цена по рынку", Ui.money(int(car["price"]))))
	stack.add_child(Ui.key_value("Рекомендация перекупа",
		Ui.money(State.car_price_advice(str(car["id"]), int(item["wear"]))), Ui.GREEN))
	var actions := Ui.row(8)
	var buy := Ui.button("Купить", "primary", 42)
	buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buy.pressed.connect(func() -> void:
		if State.buy_car(str(item["id"])):
			expanded = ""
			refresh())
	actions.add_child(buy)
	var torg := Ui.button("Торг −8 %", "ghost", 42)
	torg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	torg.pressed.connect(func() -> void:
		if State.pay(int(int(item["price"]) * 0.08)):
			State.earn(int(int(item["price"]) * 0.08))
			State.toast.emit("Продавец скинул 8 % — цена в силе", Ui.GREEN)
		else:
			State.toast.emit("Продавец отказался торговаться", Ui.RED)
		refresh())
	actions.add_child(torg)
	stack.add_child(actions)
	margin.add_child(stack)
	return margin


func _garage() -> void:
	if State.garage.is_empty():
		add(empty_state("Гараж пуст. Купи первую машину на АвтоТорге."))
		return
	for item in State.garage:
		add(_garage_card(item))


func _garage_card(item: Dictionary) -> Control:
	var car := Data.car_by_id(str(item["car_id"]))
	if car.is_empty():
		return Ui.spacer(1)
	var box := Ui.card(18, Ui.CARD, 0)
	var stack := Ui.col(0)
	stack.add_child(Ui.photo(str(car["photo"]), 120, 0.06))
	var inner := MarginContainer.new()
	inner.add_theme_constant_override("margin_left", 14)
	inner.add_theme_constant_override("margin_right", 14)
	inner.add_theme_constant_override("margin_top", 10)
	inner.add_theme_constant_override("margin_bottom", 12)
	var text_stack := Ui.col(6)
	inner.add_child(text_stack)
	text_stack.add_child(Ui.label("%s %s" % [car["brand"], car["model"]], 16, Ui.TEXT, "bold"))
	text_stack.add_child(Ui.key_value("Номер", str(item.get("plate", "—"))))
	text_stack.add_child(Ui.key_value("Покупал за", Ui.money(int(item["bought_for"]))))
	text_stack.add_child(Ui.label("Износ " + str(int(item["wear"])) + " %", 12, Ui.MUTED, "semi"))
	text_stack.add_child(Ui.progress(float(item["wear"]) / 100.0, Ui.RED, 5))
	var price := State.car_price_advice(str(item["car_id"]), int(item["wear"]))
	var actions := Ui.row(8)
	var sell := Ui.button("Продать за " + Ui.money_short(price), "primary", 40)
	sell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sell.add_theme_font_size_override("font_size", 12)
	sell.pressed.connect(func() -> void:
		if State.sell_car(str(item["uid"]), price):
			deals_done += 1
			refresh())
	actions.add_child(sell)
	var repair := Ui.button("Ремонт", "ghost", 40)
	repair.add_theme_font_size_override("font_size", 12)
	repair.pressed.connect(func() -> void:
		State.repair_car(str(item["uid"]))
		refresh())
	actions.add_child(repair)
	text_stack.add_child(actions)
	stack.add_child(inner)
	box.add_child(stack)
	return box


func _footer() -> void:
	var actions := Ui.row(8)
	var main_button := Ui.button("Обновить рынок", "primary", 46)
	main_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_button.pressed.connect(func() -> void:
		State.refresh_market()
		refresh())
	actions.add_child(main_button)
	var home := Ui.button("Домой", "ghost", 46)
	home.pressed.connect(close)
	actions.add_child(home)
	set_footer([actions])
