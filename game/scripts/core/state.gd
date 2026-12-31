extends Node
## Состояние игрока: деньги, машины, прогресс, игровые сутки и все операции экономики.

signal changed
signal toast(message: String, tone: Color)

const SAVE_PATH := "user://perekup_save_v2.json"
const XP_PER_LEVEL := 46
const MINUTES_PER_SECOND := 3
const DAYS_IN_MONTH := 30

var profile: Dictionary = {}
var garage: Array = []
var realty: Array = []
var portfolio: Dictionary = {}
var listings: Array = []       ## объявления других игроков на АвтоТорге
var server_blob_revision := 0
var game_minutes := 14 * 60
var day := 635

var _clock: Timer


func _ready() -> void:
	randomize()
	new_profile()
	load_game()
	_seed_market()
	_clock = Timer.new()
	_clock.wait_time = 1.0
	_clock.autostart = true
	_clock.timeout.connect(_on_clock)
	add_child(_clock)


func _on_clock() -> void:
	game_minutes += MINUTES_PER_SECOND
	while game_minutes >= 24 * 60:
		game_minutes -= 24 * 60
		day += 1
		_on_new_day()
	changed.emit()


func _on_new_day() -> void:
	var rent := 0
	for item in realty:
		rent += int(item.get("rent", 0))
	if rent > 0:
		profile["money"] += rent
		nudge("Аренда: +" + str(rent) + " ₽")
	if day % DAYS_IN_MONTH == 0:
		var salary := payroll()
		if salary > 0:
			profile["money"] += salary
			nudge("Оклад за 30 дней: +" + str(salary) + " ₽")
	var business_income := 0
	for biz in profile.get("businesses", []):
		business_income += int(biz.get("income", 0))
	if business_income > 0:
		profile["money"] = money() + business_income
		nudge("Бизнес: +" + str(business_income) + " ₽")
	invest_stocks()


func invest_stocks() -> void:
	for stock in Data.stocks:
		var holding := int(portfolio.get(stock["id"], 0))
		if holding <= 0:
			continue
		var jitter := randf_range(-0.04, 0.05)
		var grown := int(round(float(stock["price"]) * (1.0 + jitter)))
		stock["price"] = maxi(1, grown)
		stock["delta"] = snappedf(jitter * 100.0, 0.1)


func new_profile() -> void:
	profile = {
		"id": 0,
		"nickname": "Перекуп",
		"level": 1,
		"xp": 0,
		"money": 0,
		"cash": 0,
		"piggy": 0,
		"credit": 0,
		"credit_limit": 1290000,
		"credit_rating": 433,
		"vip": false,
		"is_admin": false,
		"is_owner": false,
		"code": "",
		"token": "",
		"agency": "army",
		"rank": 0,
		"shifts": 0,
		"deals": 0,
		"cases_opened": 0,
		"car_slots": 4,
		"rubles_spent": 0,
	}
	garage = []
	realty = []
	portfolio = {}
	game_minutes = 14 * 60
	day = 635


# ------------------------------------------------------------------ деньги/опыт


func money() -> int:
	return int(profile.get("money", 0))


func can_pay(amount: int) -> bool:
	return money() >= amount


func pay(amount: int) -> bool:
	if amount <= 0:
		return true
	if not can_pay(amount):
		toast.emit("Не хватает " + Ui.money(amount - money()), Ui.RED)
		return false
	profile["money"] = money() - amount
	profile["rubles_spent"] = int(profile.get("rubles_spent", 0)) + amount
	nudge("")
	return true


func earn(amount: int) -> void:
	profile["money"] = money() + amount
	nudge("")


func xp_need() -> int:
	return XP_PER_LEVEL * maxi(1, int(profile.get("level", 1)))


func add_xp(amount: int) -> void:
	profile["xp"] = int(profile.get("xp", 0)) + amount
	while int(profile["xp"]) >= xp_need():
		profile["xp"] = int(profile["xp"]) - xp_need()
		profile["level"] = int(profile.get("level", 1)) + 1
		profile["car_slots"] = int(profile.get("car_slots", 4)) + 1
		toast.emit("Уровень " + str(profile["level"]) + "! Слот под авто +1", Ui.AMBER)


func nudge(_reason: String) -> void:
	save_game()
	changed.emit()


func toast_message(message: String) -> void:
	toast.emit(message, Ui.TEXT)


# ------------------------------------------------------------------- объявления


