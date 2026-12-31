extends Control
## Рабочий стол: виджеты банка и уровня, сетка приложений, поиск и док.

signal open_app(app_id: String)

var _money_label: Label
var _id_label: Label
var _shown_money := -1
var _level_label: Label
var _xp_label: Label
var _auction_label: Label
var _day_label: Label
var _next_lot := 62


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	State.changed.connect(_refresh_widgets)
	var ticker := Timer.new()
	ticker.wait_time = 1.0
	ticker.autostart = true
	ticker.timeout.connect(_on_tick)
	add_child(ticker)


func _build() -> void:
	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 16)
	pad.add_theme_constant_override("margin_right", 16)
	pad.add_theme_constant_override("margin_top", 46)
	pad.add_theme_constant_override("margin_bottom", 18)
	add_child(pad)

	var stack := Ui.col(10)
	pad.add_child(stack)

	stack.add_child(_bank_widget())
	stack.add_child(_cash_widget())

	var cards := Ui.row(10)
	cards.add_child(_level_card())
	cards.add_child(_auction_card())
	stack.add_child(cards)

	stack.add_child(_grid())

	var filler := Control.new()
	filler.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(filler)

	stack.add_child(_search_pill())
	stack.add_child(_dock())
	_refresh_widgets()


func _bank_widget() -> Control:
	var box := Ui.card(20, Color(1, 1, 1, 0.055), 14)
	var row_inner := Ui.row(12)
	var check := Ui.tinted(Ui.GREEN, "✓", 38)
	row_inner.add_child(check)
	var mid := Ui.col(1)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label("Сберегай · Основной счёт", 11, Ui.MUTED, "semi"))
	_money_label = Ui.label(Ui.money(State.money()), 29, Ui.TEXT, "bold")
	mid.add_child(_money_label)
	mid.add_child(Ui.label("Копилка " + Ui.money_short(int(State.profile.get("piggy", 0))) + " · карт 2",
		11, Ui.DIM))
	row_inner.add_child(mid)
	var bar := VBoxContainer.new()
	bar.custom_minimum_size = Vector2(12, 40)
	bar.add_child(Ui.progress(float(State.money()) / 20000000.0, Ui.GREEN, 40))
	row_inner.add_child(bar)
	box.add_child(row_inner)
	Ui.on_tap(box, func() -> void:
		open_app.emit("bank"))
	return box


func _cash_widget() -> Control:
	var box := Ui.card(18, Color(1, 1, 1, 0.04), 12)
	var row_inner := Ui.row(12)
	row_inner.add_child(Ui.tinted(Ui.AMBER, "₽", 34))
	var mid := Ui.col(1)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label("Наличные", 12, Ui.TEXT, "semi"))
	mid.add_child(Ui.label("Кошелёк · не на счёте", 10, Ui.DIM))
	row_inner.add_child(mid)
	row_inner.add_child(Ui.label(Ui.money(int(State.profile.get("cash", 0))), 18, Ui.AMBER, "bold"))
	box.add_child(row_inner)
	Ui.on_tap(box, func() -> void:
		open_app.emit("bank"))
	return box


func _level_card() -> Control:
	var box := Ui.card(18, Color(1, 1, 1, 0.04), 12)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var stack := Ui.col(6)
	var head := Ui.row(10)
	var ring := Ui.card(20, Color(Ui.AMBER.r, Ui.AMBER.g, Ui.AMBER.b, 0.16), 0)
	ring.custom_minimum_size = Vector2(42, 42)
	var level := Ui.label(str(int(State.profile.get("level", 1))), 17, Ui.AMBER, "bold")
	level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ring.add_child(level)
	_level_label = level
	head.add_child(ring)
	var text_stack := Ui.col(1)
	text_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_stack.add_child(Ui.label("Уровень", 11, Ui.MUTED, "semi"))
	_id_label = Ui.label("ID " + str(int(State.profile.get("id", 0))), 10, Ui.DIM)
	text_stack.add_child(_id_label)
	head.add_child(text_stack)
	stack.add_child(head)
	_xp_label = Ui.label("", 10, Ui.DIM)
	stack.add_child(_xp_label)
	stack.add_child(Ui.progress(float(int(State.profile.get("xp", 0))) / float(State.xp_need()), Ui.AMBER, 4))
	box.add_child(stack)
	return box


