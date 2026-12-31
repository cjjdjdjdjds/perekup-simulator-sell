extends AppScreen
## Аукцион Live: лоты с живым таймером, ставки и выкуп.

var lots: Array = []
var _timer: Timer
var _labels: Array = []


func _init() -> void:
	app_id = "auction"
	title_text = "Аукцион Live"
	subtitle_text = "Торги каждые игровые сутки"
	tone = Color("e2574c")


func build() -> void:
	if lots.is_empty():
		_make_lots()
	add(_hero())
	_labels.clear()
	for lot in lots:
		add(_lot_card(lot))
	if _timer == null:
		_timer = Timer.new()
		_timer.wait_time = 1.0
		_timer.timeout.connect(_tick)
		add_child(_timer)
	_timer.start()
	_footer()


func _make_lots() -> void:
	var pool: Array = []
	for car in Data.CARS:
		pool.append(car)
	for i in range(5):
		var car: Dictionary = pool[randi() % pool.size()]
		lots.append({
			"id": "lot%d" % i,
			"car_id": str(car["id"]),
			"price": int(int(car["price"]) * randf_range(0.35, 0.6)),
			"bids": randi_range(2, 14),
			"ends": Time.get_ticks_msec() + randi_range(40, 400) * 1000,
			"closed": false,
		})


func _hero() -> Control:
	var box := Ui.card(18, Color("1c1315"), 16)
	var stack := Ui.col(6)
	stack.add_child(Ui.label("Аукцион Live", 22, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Новый лот каждые 2 часа · торги в реальном времени", 12, Ui.MUTED))
	var stats := Ui.row(8)
	stats.add_child(Ui.stat(str(lots.size()), "лотов"))
	stats.add_child(Ui.stat(str(int(State.profile.get("deals", 0))), "сделок"))
	stats.add_child(Ui.stat(Ui.money_short(State.money()), "на счету", Ui.GREEN))
	stack.add_child(stats)
	box.add_child(stack)
	return box


func _lot_card(lot: Dictionary) -> Control:
	var car := Data.car_by_id(str(lot["car_id"]))
	var box := Ui.card(16, Ui.CARD, 12)
	var stack := Ui.col(8)
	var head := Ui.row(10)
	head.add_child(Ui.icon_tile(str(car["photo"]), 46, 0.2))
	var mid := Ui.col(1)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label("%s %s" % [car["brand"], car["model"]], 14, Ui.TEXT, "semi"))
	mid.add_child(Ui.label("рынок: " + Ui.money_short(int(car["price"])), 11, Ui.DIM))
	head.add_child(mid)
	var time_label := Ui.label("—", 12, Ui.AMBER, "semi")
	head.add_child(time_label)
	_labels.append({"node": time_label, "lot": lot})
	stack.add_child(head)

	var row_price := Ui.row(8)
	row_price.add_child(Ui.label(Ui.money(int(lot["price"])), 18, Ui.TEXT, "bold"))
	row_price.add_child(Ui.flex())
	row_price.add_child(Ui.pill(str(int(lot["bids"])) + " ставок", Ui.RED))
	stack.add_child(row_price)

	var bid := Ui.button("Ставка +5 %", "primary", 38)
	bid.add_theme_font_size_override("font_size", 12)
	bid.disabled = bool(lot["closed"])
	bid.pressed.connect(func() -> void:
		_place_bid(lot))
	stack.add_child(bid)
	box.add_child(stack)
	_tick_one(time_label, lot)
	return box


func _tick() -> void:
	for entry in _labels:
		_tick_one(entry["node"], entry["lot"])


func _tick_one(node: Label, lot: Dictionary) -> void:
	if bool(lot["closed"]):
		node.text = "закрыт"
		node.add_theme_color_override("font_color", Ui.DIM)
		return
	var left := int(lot["ends"]) - Time.get_ticks_msec()
	if left <= 0:
		lot["closed"] = true
		node.text = "закрыт"
		node.add_theme_color_override("font_color", Ui.DIM)
		return
	node.text = Ui.clock_text(int(left / 1000.0 / 60.0)) + ":" + "%02d" % int(left / 1000.0) % 60
	if left < 60000:
		node.add_theme_color_override("font_color", Ui.RED)


func _place_bid(lot: Dictionary) -> void:
	if bool(lot["closed"]):
		State.toast.emit("Лот закрыт", Ui.RED)
		return
	var bid_price := int(int(lot["price"]) * 1.05)
	if not State.pay(bid_price):
		return
	lot["bids"] = int(lot["bids"]) + 1
	if randf() < 0.72:
		State.add_car(str(lot["car_id"]), 8, bid_price)
		State.add_xp(40)
		State.toast.emit("Лот ваш: " + str(Data.car_by_id(str(lot["car_id"]))["model"]), Ui.GREEN)
		lot["closed"] = true
		lots.erase(lot)
	else:
		State.earn(bid_price)
		State.toast.emit("Ставку перебили — деньги вернулись", Ui.AMBER)
	refresh()


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var reload_button := Ui.button("Новые лоты", "ghost", 46)
	reload_button.pressed.connect(func() -> void:
		lots.clear()
		refresh())
	actions.add_child(reload_button)
	set_footer([actions])