func _seed_market() -> void:
	listings = []
	for car in Data.CARS:
		var offers := randi_range(3, 26)
		for i in range(min(2, offers)):
			var price := int(float(car["price"]) * randf_range(0.86, 1.12))
			listings.append({
				"id": "%s_%d" % [car["id"], i],
				"car_id": car["id"],
				"price": price,
				"seller": Data.NICKNAMES[randi() % Data.NICKNAMES.size()],
				"offers": randi_range(3, 26),
				"wear": clampi(int(car["wear"]) + randi_range(-6, 9), 0, 95),
				"city": "Ставрополь" if randf() > 0.45 else "Вся Россия",
			})


func refresh_market() -> void:
	_seed_market()
	nudge("")


func car_price_advice(car_id: String, wear: int) -> int:
	var car := Data.car_by_id(car_id)
	if car.is_empty():
		return 0
	var base := float(car["price"]) * (1.0 - float(wear) / 160.0)
	return int(round(base))


func buy_car(listing_id: String) -> bool:
	var found := {}
	for item in listings:
		if item["id"] == listing_id:
			found = item
			break
	if found.is_empty():
		return false
	if garage.size() >= int(profile.get("car_slots", 4)):
		toast.emit("Гараж полон — продай что-нибудь", Ui.RED)
		return false
	if not pay(int(found["price"])):
		return false
	garage.append({
		"uid": "c%d" % (Time.get_ticks_usec() % 100000000),
		"car_id": found["car_id"],
		"wear": int(found["wear"]),
		"bought_for": int(found["price"]),
		"tuned": false,
		"plate": _random_plate(),
	})
	listings.erase(found)
	profile["deals"] = int(profile.get("deals", 0)) + 1
	add_xp(18)
	toast.emit("Куплено: " + Data.car_by_id(found["car_id"])["model"], Ui.GREEN)
	nudge("")
	return true


func sell_car(uid: String, price: int) -> bool:
	for item in garage:
		if item["uid"] == uid:
			var car := Data.car_by_id(item["car_id"])
			garage.erase(item)
			earn(price)
			var profit := price - int(item["bought_for"])
			add_xp(maxi(6, int(abs(profit) / 12000.0)))
			var tone: Color = Ui.GREEN if profit >= 0 else Ui.RED
			toast.emit("%s: %s %s" % [car["model"], "+" if profit >= 0 else "−", Ui.money(absi(profit))], tone)
			nudge("")
			return true
	return false


func repair_car(uid: String) -> bool:
	for item in garage:
		if item["uid"] == uid:
			var cost := repair_cost(uid)
			if not pay(cost):
				return false
			item["wear"] = maxi(0, int(item["wear"]) - 40)
			nudge("")
			toast.emit("Ремонт готов: −" + Ui.money(cost), Ui.GREEN)
			return true
	return false


func repair_cost(uid: String) -> int:
	for item in garage:
		if item["uid"] == uid:
			var car := Data.car_by_id(item["car_id"])
			var base := float(car.get("price", 100000))
			return int(round(base * 0.012 + base * float(item["wear"]) / 100.0 * 0.05))
	return 0


func tune_car(uid: String) -> bool:
	for item in garage:
		if item["uid"] == uid:
			var car := Data.car_by_id(item["car_id"])
			var cost := int(float(car.get("price", 100000)) * 0.08)
			if not pay(cost):
				return false
			item["tuned"] = true
			add_xp(25)
			nudge("")
			toast.emit("Тюнинг установлен", Ui.AMBER)
			return true
	return false


func _random_plate() -> String:
	var letters := "АВЕКМНОРСТУХ"
	return "%s %03d %s%s 26" % [letters[randi() % letters.length()], randi_range(1, 999),
		letters[randi() % letters.length()], letters[randi() % letters.length()]]


# ---------------------------------------------------------------- подработка/служба


func payroll() -> int:
	var agency := Data.agency_by_id(str(profile.get("agency", "army")))
	if agency.is_empty():
		return 0
	var rank := clampi(int(profile.get("rank", 0)), 0, agency["pay"].size() - 1)
	return int(agency["pay"][rank])


func work_shift(job_id: String) -> void:
	var job := Data.job_by_id(job_id)
	if job.is_empty():
		return
	toast.emit("Смена началась: " + str(job["title"]), Ui.BLUE)
	await get_tree().create_timer(float(job["shift"])).timeout
	var pay_amount := int(job["pay"])
	earn(pay_amount)
	profile["shifts"] = int(profile.get("shifts", 0)) + 1
	add_xp(int(job["xp"]))
	game_minutes += 90
	toast.emit("Смена закрыта: +" + Ui.money(pay_amount), Ui.GREEN)
	nudge("")


