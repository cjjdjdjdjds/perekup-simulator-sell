extends AppScreen
## Заглушка для приложений, механика которых появится в следующих итерациях.

var body_text := "Приложение уже в телефоне, механика — на подходе."


func _init() -> void:
	app_id = "soon"
	title_text = "Скоро"
	subtitle_text = "В разработке"


func _ready() -> void:
	title_text = Data.app_title(app_id) if Data.APPS.has(app_id) else title_text
	super._ready()


func build() -> void:
	var box := Ui.card(18, Ui.CARD, 16)
	var stack := Ui.col(8)
	stack.add_child(Ui.label(title_text, 18, Ui.TEXT, "bold"))
	stack.add_child(Ui.label(body_text, 12, Ui.MUTED))
	stack.add_child(Ui.key_value("Статус", "в очереди", Ui.AMBER))
	box.add_child(stack)
	add(box)
	add(note("Каркас приложения уже есть: экран, шапка, меню и стили. Осталось добавить механику."))
	_footer()


func _footer() -> void:
	var actions := Ui.row(8)
	var home := Ui.button("Домой", "primary", 46)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(close)
	actions.add_child(home)
	set_footer([actions])
