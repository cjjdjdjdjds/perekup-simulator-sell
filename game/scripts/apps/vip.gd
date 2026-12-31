extends AppScreen
## VIP: подписка, которая расширяет гараж и ускоряет опыт.

const TIERS := [
	{
		"id": "vip", "title": "VIP", "price": 29000, "tone": "e8a33d",
		"perks": ["+1 слот в гараже", "+10 % к опыту за сделки", "Значок в чате"],
	},
	{
		"id": "gold", "title": "VIP GOLD", "price": 99000, "tone": "63c37b",
		"perks": ["+2 слота в гараже", "+25 % к опыту за сделки", "Доступ к Gold Edition", "Приоритет в аукционе"],
	},
]


func _init() -> void:
	app_id = "vip"
	title_text = "VIP"
	subtitle_text = "Подписка на 30 игровых дней"
	tone = Ui.AMBER


func build() -> void:
	add(_status())
	for tier in TIERS:
		add(_tier_card(tier))
	add(note("Подписка покупается за игровые рубли. Слоты гаража не отнимаются при продлении."))
	_footer()


func _status() -> Control:
	var box := Ui.card(18, Color("1c1a12"), 16)
	var stack := Ui.col(4)
	stack.add_child(Ui.label("Статус", 11, Ui.DIM, "semi"))
	stack.add_child(Ui.label("Активен" if bool(State.profile.get("vip", false)) else "Не активен",
		20, Ui.GREEN if bool(State.profile.get("vip", false)) else Ui.MUTED, "bold"))
	stack.add_child(Ui.label("Слотов в гараже: " + str(int(State.profile.get("car_slots", 4))), 12, Ui.MUTED))
	box.add_child(stack)
	return box


func _tier_card(tier: Dictionary) -> Control:
	var tone := Color(str(tier["tone"]))
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(8)
	var head := Ui.row(10)
	head.add_child(Ui.tinted(tone, "V", 44))
	var mid := Ui.col(1)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label(str(tier["title"]), 17, Ui.TEXT, "bold"))
	mid.add_child(Ui.label(Ui.money(int(tier["price"])) + " / 30 дней", 12, Ui.MUTED))
	head.add_child(mid)
	stack.add_child(head)
	for perk in tier["perks"]:
		var line := Ui.row(6)
		line.add_child(Ui.label("·", 14, tone, "bold"))
		line.add_child(Ui.label(str(perk), 12, Ui.MUTED))
		stack.add_child(line)
	var buy := Ui.button("Активировать", "primary", 42)
	buy.pressed.connect(func() -> void:
		if State.activate_vip(str(tier["id"])):
			refresh())
	stack.add_child(buy)
	box.add_child(stack)
	return box


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	set_footer([actions])
