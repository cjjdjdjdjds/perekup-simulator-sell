extends AppScreen
## Подработка: смены на чужих бизнесах. Смена идёт в реальном времени (45–60 сек).

var busy := ""
var shifts_done := 0
var earned := 0


func _init() -> void:
	app_id = "jobs"
	title_text = "Подработка"
	subtitle_text = "Смены на бизнесах игроков"
	tone = Color("e2574c")


func build() -> void:
	add(_hero())
	for job in Data.JOBS:
		add(_job_card(job))
	add(note("Смена — это реальные 45–60 секунд. Пока идёт смена, кнопки заняты."))
	_footer()


func _hero() -> Control:
	var box := Ui.card(18, Color("1b1416"), 16)
	var stack := Ui.col(6)
	stack.add_child(Ui.label("Биржа смен", 20, Ui.TEXT, "bold"))
	stack.add_child(Ui.label("792 компании · 433 с отзывами · 800 вакансий", 12, Ui.MUTED))
	var stats := Ui.row(8)
	stats.add_child(Ui.stat(str(shifts_done), "смен закрыто"))
	stats.add_child(Ui.stat(Ui.money_short(earned), "заработано"))
	stats.add_child(Ui.stat("21 из 100", "страница"))
	stack.add_child(stats)
	box.add_child(stack)
	return box


func _job_card(job: Dictionary) -> Control:
	var box := Ui.card(16, Ui.CARD, 12)
	var stack := Ui.col(8)
	var head := Ui.row(10)
	head.add_child(Ui.tinted(Ui.RED, str(job["title"]).substr(0, 1), 42))
	var mid := Ui.col(1)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(Ui.label(str(job["title"]), 14, Ui.TEXT, "semi"))
	mid.add_child(Ui.label(str(job["company"]), 11, Ui.DIM))
	head.add_child(mid)
	head.add_child(Ui.label("до " + Ui.money_short(int(job["pay"])), 13, Ui.GREEN, "semi"))
	stack.add_child(head)

	var info := Ui.row(8)
	info.add_child(Ui.pill("смена " + str(int(job["shift"])) + " сек", Ui.BLUE))
	info.add_child(Ui.pill("+" + str(int(job["xp"])) + " XP", Ui.AMBER))
	info.add_child(Ui.flex())
	stack.add_child(info)

	var shift := Ui.button("Выйти на смену" if busy == "" else "Смена идёт…", "primary", 40)
	shift.add_theme_font_size_override("font_size", 13)
	shift.disabled = busy != ""
	shift.pressed.connect(func() -> void:
		_run_shift(str(job["id"]), int(job["pay"])))
	stack.add_child(shift)
	box.add_child(stack)
	return box


func _run_shift(job_id: String, pay_amount: int) -> void:
	busy = job_id
	refresh()
	await State.work_shift(job_id)
	busy = ""
	shifts_done += 1
	earned += pay_amount
	refresh()


func _footer() -> void:
	var actions := Ui.row(8)
	var resume := Ui.button("Резюме", "ghost", 46)
	resume.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resume.pressed.connect(func() -> void:
		State.toast.emit("Резюме: курьер ×6, навыки «Логистика» и «Торг»", Ui.MUTED))
	actions.add_child(resume)
	var home := Ui.button("Домой", "primary", 46)
	home.pressed.connect(close)
	actions.add_child(home)
	set_footer([actions])