func transfer_to(agency_id: String) -> bool:
	var agency := Data.agency_by_id(agency_id)
	if agency.is_empty():
		return false
	var current := str(profile.get("agency", "army"))
	if current == agency_id:
		return false
	var cost := 50000 + int(profile.get("rank", 0)) * 100000
	if not pay(cost):
		return false
	profile["agency"] = agency_id
	profile["rank"] = 0
	toast.emit("Перевод в «" + str(agency["title"]) + "»", Ui.AMBER)
	nudge("")
	return true


func promote() -> bool:
	var agency := Data.agency_by_id(str(profile.get("agency", "army")))
	if agency.is_empty():
		return false
	var rank := int(profile.get("rank", 0))
	if rank + 1 >= agency["ranks"].size():
		toast.emit("Вы на вершине ведомства", Ui.AMBER)
		return false
	var cost := int(agency["pay"][rank]) * 3
	if not pay(cost):
		return false
	profile["rank"] = rank + 1
	add_xp(60)
	toast.emit("Звание: " + str(agency["ranks"][rank + 1]), Ui.GREEN)
	nudge("")
	return true


# ----------------------------------------------------------------- кейсы и рынок


func open_case(case_id: String, count: int = 1) -> Array:
	var item := Data.case_by_id(case_id)
	if item.is_empty():
		return []
	var price := int(item["price"]) * count
	for bulk in item.get("bulk", []):
		if int(bulk["count"]) == count:
			price = int(bulk["price"])
	if not pay(price):
		return []
	var results: Array = []
	var total := 0
	for i in range(count):
		var loot := Data.roll_case(case_id)
		if loot.is_empty():
			continue
		results.append(loot)
		total += int(loot["value"])
	earn(total)
	profile["cases_opened"] = int(profile.get("cases_opened", 0)) + count
	add_xp(8 * count)
	var delta := total - price
	var tone: Color = Ui.GREEN if delta >= 0 else Ui.RED
	toast.emit("Из кейса: " + Ui.money(total) + " (" + ("+" if delta >= 0 else "−") + Ui.money(absi(delta)) + ")", tone)
	nudge("")
	return results


func buy_flat(flat_id: String) -> bool:
	var flat := Data.flat_by_id(flat_id)
	if flat.is_empty():
		return false
	if not pay(int(flat["price"])):
		return false
	realty.append({
		"uid": "f%d" % (Time.get_ticks_usec() % 100000000),
		"flat_id": flat_id,
		"rent": int(flat["rent"]),
		"bought_for": int(flat["price"]),
	})
	add_xp(120)
	toast.emit("Куплено: " + str(flat["title"]), Ui.GREEN)
	nudge("")
	return true


func sell_flat(uid: String) -> bool:
	for item in realty:
		if item["uid"] == uid:
			var flat := Data.flat_by_id(str(item["flat_id"]))
			realty.erase(item)
			earn(int(flat["price"]) * 9 / 10)
			add_xp(40)
			nudge("")
			toast.emit("Продано: " + str(flat["title"]), Ui.GREEN)
			return true
	return false


func trade_stock(stock_id: String, units: int, price: int, buying: bool) -> bool:
	var sum := units * price
	if buying:
		if not pay(sum):
			return false
		portfolio[stock_id] = int(portfolio.get(stock_id, 0)) + units
	else:
		if int(portfolio.get(stock_id, 0)) < units:
			toast.emit("Столько нет на счету", Ui.RED)
			return false
		portfolio[stock_id] = int(portfolio.get(stock_id, 0)) - units
		earn(sum)
	add_xp(4)
	nudge("")
	return true


func bank_deposit(amount: int) -> bool:
	if amount <= 0 or not can_pay(amount):
		return false
	profile["money"] = money() - amount
	profile["piggy"] = int(profile.get("piggy", 0)) + amount
	nudge("")
	return true


func bank_withdraw(amount: int) -> bool:
	var piggy := int(profile.get("piggy", 0))
	if amount <= 0 or piggy < amount:
		return false
	profile["piggy"] = piggy - amount
	profile["money"] = money() + amount
	nudge("")
	return true


