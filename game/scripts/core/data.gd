extends Node
## Статические каталоги мира: приложения, машины, кейсы, работа, служба, недвижимость.
## Всё, что не меняется от игрока к игроку, живёт здесь.

const APPS := {
	"bank": {"title": "Сберегай", "icon": "res://assets/icons/bank.png", "tone": "63c37b", "letter": "С"},
	"jobs": {"title": "Подработка", "icon": "res://assets/icons/jobs.png", "tone": "e2574c", "letter": "П"},
	"autotorg": {"title": "АвтоТорг", "icon": "res://assets/icons/autotorg.png", "tone": "e8a33d", "letter": "А"},
	"market": {"title": "Маркетплейс", "icon": "res://assets/icons/market.png", "tone": "63c37b", "letter": "М"},
	"telega": {"title": "Телега", "icon": "res://assets/icons/telega.png", "tone": "6f8fd6", "letter": "Т"},
	"autosalon": {"title": "Автосалон", "icon": "res://assets/icons/autosalon.png", "tone": "e8a33d", "letter": "А"},
	"sto": {"title": "СТО", "icon": "res://assets/icons/sto.png", "tone": "e2574c", "letter": "С"},
	"taxigo": {"title": "ТаксоГО", "icon": "res://assets/icons/taxigo.png", "tone": "e8a33d", "letter": "Т"},
	"auction": {"title": "Аукцион Live", "icon": "res://assets/icons/auction.png", "tone": "e2574c", "letter": "А"},
	"realty": {"title": "Недвижимость", "icon": "res://assets/icons/realty.png", "tone": "6f8fd6", "letter": "Н"},
	"autoclubs": {"title": "Автоклубы", "icon": "res://assets/icons/autoclubs.png", "tone": "e8a33d", "letter": "К"},
	"vip": {"title": "VIP", "icon": "res://assets/icons/vip.png", "tone": "e8a33d", "letter": "V"},
	"settings": {"title": "Настройки", "icon": "res://assets/icons/settings.png", "tone": "8d959f", "letter": "Н"},
	"business": {"title": "Бизнес", "icon": "res://assets/icons/business.png", "tone": "6f8fd6", "letter": "Б"},
	"azart": {"title": "Азарт", "icon": "res://assets/icons/azart.png", "tone": "e2574c", "letter": "А"},
	"street": {"title": "Улица", "icon": "res://assets/icons/street.png", "tone": "8d959f", "letter": "У"},
	"services": {"title": "Сервисы", "icon": "res://assets/icons/services.png", "tone": "9a86d6", "letter": "С"},
	"admin": {"title": "Админ-панель", "icon": "res://assets/icons/admin.png", "tone": "e8a33d", "letter": "A"},
}

const HOME_GRID := [
	"jobs", "autotorg", "market", "telega",
	"autosalon", "sto", "taxigo", "auction",
	"realty", "autoclubs", "vip", "settings",
	"business", "azart", "street", "services",
]

const DOCK := ["bank", "market", "telega", "admin"]

const FOLDER_APPS := {
	"business": [
		{"id": "auction", "title": "Аукцион"},
		{"id": "sluzhba", "title": "Служба"},
		{"id": "moe_delo", "title": "Моё дело"},
		{"id": "commerce", "title": "Коммерция"},
		{"id": "diler", "title": "Я дилер"},
		{"id": "taxopark", "title": "Таксопарк"},
		{"id": "avtobaza", "title": "Моя Автобаза"},
		{"id": "prigon", "title": "Пригон"},
	],
	"azart": [
		{"id": "slots", "title": "777"},
		{"id": "wheel", "title": "Колесо"},
		{"id": "race", "title": "Заезд"},
		{"id": "mandarin", "title": "Мандаринка"},
		{"id": "upgrader", "title": "Upgrader"},
		{"id": "numbers", "title": "Номера"},
	],
	"street": [
		{"id": "fight", "title": "Бойцовский клуб"},
		{"id": "blackmarket", "title": "Чёрный рынок"},
		{"id": "temki", "title": "Темки"},
	],
	"services": [
		{"id": "oracle", "title": "Оракул"},
		{"id": "calculator", "title": "Калькулятор"},
		{"id": "fund", "title": "Фонд"},
		{"id": "documents", "title": "Документы"},
		{"id": "notary", "title": "Нотариус"},
		{"id": "statistics", "title": "Статистика"},
		{"id": "safe", "title": "Сейф"},
	],
}

