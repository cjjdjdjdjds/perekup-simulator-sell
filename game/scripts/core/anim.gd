class_name Anim
extends RefCounted
## Небольшая библиотека анимаций интерфейса: появление блоков, отклик на нажатие,
## переходы между экранами, счётчик денег, вспышки и «прокрутка» в азартных играх.
## Всё построено на Tween, поэтому не требует отдельных узлов и ресурсов.

const POP_TRANS := Tween.TRANS_BACK
const EASE_OUT := Tween.EASE_OUT


static func _alive(node: Node) -> bool:
	return node != null and is_instance_valid(node)


static func _center(node: Control) -> void:
	if _alive(node):
		node.pivot_offset = node.size / 2.0


## Плавное появление: блок проявляется и чуть подрастает.
static func enter(node: Control, delay := 0.0, from := 0.94) -> void:
	if not _alive(node):
		return
	node.modulate.a = 0.0
	node.scale = Vector2(from, from)
	var center := func() -> void: _center(node)
	var tween := node.create_tween()
	tween.tween_interval(delay)
	tween.tween_callback(center)
	tween.set_parallel(true)
	tween.tween_property(node, "modulate:a", 1.0, 0.22)
	tween.tween_property(node, "scale", Vector2.ONE, 0.3).set_trans(POP_TRANS).set_ease(EASE_OUT)


## Короткий «пружинный» толчок — для карточек, иконок и всплывающих окон.
static func pop(node: Control, delay := 0.0) -> void:
	if not _alive(node):
		return
	var center := func() -> void: _center(node)
	var tween := node.create_tween()
	tween.tween_interval(delay)
	tween.tween_callback(center)
	tween.tween_property(node, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_SINE)
	tween.tween_property(node, "scale", Vector2.ONE, 0.24).set_trans(POP_TRANS).set_ease(EASE_OUT)


## Отклик на нажатие: кнопка мягко «вдавливается» и возвращается.
static func press(node: Control) -> void:
	if not _alive(node):
		return
	_center(node)
	var tween := node.create_tween()
	tween.tween_property(node, "scale", Vector2(0.96, 0.96), 0.07)
	tween.tween_property(node, "scale", Vector2.ONE, 0.18).set_trans(POP_TRANS).set_ease(EASE_OUT)


## Подключает отклик нажатия к любой кнопке (в том числе невидимой «нажималке» плитки).
static func tap(button: BaseButton) -> void:
	if not _alive(button):
		return
	var handler := func() -> void: press(button)
	button.button_down.connect(handler)


## Экран приложения «въезжает»: прозрачность + лёгкое увеличение.
static func screen_in(screen: Control) -> void:
	if not _alive(screen):
		return
	screen.modulate.a = 0.0
	screen.scale = Vector2(0.97, 0.97)
	var tween := screen.create_tween()
	tween.set_parallel(true)
	tween.tween_property(screen, "modulate:a", 1.0, 0.2)
	tween.tween_property(screen, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(EASE_OUT)


## Экран уходит и освобождается.
static func screen_out(screen: Control) -> void:
	if not _alive(screen):
		return
	_center(screen)
	var tween := screen.create_tween()
	tween.set_parallel(true)
	tween.tween_property(screen, "modulate:a", 0.0, 0.16)
	tween.tween_property(screen, "scale", Vector2(0.97, 0.97), 0.16)
	var free_screen := func() -> void:
		if _alive(screen):
			screen.queue_free()
	tween.chain().tween_callback(free_screen)


## Счётчик: число на глазах «докручивается» до нового значения.
static func count_money(label: Label, from: int, to: int, suffix := " ₽", duration := 0.45) -> void:
	if not _alive(label):
		return
	if from == to:
		label.text = group(to) + suffix
		return
	var step := func(value: float) -> void:
		if _alive(label):
			label.text = group(int(round(value))) + suffix
	var tween := label.create_tween()
	tween.tween_method(step, float(from), float(to), duration).set_trans(Tween.TRANS_CUBIC).set_ease(EASE_OUT)


## 1234567 → «1 234 567».
static func group(value: int) -> String:
	var text := str(absi(value))
	var out := ""
	var count := 0
	for index in range(text.length() - 1, -1, -1):
		out = text[index] + out
		count += 1
		if count % 3 == 0 and index > 0:
			out = " " + out
	return ("-" if value < 0 else "") + out


## Вспышка: блок на миг светлеет и возвращается в норму.
static func flash(node: CanvasItem, duration := 0.4) -> void:
	if not _alive(node):
		return
	var tween := node.create_tween()
	tween.tween_property(node, "modulate", Color(1.4, 1.4, 1.4, 1.0), duration * 0.25)
	tween.tween_property(node, "modulate", Color.WHITE, duration * 0.75)


## Дрожь — для проигрышей и отказов.
static func shake(node: Control, strength := 6.0, duration := 0.3) -> void:
	if not _alive(node):
		return
	var base := node.position
	var tween := node.create_tween()
	var steps := 5
	for index in steps:
		var direction := 1.0 if index % 2 == 0 else -1.0
		var swing := strength * (1.0 - float(index) / float(steps)) * direction
		tween.tween_property(node, "position", base + Vector2(swing, 0), duration / float(steps * 2))
	tween.tween_property(node, "position", base, duration / float(steps * 2))


## Прокрутка колеса: обороты с плавным торможением.
static func spin_wheel(node: Control, full_turns := 2, duration := 1.1, done := Callable()) -> void:
	if not _alive(node):
		return
	_center(node)
	var reset := func() -> void:
		if _alive(node):
			node.rotation = 0.0
		if done.is_valid():
			done.call()
	var tween := node.create_tween()
	tween.tween_property(node, "rotation", TAU * float(full_turns), duration) \
		.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.tween_callback(reset)


## «Барабан» слот-машины: символы быстро перебираются, затем срабатывает результат.
static func roll_symbols(labels: Array, symbols: Array, done: Callable) -> void:
	var alive: Array = []
	for item in labels:
		if _alive(item):
			alive.append(item)
	if alive.is_empty() or symbols.is_empty():
		done.call()
		return
	var cycle := func() -> void:
		for label in alive:
			if _alive(label):
				label.text = str(symbols[randi() % symbols.size()])
	var first: Node = alive[0]
	var tween := first.create_tween()
	for step in 9:
		tween.tween_callback(cycle)
		tween.tween_interval(0.05 + float(step) * 0.012)
	tween.tween_callback(done)
