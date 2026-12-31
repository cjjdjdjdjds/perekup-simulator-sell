extends AppScreen
## Бизнес: своё дело, коммерция, таксопарк и автобаза. Каждый бизнес платит раз в игровой день.

var mode := "moe_delo"

const OFFERS := [
	{"id": "avtobaza", "title": "Моя Автобаза", "note": "Пять эвакуаторов и склад", "price": 500000, "income": 45000},
	{"id": "taxopark", "title": "Таксопарк", "note": "Машины в аренду водителям", "price": 1200000, "income": 110000},
	{"id": "prigon", "title": "Пригон", "note": "Перегон машин из Казахстана", "price": 2500000, "income": 240000},
	{"id": "commerce", "title": "Коммерция", "note": "Опт запчастей со склада", "price": 4000000, "income": 420000},
	{"id": "diler", "title": "Я дилер", "note": "Свой шоурум на АвтоТорге", "price": 8000000, "income": 900000},
]


func _init() -> void:
	app_id = "business"
	title_text = "Бизнес"
	subtitle_text = "Своё дело и пассивный доход"
	tone = Ui.BLUE


func build() -> void:
	add(_hero())
	add(_owned_block())
	add(_offers_block())
	add(note("Бизнес платит каждый игровой день, пока игра открыта. Доход капает в основной счёт."))
	_footer()


func _hero() -> Control:
	var box := Ui.card(18, Color("141a22"), 16)
	var stack := Ui.col(6)
	stack.add_child(Ui.label("Моё дело", 20, Ui.TEXT, "bold"))
	var income := 0
	for biz in State.profile.get("businesses", []):
		income += int(biz.get("income", 0))
	stack.add_child(Ui.label("Суммарный доход: " + Ui.money(income) + " в день", 12, Ui.MUTED))
	var stats := Ui.row(8)
	stats.add_child(Ui.stat(str(State.profile.get("businesses", []).size()), "бизнесов"))
	stats.add_child(Ui.stat(Ui.money_short(income), "в день", Ui.GREEN))
	stats.add_child(Ui.stat(Ui.money_short(State.money()), "на счету"))
	stack.add_child(stats)
	box.add_child(stack)
	return box


func _owned_block() -> Control:
	var list: Array = State.profile.get("businesses", [])
	if list.is_empty():
		return Ui.spacer(1)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Уже работает", 12, Ui.DIM, "semi"))
	for biz in list:
		var box := Ui.card(14, Ui.CARD, 12)
		var row_in = Ui.row(8)
		row_in.add_child(Ui.pill("+", Ui.GREEN))
		var mid := Ui.col(1)
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid.add_child(Ui.label(str(biz.get("title", "Бизнес")), 13, Ui.TEXT, "semi"))
		mid.add_child(Ui.label("+" + Ui.money(int(biz.get("income", 0))) + " в день", 11, Ui.GREEN))
		row_in.add_child(mid)
		box.add_child(row_in)
		stack.add_child(box)
	return stack


func _offers_block() -> Control:
	var stack := Ui.col(10)
	stack.add_child(Ui.label("Купить бизнес", 12, Ui.DIM, "semi"))
	for offer in OFFERS:
		var owned := false
		for biz in State.profile.get("businesses", []):
			if str(biz.get("id", "")) == str(offer["id"]):
				owned = true
		var box := Ui.card(16, Ui.CARD, 14)
		var inner := Ui.col(6)
		inner.add_child(Ui.label(str(offer["title"]), 15, Ui.TEXT, "semi"))
		inner.add_child(Ui.label(str(offer["note"]), 11, Ui.DIM))
		inner.add_child(Ui.key_value("Доход", "+" + Ui.money(int(offer["income"])) + " / день", Ui.GREEN))
		var buy := Ui.button("Купить" if not owned else "Уже ваше", "primary" if not owned else "ghost", 40)
		buy.add_theme_font_size_override("font_size", 12)
		buy.disabled = owned
		buy.pressed.connect(func() -> void:
			if State.buy_business(str(offer["id"]), str(offer["title"]), int(offer["price"]), int(offer["income"])):
				refresh())
		inner.add_child(buy)
		inner.add_child(Ui.label("Цена: " + Ui.money(int(offer["price"])), 11, Ui.MUTED))
		box.add_child(inner)
		stack.add_child(box)
	return stack


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var jobs := Ui.button("Подработка", "ghost", 46)
	jobs.pressed.connect(func() -> void:
		Router.open("jobs"))
	actions.add_child(jobs)
	set_footer([actions])