## Автомобили: цена в рублях, ТТХ как в объявлениях.
const CARS := [
	{
		"id": "kalina", "brand": "Lada", "model": "Kalina", "year": 2018, "klass": "Эконом",
		"price": 223000, "power": 98, "accel": 12.5, "speed": 168, "wear": 46,
		"photo": "res://assets/photos/lada.png",
	},
	{
		"id": "iskra", "brand": "Lada", "model": "Iskra", "year": 2025, "klass": "Эконом",
		"price": 3400000, "power": 106, "accel": 10.4, "speed": 190, "wear": 3,
		"photo": "res://assets/photos/lada.png",
	},
	{
		"id": "audi_a4", "brand": "Audi", "model": "A4", "year": 2019, "klass": "Комфорт",
		"price": 1700000, "power": 190, "accel": 7.3, "speed": 240, "wear": 21,
		"photo": "res://assets/photos/audi.png",
	},
	{
		"id": "jeep", "brand": "Jeep", "model": "Grand Cherokee", "year": 2016, "klass": "Бизнес",
		"price": 5840000, "power": 249, "accel": 8.2, "speed": 200, "wear": 17,
		"photo": "res://assets/photos/jeep.png",
	},
	{
		"id": "aurus", "brand": "Aurus", "model": "Senat", "year": 2023, "klass": "Премиум",
		"price": 59000000, "power": 598, "accel": 4.9, "speed": 250, "wear": 2,
		"photo": "res://assets/photos/aurus.png",
	},
	{
		"id": "avtr", "brand": "Mercedes-Benz", "model": "Vision AVTR", "year": 2022, "klass": "Премиум",
		"price": 692430000, "power": 476, "accel": 4.4, "speed": 320, "wear": 0,
		"photo": "res://assets/photos/avtr.png",
	},
	{
		"id": "onevia", "brand": "Nissan", "model": "S13 Onevia Gold", "year": 1993, "klass": "Тюнинг",
		"price": 2990000, "power": 1107, "accel": 1.1, "speed": 1213, "wear": 0,
		"photo": "res://assets/photos/onevia.png",
		"gold": true,
	},
	{
		"id": "trident", "brand": "CFMOTO", "model": "CFORCE 500", "year": 2024, "klass": "Квадро",
		"price": 853000, "power": 41, "accel": 9.0, "speed": 90, "wear": 8,
		"photo": "res://assets/photos/jeep.png",
	},
]

const NICKNAMES := [
	"Тимур Андреев19", "NM Nico", "Евгений Никитич48", "Алексей Катюков",
	"Волков Кирилл", "Саня Ставрополь", "Магомед 26", "Дядя Вова",
	"Артём Пригон", "Костя Лязган", "Руслан Тачки", "Дима Перекуп",
]

## Кейсы маркетплейса: цена, что падает и с каким шансом (в процентах).
const CASES := [
	{
		"id": "sakura", "title": "Кейс «Сакура»", "subtitle": "Японские запчасти и тюнинг",
		"price": 375, "bulk": [{"count": 5, "price": 1225}, {"count": 20, "price": 3900}],
		"loot": [
			{"title": "Фильтр", "value": 900, "chance": 40},
			{"title": "Турбина", "value": 9800, "chance": 26},
			{"title": "Ковка R17", "value": 46000, "chance": 18},
			{"title": "Двигатель SR20", "value": 220000, "chance": 11},
			{"title": "Кузов S13", "value": 890000, "chance": 5},
		],
	},
	{
		"id": "mandarin", "title": "Кейс «Мандаринка»", "subtitle": "Китайский контейнер",
		"price": 1200, "bulk": [{"count": 5, "price": 4900}, {"count": 20, "price": 14800}],
		"loot": [
			{"title": "Фара", "value": 2400, "chance": 42},
			{"title": "Бампер", "value": 14500, "chance": 28},
			{"title": "Мотор 1.5", "value": 120000, "chance": 20},
			{"title": "Кузов целиком", "value": 640000, "chance": 8},
			{"title": "Электрокар", "value": 2400000, "chance": 2},
		],
	},
	{
		"id": "usa", "title": "Контейнер США 40 футов", "subtitle": "Американский лом",
		"price": 14000000, "bulk": [],
		"loot": [
			{"title": "Запчасти россыпью", "value": 6000000, "chance": 46},
			{"title": "Пикап F-150", "value": 18000000, "chance": 30},
			{"title": "Мустанг", "value": 34000000, "chance": 18},
			{"title": "Корвет", "value": 74000000, "chance": 6},
		],
	},
]

