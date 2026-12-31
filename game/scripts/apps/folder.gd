extends AppScreen
## Папка на рабочем столе: сетка приложений внутри (Бизнес, Азарт, Улица, Сервисы).

var folder_id := "business"


func _init() -> void:
	app_id = "folder"
	title_text = "Папка"
	subtitle_text = ""


func _ready() -> void:
	title_text = Data.app_title(folder_id)
	subtitle_text = "Папка приложений"
	tone = Data.app_tone(folder_id)
	super._ready()


func build() -> void:
	add(note("Внутри папки — приложения этого раздела. Работают те, что уже открыты в игре."))
	var items: Array = Data.FOLDER_APPS.get(folder_id, [])
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 16)
	for item in items:
		grid.add_child(_cell(str(item["id"]), str(item["title"])))
	add(grid)


func _cell(child_id: String, caption: String) -> Control:
	var stack := Ui.col(6)
	stack.custom_minimum_size = Vector2(0, 84)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(54, 54)
	var path := Data.app_icon(child_id)
	var icon: Control
	if path != "" and ResourceLoader.exists(path):
		icon = Ui.icon_tile(path, 54, 0.235)
	else:
		icon = Ui.tinted(Data.app_tone(child_id), caption.substr(0, 1), 54)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.custom_minimum_size = Vector2(54, 54)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(icon)
	var center := CenterContainer.new()
	center.add_child(holder)
	stack.add_child(center)
	var name_label := Ui.label(caption, 10, Ui.TEXT)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(name_label)
	return Ui.tap(stack, func() -> void:
		Router.open(child_id))


func _footer() -> void:
	pass