func take_credit(amount: int) -> bool:
	var limit := int(profile.get("credit_limit", 0))
	if amount <= 0 or amount > limit:
		toast.emit("Одобрено до " + Ui.money(limit), Ui.RED)
		return false
	profile["credit"] = int(profile.get("credit", 0)) + amount
	profile["money"] = money() + amount
	profile["credit_rating"] = maxi(300, int(profile.get("credit_rating", 433)) - 12)
	nudge("")
	return true


func repay_credit(amount: int) -> bool:
	var debt := int(profile.get("credit", 0))
	if debt <= 0 or not can_pay(amount):
		return false
	var real := mini(amount, debt)
	profile["money"] = money() - real
	profile["credit"] = debt - real
	profile["credit_rating"] = mini(999, int(profile.get("credit_rating", 433)) + 9)
	nudge("")
	return true


func cash_out(amount: int) -> bool:
	if amount <= 0 or not can_pay(amount):
		return false
	profile["money"] = money() - amount
	profile["cash"] = int(profile.get("cash", 0)) + amount
	nudge("")
	return true


# ---------------------------------------------------------------------- азарт


func spin_wheel(bet: int) -> void:
	if not pay(bet):
		return
	var segment: Dictionary = Data.WHEEL[randi() % Data.WHEEL.size()]
	var payout := int(round(float(bet) * float(segment["payout"])))
	if payout > 0:
		earn(payout)
	var tone: Color = Ui.GREEN if payout > bet else Ui.RED
	toast.emit("Колесо: " + str(segment["title"]) + " → " + Ui.money(payout), tone)
	nudge("")


func spin_slots(bet: int) -> void:
	if not pay(bet):
		return
	var symbols: Array[String] = ["7", "BAR", "A", "K", "Q", "J"]
	var a: String = symbols[randi() % symbols.size()]
	var b: String = symbols[randi() % symbols.size()]
	var c: String = symbols[randi() % symbols.size()]
	var payout := 0
	if a == b and b == c:
		payout = bet * (7 if a == "7" else 5)
	elif a == b or b == c or a == c:
		payout = int(round(bet * 1.4))
	if payout > 0:
		earn(payout)
	var tone: Color = Ui.GREEN if payout > 0 else Ui.RED
	toast.emit("%s %s %s → %s" % [a, b, c, Ui.money(payout)], tone)
	nudge("")


func upgrade_bet(amount: int) -> void:
	if not pay(amount):
		return
	if randf() < 0.42:
		earn(amount * 2)
		toast.emit("Upgrader: удвоение! +" + Ui.money(amount), Ui.GREEN)
	else:
		toast.emit("Upgrader: сгорело " + Ui.money(amount), Ui.RED)
	nudge("")


func buy_black_market(index: int) -> void:
	if index < 0 or index >= Data.BLACK_MARKET.size():
		return
	var lot: Dictionary = Data.BLACK_MARKET[index]
	if not pay(int(lot["price"])):
		return
	if randf() * 100.0 < float(lot["risk"]):
		toast.emit("Машину перехватило МВД. Деньги ушли.", Ui.RED)
		profile["credit_rating"] = maxi(300, int(profile.get("credit_rating", 433)) - 25)
	else:
		earn(int(lot["value"]))
		toast.emit("Ушло с рук: +" + Ui.money(int(lot["value"])), Ui.GREEN)
		add_xp(30)
	nudge("")


# ------------------------------------------------------------------ админ/коды


func apply_role(code: String) -> Dictionary:
	var clean := code.strip_edges()
	if clean == "":
		toast.emit("Нужен код доступа", Ui.RED)
		return {"ok": false}
	var result := await Net.admin_login(clean)
	if not bool(result.get("ok", false)):
		toast.emit("Код не подходит", Ui.RED)
		return {"ok": false}
	var role := str(result.get("role", "admin"))
	profile["is_admin"] = true
	profile["is_owner"] = role == "owner"
	toast.emit("Открыт полный доступ владельца" if role == "owner" else "Админ-доступ открыт", Ui.AMBER)
	nudge("")
	return {"ok": true, "owner": role == "owner"}


func grant_admin(target_id: int, code: String) -> void:
	if not profile.get("is_owner", false):
		toast.emit("Только владелец может выдавать админку", Ui.RED)
		return
	Net.admin_grant(target_id, code)
	toast.emit("Отправлено: ID " + str(target_id) + " → админ", Ui.AMBER)


func admin_top_up(amount: int) -> void:
	if not profile.get("is_admin", false):
		return
	earn(amount)
	toast.emit("Начислено " + Ui.money(amount), Ui.AMBER)