## Подработка: смены, как в объявлениях hh-подобного приложения.
const JOBS := [
	{"id": "courier", "title": "Курьер", "company": "Самокат-Доставка", "pay": 17000, "shift": 50, "xp": 12},
	{"id": "market", "title": "Маркетплейс-склад", "company": "Почта России", "pay": 17000, "shift": 50, "xp": 14},
	{"id": "factory", "title": "Завод стройматериалов", "company": "ITALIANO INDUSTRY",
		"pay": 9200, "shift": 50, "xp": 9},
	{"id": "carwash", "title": "Автомойка", "company": "С ветерком", "pay": 3900, "shift": 45, "xp": 5},
	{"id": "barista", "title": "Бариста", "company": "Retu", "pay": 3670, "shift": 50, "xp": 5},
	{"id": "engineer", "title": "Инженер-технолог", "company": "СтройТехАльянс", "pay": 24000, "shift": 60, "xp": 22},
]

## Биржа ведомств: звания с окладом и ценой перевода.
const AGENCIES := [
	{
		"id": "army", "title": "Армия", "note": "Служба в армии нужна для МВД и МЧС",
		"ranks": ["Рядовой", "Сержант", "Лейтенант", "Капитан", "Полковник", "Генерал армии"],
		"pay": [150000, 260000, 480000, 900000, 1800000, 3500000],
	},
	{
		"id": "mvd", "title": "МВД", "note": "Патрули, ДПС, розыск угнанных машин",
		"ranks": ["Рядовой полиции", "Сержант", "Лейтенант", "Майор", "Полковник", "Генерал полиции РФ"],
		"pay": [200000, 340000, 620000, 1100000, 2200000, 4000000],
	},
	{
		"id": "gov", "title": "Правительство", "note": "Гражданская служба, приём граждан",
		"ranks": ["Специалист", "Секретарь", "Советник", "Ведущий специалист", "Министр", "Премьер-министр"],
		"pay": [250000, 380000, 520000, 760000, 1600000, 5000000],
	},
	{
		"id": "opg", "title": "ОПГ", "note": "Рэкет, чёрные схемы, свои люди в МВД",
		"ranks": ["Шестёрка", "Бегунок", "Бригадир", "Смотрящий", "Авторитет", "Пахан"],
		"pay": [180000, 320000, 640000, 1200000, 2400000, 4500000],
	},
]

const FLATS := [
	{
		"id": "gagarina", "title": "1-к. квартира", "address": "Ставрополь, ул. Гагарина, 58",
		"area": 38, "price": 14400000, "per_m2": 378900, "rent": 3564, "rooms": "1 из 8",
		"photo": "res://assets/photos/flat.png",
	},
	{
		"id": "central", "title": "2-к. квартира", "address": "Ставрополь, Центральная, 103",
		"area": 56, "price": 25910000, "per_m2": 462700, "rent": 6100, "rooms": "7 из 7",
		"photo": "res://assets/photos/flat.png",
	},
	{
		"id": "city", "title": "Апартаменты в Москва-Сити", "address": "Москва, башня «Сити»",
		"area": 120, "price": 181770000, "per_m2": 1514750, "rent": 41000, "rooms": "1 из 16",
		"photo": "res://assets/photos/tower.png",
	},
]

