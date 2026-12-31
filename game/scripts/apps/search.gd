extends AppScreen
## Поиск по приложениям телефона: фильтр по названию, переход в раздел.

var query := ""
var _results: VBoxContainer


func _init() -> void:
	app_id = "search"
	title_text = "Поиск"
	subtitle_text = "Приложения и разделы"


func build() -> void:
	var field := Ui.field("Название приложения")
	field.text = query
	field.text_changed.connect(_on_query)
	add(field)
	_results = Ui.col(8)
	add(_results)
	_fill()


func _on_query(value: String) -> void:
	query = value
	_fill()


func _fill() -> void:
	for child in _results.get_children():
		_results.remove_child(child)
		child.queue_free()
	var needle := query.strip_edges().to_lower()
	var shown := 0
	for app_id in Data.APPS.keys():
		var title_value := Data.app_title(str(app_id))
		if needle != "" and not title_value.to_lower().contains(needle):
			continue
		_results.add_child(_row(str(app_id), title_value))
		shown += 1
	for folder_id in Data.FOLDER_APPS.keys():
		for item in Data.FOLDER_APPS[folder_id]:
			var title_value := str(item["title"])
			if needle != "" and not title_value.to_lower().contains(needle):
				continue
			_results.add_child(_row(str(item["id"]), title_value))
			shown += 1
	if shown == 0:
		_results.add_child(empty_state("Ничего не нашлось"))


func _row(app_id: String, title_value: String) -> Control:
	var box := Ui.card(14, Ui.CARD, 10)
	var row_inner := Ui.row(10)
	var path := Data.app_icon(app_id)
	if path != "" and ResourceLoader.exists(path):
		row_inner.add_child(Ui.icon_tile(path, 34, 0.24))
	else:
		row_inner.add_child(Ui.tinted(Data.app_tone(app_id), title_value.substr(0, 1), 34))
	row_inner.add_child(Ui.label(title_value, 14, Ui.TEXT, "semi"))
	row_inner.add_child(Ui.flex())
	row_inner.add_child(Ui.label("›", 16, Ui.DIM, "bold"))
	box.add_child(row_inner)
	Ui.on_tap(box, func() -> void:
		Router.open(app_id))
	return box
