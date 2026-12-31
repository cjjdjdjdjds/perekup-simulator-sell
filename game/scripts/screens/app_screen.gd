class_name AppScreen
extends Control
## Общий каркас экрана приложения: фон, шапка «‹ Домой», прокручиваемое тело,
## нижняя панель действий. Наследники переопределяют только build().

signal closed

var app_id := ""
var title_text := ""
var subtitle_text := ""
var tone: Color = Color("e8a33d")

var body: VBoxContainer
var footer: VBoxContainer

var _scroll: ScrollContainer
var _add_seq := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme
	_build_chrome()
	build()


func _build_chrome() -> void:
	var bg := ColorRect.new()
	bg.color = Ui.INK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var root := Ui.col(0)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	root.add_child(_build_header())

	_scroll = Ui.scroll()
	root.add_child(_scroll)

	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 16)
	pad.add_theme_constant_override("margin_right", 16)
	pad.add_theme_constant_override("margin_bottom", 18)
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(pad)

	body = Ui.col(12)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_child(body)

	var foot_pad := MarginContainer.new()
	foot_pad.add_theme_constant_override("margin_left", 16)
	foot_pad.add_theme_constant_override("margin_right", 16)
	foot_pad.add_theme_constant_override("margin_bottom", 22)
	root.add_child(foot_pad)
	footer = Ui.col(8)
	foot_pad.add_child(footer)


func _build_header() -> Control:
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 16)
	pad.add_theme_constant_override("margin_right", 16)
	pad.add_theme_constant_override("margin_top", 52)
	pad.add_theme_constant_override("margin_bottom", 10)
	var stack := Ui.col(2)
	pad.add_child(stack)

	var back := Ui.button("‹  Домой", "ghost", 30)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.add_theme_font_size_override("font_size", 12)
	back.add_theme_constant_override("outline_size", 0)
	back.pressed.connect(close)
	stack.add_child(back)
	stack.add_child(Ui.title(title_text, 30))
	if subtitle_text != "":
		stack.add_child(Ui.label(subtitle_text, 13, Ui.DIM))
	return pad


## Переопределяется экраном приложения.
func build() -> void:
	pass


func add(node: Node) -> Node:
	body.add_child(node)
	if node is Control:
		Anim.enter(node as Control, minf(0.26, float(_add_seq) * 0.035))
		_add_seq += 1
	return node


func section(text_value: String) -> Label:
	var node := Ui.label(text_value, 12, Ui.DIM, "semi")
	body.add_child(node)
	return node


func refresh() -> void:
	_add_seq = 0
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	for child in footer.get_children():
		footer.remove_child(child)
		child.queue_free()
	build()


func set_footer(nodes: Array) -> void:
	for child in footer.get_children():
		footer.remove_child(child)
		child.queue_free()
	for node in nodes:
		footer.add_child(node)


func close() -> void:
	closed.emit()
	queue_free()


func note(text_value: String) -> Control:
	var box := Ui.bordered(14, Color(1, 1, 1, 0.02))
	box.add_child(Ui.label(text_value, 12, Ui.DIM))
	return box


func empty_state(text_value: String) -> Control:
	var box := Ui.col(6)
	var head := Ui.label(text_value, 15, Ui.MUTED, "semi")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(Ui.spacer(30))
	box.add_child(head)
	box.add_child(Ui.spacer(30))
	return box