var stocks := [
	{"id": "gold", "title": "Золото", "unit": "г", "price": 7450, "delta": -3.1},
	{"id": "silver", "title": "Серебро", "unit": "г", "price": 89, "delta": -6.7},
	{"id": "rgs", "title": "RGS Market", "unit": "акция", "price": 1280, "delta": 4.2},
	{"id": "avito", "title": "АвтоТорг", "unit": "акция", "price": 340, "delta": 1.8},
]

const WHEEL := [
	{"title": "Пусто", "tone": "8d959f", "payout": 0},
	{"title": "x2", "tone": "63c37b", "payout": 2},
	{"title": "Пусто", "tone": "8d959f", "payout": 0},
	{"title": "x1,5", "tone": "63c37b", "payout": 1.5},
	{"title": "Пусто", "tone": "8d959f", "payout": 0},
	{"title": "x3", "tone": "e8a33d", "payout": 3},
	{"title": "Пусто", "tone": "8d959f", "payout": 0},
	{"title": "x10", "tone": "e2574c", "payout": 10},
]

const BLACK_MARKET := [
	{"title": "Lada Kalina без номеров", "price": 96000, "risk": 34, "value": 223000},
	{"title": "Audi A4 «из-под хозяина»", "price": 780000, "risk": 46, "value": 1700000},
	{"title": "Jeep без ПТС", "price": 2400000, "risk": 58, "value": 5840000},
	{"title": "Контейнер «по знакомству»", "price": 3200000, "risk": 41, "value": 8000000},
]

const TELEGA_CHATS := [
	{"id": "general", "title": "Общий чат", "preview": "Кто продаёт кузов S13? Пишите в личку", "unread": 3},
	{"id": "incidents", "title": "Доска происшествий", "preview": "Крутые сделки, новые бизнесы и слухи", "unread": 0},
	{"id": "region", "title": "Ставропольский край", "preview": "Игроки вашего региона", "unread": 12},
	{"id": "club", "title": "Клуб (SUPER)", "preview": "Только участники клуба", "unread": 0},
	{"id": "timur", "title": "Тимур Андреев19", "preview": "Работать на меня за двоих приму", "unread": 1},
	{"id": "nico", "title": "NM Nico", "preview": "Так у тебя доход есть, скоро и своё куплю", "unread": 0},
	{"id": "admin", "title": "Алексей Катюков · администрация", "preview": "Удачи и приятной игры!", "unread": 0},
]


func app_icon(app_id: String) -> String:
	if APPS.has(app_id):
		return APPS[app_id]["icon"]
	return ""


func app_tone(app_id: String) -> Color:
	if APPS.has(app_id):
		return Color(APPS[app_id]["tone"])
	return Color("8d959f")


func app_title(app_id: String) -> String:
	if APPS.has(app_id):
		return APPS[app_id]["title"]
	return app_id.capitalize()


func stock_by_id(stock_id: String) -> Dictionary:
	for stock in stocks:
		if stock["id"] == stock_id:
			return stock
	return {}


func car_by_id(car_id: String) -> Dictionary:
	for car in CARS:
		if car["id"] == car_id:
			return car
	return {}


func job_by_id(job_id: String) -> Dictionary:
	for job in JOBS:
		if job["id"] == job_id:
			return job
	return {}


func agency_by_id(agency_id: String) -> Dictionary:
	for agency in AGENCIES:
		if agency["id"] == agency_id:
			return agency
	return {}


func case_by_id(case_id: String) -> Dictionary:
	for item in CASES:
		if item["id"] == case_id:
			return item
	return {}


func flat_by_id(flat_id: String) -> Dictionary:
	for flat in FLATS:
		if flat["id"] == flat_id:
			return flat
	return {}


func roll_case(case_id: String) -> Dictionary:
	var item: Dictionary = case_by_id(case_id)
	if item.is_empty():
		return {}
	var total := 0
	for loot in item["loot"]:
		total += int(loot["chance"])
	var roll := randi_range(1, total)
	var acc := 0
	for loot in item["loot"]:
		acc += int(loot["chance"])
		if roll <= acc:
			return loot
	return item["loot"][0]
