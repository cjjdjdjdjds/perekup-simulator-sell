extends Node
## Дизайн-система: палитра, шрифты, готовые блоки интерфейса.
## Экраны приложений не задают цвета и отступы сами — только берут отсюда.

const INK := Color("0b0d10")
const INK_DEEP := Color("07080a")
const CARD := Color("171b21")
const CARD_HI := Color("1f242c")
const LINE := Color("2b323c")
const TEXT := Color("f2f4f7")
const MUTED := Color("8d959f")
const DIM := Color("656d78")
const AMBER := Color("e8a33d")
const GREEN := Color("63c37b")
const RED := Color("e2574c")
const BLUE := Color("6f8fd6")
const VIOLET := Color("9a86d6")

const RADIUS := 18

var font_regular: Font
var font_semibold: Font
var font_bold: Font
var theme: Theme

var _squircle: Shader


func _ready() -> void:
	font_regular = _load_font("res://assets/fonts/Manrope-Regular.ttf")
	font_semibold = _load_font("res://assets/fonts/Manrope-SemiBold.ttf")
	font_bold = _load_font("res://assets/fonts/Manrope-ExtraBold.ttf")
	_squircle = load("res://assets/shaders/squircle.gdshader")
	theme = _build_theme()


func _load_font(path: String) -> Font:
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Font:
			return res
	return ThemeDB.fallback_font


# ---------------------------------------------------------------- шрифты/текст


func font_for(weight: String) -> Font:
	if weight == "bold":
		return font_bold
	if weight == "semi":
		return font_semibold
	return font_regular


func label(value: String, size: int = 14, color: Color = MUTED, weight: String = "regular") -> Label:
	var node := Label.new()
	node.text = value
	node.add_theme_font_override("font", font_for(weight))
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node


func title(value: String, size: int = 28) -> Label:
	return label(value, size, TEXT, "bold")


func caption(value: String) -> Label:
	return label(value, 12, DIM, "semi")


func money(amount: int) -> String:
	var negative := amount < 0
	var digits := str(absi(amount))
	var out := ""
	var count := 0
	for i in range(digits.length() - 1, -1, -1):
		out = digits[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = " " + out
	return ("−" if negative else "") + out + " ₽"


func money_short(amount: int) -> String:
	var value := float(absi(amount))
	var sign_text := "−" if amount < 0 else ""
	if value >= 1000000000.0:
		return sign_text + _fixed1(value / 1000000000.0) + " млрд ₽"
	if value >= 1000000.0:
		return sign_text + _fixed1(value / 1000000.0) + " млн ₽"
	if value >= 1000.0:
		return sign_text + _fixed1(value / 1000.0) + " тыс ₽"
	return money(amount)


func _fixed1(value: float) -> String:
	return str(snappedf(value, 0.1)).replace(".", ",")


func clock_text(minutes: int) -> String:
	var hour := int(minutes / 60.0) % 24
	var minute := minutes % 60
	return "%02d:%02d" % [hour, minute]


# ------------------------------------------------------------------ контейнеры


func col(separation: int = 12) -> VBoxContainer:
	var node := VBoxContainer.new()
	node.add_theme_constant_override("separation", separation)
	return node


func row(separation: int = 10) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.add_theme_constant_override("separation", separation)
	return node


func spacer(height: int = 8) -> Control:
	var node := Control.new()
	node.custom_minimum_size = Vector2(0, height)
	return node


func flex() -> Control:
	var node := Control.new()
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node


func card(radius: int = RADIUS, bg: Color = CARD, pad: int = 14) -> PanelContainer:
	var node := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(pad)
	node.add_theme_stylebox_override("panel", box)
	return node


func bordered(radius: int = RADIUS, bg: Color = Color(1, 1, 1, 0.03), border: Color = LINE) -> PanelContainer:
	var node := card(radius, bg)
	var box: StyleBoxFlat = node.get_theme_stylebox("panel")
	box.border_color = border
	box.set_border_width_all(1)
	return node


func divider(alpha: float = 0.5) -> ColorRect:
	var node := ColorRect.new()
	node.color = Color(LINE.r, LINE.g, LINE.b, alpha)
	node.custom_minimum_size = Vector2(0, 1)
	return node


func scroll() -> ScrollContainer:
	var node := ScrollContainer.new()
	node.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return node


# --------------------------------------------------------------------- кнопки


func button(text_value: String, kind: String = "primary", height: int = 46) -> Button:
	var node := Button.new()
	node.text = text_value
	node.custom_minimum_size = Vector2(0, height)
	node.focus_mode = Control.FOCUS_NONE
	node.add_theme_font_override("font", font_semibold)
	node.add_theme_font_size_override("font_size", 15)
	node.add_theme_stylebox_override("normal", _button_box(kind, "normal"))
	node.add_theme_stylebox_override("hover", _button_box(kind, "hover"))
	node.add_theme_stylebox_override("pressed", _button_box(kind, "pressed"))
	node.add_theme_stylebox_override("disabled", _button_box(kind, "disabled"))
	node.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var tone := _button_text_color(kind)
	node.add_theme_color_override("font_color", tone)
	node.add_theme_color_override("font_hover_color", tone)
	node.add_theme_color_override("font_pressed_color", tone)
	node.add_theme_color_override("font_disabled_color", Color(tone.r, tone.g, tone.b, 0.45))
	Anim.tap(node)
	return node


func _button_box(kind: String, state: String) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.set_corner_radius_all(14)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	var dim := 0.0
	if state == "pressed":
		dim = 0.1
	elif state == "hover":
		dim = -0.06
	if kind == "primary":
		box.bg_color = _shift(AMBER, dim)
	elif kind == "success":
		box.bg_color = _shift(GREEN, dim)
	elif kind == "danger":
		box.bg_color = _shift(RED, dim)
	elif kind == "ghost":
		box.bg_color = Color(1, 1, 1, 0.05 + dim)
		box.border_color = LINE
		box.set_border_width_all(1)
	else:
		box.bg_color = _shift(CARD_HI, dim)
	if state == "disabled":
		box.bg_color = Color(box.bg_color.r, box.bg_color.g, box.bg_color.b, 0.35)
	return box


func _button_text_color(kind: String) -> Color:
	if kind == "primary":
		return INK
	if kind == "success":
		return INK
	if kind == "danger":
		return Color("ffffff")
	return TEXT


func _shift(color: Color, amount: float) -> Color:
	return Color(
		clampf(color.r + amount, 0.0, 1.0),
		clampf(color.g + amount, 0.0, 1.0),
		clampf(color.b + amount, 0.0, 1.0),
		color.a
	)


func field(placeholder: String) -> LineEdit:
	var node := LineEdit.new()
	node.placeholder_text = placeholder
	node.custom_minimum_size = Vector2(0, 46)
	node.add_theme_font_override("font", font_regular)
	node.add_theme_font_size_override("font_size", 15)
	node.add_theme_color_override("font_color", TEXT)
	node.add_theme_color_override("font_placeholder_color", DIM)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(1, 1, 1, 0.04)
	box.set_corner_radius_all(14)
	box.set_border_width_all(1)
	box.border_color = LINE
	box.set_content_margin_all(12)
	node.add_theme_stylebox_override("normal", box)
	node.add_theme_stylebox_override("focus", box)
	return node


# ------------------------------------------------------------------- иконки/фото


func icon_tile(path: String, px: int = 58, radius: float = 0.24) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(px, px)
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			tex = res
	if tex == null:
		var fallback := ColorRect.new()
		fallback.color = CARD_HI
		fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.add_child(fallback)
		return holder
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = _round_material(radius)
	holder.add_child(rect)
	return holder


func photo(path: String, height: int, radius: float = 0.06) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, height)
	holder.clip_contents = false
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			tex = res
	var backdrop := ColorRect.new()
	backdrop.color = Color(1, 1, 1, 0.045)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.material = _round_material(radius)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(backdrop)
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.material = _round_material(radius)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(rect)
	return holder


