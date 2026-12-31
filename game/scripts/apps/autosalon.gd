extends AppScreen
## Автосалон: новые машины из наличия и витрина Gold Edition.

var gold := false


func _init() -> void:
	app_id = "autosalon"
	title_text = "Автосалон"
	subtitle_text = "Новые машины · Gold Edition"
	tone = Ui.AMBER


func build() -> void:
	add(_tabs())
	if gold:
		_add_gold_feed()
	else:
		_add_regular_feed()
	add(note("Из салона машина выходит без износа. Gold Edition — сразу с тюнингом и легендой в ПТС."))
	_footer()


func _tabs() -> Control:
	var row_tabs := Ui.row(8)
	row_tabs.add_child(_tab_button("Каталог", false))
	row_tabs.add_child(_tab_button("Gold Edition", true))
	return row_tabs


func _tab_button(text_value: String, mode: bool) -> Control:
	var node := Ui.button(text_value, "primary" if gold == mode else "ghost", 40)
	node.add_theme_font_size_override("font_size", 13)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.pressed.connect(func() -> void:
		gold = mode
		refresh())
	return node


func _add_regular_feed() -> void:
	for car in Data.CARS:
		if bool(car.get("gold", false)):
			continue
		add(_car_card(car, false))


func _add_gold_feed() -> void:
	for car in Data.CARS:
		if bool(car.get("gold", false)):
			add(_car_card(car, true))
	add(note("Здесь стоят машины, которых не бывает в жизни: 1 107 л.с. и 1 213 км/ч."))


func _car_card(car: Dictionary, is_gold: bool) -> Control:
	var box := Ui.card(18, Ui.CARD, 0)
	var stack := Ui.col(0)
	stack.add_child(Ui.photo(str(car["photo"]), 126, 0.06))
	var inner := MarginContainer.new()
	inner.add_theme_constant_override("margin_left", 14)
	inner.add_theme_constant_override("margin_right", 14)
	inner.add_theme_constant_override("margin_top", 10)
	inner.add_theme_constant_override("margin_bottom", 12)
	var text_stack := Ui.col(6)
	inner.add_child(text_stack)
	var head := Ui.row(8)
	head.add_child(Ui.pill("GOLD" if is_gold else str(car["klass"]), Ui.AMBER if is_gold else Ui.BLUE))
	head.add_child(Ui.flex())
	head.add_child(Ui.label(str(int(car["year"])), 11, Ui.DIM))
	text_stack.add_child(head)
	text_stack.add_child(Ui.label("%s %s" % [car["brand"], car["model"]], 16, Ui.TEXT, "bold"))
	var specs := Ui.row(8)
	specs.add_child(Ui.label(str(int(car["power"])) + " л.с.", 11, Ui.MUTED))
	specs.add_child(Ui.label("%.1f с" % float(car["accel"]), 11, Ui.MUTED))
	specs.add_child(Ui.label(str(int(car["speed"])) + " км/ч", 11, Ui.MUTED))
	text_stack.add_child(specs)
	var price := int(car["price"])
	if is_gold:
		price = int(price * 1.35)
	var buy := Ui.button(Ui.money(price) + " · купить", "primary", 42)
	buy.add_theme_font_size_override("font_size", 13)
	buy.pressed.connect(func() -> void:
		if State.buy_new_car(str(car["id"]), is_gold):
			refresh())
	text_stack.add_child(buy)
	stack.add_child(inner)
	box.add_child(stack)
	return box


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var garage := Ui.button("Гараж", "ghost", 46)
	garage.pressed.connect(close)
	actions.add_child(garage)
	set_footer([actions])
