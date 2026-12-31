extends AppScreen
## СТО: диагностика, ремонт и тюнинг машин из гаража.


func _init() -> void:
	app_id = "sto"
	title_text = "СТО"
	subtitle_text = "Ремонт, диагностика, тюнинг"
	tone = Color("e2574c")


func build() -> void:
	add(_hero())
	if State.garage.is_empty():
		add(empty_state("Ремонтировать нечего: гараж пуст."))
		_footer()
		return
	for item in State.garage:
		add(_car_card(item))
	add(note("Ремонт снимает 40 %% износа. Тюнинг поднимает цену на перепродаже и даёт опыт."))
	_footer()


func _hero() -> Control:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(6)
	stack.add_child(Ui.label("Мастерская", 20, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Диагностика бесплатно, работы по прайсу. Очередь 3 машины.", 12, Ui.MUTED))
	var stats := Ui.row(8)
	stats.add_child(Ui.stat(str(State.garage.size()), "машин в работе"))
	stats.add_child(Ui.stat(Ui.money_short(State.money()), "на счету", Ui.GREEN))
	stack.add_child(stats)
	box.add_child(stack)
	return box


func _car_card(item: Dictionary) -> Control:
	var car := Data.car_by_id(str(item["car_id"]))
	if car.is_empty():
		return Ui.spacer(1)
	var box := Ui.card(18, Ui.CARD, 14)
	var stack := Ui.col(8)
	var head := Ui.row(10)
	head.add_child(Ui.icon_tile(str(car["photo"]), 44, 0.2))
	var mid := Ui.col(1)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label("%s %s" % [car["brand"], car["model"]], 14, Ui.TEXT, "semi"))
	var state_text := "тюнинг есть" if bool(item.get("tuned", false)) else "сток"
	mid.add_child(Ui.label("износ " + str(int(item["wear"])) + " % · " + state_text, 11, Ui.DIM))
	head.add_child(mid)
	head.add_child(Ui.pill(str(car["klass"]), Ui.AMBER))
	stack.add_child(head)
	stack.add_child(Ui.progress(float(item["wear"]) / 100.0, Ui.RED, 5))

	var costs := Ui.row(8)
	var repair := Ui.button("Ремонт " + Ui.money_short(State.repair_cost(str(item["uid"]))), "primary", 40)
	repair.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	repair.add_theme_font_size_override("font_size", 12)
	repair.pressed.connect(func() -> void:
		State.repair_car(str(item["uid"]))
		refresh())
	costs.add_child(repair)
	var tune := Ui.button("Тюнинг", "ghost", 40)
	tune.add_theme_font_size_override("font_size", 12)
	tune.disabled = bool(item.get("tuned", false))
	tune.pressed.connect(func() -> void:
		State.tune_car(str(item["uid"]))
		refresh())
	costs.add_child(tune)
	stack.add_child(costs)
	box.add_child(stack)
	return box


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var torg := Ui.button("Продать", "ghost", 46)
	torg.pressed.connect(close)
	actions.add_child(torg)
	set_footer([actions])