func _auction_card() -> Control:
	var box := Ui.card(18, Color(1, 1, 1, 0.04), 12)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var stack := Ui.col(5)
	var head := Ui.row(8)
	head.add_child(Ui.tinted(Ui.RED, "⚒", 30))
	head.add_child(Ui.label("Аукцион", 11, Ui.MUTED, "semi"))
	stack.add_child(head)
	stack.add_child(Ui.label("5 лотов", 15, Ui.TEXT, "bold"))
	_auction_label = Ui.label("", 10, Ui.DIM)
	stack.add_child(_auction_label)
	_day_label = Ui.label("", 10, Ui.DIM)
	stack.add_child(_day_label)
	box.add_child(stack)
	Ui.on_tap(box, func() -> void:
		open_app.emit("auction"))
	return box


func _grid() -> Control:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 14)
	for app_id in Data.HOME_GRID:
		grid.add_child(_app_cell(app_id))
	return grid


func _app_cell(app_id: String) -> Control:
	var stack := Ui.col(4)
	stack.custom_minimum_size = Vector2(0, 76)
	var holder := _tile_for(app_id, 58)
	stack.add_child(holder)
	var name_label := Ui.label(Data.app_title(app_id), 10, Ui.TEXT)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.custom_minimum_size = Vector2(76, 0)
	stack.add_child(name_label)
	var button := Ui.tap(stack, func() -> void:
		open_app.emit(app_id))
	button.custom_minimum_size = Vector2(76, 76)
	return button


func _tile_for(app_id: String, px: int) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(px, px)
	var path := Data.app_icon(app_id)
	var icon: Control
	if path != "" and ResourceLoader.exists(path):
		icon = Ui.icon_tile(path, px, 0.235)
	else:
		var letter := "?"
		if Data.APPS.has(app_id):
			letter = str(Data.APPS[app_id]["letter"])
		icon = Ui.tinted(Data.app_tone(app_id), letter, px)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.custom_minimum_size = Vector2(px, px)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(icon)
	var count := _badge_count(app_id)
	if count > 0:
		var badge := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Ui.RED
		style.set_corner_radius_all(9)
		style.content_margin_left = 5
		style.content_margin_right = 5
		style.content_margin_top = 0
		style.content_margin_bottom = 0
		badge.add_theme_stylebox_override("panel", style)
		badge.anchor_left = 1.0
		badge.anchor_right = 1.0
		badge.offset_left = -18
		badge.offset_right = 6
		badge.offset_top = -4
		badge.offset_bottom = 16
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var badge_label := Ui.label(str(count), 10, Color("ffffff"), "bold")
		badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.add_child(badge_label)
		holder.add_child(badge)
	return holder


func _badge_count(app_id: String) -> int:
	if app_id == "telega":
		return 2
	if app_id == "market":
		return 2
	if app_id == "business":
		return 6
	if app_id == "services":
		return 3
	return 0


func _search_pill() -> Control:
	var box := Ui.card(18, Color(1, 1, 1, 0.05), 10)
	var row_inner := Ui.row(8)
	row_inner.alignment = BoxContainer.ALIGNMENT_CENTER
	row_inner.add_child(Ui.label("Поиск", 12, Ui.DIM, "semi"))
	box.add_child(row_inner)
	box.custom_minimum_size = Vector2(120, 36)
	var center := CenterContainer.new()
	center.add_child(box)
	Ui.on_tap(box, func() -> void:
		open_app.emit("search"))
	return center


func _dock() -> Control:
	var dock := Ui.card(26, Color(1, 1, 1, 0.06), 8)
	var row_inner := Ui.row(14)
	row_inner.alignment = BoxContainer.ALIGNMENT_CENTER
	for app_id in Data.DOCK:
		var holder := _tile_for(app_id, 52)
		var button := Ui.tap(holder, func() -> void:
			open_app.emit(app_id))
		button.custom_minimum_size = Vector2(52, 52)
		row_inner.add_child(button)
	dock.add_child(row_inner)
	return dock


func _on_tick() -> void:
	_next_lot -= 1
	if _next_lot < 0:
		_next_lot = 400
	_refresh_widgets()


func _refresh_widgets() -> void:
	if _money_label == null:
		return
	var money_now := State.money()
	if _shown_money < 0:
		_money_label.text = Ui.money(money_now)
	elif money_now != _shown_money:
		Anim.count_money(_money_label, _shown_money, money_now)
		if money_now > _shown_money:
			Anim.pop(_money_label)
	_shown_money = money_now
	if _id_label != null:
		_id_label.text = "ID " + str(int(State.profile.get("id", 0)))
	_level_label.text = str(int(State.profile.get("level", 1)))
	_xp_label.text = "%d / %d XP" % [int(State.profile.get("xp", 0)), State.xp_need()]
	_auction_label.text = "Новый через " + Ui.clock_text(int(_next_lot / 60.0)) + ":" + "%02d" % (_next_lot % 60)
	_day_label.text = "День " + str(State.day)
