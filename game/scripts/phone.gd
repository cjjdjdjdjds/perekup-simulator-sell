extends Control
## Оболочка телефона: фон, статус-бар, рабочий стол, стек экранов приложений и тосты.

const HomeScreen := preload("res://scripts/screens/home.gd")
const FolderScreen := preload("res://scripts/apps/folder.gd")
const SoonScreen := preload("res://scripts/apps/soon.gd")

const SearchApp := preload("res://scripts/apps/search.gd")
const BankApp := preload("res://scripts/apps/bank.gd")
const AutotorgApp := preload("res://scripts/apps/autotorg.gd")
const MarketApp := preload("res://scripts/apps/market.gd")
const TelegaApp := preload("res://scripts/apps/telega.gd")
const AutosalonApp := preload("res://scripts/apps/autosalon.gd")
const StoApp := preload("res://scripts/apps/sto.gd")
const TaxigoApp := preload("res://scripts/apps/taxigo.gd")
const AuctionApp := preload("res://scripts/apps/auction.gd")
const RealtyApp := preload("res://scripts/apps/realty.gd")
const JobsApp := preload("res://scripts/apps/jobs.gd")
const VipApp := preload("res://scripts/apps/vip.gd")
const SettingsApp := preload("res://scripts/apps/settings.gd")
const AdminApp := preload("res://scripts/apps/admin.gd")
const SluzhbaApp := preload("res://scripts/apps/sluzhba.gd")
const BusinessApp := preload("res://scripts/apps/business.gd")
const CasinoApp := preload("res://scripts/apps/casino.gd")
const StreetApp := preload("res://scripts/apps/street.gd")
const ServicesApp := preload("res://scripts/apps/services.gd")

const ROUTES := {
	"search": {"script": SearchApp},
	"bank": {"script": BankApp},
	"autotorg": {"script": AutotorgApp},
	"market": {"script": MarketApp},
	"telega": {"script": TelegaApp},
	"autosalon": {"script": AutosalonApp},
	"sto": {"script": StoApp},
	"taxigo": {"script": TaxigoApp},
	"auction": {"script": AuctionApp},
	"realty": {"script": RealtyApp},
	"jobs": {"script": JobsApp},
	"vip": {"script": VipApp},
	"settings": {"script": SettingsApp},
	"admin": {"script": AdminApp},
	"business": {"folder": "business"},
	"azart": {"folder": "azart"},
	"street": {"folder": "street"},
	"services": {"folder": "services"},
	"sluzhba": {"script": SluzhbaApp},
	"moe_delo": {"script": BusinessApp},
	"commerce": {"script": BusinessApp},
	"diler": {"script": BusinessApp},
	"taxopark": {"script": BusinessApp},
	"avtobaza": {"script": BusinessApp},
	"prigon": {"script": BusinessApp},
	"slots": {"script": CasinoApp, "prop": "mode", "value": "slots"},
	"wheel": {"script": CasinoApp, "prop": "mode", "value": "wheel"},
	"upgrader": {"script": CasinoApp, "prop": "mode", "value": "upgrade"},
	"fight": {"script": StreetApp, "prop": "mode", "value": "fight"},
	"blackmarket": {"script": StreetApp, "prop": "mode", "value": "blackmarket"},
	"temki": {"script": StreetApp, "prop": "mode", "value": "temki"},
	"fund": {"script": ServicesApp, "prop": "mode", "value": "fund"},
	"statistics": {"script": ServicesApp, "prop": "mode", "value": "statistics"},
	"documents": {"script": ServicesApp, "prop": "mode", "value": "documents"},
	"notary": {"script": ServicesApp, "prop": "mode", "value": "notary"},
	"calculator": {"script": ServicesApp, "prop": "mode", "value": "calculator"},
	"oracle": {"script": ServicesApp, "prop": "mode", "value": "oracle"},
	"calculator": {"script": ServicesApp, "prop": "mode", "value": "calculator"},
	"safe": {"script": ServicesApp, "prop": "mode", "value": "safe"},
	"mandarin": {"script": MarketApp},
}

var _app_layer: Control
var _toast_box: VBoxContainer
var _time_label: Label
var _open_screens: Array = []


func _ready() -> void:
	theme = Ui.theme
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_background()
	_build_home()
	_build_app_layer()
	_build_status_bar()
	_build_toasts()
	_build_home_indicator()
	Router.open_requested.connect(open_app)
	State.toast.connect(show_toast)
	State.changed.connect(_on_state_changed)
	Net.status_changed.connect(_on_net_status)
	Net.schedule_push()
	Net.login()