func add_car(car_id: String, wear: int, paid: int, tuned: bool = false) -> bool:
	if garage.size() >= int(profile.get("car_slots", 4)):
		toast.emit("Гараж полон", Ui.RED)
		return false
	garage.append({
		"uid": "c%d" % (Time.get_ticks_usec() % 100000000),
		"car_id": car_id,
		"wear": clampi(wear, 0, 100),
		"bought_for": paid,
		"tuned": tuned,
		"plate": _random_plate(),
	})
	nudge("")
	return true


func buy_new_car(car_id: String, tuned: bool = false) -> bool:
	var car := Data.car_by_id(car_id)
	if car.is_empty():
		return false
	var price := int(car["price"])
	if tuned:
		price = int(price * 1.35)
	if garage.size() >= int(profile.get("car_slots", 4)):
		toast.emit("Гараж полон — освободи слот", Ui.RED)
		return false
	if not pay(price):
		return false
	add_car(car_id, 0, price, tuned)
	add_xp(35)
	toast.emit("Из салона: " + str(car["model"]), Ui.GREEN)
	return true



func buy_flat_mortgage(flat_id: String) -> bool:
	var flat := Data.flat_by_id(flat_id)
	if flat.is_empty():
		return false
	var price := int(flat["price"])
	var down := int(price * 0.1)
	if not pay(down):
		return false
	profile["credit"] = int(profile.get("credit", 0)) + (price - down)
	realty.append({
		"uid": "f%d" % (Time.get_ticks_usec() % 100000000),
		"flat_id": flat_id,
		"rent": int(flat["rent"]),
		"bought_for": price,
		"mortgage": true,
	})
	add_xp(90)
	toast.emit("Ипотека: взнос " + Ui.money(down), Ui.AMBER)
	nudge("")
	return true


func activate_vip(tier: String) -> bool:
	var price := 99000 if tier == "gold" else 29000
	if not pay(price):
		return false
	profile["vip"] = true
	profile["car_slots"] = int(profile.get("car_slots", 4)) + (2 if tier == "gold" else 1)
	add_xp(50)
	toast.emit("VIP активирован на 30 дней", Ui.AMBER)
	nudge("")
	return true



func reset_progress() -> void:
	new_profile()
	_seed_market()
	save_game()
	changed.emit()
	toast.emit("Прогресс сброшен", Ui.RED)


func rename(new_name: String) -> void:
	var clean := new_name.strip_edges()
	if clean == "":
		return
	profile["nickname"] = clean.substr(0, 22)
	nudge("")



func buy_business(biz_id: String, title_text_value: String, price: int, income: int) -> bool:
	if not pay(price):
		return false
	var list: Array = profile.get("businesses", [])
	for biz in list:
		if str(biz.get("id", "")) == biz_id:
			toast.emit("Этот бизнес уже ваш", Ui.AMBER)
			return false
	list.append({"id": biz_id, "title": title_text_value, "income": income})
	profile["businesses"] = list
	add_xp(120)
	toast.emit("Куплено: " + title_text_value + " · +" + str(income) + " ₽/день", Ui.GREEN)
	nudge("")
	return true


func net_worth() -> int:
	var total := money() + int(profile.get("piggy", 0)) + int(profile.get("cash", 0))
	for item in garage:
		total += car_price_advice(str(item["car_id"]), int(item["wear"]))
	for item in realty:
		var flat := Data.flat_by_id(str(item["flat_id"]))
		total += int(flat.get("price", 0))
	for stock in Data.stocks:
		total += int(State.portfolio.get(str(stock["id"]), 0)) * int(stock["price"])
	total -= int(profile.get("credit", 0))
	return total


# ------------------------------------------------------------------ сохранение


func snapshot() -> Dictionary:
	return {
		"profile": profile,
		"garage": garage,
		"realty": realty,
		"portfolio": portfolio,
		"day": day,
		"game_minutes": game_minutes,
	}


func restore(blob: Dictionary) -> void:
	if blob.has("profile"):
		profile = blob["profile"]
	if blob.has("garage"):
		garage = blob["garage"]
	if blob.has("realty"):
		realty = blob["realty"]
	if blob.has("portfolio"):
		portfolio = blob["portfolio"]
	day = int(blob.get("day", day))
	game_minutes = int(blob.get("game_minutes", game_minutes))
	changed.emit()


func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(snapshot()))
	file.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		restore(parsed)
