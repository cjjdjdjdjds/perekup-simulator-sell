extends AppScreen
## RGS Market: контейнеры и кейсы, скупщик запчастей, история дропов.

var tab := "cases"
var drops: Array = []
var spent_total := 0
var earned_total := 0


func _init() -> void:
	app_id = "market"
	title_text = "RGS Market"
	subtitle_text = "Контейнеры и кейсы"
	tone = Color("63c37b")


func build() -> void:
	add(_hero())
	add(_tabs())
	if tab == "cases":
		_cases_feed()
	else:
		_containers_feed()
	if not drops.is_empty():
		add(_last_drops())
	add(note("Скупщик запчастей принимает лут за 75 % от кассы. Кейсы открываются мгновенно."))
	_footer()


func _hero() -> Control:
	var box := Ui.card(20, Color("121a15"), 16)
	var stack := Ui.col(6)
	stack.add_child(Ui.label("RGS Market", 24, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Кейсы, контейнеры и запчасти со всей страны", 12, Ui.MUTED))
	var stats := Ui.row(8)
	stats.add_child(Ui.stat(Ui.money_short(State.money()), "на счету", Ui.GREEN))
	stats.add_child(Ui.stat(Ui.money_short(spent_total), "потрачено"))
	stats.add_child(Ui.stat(Ui.money_short(earned_total), "выпало"))
	stack.add_child(stats)
	box.add_child(stack)
	return box


func _tabs() -> Control:
	var row_tabs := Ui.row(8)
	row_tabs.add_child(_tab_button("Кейсы", "cases"))
	row_tabs.add_child(_tab_button("Контейнеры", "containers"))
	return row_tabs


func _tab_button(text_value: String, mode: String) -> Control:
	var node := Ui.button(text_value, "primary" if tab == mode else "ghost", 40)
	node.add_theme_font_size_override("font_size", 13)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.pressed.connect(func() -> void:
		tab = mode
		refresh())
	return node


func _cases_feed() -> void:
	for item in Data.CASES:
		if int(item["price"]) > 1000000:
			continue
		add(_case_card(item))


func _containers_feed() -> void:
	for item in Data.CASES:
		if int(item["price"]) <= 1000000:
			continue
		add(_case_card(item))
	add(note("Контейнеры приходят морем: деньги уходят сегодня, лут — сразу в кассу."))


func _case_card(item: Dictionary) -> Control:
	var box := Ui.card(18, Ui.CARD, 0)
	var stack := Ui.col(0)
	var top := Ui.row(0)
	var art := Ui.photo("res://assets/photos/container.png", 108, 0.05)
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(art)
	stack.add_child(top)
	var inner := MarginContainer.new()
	inner.add_theme_constant_override("margin_left", 14)
	inner.add_theme_constant_override("margin_right", 14)
	inner.add_theme_constant_override("margin_top", 10)
	inner.add_theme_constant_override("margin_bottom", 12)
	var text_stack := Ui.col(6)
	inner.add_child(text_stack)
	text_stack.add_child(Ui.label(str(item["title"]), 16, Ui.TEXT, "bold"))
	text_stack.add_child(Ui.label(str(item["subtitle"]), 11, Ui.DIM))
	var loot_line := ""
	for loot in item["loot"]:
		if loot_line.length() > 42:
			break
		loot_line += str(loot["title"]) + " · "
	text_stack.add_child(Ui.label(loot_line.trim_suffix(" · "), 11, Ui.MUTED))

	var price_row := Ui.row(6)
	var price_button := Ui.button(Ui.money(int(item["price"])), "primary", 40)
	price_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	price_button.add_theme_font_size_override("font_size", 13)
	price_button.pressed.connect(func() -> void:
		_open(str(item["id"]), 1))
	price_row.add_child(price_button)
	for bulk in item.get("bulk", []):
		var count := int(bulk["count"])
		var bulk_button := Ui.button("×" + str(count), "ghost", 40)
		bulk_button.add_theme_font_size_override("font_size", 13)
		bulk_button.pressed.connect(func() -> void:
			_open(str(item["id"]), count))
		price_row.add_child(bulk_button)
	text_stack.add_child(price_row)
	stack.add_child(inner)
	box.add_child(stack)
	return box


func _open(case_id: String, count: int) -> void:
	var before := State.money()
	var results := State.open_case(case_id, count)
	if results.is_empty():
		return
	spent_total += before - State.money()
	var gained := 0
	for loot in results:
		gained += int(loot["value"])
		drops.push_front(str(loot["title"]) + " · " + Ui.money(int(loot["value"])))
	earned_total += gained
	if drops.size() > 6:
		drops = drops.slice(0, 6)
	refresh()
	Anim.flash(self, 0.45)
	var first_block := body.get_child(0)
	if first_block is Control:
		Anim.pop(first_block as Control)
	if gained >= 100000:
		State.toast.emit("Крупный дроп: " + Ui.money(gained), Ui.AMBER)


func _last_drops() -> Control:
	var box := Ui.card(16, Ui.CARD, 12)
	var stack := Ui.col(6)
	stack.add_child(Ui.label("Последние дропы", 12, Ui.MUTED, "semi"))
	for line in drops:
		stack.add_child(Ui.label(str(line), 12, Ui.TEXT))
	box.add_child(stack)
	return box


func _footer() -> void:
	var actions := Ui.row(8)
	var back_button := Ui.button("Домой", "primary", 46)
	back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_button.pressed.connect(close)
	actions.add_child(back_button)
	var garage := Ui.button("Гараж", "ghost", 46)
	garage.pressed.connect(close)
	actions.add_child(garage)
	set_footer([actions])