func _build_background() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if ResourceLoader.exists("res://assets/ui/wallpaper.png"):
		var res: Resource = load("res://assets/ui/wallpaper.png")
		if res is Texture2D:
			bg.texture = res
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.025, 0.03, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)


func _build_home() -> void:
	var home := HomeScreen.new()
	home.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home.open_app.connect(open_app)
	add_child(home)


func _build_app_layer() -> void:
	_app_layer = Control.new()
	_app_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_app_layer)


func _build_status_bar() -> void:
	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 26)
	pad.add_theme_constant_override("margin_right", 22)
	pad.add_theme_constant_override("margin_top", 12)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var align := VBoxContainer.new()
	align.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	align.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(align)

	var row_inner := Ui.row(6)
	row_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_time_label = Ui.label(Ui.clock_text(State.game_minutes), 14, Ui.TEXT, "semi")
	row_inner.add_child(_time_label)
	row_inner.add_child(Ui.flex())
	for i in range(4):
		var bar := ColorRect.new()
		bar.color = Ui.TEXT
		bar.custom_minimum_size = Vector2(3, 4 + i * 3)
		bar.size_flags_vertical = Control.SIZE_SHRINK_END
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_inner.add_child(bar)
	var battery := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.15)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(0)
	battery.add_theme_stylebox_override("panel", style)
	battery.custom_minimum_size = Vector2(24, 12)
	battery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var battery_inner := Control.new()
	battery_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	battery.add_child(battery_inner)
	var charge := ColorRect.new()
	charge.color = Ui.GREEN
	charge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	charge.offset_right = -6
	charge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	battery_inner.add_child(charge)
	row_inner.add_child(battery)
	align.add_child(row_inner)
	add_child(pad)


func _build_toasts() -> void:
	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 16)
	pad.add_theme_constant_override("margin_right", 16)
	pad.add_theme_constant_override("margin_bottom", 54)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var align := VBoxContainer.new()
	align.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	align.alignment = BoxContainer.ALIGNMENT_END
	align.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(align)
	_toast_box = Ui.col(6)
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	align.add_child(_toast_box)
	add_child(pad)


func _build_home_indicator() -> void:
	var bar := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.5)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(0)
	bar.add_theme_stylebox_override("panel", style)
	bar.custom_minimum_size = Vector2(120, 5)
	bar.anchor_left = 0.5
	bar.anchor_right = 0.5
	bar.anchor_top = 1.0
	bar.anchor_bottom = 1.0
	bar.offset_left = -60
	bar.offset_right = 60
	bar.offset_top = -14
	bar.offset_bottom = -9
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)


func open_app(app_id: String) -> void:
	var route: Dictionary = ROUTES.get(app_id, {})
	var screen: Control
	if route.has("folder"):
		var folder: AppScreen = FolderScreen.new()
		folder.folder_id = str(route["folder"])
		screen = folder
	elif route.has("script"):
		var instance: AppScreen = route["script"].new()
		if route.has("prop"):
			instance.set(str(route["prop"]), str(route["value"]))
		screen = instance
	else:
		var soon: AppScreen = SoonScreen.new()
		soon.app_id = app_id
		soon.title_text = Data.app_title(app_id)
		screen = soon
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app_layer.add_child(screen)
	Anim.screen_in(screen)
	_open_screens.append(screen)


func close_top_screen() -> void:
	if _open_screens.is_empty():
		return
	var screen: Control = _open_screens.pop_back()
	if is_instance_valid(screen):
		Anim.screen_out(screen)


func show_toast(message: String, tone: Color) -> void:
	if _toast_box == null:
		return
	while _toast_box.get_child_count() >= 3:
		var oldest := _toast_box.get_child(0)
		_toast_box.remove_child(oldest)
		oldest.queue_free()
	var box := Ui.card(14, Color("232a33"), 12)
	var label_node := Ui.label(message, 13, tone, "semi")
	box.add_child(label_node)
	box.modulate = Color(1, 1, 1, 0)
	_toast_box.add_child(box)
	Anim.pop(box)
	var tween := create_tween()
	tween.tween_property(box, "modulate:a", 1.0, 0.15)
	tween.tween_interval(2.2)
	tween.tween_property(box, "modulate:a", 0.0, 0.35)
	tween.tween_callback(box.queue_free)


func _on_state_changed() -> void:
	if _time_label != null:
		_time_label.text = Ui.clock_text(State.game_minutes)
	Net.schedule_push()


func _on_net_status(_is_online: bool) -> void:
	pass


func _process(_delta: float) -> void:
	if _time_label != null:
		_time_label.text = Ui.clock_text(State.game_minutes)
