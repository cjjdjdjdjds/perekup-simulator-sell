extends AppScreen
## Служба и Биржа: ведомства, звания, оклад раз в 30 игровых дней, переводы.

var show_agency_list := false


func _init() -> void:
	app_id = "sluzhba"
	title_text = "Служба"
	subtitle_text = "Биржа официального трудоустройства"
	tone = Ui.AMBER


func build() -> void:
	add(_service_card())
	add(_operation_block())
	if show_agency_list:
		for agency in Data.AGENCIES:
			add(_agency_card(agency))
	else:
		add(_birzha_card())
	_footer()


func _service_card() -> Control:
	var agency := Data.agency_by_id(str(State.profile.get("agency", "army")))
	var rank := clampi(int(State.profile.get("rank", 0)), 0, agency["ranks"].size() - 1)
	var box := Ui.card(20, Color("1a1712"), 16)
	var stack := Ui.col(8)
	stack.add_child(Ui.label(str(agency["title"]), 11, Ui.AMBER, "semi"))
	var head := Ui.row(12)
	head.add_child(Ui.tinted(Ui.AMBER, "★", 46))
	var mid := Ui.col(2)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label(str(agency["ranks"][rank]), 19, Ui.TEXT, "bold"))
	mid.add_child(Ui.label("Уровень %d из %d · %s" % [rank + 1, agency["ranks"].size(), agency["title"]], 11, Ui.DIM))
	head.add_child(mid)
	stack.add_child(head)
	var stats := Ui.row(8)
	stats.add_child(Ui.stat(Ui.money_short(State.payroll()), "оклад"))
	stats.add_child(Ui.stat(str(int(State.profile.get("shifts", 0))) + " дн.", "выслуга"))
	stats.add_child(Ui.stat(str(int(State.profile.get("rank", 0)) + 1), "звание"))
	stack.add_child(stats)
	var promote := Ui.button("Повысить звание · " + Ui.money_short(State.payroll() * 3), "primary", 42)
	promote.pressed.connect(func() -> void:
		State.promote()
		refresh())
	stack.add_child(promote)
	box.add_child(stack)
	return box


func _operation_block() -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Совместная операция", 11, Ui.DIM, "semi"))
	stack.add_child(Ui.label("Учения «Безопасный город»", 17, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Армия, МВД и МЧС отрабатывают действия при угрозе городу.", 11, Ui.MUTED))
	for unit in [{"name": "Армия", "value": 1.0, "tone": Ui.GREEN},
			{"name": "МВД", "value": 1.0, "tone": Ui.BLUE},
			{"name": "МЧС", "value": 0.62, "tone": Ui.AMBER}]:
		var line := Ui.row(8)
		var name_label := Ui.label(str(unit["name"]), 12, Ui.MUTED)
		name_label.custom_minimum_size = Vector2(58, 0)
		line.add_child(name_label)
		var bar := Ui.progress(float(unit["value"]), unit["tone"], 6)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(bar)
		stack.add_child(line)
	stack.add_child(Ui.label("До конца операции 9:27 · ваше ведомство не участвует", 11, Ui.DIM))
	box.add_child(stack)
	return box


func _birzha_card() -> Control:
	var box := Ui.card(16, Color("141a26"), 16)
	var stack := Ui.col(8)
	stack.add_child(Ui.label("Биржа", 18, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("Официальное трудоустройство · 4 ведомства · 9 843 игрока", 12, Ui.MUTED))
	var open := Ui.button("Все ведомства", "ghost", 42)
	open.pressed.connect(func() -> void:
		show_agency_list = true
		refresh())
	stack.add_child(open)
	box.add_child(stack)
	return box


func _agency_card(agency: Dictionary) -> Control:
	var box := Ui.card(16, Ui.CARD, 14)
	var stack := Ui.col(8)
	var head := Ui.row(10)
	var mid := Ui.col(1)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label(str(agency["title"]), 15, Ui.TEXT, "semi"))
	mid.add_child(Ui.label(str(agency["note"]), 11, Ui.DIM))
	head.add_child(mid)
	if str(agency["id"]) == str(State.profile.get("agency", "army")):
		head.add_child(Ui.pill("вы здесь", Ui.GREEN))
	stack.add_child(head)
	var ranks := ""
	for rank_title in agency["ranks"]:
		ranks += str(rank_title) + " · "
	stack.add_child(Ui.label(ranks.trim_suffix(" · "), 11, Ui.MUTED))
	var lowest := int(agency["pay"][0])
	var highest := int(agency["pay"][agency["pay"].size() - 1])
	stack.add_child(Ui.key_value("Оклад", Ui.money_short(lowest) + " → " + Ui.money_short(highest), Ui.AMBER))
	var transfer := Ui.button("Перевестись", "ghost", 38)
	transfer.add_theme_font_size_override("font_size", 12)
	transfer.disabled = str(agency["id"]) == str(State.profile.get("agency", "army"))
	transfer.pressed.connect(func() -> void:
		State.transfer_to(str(agency["id"]))
		refresh())
	stack.add_child(transfer)
	box.add_child(stack)
	return box


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	var birzha := Ui.button("Биржа", "ghost", 46)
	birzha.pressed.connect(func() -> void:
		show_agency_list = not show_agency_list
		refresh())
	actions.add_child(birzha)
	set_footer([actions])
