extends AppScreen
## ТаксоГО: смена на линии. Чем мощнее машина в гараже, тем дороже заказы.

var busy := false
var rides := 0
var earned := 0


func _init() -> void:
	app_id = "taxigo"
	title_text = "ТаксоГО"
	subtitle_text = "Смена на линии"
	tone = Ui.AMBER


func build() -> void:
	add(_hero())
	add(_car_hint())
	add(_order_block())
	add(note("Заказы идут 20 реальных секунд. Без своей машины платят меньше — такси дают на смену."))
	_footer()


func _hero() -> Control:
	var box := Ui.card(18, Color("1b1712"), 16)
	var stack := Ui.col(6)
	stack.add_child(Ui.label("ТаксоГО", 22, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Город Ставрополь · спрос высокий · коэффициент 1,3", 12, Ui.MUTED))
	var stats := Ui.row(8)
	stats.add_child(Ui.stat(str(rides), "поездок"))
	stats.add_child(Ui.stat(Ui.money_short(earned), "за смену"))
	stats.add_child(Ui.stat("4,9", "рейтинг"))
	stack.add_child(stats)
	box.add_child(stack)
	return box


func _car_hint() -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(4)
	if State.garage.is_empty():
		stack.add_child(Ui.label("Своей машины нет", 14, Ui.TEXT, "semi"))
		stack.add_child(Ui.label("Возьмёшь машину парка — заберёшь 55 % выручки.", 11, Ui.DIM))
	else:
		var item: Dictionary = State.garage[0]
		var car := Data.car_by_id(str(item["car_id"]))
		stack.add_child(Ui.label("%s %s" % [car["brand"], car["model"]], 14, Ui.TEXT, "semi"))
		stack.add_child(Ui.label("Своя машина: 100 % выручки, износ растёт", 11, Ui.GREEN))
	box.add_child(stack)
	return box


func _order_block() -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Заказ", 12, Ui.DIM, "semi"))
	stack.add_child(Ui.label("Пятигорск → Ставрополь", 16, Ui.TEXT, "bold"))
	stack.add_child(Ui.key_value("Расстояние", "41 км"))
	stack.add_child(Ui.key_value("Оплата", Ui.money(_order_price()), Ui.GREEN))
	var go := Ui.button("Выйти на линию" if not busy else "На линии…", "primary", 44)
	go.disabled = busy
	go.pressed.connect(func() -> void:
		_drive())
	stack.add_child(go)
	box.add_child(stack)
	return box


func _order_price() -> int:
	var base := 1800
	if not State.garage.is_empty():
		var item: Dictionary = State.garage[0]
		var car := Data.car_by_id(str(item["car_id"]))
		base += int(car.get("power", 100)) * 12
	return base


func _drive() -> void:
	busy = true
	refresh()
	await get_tree().create_timer(20.0).timeout
	if not is_inside_tree():
		return
	var pay_amount := _order_price()
	if State.garage.is_empty():
		pay_amount = int(pay_amount * 0.55)
	State.earn(pay_amount)
	State.add_xp(9)
	rides += 1
	earned += pay_amount
	busy = false
	State.toast.emit("Заказ закрыт: +" + Ui.money(pay_amount), Ui.GREEN)
	refresh()


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var garage := Ui.button("АвтоТорг", "ghost", 46)
	garage.pressed.connect(close)
	actions.add_child(garage)
	set_footer([actions])