func _round_material(radius: float) -> ShaderMaterial:
	if _squircle == null:
		return null
	var mat := ShaderMaterial.new()
	mat.shader = _squircle
	mat.set_shader_parameter("radius", radius)
	return mat


func tinted(tint: Color, text_value: String, px: int = 42) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(px, px)
	var box := PanelContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(tint.r, tint.g, tint.b, 0.18)
	style.set_corner_radius_all(int(px * 0.3))
	style.set_content_margin_all(0)
	box.add_theme_stylebox_override("panel", style)
	var letter := label(text_value, int(px * 0.42), tint, "bold")
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.autowrap_mode = TextServer.AUTOWRAP_OFF
	box.add_child(letter)
	holder.add_child(box)
	return holder


# ---------------------------------------------------------------- мелкие блоки


func pill(text_value: String, tone: Color = AMBER) -> PanelContainer:
	var box := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(tone.r, tone.g, tone.b, 0.16)
	style.set_corner_radius_all(9)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	box.add_theme_stylebox_override("panel", style)
	box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(label(text_value, 11, tone, "semi"))
	return box


func badge(text_value: String) -> PanelContainer:
	var box := pill(text_value, RED)
	return box


func progress(value: float, tone: Color = GREEN, height: int = 6) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = clampf(value, 0.0, 1.0)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(1, 1, 1, 0.08)
	back.set_corner_radius_all(int(height / 2.0))
	var fill := StyleBoxFlat.new()
	fill.bg_color = tone
	fill.set_corner_radius_all(int(height / 2.0))
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


func key_value(key: String, value: String, tone: Color = TEXT) -> HBoxContainer:
	var box := row(8)
	box.add_child(label(key, 13, MUTED))
	box.add_child(flex())
	box.add_child(label(value, 13, tone, "semi"))
	return box


func stat(value: String, key: String, tone: Color = TEXT) -> VBoxContainer:
	var box := col(2)
	box.add_child(label(value, 17, tone, "bold"))
	box.add_child(label(key, 11, DIM))
	return box


func toast_text(message: String, tone: Color = AMBER) -> Control:
	var box := card(14, Color(tone.r * 0.25, tone.g * 0.25, tone.b * 0.25, 0.96), 12)
	box.add_child(label(message, 13, TEXT, "semi"))
	return box


# ------------------------------------------------------------- обработка нажатий


func on_tap(node: Control, callable: Callable) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_STOP
	node.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			Anim.press(node)
			callable.call()
		elif event is InputEventScreenTouch and event.pressed:
			Anim.press(node)
			callable.call()
	)


func tap(content: Control, callable: Callable) -> Button:
	var node := Button.new()
	node.flat = true
	node.focus_mode = Control.FOCUS_NONE
	node.custom_minimum_size = content.get_combined_minimum_size()
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		node.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	node.pressed.connect(callable)
	Anim.tap(node)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_child(content)
	return node


# ----------------------------------------------------------------------- тема


func _build_theme() -> Theme:
	var built := Theme.new()
	built.default_font = font_regular
	built.default_font_size = 14
	built.set_color("font_color", "Label", TEXT)
	built.set_color("font_color", "Button", TEXT)
	built.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	return built
