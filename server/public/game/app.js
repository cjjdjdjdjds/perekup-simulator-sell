"use strict";

/* ============================================================== помощники */

const el = (tag, cls, text) => {
  const node = document.createElement(tag);
  if (cls) node.className = cls;
  if (text != null) node.textContent = text;
  return node;
};

const div = (cls, ...children) => {
  const node = el("div", cls);
  node.append(...children.filter(Boolean));
  return node;
};

const row = (...children) => div("row", ...children);
const col = (...children) => div("col grow", ...children);

const nf = new Intl.NumberFormat("ru-RU");
const money = (value) => nf.format(Math.trunc(Number(value) || 0)) + " ₽";
const shortMoney = (value) => {
  const v = Math.abs(Number(value) || 0);
  const sign = value < 0 ? "−" : "";
  if (v >= 1e9) return sign + (v / 1e9).toFixed(1).replace(".", ",") + " млрд ₽";
  if (v >= 1e6) return sign + (v / 1e6).toFixed(1).replace(".", ",") + " млн ₽";
  if (v >= 1e3) return sign + (v / 1e3).toFixed(1).replace(".", ",") + " тыс ₽";
  return money(value);
};

const clock = (minutes) => {
  const h = Math.floor(minutes / 60) % 24;
  const m = Math.trunc(minutes % 60);
  return `${String(h).padStart(2, "0")}:${String(m).padStart(2, "0")}`;
};

const rnd = (min, max) => min + Math.random() * (max - min);
const rndInt = (min, max) => Math.floor(rnd(min, max + 1));
const pick = (list) => list[Math.floor(Math.random() * list.length)];
const clamp = (v, min, max) => Math.min(max, Math.max(min, v));
const pct = (value, total) => clamp((value / total) * 100, 0, 100);

/* ================================================================= данные */

const APPS = {
  jobs: { title: "Подработка", tone: "e2574c", letter: "П" },
  autotorg: { title: "АвтоТорг", tone: "e8a33d", letter: "А" },
  market: { title: "Маркетплейс", tone: "63c37b", letter: "М" },
  telega: { title: "Телега", tone: "6f8fd6", letter: "Т" },
  autosalon: { title: "Автосалон", tone: "e8a33d", letter: "А" },
  sto: { title: "СТО", tone: "e2574c", letter: "С" },
  taxigo: { title: "ТаксоГО", tone: "e8a33d", letter: "Т" },
  auction: { title: "Аукцион Live", tone: "e2574c", letter: "А" },
  realty: { title: "Недвижимость", tone: "6f8fd6", letter: "Н" },
  autoclubs: { title: "Автоклубы", tone: "e8a33d", letter: "К" },
  vip: { title: "VIP", tone: "e8a33d", letter: "V" },
  settings: { title: "Настройки", tone: "8d959f", letter: "Н" },
  business: { title: "Бизнес", tone: "6f8fd6", letter: "Б" },
  azart: { title: "Азарт", tone: "e2574c", letter: "А" },
  street: { title: "Улица", tone: "8d959f", letter: "У" },
  services: { title: "Сервисы", tone: "9a86d6", letter: "С" },
  bank: { title: "Сберегай", tone: "63c37b", letter: "С" },
  admin: { title: "Админ-панель", tone: "e8a33d", letter: "A" },
  search: { title: "Поиск", tone: "8d959f", letter: "П" },
  sluzhba: { title: "Служба", tone: "e8a33d", letter: "С" },
  moe_delo: { title: "Моё дело", tone: "6f8fd6", letter: "М" },
  commerce: { title: "Коммерция", tone: "6f8fd6", letter: "К" },
  diler: { title: "Я дилер", tone: "6f8fd6", letter: "Д" },
  taxopark: { title: "Таксопарк", tone: "6f8fd6", letter: "Т" },
  avtobaza: { title: "Моя Автобаза", tone: "6f8fd6", letter: "А" },
  prigon: { title: "Пригон", tone: "6f8fd6", letter: "П" },
  slots: { title: "777", tone: "e2574c", letter: "7" },
  wheel: { title: "Колесо", tone: "e2574c", letter: "К" },
  upgrader: { title: "Upgrader", tone: "e2574c", letter: "U" },
  mandarin: { title: "Мандаринка", tone: "e2574c", letter: "М" },
  numbers: { title: "Номера", tone: "e2574c", letter: "Н" },
  race: { title: "Заезд", tone: "e2574c", letter: "З" },
  fight: { title: "Бойцовский клуб", tone: "8d959f", letter: "Б" },
  blackmarket: { title: "Чёрный рынок", tone: "8d959f", letter: "Ч" },
  temki: { title: "Темки", tone: "8d959f", letter: "Т" },
  fund: { title: "Фонд", tone: "9a86d6", letter: "Ф" },
  documents: { title: "Документы", tone: "9a86d6", letter: "Д" },
  notary: { title: "Нотариус", tone: "9a86d6", letter: "Н" },
  statistics: { title: "Статистика", tone: "9a86d6", letter: "С" },
  calculator: { title: "Калькулятор", tone: "9a86d6", letter: "К" },
  oracle: { title: "Оракул", tone: "9a86d6", letter: "О" },
  safe: { title: "Сейф", tone: "9a86d6", letter: "С" },
};

const ICON_FILES = new Set([
  "admin",
  "auction",
  "autoclubs",
  "autosalon",
  "autotorg",
  "azart",
  "bank",
  "business",
  "jobs",
  "market",
  "realty",
  "services",
  "settings",
  "sto",
  "street",
  "taxigo",
  "telega",
  "vip",
]);

const GRID = [
  "jobs", "autotorg", "market", "telega",
  "autosalon", "sto", "taxigo", "auction",
  "realty", "autoclubs", "vip", "settings",
  "business", "azart", "street", "services",
];

const DOCK = ["bank", "market", "telega", "admin"];

const FOLDERS = {
  business: ["auction", "sluzhba", "moe_delo", "commerce", "diler", "taxopark", "avtobaza", "prigon"],
  azart: ["slots", "wheel", "upgrader", "mandarin"],
  street: ["fight", "blackmarket", "temki"],
  services: ["fund", "statistics", "documents", "notary", "calculator", "oracle", "safe"],
};

const BADGES = { telega: 2, market: 2, business: 6, services: 3 };

const CARS = [
  { id: "kalina", brand: "Lada", model: "Kalina", year: 2018, klass: "Эконом", price: 223000, power: 98, accel: 12.5, speed: 168, wear: 46 },
  { id: "iskra", brand: "Lada", model: "Iskra", year: 2025, klass: "Эконом", price: 3400000, power: 106, accel: 10.4, speed: 190, wear: 3 },
  { id: "audi_a4", brand: "Audi", model: "A4", year: 2019, klass: "Комфорт", price: 1700000, power: 190, accel: 7.3, speed: 240, wear: 21 },
  { id: "jeep", brand: "Jeep", model: "Grand Cherokee", year: 2016, klass: "Бизнес", price: 5840000, power: 249, accel: 8.2, speed: 200, wear: 17 },
  { id: "aurus", brand: "Aurus", model: "Senat", year: 2023, klass: "Премиум", price: 59000000, power: 598, accel: 4.9, speed: 250, wear: 2 },
  { id: "avtr", brand: "Mercedes-Benz", model: "Vision AVTR", year: 2022, klass: "Премиум", price: 692430000, power: 476, accel: 4.4, speed: 320, wear: 0 },
  { id: "onevia", brand: "Nissan", model: "S13 Onevia Gold", year: 1993, klass: "Тюнинг", price: 2990000, power: 1107, accel: 1.1, speed: 1213, wear: 0, gold: true },
  { id: "trident", brand: "CFMOTO", model: "CFORCE 500", year: 2024, klass: "Квадро", price: 853000, power: 41, accel: 9, speed: 90, wear: 8 },
];

const CASES = [
  {
    id: "sakura", title: "Кейс «Сакура»", subtitle: "Японские запчасти и тюнинг", price: 375,
    bulk: [{ count: 5, price: 1225 }, { count: 20, price: 3900 }],
    loot: [
      { title: "Фильтр", value: 900, chance: 40 },
      { title: "Турбина", value: 9800, chance: 26 },
      { title: "Ковка R17", value: 46000, chance: 18 },
      { title: "Двигатель SR20", value: 220000, chance: 11 },
      { title: "Кузов S13", value: 890000, chance: 5 },
    ],
  },
  {
    id: "mandarin", title: "Кейс «Мандаринка»", subtitle: "Китайский контейнер", price: 1200,
    bulk: [{ count: 5, price: 4900 }, { count: 20, price: 14800 }],
    loot: [
      { title: "Фара", value: 2400, chance: 42 },
      { title: "Бампер", value: 14500, chance: 28 },
      { title: "Мотор 1.5", value: 120000, chance: 20 },
      { title: "Кузов целиком", value: 640000, chance: 8 },
      { title: "Электрокар", value: 2400000, chance: 2 },
    ],
  },
  {
    id: "usa", title: "Контейнер США 40 футов", subtitle: "Американский лом", price: 14000000, bulk: [],
    loot: [
      { title: "Запчасти россыпью", value: 6000000, chance: 46 },
      { title: "Пикап F-150", value: 18000000, chance: 30 },
      { title: "Мустанг", value: 34000000, chance: 18 },
      { title: "Корвет", value: 74000000, chance: 6 },
    ],
  },
];

const JOBS = [
  { id: "courier", title: "Курьер", company: "Самокат-Доставка", pay: 17000, shift: 20, xp: 12 },
  { id: "market", title: "Маркетплейс-склад", company: "Почта России", pay: 17000, shift: 20, xp: 14 },
  { id: "factory", title: "Завод стройматериалов", company: "ITALIANO INDUSTRY", pay: 9200, shift: 18, xp: 9 },
  { id: "carwash", title: "Автомойка", company: "С ветерком", pay: 3900, shift: 15, xp: 5 },
  { id: "barista", title: "Бариста", company: "Retu", pay: 3670, shift: 15, xp: 5 },
  { id: "engineer", title: "Инженер-технолог", company: "СтройТехАльянс", pay: 24000, shift: 25, xp: 22 },
];

const AGENCIES = [
  { id: "army", title: "Армия", note: "Служба в армии нужна для МВД и МЧС", ranks: ["Рядовой", "Сержант", "Лейтенант", "Капитан", "Полковник", "Генерал армии"], pay: [150000, 260000, 480000, 900000, 1800000, 3500000] },
  { id: "mvd", title: "МВД", note: "Патрули, ДПС, розыск угнанных машин", ranks: ["Рядовой полиции", "Сержант", "Лейтенант", "Майор", "Полковник", "Генерал полиции РФ"], pay: [200000, 340000, 620000, 1100000, 2200000, 4000000] },
  { id: "gov", title: "Правительство", note: "Гражданская служба, приём граждан", ranks: ["Специалист", "Секретарь", "Советник", "Ведущий специалист", "Министр", "Премьер-министр"], pay: [250000, 380000, 520000, 760000, 1600000, 5000000] },
  { id: "opg", title: "ОПГ", note: "Рэкет, чёрные схемы, свои люди в МВД", ranks: ["Шестёрка", "Бегунок", "Бригадир", "Смотрящий", "Авторитет", "Пахан"], pay: [180000, 320000, 640000, 1200000, 2400000, 4500000] },
];

const FLATS = [
  { id: "gagarina", title: "1-к. квартира", address: "Ставрополь, ул. Гагарина, 58", area: 38, price: 14400000, per_m2: 378900, rent: 3564, rooms: "1 из 8" },
  { id: "central", title: "2-к. квартира", address: "Ставрополь, Центральная, 103", area: 56, price: 25910000, per_m2: 462700, rent: 6100, rooms: "7 из 7" },
  { id: "city", title: "Апартаменты в Москва-Сити", address: "Москва, башня «Сити»", area: 120, price: 181770000, per_m2: 1514750, rent: 41000, rooms: "1 из 16" },
];

const STOCKS = [
  { id: "gold", title: "Золото", unit: "г", price: 7450, delta: -3.1 },
  { id: "silver", title: "Серебро", unit: "г", price: 89, delta: -6.7 },
  { id: "rgs", title: "RGS Market", unit: "акция", price: 1280, delta: 4.2 },
  { id: "avito", title: "АвтоТорг", unit: "акция", price: 340, delta: 1.8 },
];

const WHEEL = [
  { title: "Пусто", payout: 0 },
  { title: "x2", payout: 2 },
  { title: "Пусто", payout: 0 },
  { title: "x1,5", payout: 1.5 },
  { title: "Пусто", payout: 0 },
  { title: "x3", payout: 3 },
  { title: "Пусто", payout: 0 },
  { title: "x10", payout: 10 },
];

const BLACK = [
  { title: "Lada Kalina без номеров", price: 96000, risk: 34, value: 223000 },
  { title: "Audi A4 «из-под хозяина»", price: 780000, risk: 46, value: 1700000 },
  { title: "Jeep без ПТС", price: 2400000, risk: 58, value: 5840000 },
  { title: "Контейнер «по знакомству»", price: 3200000, risk: 41, value: 8000000 },
];

const CHATS = [
  { id: "general", title: "Общий чат", preview: "Кто продаёт кузов S13? Пишите в личку", unread: 3 },
  { id: "incidents", title: "Доска происшествий", preview: "Крутые сделки, новые бизнесы и слухи", unread: 0 },
  { id: "region", title: "Ставропольский край", preview: "Игроки вашего региона", unread: 12 },
  { id: "club", title: "Клуб (SUPER)", preview: "Только участники клуба", unread: 0 },
  { id: "timur", title: "Тимур Андреев19", preview: "Работать на меня за двоих приму", unread: 1 },
  { id: "nico", title: "NM Nico", preview: "Так у тебя доход есть, скоро и своё куплю", unread: 0 },
  { id: "admin", title: "Алексей Катюков · администрация", preview: "Удачи и приятной игры!", unread: 0 },
];

const CLUBS = [
  { title: "S13 Garage", city: "Ставрополь", members: 248, price: 15000 },
  { title: "Ночные гонки 26", city: "Пятигорск", members: 512, price: 25000 },
  { title: "Дрифт Юг", city: "Краснодар", members: 891, price: 40000 },
  { title: "Кузовной цех", city: "Ставрополь", members: 133, price: 9000 },
];

const BUSINESSES = [
  { id: "avtobaza", title: "Моя Автобаза", note: "Пять эвакуаторов и склад", price: 500000, income: 45000 },
  { id: "taxopark", title: "Таксопарк", note: "Машины в аренду водителям", price: 1200000, income: 110000 },
  { id: "prigon", title: "Пригон", note: "Перегон машин из Казахстана", price: 2500000, income: 240000 },
  { id: "commerce", title: "Коммерция", note: "Опт запчастей со склада", price: 4000000, income: 420000 },
  { id: "diler", title: "Я дилер", note: "Свой шоурум на АвтоТорге", price: 8000000, income: 900000 },
];

const NICKNAMES = [
  "Тимур Андреев19", "NM Nico", "Евгений Никитич48", "Алексей Катюков", "Волков Кирилл",
  "Саня Ставрополь", "Магомед 26", "Дядя Вова", "Артём Пригон", "Костя Лязган",
];

/* ============================================================== состояние */

const SAVE_KEY = "perekup.save.v1";

function newState() {
  return {
    profile: {
      id: rndInt(100000000, 999999999),
      nickname: "Перекуп",
      level: 1,
      xp: 0,
      money: 62971,
      cash: 0,
      piggy: 0,
      credit: 0,
      creditLimit: 1290000,
      creditRating: 433,
      vip: false,
      isAdmin: false,
      isOwner: false,
      agency: "army",
      rank: 0,
      shifts: 0,
      deals: 0,
      cases: 0,
      carSlots: 4,
      businesses: [],
      clubs: [],
    },
    garage: [],
    realty: [],
    portfolio: {},
    listings: [],
    day: 635,
    minutes: 14 * 60,
    threads: {},
    joined: [],
  };
}

let S = newState();

function save() {
  try {
    localStorage.setItem(SAVE_KEY, JSON.stringify(S));
  } catch {
    /* приватный режим — играем без сохранения */
  }
}

function mergeDeep(base, extra) {
  const out = Array.isArray(base) ? base.slice() : { ...base };
  for (const [key, value] of Object.entries(extra || {})) {
    const current = base ? base[key] : undefined;
    const bothObjects =
      value && typeof value === "object" && !Array.isArray(value) &&
      current && typeof current === "object" && !Array.isArray(current);
    out[key] = bothObjects ? mergeDeep(current, value) : value;
  }
  return out;
}

function load() {
  try {
    const raw = localStorage.getItem(SAVE_KEY);
    if (!raw) return false;
    const parsed = JSON.parse(raw);
    if (!parsed || typeof parsed !== "object") return false;
    /* Старый сейв без новых полей не должен ломать игру: доливаем недостающее из дефолтов. */
    S = mergeDeep(newState(), parsed);
    return true;
  } catch {
    return false;
  }
}

let saveTimer = null;
function touch() {
  clearTimeout(saveTimer);
  saveTimer = setTimeout(() => {
    save();
    schedulePush();
  }, 400);
}

/* ================================================================ экономика */

function toast(message, tone = "") {
  const box = el("div", "toast", message);
  if (tone) box.style.color = `var(--${tone})`;
  els.toasts.append(box);
  setTimeout(() => {
    box.style.opacity = "0";
    box.style.transition = "opacity 250ms ease";
    setTimeout(() => box.remove(), 260);
  }, 2300);
}

function pay(amount) {
  if (S.profile.money < amount) {
    toast(`Не хватает ${money(amount - S.profile.money)}`, "red");
    return false;
  }
  S.profile.money -= amount;
  touch();
  return true;
}

function earn(amount) {
  S.profile.money += amount;
  touch();
}

const xpNeed = () => 46 * Math.max(1, S.profile.level);

function addXp(amount) {
  S.profile.xp += amount;
  while (S.profile.xp >= xpNeed()) {
    S.profile.xp -= xpNeed();
    S.profile.level += 1;
    S.profile.carSlots += 1;
    toast(`Уровень ${S.profile.level} · слот под авто +1`, "amber");
  }
  touch();
}

const carById = (id) => CARS.find((car) => car.id === id) || {};
const caseById = (id) => CASES.find((item) => item.id === id) || {};
const flatById = (id) => FLATS.find((item) => item.id === id) || {};
const stockById = (id) => STOCKS.find((item) => item.id === id) || {};

const carValue = (carId, wear) => Math.round(carById(carId).price * (1 - wear / 160));

function seedMarket() {
  S.listings = [];
  for (const car of CARS) {
    for (let i = 0; i < 2; i += 1) {
      S.listings.push({
        id: `${car.id}_${i}_${rndInt(1000, 9999)}`,
        carId: car.id,
        price: Math.round(car.price * rnd(0.86, 1.12)),
        seller: pick(NICKNAMES),
        offers: rndInt(3, 26),
        wear: clamp(car.wear + rndInt(-6, 9), 0, 95),
        city: Math.random() > 0.45 ? "Ставрополь" : "Вся Россия",
      });
    }
  }
}

function plate() {
  const letters = "АВЕКМНОРСТУХ";
  return `${pick(letters)} ${String(rndInt(1, 999)).padStart(3, "0")} ${pick(letters)}${pick(letters)} 26`;
}

function buyCar(listingId) {
  const found = S.listings.find((item) => item.id === listingId);
  if (!found) return;
  if (S.garage.length >= S.profile.carSlots) {
    toast("Гараж полон — продай что-нибудь", "red");
    return;
  }
  if (!pay(found.price)) return;
  S.garage.push({
    uid: `c${Date.now()}${rndInt(10, 99)}`,
    carId: found.carId,
    wear: found.wear,
    boughtFor: found.price,
    tuned: false,
    plate: plate(),
  });
  S.listings = S.listings.filter((item) => item.id !== listingId);
  S.profile.deals += 1;
  addXp(18);
  toast(`Куплено: ${carById(found.carId).model}`, "green");
  touch();
}

function sellCar(uid, price) {
  const item = S.garage.find((car) => car.uid === uid);
  if (!item) return;
  S.garage = S.garage.filter((car) => car.uid !== uid);
  earn(price);
  const profit = price - item.boughtFor;
  addXp(Math.max(6, Math.round(Math.abs(profit) / 12000)));
  toast(`${carById(item.carId).model}: ${profit >= 0 ? "+" : "−"}${money(Math.abs(profit))}`, profit >= 0 ? "green" : "red");
}

const repairCost = (uid) => {
  const item = S.garage.find((car) => car.uid === uid);
  if (!item) return 0;
  const base = carById(item.carId).price;
  return Math.round(base * 0.012 + (base * item.wear) / 100 * 0.05);
};

function repairCar(uid) {
  const cost = repairCost(uid);
  if (!pay(cost)) return;
  const item = S.garage.find((car) => car.uid === uid);
  item.wear = Math.max(0, item.wear - 40);
  toast(`Ремонт готов: −${money(cost)}`, "green");
  touch();
}

function tuneCar(uid) {
  const item = S.garage.find((car) => car.uid === uid);
  if (!item) return;
  const cost = Math.round(carById(item.carId).price * 0.08);
  if (!pay(cost)) return;
  item.tuned = true;
  addXp(25);
  toast("Тюнинг установлен", "amber");
  touch();
}

function buyNewCar(carId, tuned = false) {
  if (S.garage.length >= S.profile.carSlots) {
    toast("Гараж полон", "red");
    return;
  }
  const car = carById(carId);
  const price = Math.round(car.price * (tuned ? 1.35 : 1));
  if (!pay(price)) return;
  S.garage.push({ uid: `c${Date.now()}`, carId, wear: 0, boughtFor: price, tuned, plate: plate() });
  addXp(35);
  toast(`Из салона: ${car.model}`, "green");
  touch();
}

function rollCase(caseId) {
  const item = caseById(caseId);
  const total = item.loot.reduce((sum, loot) => sum + loot.chance, 0);
  let roll = rndInt(1, total);
  for (const loot of item.loot) {
    roll -= loot.chance;
    if (roll <= 0) return loot;
  }
  return item.loot[0];
}

function openCase(caseId, count = 1) {
  const item = caseById(caseId);
  let price = item.price * count;
  const bulk = item.bulk.find((entry) => entry.count === count);
  if (bulk) price = bulk.price;
  if (!pay(price)) return [];
  const loot = [];
  let total = 0;
  for (let i = 0; i < count; i += 1) {
    const drop = rollCase(caseId);
    loot.push(drop);
    total += drop.value;
  }
  earn(total);
  S.profile.cases += count;
  addXp(8 * count);
  const delta = total - price;
  toast(`Из кейса: ${money(total)} (${delta >= 0 ? "+" : "−"}${money(Math.abs(delta))})`, delta >= 0 ? "green" : "red");
  return loot;
}

function buyFlat(flatId, mortgage = false) {
  const flat = flatById(flatId);
  const down = mortgage ? Math.round(flat.price * 0.1) : flat.price;
  if (!pay(down)) return;
  if (mortgage) S.profile.credit += flat.price - down;
  S.realty.push({ uid: `f${Date.now()}`, flatId, rent: flat.rent, boughtFor: flat.price, mortgage });
  addXp(mortgage ? 90 : 120);
  toast(`Куплено: ${flat.title}`, "green");
  touch();
}

function sellFlat(uid) {
  const item = S.realty.find((flat) => flat.uid === uid);
  if (!item) return;
  S.realty = S.realty.filter((flat) => flat.uid !== uid);
  earn(Math.round(flatById(item.flatId).price * 0.9));
  toast("Квартира продана", "green");
  touch();
}

function tradeStock(stockId, units, buying) {
  const stock = stockById(stockId);
  const sum = units * stock.price;
  const owned = S.portfolio[stockId] || 0;
  if (buying) {
    if (!pay(sum)) return;
    S.portfolio[stockId] = owned + units;
  } else {
    if (owned < units) {
      toast("Столько нет на счету", "red");
      return;
    }
    S.portfolio[stockId] = owned - units;
    earn(sum);
  }
  addXp(4);
  touch();
}

function takeCredit(amount) {
  const limit = S.profile.creditLimit - S.profile.credit;
  if (amount > limit) {
    toast(`Одобрено до ${money(Math.max(0, limit))}`, "red");
    return;
  }
  S.profile.credit += amount;
  S.profile.money += amount;
  S.profile.creditRating = Math.max(300, S.profile.creditRating - 12);
  touch();
}

function repayCredit(amount) {
  const real = Math.min(amount, S.profile.credit);
  if (real <= 0 || !pay(real)) return;
  S.profile.credit -= real;
  S.profile.creditRating = Math.min(999, S.profile.creditRating + 9);
  toast(`Погашено ${money(real)}`, "green");
  touch();
}

function spinSlots(bet) {
  if (!pay(bet)) return { cells: ["7", "BAR", "A"], payout: 0 };
  const symbols = ["7", "BAR", "A", "K", "Q", "J"];
  const cells = [pick(symbols), pick(symbols), pick(symbols)];
  let payout = 0;
  if (cells[0] === cells[1] && cells[1] === cells[2]) payout = bet * (cells[0] === "7" ? 7 : 5);
  else if (cells[0] === cells[1] || cells[1] === cells[2] || cells[0] === cells[2]) payout = Math.round(bet * 1.4);
  if (payout) earn(payout);
  toast(`Ставка ${shortMoney(bet)} → ${money(payout)}`, payout ? "green" : "red");
  return { cells, payout };
}

function spinWheel(bet) {
  if (!pay(bet)) return null;
  const segment = pick(WHEEL);
  const payout = Math.round(bet * segment.payout);
  if (payout) earn(payout);
  toast(`Колесо: ${segment.title} → ${money(payout)}`, payout > bet ? "green" : "red");
  return segment;
}

function upgradeBet(amount) {
  if (!pay(amount)) return false;
  if (Math.random() < 0.42) {
    earn(amount * 2);
    toast(`Удвоение: +${money(amount)}`, "green");
    return true;
  }
  toast(`Сгорело ${money(amount)}`, "red");
  return false;
}

function buyBlack(index) {
  const lot = BLACK[index];
  if (!pay(lot.price)) return;
  if (rnd(0, 100) < lot.risk) {
    S.profile.creditRating = Math.max(300, S.profile.creditRating - 25);
    toast("Машину перехватило МВД. Деньги ушли.", "red");
  } else {
    earn(lot.value);
    addXp(30);
    toast(`Ушло с рук: +${money(lot.value)}`, "green");
  }
  touch();
}

function fight(bet) {
  if (!pay(bet)) return;
  if (Math.random() < 0.5) {
    earn(Math.round(bet * 1.9));
    addXp(12);
    toast(`Победа: +${money(Math.round(bet * 1.9))}`, "green");
  } else {
    toast("Нокаут. Ставка ушла клубу", "red");
  }
}

function buyBusiness(offer) {
  if (S.profile.businesses.some((biz) => biz.id === offer.id)) {
    toast("Этот бизнес уже ваш", "amber");
    return;
  }
  if (!pay(offer.price)) return;
  S.profile.businesses.push({ id: offer.id, title: offer.title, income: offer.income });
  addXp(120);
  toast(`Куплено: ${offer.title} · +${money(offer.income)}/день`, "green");
}

const payroll = () => {
  const agency = AGENCIES.find((item) => item.id === S.profile.agency) || AGENCIES[0];
  return agency.pay[clamp(S.profile.rank, 0, agency.pay.length - 1)];
};

function promote() {
  const agency = AGENCIES.find((item) => item.id === S.profile.agency) || AGENCIES[0];
  if (S.profile.rank + 1 >= agency.ranks.length) {
    toast("Вы на вершине ведомства", "amber");
    return;
  }
  const cost = agency.pay[S.profile.rank] * 3;
  if (!pay(cost)) return;
  S.profile.rank += 1;
  addXp(60);
  toast(`Звание: ${agency.ranks[S.profile.rank]}`, "green");
}

function transferTo(agencyId) {
  if (S.profile.agency === agencyId) return;
  const cost = 50000 + S.profile.rank * 100000;
  if (!pay(cost)) return;
  S.profile.agency = agencyId;
  S.profile.rank = 0;
  toast(`Перевод в «${AGENCIES.find((a) => a.id === agencyId).title}»`, "amber");
}

function netWorth() {
  let total = S.profile.money + S.profile.piggy + S.profile.cash;
  for (const item of S.garage) total += carValue(item.carId, item.wear);
  for (const item of S.realty) total += flatById(item.flatId).price;
  for (const stock of STOCKS) total += (S.portfolio[stock.id] || 0) * stock.price;
  return total - S.profile.credit;
}

/* ================================================================ отрисовка */

const els = {
  host: document.getElementById("host"),
  toasts: document.getElementById("toasts"),
  clock: document.getElementById("clock"),
};

const stack = [];

const iconStyle = (id) => {
  const app = APPS[id] || {};
  if (ICON_FILES.has(id)) {
    return `background-image:url("./assets/icons/${id}.png")`;
  }
  return `background:#${app.tone}29;color:#${app.tone}`;
};

const CAR_PHOTO = "assets/photos/lada.png";

/* Фотографии: у машин — снимок из объявления, у остальных блоков — тонированные плашки. */
const photoNode = (options = {}) => {
  const node = el("div", `photo${options.small ? " small" : ""}`);
  if (options.car) {
    node.style.backgroundImage = `url("${CAR_PHOTO}")`;
    node.classList.add("shot");
  } else {
    node.classList.add(`tone-${(options.tone || 0) % 4}`);
  }
  if (options.overlay) node.append(options.overlay);
  return node;
};

const iconNode = (id, cls = "icon") => {
  const node = el("div", cls, ICON_FILES.has(id) ? "" : (APPS[id]?.letter || "?"));
  node.setAttribute("style", iconStyle(id));
  return node;
};

const pill = (text, tone = "") => el("span", `pill ${tone}`, text);

const button = (text, cls = "primary", onClick = null) => {
  const node = el("button", cls, text);
  if (onClick) node.addEventListener("click", onClick);
  return node;
};

const bar = (value, tone = "green", height = 6) => {
  const wrap = el("div", "bar");
  wrap.style.height = `${height}px`;
  const fill = el("i");
  fill.style.background = `var(--${tone})`;
  fill.style.width = `${clamp(value, 0, 100)}%`;
  wrap.append(fill);
  return wrap;
};

const kv = (key, value, tone = "") => {
  const line = el("div", "kv");
  const left = el("span", "", key);
  const right = el("span", tone, value);
  line.append(left, right);
  return line;
};

const stats = (items) => {
  const grid = el("div", "stat-grid");
  for (const [value, caption, tone] of items) {
    const cell = el("div");
    const strong = el("b", tone || "", value);
    const captionNode = el("i", "", caption);
    cell.append(strong, captionNode);
    grid.append(cell);
  }
  return grid;
};

/* --------------------------------------------------------------- оболочка */

function render() {
  const id = stack[stack.length - 1];
  els.host.innerHTML = "";
  els.host.append(id ? appScreen(id) : homeScreen());
}

function open(id) {
  stack.push(id);
  render();
}

function back() {
  stack.pop();
  render();
}

function appScreen(id) {
  const meta = APPS[id] || {};
  const result = FOLDERS[id]
    ? { sub: "Папка приложений", nodes: folderScreen(id), footer: [button("Домой", "ghost wide", back)] }
    : (SCREENS[id] || notReady)();
  const wrap = el("div", "screen");
  const header = el("div", "app-header");
  const backBtn = el("div", "back", "‹  Домой");
  backBtn.addEventListener("click", back);
  header.append(backBtn, el("h1", "app-title", meta.title || id));
  if (result.sub) header.append(el("div", "app-sub", result.sub));
  const body = el("div", "screen-body");
  body.append(...result.nodes.filter(Boolean));
  wrap.append(header, body);
  if (result.footer && result.footer.length) {
    const footer = el("div", "app-footer");
    footer.append(...result.footer.filter(Boolean));
    wrap.append(footer);
  }
  return wrap;
}

function notReady() {
  return {
    sub: "Сервис на профилактике",
    nodes: [
      div("card", el("div", "t-lg", "Раздел откроется позже"), el("div", "t-sm", "Сервис обновляется.")),
    ],
  };
}

/* ------------------------------------------------------------- рабочий стол */

function homeScreen() {
  const wrap = el("div", "screen");
  const body = el("div", "screen-body home-body");

  const bankWidget = div("widget");
  const bankRow = div("widget-main");
  const check = el("div", "icon", "✓");
  check.style.cssText = "width:38px;height:38px;border-radius:11px;background:#63c37b26;color:#63c37b;font-size:18px";
  const bankText = col(
    el("div", "t-sm", "Сберегай · Основной счёт"),
    (() => {
      const value = el("div", "t-money", money(S.profile.money));
      value.id = "home-money";
      return value;
    })(),
    el("div", "t-sm", `Копилка ${shortMoney(S.profile.piggy)} · карт 2`)
  );
  bankRow.append(check, bankText);
  bankWidget.append(bankRow);
  bankWidget.addEventListener("click", () => open("bank"));

  const cashWidget = div("widget");
  const cashRow = div("widget-main");
  const cashIcon = el("div", "icon", "₽");
  cashIcon.style.cssText = "width:34px;height:34px;border-radius:10px;background:#e8a33d26;color:#e8a33d;font-size:16px";
  cashRow.append(
    cashIcon,
    col(el("div", "t-lg", "Наличные"), el("div", "t-sm", "Кошелёк · не на счёте")),
    el("div", "t-lg amber", money(S.profile.cash))
  );
  cashWidget.append(cashRow);
  cashWidget.addEventListener("click", () => open("bank"));

  const levelCard = div("card soft tap");
  levelCard.style.cssText = "flex:1;padding:11px";
  const ring = el("div", "icon", String(S.profile.level));
  ring.style.cssText = "width:40px;height:40px;border-radius:20px;background:#e8a33d29;color:#e8a33d;font-size:16px";
  levelCard.append(
    row(ring, col(el("div", "t-sm semi", "Уровень"), el("div", "t-sm", `ID ${S.profile.id}`))),
    el("div", "t-sm", `${S.profile.xp} / ${xpNeed()} XP`),
    bar(pct(S.profile.xp, xpNeed()), "amber", 4)
  );

  const auctionCard = div("card soft tap");
  auctionCard.style.cssText = "flex:1;padding:11px";
  auctionCard.append(
    row(pill("Аукцион", "red")),
    el("div", "t-lg", "5 лотов"),
    el("div", "t-sm", `Новый через ${clock(1)}`),
    el("div", "t-sm", `День ${S.day}`)
  );
  auctionCard.addEventListener("click", () => open("auction"));

  const grid = el("div", "grid-apps");
  for (const id of GRID) {
    const cell = el("div", "app-cell");
    cell.append(iconNode(id), el("span", "", APPS[id].title));
    if (BADGES[id]) cell.append(el("div", "badge", String(BADGES[id])));
    cell.addEventListener("click", () => open(id));
    grid.append(cell);
  }

  const searchPill = el("div", "search-pill", "Поиск");
  searchPill.addEventListener("click", () => open("search"));

  const dock = el("div", "dock");
  for (const id of DOCK) {
    const icon = iconNode(id);
    icon.style.position = "relative";
    icon.addEventListener("click", () => open(id));
    dock.append(icon);
  }

  body.append(bankWidget, cashWidget, row(levelCard, auctionCard), grid, searchPill, dock);
  wrap.append(body);
  return wrap;
}

/* ================================================================= экраны */

const SCREENS = {};

SCREENS.bank = () => {
  const nodes = [];
  nodes.push(
    div(
      "card",
      el("div", "t-sm", "Основной счёт"),
      el("div", "t-money", money(S.profile.money)),
      row(
        el("div", "t-sm", `Копилка ${shortMoney(S.profile.piggy)}`),
        el("div", "flex"),
        el("div", "t-sm", "карт 2")
      ),
      bar(pct(S.profile.money, 20000000), "green", 5)
    )
  );

  const actions = el("div", "stat-grid");
  const quick = (label, fn) => {
    const node = button(label, "ghost");
    node.style.fontSize = "12px";
    node.addEventListener("click", () => {
      fn();
      render();
    });
    return node;
  };
  actions.append(
    quick("В копилку", () => {
      const amount = Math.max(1000, Math.round(S.profile.money / 10));
      if (!pay(amount)) return;
      S.profile.piggy += amount;
      save();
      toast(`В копилку: ${money(amount)}`, "green");
    }),
    quick("Из копилки", () => {
      if (S.profile.piggy <= 0) return;
      S.profile.money += S.profile.piggy;
      S.profile.piggy = 0;
      touch();
      toast("Копилка снята", "green");
    }),
    quick("В наличные", () => {
      const amount = Math.max(1000, Math.round(S.profile.money / 4));
      if (!pay(amount)) return;
      S.profile.cash += amount;
      save();
      toast("Наличные в кошельке", "amber");
    })
  );
  nodes.push(actions);

  nodes.push(el("div", "t-sm semi", "Мои карты"));
  for (const [title, note, tone] of [
    ["СберКарта · · · · 4032", "Дебетовая · кешбэк 1 %", "green"],
    ["СберПремьер · · · · 9418", "Кредитная · лимит 1,29 млн ₽", "amber"],
  ]) {
    nodes.push(
      div(
        "card",
        row(
          (() => {
            const icon = el("div", "icon", title[0]);
            icon.style.cssText = "width:38px;height:38px;border-radius:11px;font-size:16px";
            icon.style.background = `var(--${tone})26`;
            icon.style.color = `var(--${tone})`;
            return icon;
          })(),
          col(el("div", "t-lg", title), el("div", "t-sm", note))
        )
      )
    );
  }

  nodes.push(el("div", "t-sm semi", "Вклады и счета"));
  nodes.push(
    div(
      "card",
      kv("Копилка", money(S.profile.piggy), "green"),
      el("div", "t-sm", "+0,02 % в день · снять можно в любой момент"),
      bar(pct(S.profile.piggy, 20000000), "green", 5)
    )
  );

  nodes.push(el("div", "t-sm semi", "Слитки"));
  const metals = row();
  for (const stock of STOCKS.filter((item) => item.id === "gold" || item.id === "silver")) {
    const card = div("card tap");
    card.style.flex = "1";
    card.append(
      el("div", "t-sm semi", stock.title),
      el("div", "t-lg", `${money(stock.price)} / ${stock.unit}`),
      el("div", `t-sm ${stock.delta >= 0 ? "green" : "red"}`, `${stock.delta > 0 ? "+" : ""}${stock.delta} % за сутки`),
      el("div", "t-sm", `на руках: ${S.portfolio[stock.id] || 0} ${stock.unit}`)
    );
    card.addEventListener("click", () => {
      tradeStock(stock.id, 1, true);
      render();
    });
    metals.append(card);
  }
  nodes.push(metals);

  nodes.push(el("div", "t-sm semi", "Кредиты"));
  nodes.push(
    div(
      "card",
      row(
        el("div", "icon", "₽"),
        col(
          el("div", "t-lg", `Одобрено до ${shortMoney(S.profile.creditLimit - S.profile.credit)}`),
          el("div", "t-sm", "0,54 % в день · без залога")
        ),
        pill(`Рейтинг ${S.profile.creditRating}`, "green")
      ),
      kv("Долг", money(S.profile.credit), S.profile.credit > 0 ? "red" : ""),
      row(
        button("Взять 100 тыс", "ghost", () => {
          takeCredit(100000);
          render();
        }),
        button("Погасить", "ghost", () => {
          repayCredit(Math.min(100000, S.profile.credit));
          render();
        })
      )
    )
  );

  return {
    sub: "Основной счёт · копилка · кредит",
    nodes,
    footer: [button("Домой", "ghost wide", back)],
  };
};

SCREENS.autotorg = () => {
  const state = { tab: "list", city: "all", sort: "top", open: null };
  const nodes = [];

  const hero = div(
    "card",
    el("div", "t-sm semi", "Рынок игроков · вся Россия"),
    el("div", "t-xl", "АвтоТорг"),
    el("div", "t", "Только живые продавцы: торг, личная цена, безопасная сделка."),
    stats([
      [String(S.listings.length), "объявлений"],
      [String(S.garage.length), "в гараже"],
      ["Ставрополь", "ваш город"],
    ])
  );
  nodes.push(hero);

  const tabs = el("div", "chip-row");
  const tab = (label, key) => {
    const node = el("div", `chip${state.tab === key ? " on" : ""}`, label);
    node.addEventListener("click", () => {
      state.tab = key;
      draw();
    });
    return node;
  };
  tabs.append(tab("Объявления", "list"), tab(`Гараж · ${S.garage.length}`, "garage"));
  nodes.push(tabs);

  const content = el("div", "col");
  nodes.push(content);

  const draw = () => {
    content.innerHTML = "";
    if (state.tab === "garage") {
      if (!S.garage.length) {
        content.append(el("div", "empty", "Гараж пуст. Купи первую машину."));
      }
      for (const item of S.garage) {
        const car = carById(item.carId);
        const price = carValue(item.carId, item.wear);
        content.append(
          div(
            "card",
            photoNode({ car: true, overlay: el("div", "plate", item.plate) }),
            el("div", "t-lg", `${car.brand} ${car.model}`),
            kv("Покупал за", money(item.boughtFor)),
            el("div", "t-sm", `Износ ${item.wear} %${item.tuned ? " · тюнинг" : ""}`),
            bar(item.wear, "red", 5),
            row(
              button(`Продать за ${shortMoney(price)}`, "primary", () => {
                sellCar(item.uid, price);
                draw();
              }),
              button("Ремонт", "ghost", () => {
                repairCar(item.uid);
                draw();
              })
            )
          )
        );
      }
      return;
    }

    const filters = el("div", "chip-row");
    const chip = (label, active, fn) => {
      const node = el("div", `chip${active ? " on" : ""}`, label);
      node.addEventListener("click", fn);
      return node;
    };
    filters.append(
      chip("Вся Россия", state.city === "all", () => {
        state.city = "all";
        draw();
      }),
      chip("Ставрополь", state.city === "stav", () => {
        state.city = "stav";
        draw();
      }),
      chip("Дешевле", state.sort === "cheap", () => {
        state.sort = "cheap";
        draw();
      }),
      chip("Дороже", state.sort === "rich", () => {
        state.sort = "rich";
        draw();
      })
    );
    content.append(filters);

    let items = [...S.listings];
    if (state.city === "stav") items = items.filter((item) => item.city === "Ставрополь");
    if (state.sort === "cheap") items.sort((a, b) => a.price - b.price);
    if (state.sort === "rich") items.sort((a, b) => b.price - a.price);

    for (const item of items.slice(0, 8)) {
      const car = carById(item.carId);
      const card = div("card");
      card.append(
        photoNode({ car: true }),
        row(
          pill(car.klass, "amber"),
          el("div", "flex"),
          el("div", "t-sm", item.city)
        ),
        el("div", "t-lg", `${car.brand} ${car.model}, ${car.year}`),
        row(
          el("div", "t-xl", money(item.price)),
          el("div", "flex"),
          pill(`износ ${item.wear} %`, item.wear > 40 ? "red" : "green")
        ),
        el("div", "t-sm", `Продавец ${item.seller} · ${item.offers} предложений`)
      );
      const details = el("div", "col");
      details.hidden = state.open !== item.id;
      details.append(
        stats([
          [`${car.power} л.с.`, "мощность"],
          [`${car.accel} с`, "до 100"],
          [`${car.speed} км/ч`, "максимум"],
        ]),
        kv("Средняя цена по рынку", money(car.price)),
        kv("Рекомендация перекупа", money(carValue(item.carId, item.wear)), "green"),
        row(
          button("Купить", "primary", () => {
            buyCar(item.id);
            draw();
          }),
          button("Торг −8 %", "ghost", () => {
            if (Math.random() < 0.6) {
              item.price = Math.round(item.price * 0.92);
              toast("Продавец скинул 8 %", "green");
            } else {
              toast("Продавец отказался торговаться", "red");
            }
            draw();
          })
        )
      );
      card.append(
        button(state.open === item.id ? "Свернуть" : "Подробнее и торг", "ghost", () => {
          state.open = state.open === item.id ? null : item.id;
          draw();
        }),
        details
      );
      content.append(card);
    }
    if (!items.length) content.append(el("div", "empty", "Объявлений нет. Обнови рынок."));
  };

  draw();

  return {
    sub: "Машины от живых людей",
    nodes,
    footer: [
      button("Обновить рынок", "primary wide", () => {
        seedMarket();
        save();
        draw();
        toast("Рынок обновлён", "green");
      }),
      button("Домой", "ghost", back),
    ],
  };
};

SCREENS.market = () => {
  const state = { tab: "cases", drops: [] };
  const nodes = [];
  const content = el("div", "col");

  nodes.push(
    div(
      "card",
      el("div", "t-xl", "RGS Market"),
      el("div", "t", "Кейсы, контейнеры и запчасти со всей страны"),
      stats([
        [shortMoney(S.profile.money), "на счету"],
        [String(S.profile.cases), "открыто"],
        [state.drops.length ? shortMoney(state.drops[0].value) : "—", "последний дроп"],
      ])
    )
  );

  const tabs = el("div", "chip-row");
  const tab = (label, key) => {
    const node = el("div", `chip${state.tab === key ? " on" : ""}`, label);
    node.addEventListener("click", () => {
      state.tab = key;
      draw();
    });
    return node;
  };
  tabs.append(tab("Кейсы", "cases"), tab("Контейнеры", "containers"));
  nodes.push(tabs, content);

  const draw = () => {
    content.innerHTML = "";
    const list = CASES.filter((item) =>
      state.tab === "cases" ? item.price < 1000000 : item.price >= 1000000
    );
    for (const item of list) {
      const card = div("card");
      card.append(
        photoNode({ small: true, tone: CASES.indexOf(item) }),
        el("div", "t-lg", item.title),
        el("div", "t-sm", item.subtitle),
        el("div", "t-sm", item.loot.slice(0, 3).map((loot) => loot.title).join(" · "))
      );
      const buttons = row(button(money(item.price), "primary", () => run(item.id, 1)));
      for (const bulk of item.bulk) {
        buttons.append(button(`×${bulk.count}`, "ghost", () => run(item.id, bulk.count)));
      }
      card.append(buttons);
      content.append(card);
    }
    if (state.drops.length) {
      const last = div("card");
      last.append(el("div", "t-sm semi", "Последние дропы"));
      for (const drop of state.drops.slice(0, 5)) {
        last.append(kv(drop.title, money(drop.value), "green"));
      }
      content.append(last);
    }
  };

  const run = (caseId, count) => {
    const loot = openCase(caseId, count);
    if (loot.length) state.drops = [...loot, ...state.drops].slice(0, 8);
    draw();
  };

  draw();
  return { sub: "Контейнеры и кейсы", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.telega = () => {
  const state = { chat: null };
  const nodes = [];
  const content = el("div", "col");
  nodes.push(content);

  const seed = (id) => {
    if (S.threads[id]) return;
    const presets = {
      general: ["Кто продаёт кузов S13? Пишите в личку", "Есть контейнер из Китая, распил на двоих", "Завтра аукцион, лоты жирные"],
      region: ["Ставрополь, кто на АвтоТорге сидит? Скину прайс", "Калину за 223 заберу сегодня"],
      admin: ["Удачи и приятной игры!"],
    };
    S.threads[id] = (presets[id] || ["Привет. На связи."]).map((text) => ({ text, mine: false }));
  };

  const draw = () => {
    content.innerHTML = "";
    if (!state.chat) {
      for (const chat of CHATS) {
        const line = el("div", "list-row");
        const avatar = el("div", "icon", chat.title[0]);
        avatar.style.cssText = "width:42px;height:42px;border-radius:12px;background:#6f8fd626;color:#6f8fd6;font-size:16px";
        line.append(avatar, col(el("div", "t-lg", chat.title), el("div", "t-sm", chat.preview)));
        if (chat.unread) line.append(el("div", "badge", String(chat.unread)));
        line.addEventListener("click", () => {
          state.chat = chat.id;
          seed(chat.id);
          draw();
        });
        content.append(line);
      }
      return;
    }
    const chat = CHATS.find((item) => item.id === state.chat);
    content.append(
      row(
        button("‹  Назад", "ghost", () => {
          state.chat = null;
          draw();
        }),
        el("div", "t-lg", chat.title)
      )
    );
    const thread = el("div", "col");
    for (const message of S.threads[state.chat]) {
      thread.append(el("div", `bubble${message.mine ? " mine" : ""}`, message.text));
    }
    content.append(thread);

    const input = el("input", "field");
    input.placeholder = "Сообщение";
    const send = button("Отправить", "primary", () => {
      const text = input.value.trim();
      if (!text) return;
      S.threads[state.chat].push({ text, mine: true });
      touch();
      input.value = "";
      draw();
      setTimeout(() => {
        S.threads[state.chat].push({ text: pick(["Принял, гляну вечером", "Скинь фото и цену", "Не, за такие деньги не возьму", "Есть покупатель, держи в резерве"]), mine: false });
        touch();
        if (state.chat) draw();
      }, 1400);
    });
    content.append(input, send);
  };

  draw();
  return { sub: "Мессенджер перекупов", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.autosalon = () => {
  const state = { gold: false };
  const nodes = [];
  const tabs = el("div", "chip-row");
  const content = el("div", "col");
  const tab = (label, gold) => {
    const node = el("div", `chip${state.gold === gold ? " on" : ""}`, label);
    node.addEventListener("click", () => {
      state.gold = gold;
      draw();
    });
    return node;
  };
  tabs.append(tab("Каталог", false), tab("Gold Edition", true));
  nodes.push(tabs, content);

  const draw = () => {
    content.innerHTML = "";
    for (const car of CARS.filter((item) => Boolean(item.gold) === state.gold)) {
      const price = Math.round(car.price * (state.gold ? 1.35 : 1));
      content.append(
        div(
          "card",
          photoNode({ car: true }),
          row(
            pill(state.gold ? "GOLD" : car.klass, state.gold ? "amber" : "blue"),
            el("div", "flex"),
            el("div", "t-sm", String(car.year))
          ),
          el("div", "t-lg", `${car.brand} ${car.model}`),
          el("div", "t-sm", `${car.power} л.с. · ${car.accel} с · ${car.speed} км/ч`),
          button(`${money(price)} · купить`, "primary wide", () => {
            buyNewCar(car.id, state.gold);
            draw();
          })
        )
      );
    }
  };
  draw();
  return { sub: "Новые машины · Gold Edition", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.sto = () => {
  const nodes = [];
  if (!S.garage.length) {
    nodes.push(el("div", "empty", "Ремонтировать нечего: гараж пуст."));
  }
  for (const item of S.garage) {
    const car = carById(item.carId);
    nodes.push(
      div(
        "card",
        row(
          iconNode("sto"),
          col(el("div", "t-lg", `${car.brand} ${car.model}`), el("div", "t-sm", `износ ${item.wear} %`)),
          pill(car.klass, "amber")
        ),
        bar(item.wear, "red", 5),
        row(
          button(`Ремонт ${shortMoney(repairCost(item.uid))}`, "primary", () => {
            repairCar(item.uid);
            render();
          }),
          button("Тюнинг", "ghost", () => {
            tuneCar(item.uid);
            render();
          })
        )
      )
    );
  }
  return { sub: "Ремонт, диагностика, тюнинг", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.taxigo = () => {
  const nodes = [];
  const busy = { value: false };
  const orderPrice = () => {
    let base = 1800;
    if (S.garage.length) base += carById(S.garage[0].carId).power * 12;
    return base;
  };
  const status = el("div", "t-sm", "Свободен");
  const go = button("Выйти на линию", "primary wide");
  go.addEventListener("click", () => {
    if (busy.value) return;
    busy.value = true;
    go.disabled = true;
    status.textContent = "На линии…";
    setTimeout(() => {
      let price = orderPrice();
      if (!S.garage.length) price = Math.round(price * 0.55);
      earn(price);
      addXp(9);
      toast(`Заказ закрыт: +${money(price)}`, "green");
      busy.value = false;
      go.disabled = false;
      status.textContent = "Свободен";
      render();
    }, 8000);
  });

  nodes.push(
    div(
      "card",
      el("div", "t-xl", "ТаксоГО"),
      el("div", "t", "Город Ставрополь · спрос высокий · коэффициент 1,3"),
      stats([["4,9", "рейтинг"], [money(orderPrice()), "за заказ"], [S.garage.length ? "своя" : "парк", "машина"]])
    ),
    div(
      "card",
      el("div", "t-sm semi", "Заказ"),
      el("div", "t-lg", "Пятигорск → Ставрополь"),
      kv("Расстояние", "41 км"),
      kv("Оплата", money(orderPrice()), "green"),
      status,
      go
    )
  );
  return { sub: "Смена на линии", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.auction = () => {
  const lots = AUCTION.lots;
  const nodes = [div("card", el("div", "t-xl", "Аукцион Live"), el("div", "t", "Лоты обновляются каждые 2 часа"), stats([[String(lots.length), "лотов"], [String(S.profile.deals), "сделок"], [shortMoney(S.profile.money), "на счету"]]))];
  const list = el("div", "col");
  nodes.push(list);

  const draw = () => {
    list.innerHTML = "";
    for (const lot of lots) {
      const car = carById(lot.carId);
      const card = div("card");
      const timer = el("div", "t-sm amber semi", "—");
      timer.dataset.ends = lot.ends;
      card.append(
        row(iconNode("auction", "icon"), col(el("div", "t-lg", `${car.brand} ${car.model}`), el("div", "t-sm", `рынок: ${shortMoney(car.price)}`)), timer),
        row(el("div", "t-xl", money(lot.price)), el("div", "flex"), pill(`${lot.bids} ставок`, "red")),
        button("Ставка +5 %", "primary wide", () => {
          if (lot.closed) return;
          const bid = Math.round(lot.price * 1.05);
          if (!pay(bid)) return;
          lot.bids += 1;
          if (Math.random() < 0.72) {
            S.garage.push({ uid: `c${Date.now()}`, carId: lot.carId, wear: 8, boughtFor: bid, tuned: false, plate: plate() });
            addXp(40);
            lot.closed = true;
            toast(`Лот ваш: ${car.model}`, "green");
          } else {
            earn(bid);
            toast("Ставку перебили — деньги вернулись", "amber");
          }
          draw();
        })
      );
      if (lot.closed) card.style.opacity = "0.5";
      list.append(card);
    }
  };
  draw();
  return { sub: "Торги в реальном времени", nodes, footer: [button("Новые лоты", "ghost wide", () => { AUCTION.reset(); render(); })] };
};

const AUCTION = {
  lots: [],
  reset() {
    this.lots = Array.from({ length: 5 }, (_, index) => {
      const car = pick(CARS);
      return {
        id: index,
        carId: car.id,
        price: Math.round(car.price * rnd(0.35, 0.6)),
        bids: rndInt(2, 14),
        ends: Date.now() + rndInt(40, 400) * 1000,
        closed: false,
      };
    });
  },
};
AUCTION.reset();

SCREENS.realty = () => {
  const state = { tab: "market" };
  const nodes = [];
  const content = el("div", "col");
  const tabs = el("div", "chip-row");
  const tab = (label, key) => {
    const node = el("div", `chip${state.tab === key ? " on" : ""}`, label);
    node.addEventListener("click", () => {
      state.tab = key;
      draw();
    });
    return node;
  };
  tabs.append(tab("Рынок", "market"), tab(`У меня · ${S.realty.length}`, "mine"));
  nodes.push(tabs, content);

  const draw = () => {
    content.innerHTML = "";
    if (state.tab === "mine") {
      if (!S.realty.length) {
        content.append(el("div", "empty", "Пока ничего не куплено."));
        return;
      }
      for (const item of S.realty) {
        const flat = flatById(item.flatId);
        content.append(
          div(
            "card",
            el("div", "t-lg", flat.title),
            el("div", "t-sm", flat.address),
            kv("Аренда в день", money(item.rent), "green"),
            button(`Продать за ${shortMoney(Math.round(flat.price * 0.9))}`, "ghost", () => {
              sellFlat(item.uid);
              draw();
            })
          )
        );
      }
      return;
    }
    for (const flat of FLATS) {
      content.append(
        div(
          "card",
          photoNode({ small: true, tone: 2 }),
          pill("ниже рынка на 8 %", "green"),
          el("div", "t-lg", flat.title),
          el("div", "t-sm", flat.address),
          stats([[`${flat.area} м²`, "площадь"], [shortMoney(flat.per_m2), "за м²"], [flat.rooms, "дом"]]),
          kv("Аренда", `${money(flat.rent)} / день`, "green"),
          button(`Купить · ${shortMoney(flat.price)}`, "primary wide", () => {
            buyFlat(flat.id);
            draw();
          }),
          button(`В ипотеку · взнос ${shortMoney(Math.round(flat.price * 0.1))}`, "ghost wide", () => {
            buyFlat(flat.id, true);
            draw();
          })
        )
      );
    }
  };
  draw();
  return { sub: "Квартиры, ипотека, аренда", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.jobs = () => {
  const nodes = [
    div(
      "card",
      el("div", "t-xl", "Биржа смен"),
      el("div", "t", "792 компании · 433 с отзывами · смены на бизнесах игроков"),
      stats([[String(S.profile.shifts), "смен закрыто"], [shortMoney(S.profile.money), "на счету"], ["21 из 100", "страница"]])
    ),
  ];
  for (const job of JOBS) {
    const btn = button(`Выйти на смену · до ${shortMoney(job.pay)}`, "primary wide");
    btn.addEventListener("click", () => {
      btn.disabled = true;
      btn.textContent = "Смена идёт…";
      setTimeout(() => {
        earn(job.pay);
        S.profile.shifts += 1;
        addXp(job.xp);
        toast(`Смена закрыта: +${money(job.pay)}`, "green");
        render();
      }, job.shift * 1000);
    });
    nodes.push(
      div(
        "card",
        row(iconNode("jobs"), col(el("div", "t-lg", job.title), el("div", "t-sm", job.company)), el("div", "t-lg green", `до ${shortMoney(job.pay)}`)),
        row(pill(`смена ${job.shift} сек`, "blue"), pill(`+${job.xp} XP`, "amber")),
        btn
      )
    );
  }
  return { sub: "Смены на бизнесах игроков", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.sluzhba = () => {
  const agency = AGENCIES.find((item) => item.id === S.profile.agency) || AGENCIES[0];
  const nodes = [
    div(
      "card",
      el("div", "t-sm semi amber", agency.title),
      el("div", "t-xl", agency.ranks[S.profile.rank]),
      el("div", "t-sm", `Уровень ${S.profile.rank + 1} из ${agency.ranks.length}`),
      stats([[shortMoney(payroll()), "оклад"], [`${S.profile.shifts} дн.`, "выслуга"], [String(S.profile.rank + 1), "звание"]]),
      button(`Повысить звание · ${shortMoney(payroll() * 3)}`, "primary wide", () => {
        promote();
        render();
      })
    ),
    div(
      "card",
      el("div", "t-sm semi", "Совместная операция"),
      el("div", "t-lg", "Учения «Безопасный город»"),
      el("div", "t-sm", "Армия, МВД и МЧС отрабатывают действия при угрозе городу."),
      kv("Армия", "40 / 40", "green"),
      kv("МВД", "40 / 40", "blue"),
      kv("МЧС", "20 / 20", "amber"),
      el("div", "t-sm", "До конца операции 9:27 · ваше ведомство не участвует")
    ),
    el("div", "t-sm semi", "Биржа ведомств"),
  ];
  for (const item of AGENCIES) {
    nodes.push(
      div(
        "card",
        row(el("div", "t-lg", item.title), el("div", "flex"), S.profile.agency === item.id ? pill("вы здесь", "green") : null),
        el("div", "t-sm", item.note),
        el("div", "t-sm", item.ranks.join(" · ")),
        kv("Оклад", `${shortMoney(item.pay[0])} → ${shortMoney(item.pay[item.pay.length - 1])}`, "amber"),
        S.profile.agency === item.id
          ? null
          : button("Перевестись", "ghost wide", () => {
              transferTo(item.id);
              render();
            })
      )
    );
  }
  return { sub: "Биржа официального трудоустройства", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.business = () => {
  const income = S.profile.businesses.reduce((sum, biz) => sum + biz.income, 0);
  const nodes = [
    div(
      "card",
      el("div", "t-xl", "Моё дело"),
      el("div", "t", `Суммарный доход: ${money(income)} в день`),
      stats([[String(S.profile.businesses.length), "бизнесов"], [shortMoney(income), "в день"], [shortMoney(S.profile.money), "на счету"]])
    ),
  ];
  for (const offer of BUSINESSES) {
    const owned = S.profile.businesses.some((biz) => biz.id === offer.id);
    const btn = button(owned ? "Уже ваше" : "Купить", owned ? "ghost wide" : "primary wide");
    btn.disabled = owned;
    btn.addEventListener("click", () => {
      buyBusiness(offer);
      render();
    });
    nodes.push(
      div(
        "card",
        el("div", "t-lg", offer.title),
        el("div", "t-sm", offer.note),
        kv("Доход", `+${money(offer.income)} / день`, "green"),
        kv("Цена", money(offer.price)),
        btn
      )
    );
  }
  return { sub: "Своё дело и пассивный доход", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.azart = (options = {}) => {
  const state = { mode: options.mode || "slots", bet: 1000 };
  const nodes = [];
  const content = el("div", "col");

  nodes.push(
    div("card", el("div", "t-xl", "Азарт"), el("div", "t", "Ставка списывается мгновенно, выигрыш — сразу в кассу"), stats([[shortMoney(S.profile.money), "на счету"], ["777", "автомат"], ["30", "игроков онлайн"]]))
  );

  const tabs = el("div", "chip-row");
  for (const [label, key] of [["777", "slots"], ["Колесо", "wheel"], ["Upgrader", "upgrade"]]) {
    const node = el("div", `chip${state.mode === key ? " on" : ""}`, label);
    node.addEventListener("click", () => {
      state.mode = key;
      draw();
    });
    tabs.append(node);
  }
  nodes.push(tabs, content);

  const bets = el("div", "chip-row");
  for (const value of [1000, 10000, 100000]) {
    const node = el("div", `chip${state.bet === value ? " on" : ""}`, shortMoney(value));
    node.addEventListener("click", () => {
      state.bet = value;
      draw();
    });
    bets.append(node);
  }

  const draw = () => {
    content.innerHTML = "";
    content.append(bets);
    if (state.mode === "slots") {
      const reels = row();
      for (const symbol of ["7", "BAR", "A"]) {
        const slot = el("div", "slot", symbol);
        reels.append(slot);
      }
      content.append(
        div(
          "card",
          reels,
          button(`Крутить за ${shortMoney(state.bet)}`, "primary wide", () => {
            const result = spinSlots(state.bet);
            [...reels.children].forEach((node, index) => {
              node.textContent = result.cells[index];
            });
          })
        )
      );
    } else if (state.mode === "wheel") {
      const segments = el("div", "stat-grid");
      segments.style.gridTemplateColumns = "repeat(4, 1fr)";
      for (const segment of WHEEL) {
        const cell = el("div", "", segment.title);
        cell.style.fontSize = "11px";
        cell.style.textAlign = "center";
        segments.append(cell);
      }
      content.append(
        div(
          "card",
          segments,
          button(`Крутить за ${shortMoney(state.bet)}`, "primary wide", () => {
            spinWheel(state.bet);
          })
        )
      );
    } else {
      content.append(
        div(
          "card",
          el("div", "t-lg", "Шанс удвоения: 42 %"),
          bar(42, "amber", 6),
          el("div", "t-sm", "Не повезло — ставка сгорает."),
          button(`Апгрейд на ${shortMoney(state.bet)}`, "primary wide", () => {
            upgradeBet(state.bet);
          })
        )
      );
    }
  };
  draw();
  return { sub: "777 · колесо · апгрейдер", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.street = (options = {}) => {
  const state = { mode: options.mode || "blackmarket", bet: 5000 };
  const nodes = [];
  const content = el("div", "col");
  const tabs = el("div", "chip-row");
  for (const [label, key] of [["Рынок", "blackmarket"], ["Клуб", "fight"], ["Темки", "temki"]]) {
    const node = el("div", `chip${state.mode === key ? " on" : ""}`, label);
    node.addEventListener("click", () => {
      state.mode = key;
      draw();
    });
    tabs.append(node);
  }
  nodes.push(tabs, content);

  const draw = () => {
    content.innerHTML = "";
    if (state.mode === "blackmarket") {
      content.append(el("div", "note", "Гарантий нет. Чем дешевле лот, тем выше шанс, что машину перехватит МВД."));
      BLACK.forEach((lot, index) => {
        content.append(
          div(
            "card",
            row(pill(`риск ${lot.risk} %`, "red"), el("div", "flex"), el("div", "t-sm green", `выхлоп ${shortMoney(lot.value)}`)),
            el("div", "t-lg", lot.title),
            kv("Отдаёшь", money(lot.price), "amber"),
            button("Взять", "danger wide", () => {
              buyBlack(index);
              draw();
            })
          )
        );
      });
      return;
    }
    if (state.mode === "fight") {
      const bets2 = el("div", "chip-row");
      for (const value of [5000, 20000, 100000]) {
        const node = el("div", `chip${state.bet === value ? " on" : ""}`, shortMoney(value));
        node.addEventListener("click", () => {
          state.bet = value;
          draw();
        });
        bets2.append(node);
      }
      content.append(
        div(
          "card",
          el("div", "t-xl", "Бойцовский клуб"),
          el("div", "t", "Ставка на себя. Выигрыш ×1,9, проигрыш — ставка уходит клубу."),
          bets2,
          button("Выйти на ринг", "danger wide", () => {
            fight(state.bet);
          })
        )
      );
      return;
    }
    for (const theme of [
      { title: "Перегон из Казахстана", reward: "дешёвые машины без пробега", price: 120000 },
      { title: "Свои люди на таможне", reward: "−20 % к растаможке", price: 250000 },
      { title: "Крыша в МВД", reward: "риск чёрного рынка −20 %", price: 400000 },
    ]) {
      content.append(
        div(
          "card",
          el("div", "t-lg", theme.title),
          el("div", "t-sm", theme.reward),
          button(`Договориться · ${shortMoney(theme.price)}`, "ghost wide", () => {
            if (!pay(theme.price)) return;
            addXp(45);
            toast(`Тема закрыта: ${theme.title}`, "amber");
            draw();
          })
        )
      );
    }
  };
  draw();
  return { sub: "Чёрный рынок · клуб · темки", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.services = (options = {}) => {
  const state = { mode: options.mode || "fund" };
  const nodes = [];
  const content = el("div", "col");
  const tabs = el("div", "chip-row");
  tabs.style.flexWrap = "wrap";
  for (const [label, key] of [["Фонд", "fund"], ["Статистика", "statistics"], ["Документы", "documents"], ["Нотариус", "notary"], ["Калькулятор", "calculator"], ["Оракул", "oracle"], ["Сейф", "safe"]]) {
    const node = el("div", `chip${state.mode === key ? " on" : ""}`, label);
    node.style.flex = "1 0 30%";
    node.addEventListener("click", () => {
      state.mode = key;
      draw();
    });
    tabs.append(node);
  }
  nodes.push(tabs, content);

  const draw = () => {
    content.innerHTML = "";
    if (state.mode === "fund") {
      for (const stock of STOCKS) {
        content.append(
          div(
            "card",
            row(el("div", "t-lg", stock.title), el("div", "flex"), el("div", `t-sm ${stock.delta >= 0 ? "green" : "red"}`, `${stock.delta > 0 ? "+" : ""}${stock.delta} %`)),
            kv(`Цена за ${stock.unit}`, money(stock.price)),
            kv("На руках", `${S.portfolio[stock.id] || 0} ${stock.unit}`),
            row(
              button("Купить 10", "primary", () => {
                tradeStock(stock.id, 10, true);
                draw();
              }),
              button("Продать 10", "ghost", () => {
                tradeStock(stock.id, 10, false);
                draw();
              })
            )
          )
        );
      }
      return;
    }
    if (state.mode === "statistics") {
      content.append(
        div(
          "card",
          el("div", "t-sm semi", "Капитал"),
          el("div", "t-money", money(netWorth())),
          kv("На счету", money(S.profile.money), "green"),
          kv("Копилка", money(S.profile.piggy)),
          kv("Наличные", money(S.profile.cash)),
          kv("Долг", money(S.profile.credit), "red"),
          kv("Сделок", String(S.profile.deals)),
          kv("Кейсов открыто", String(S.profile.cases))
        )
      );
      return;
    }
    if (state.mode === "documents") {
      content.append(
        div(
          "card",
          pill("RUS", "blue"),
          el("div", "t-sm semi", "ВОДИТЕЛЬСКОЕ УДОСТОВЕРЕНИЕ"),
          el("div", "t-lg", S.profile.nickname),
          kv("Категории", "B, B1, M"),
          kv("ГИБДД", "Ставропольский край"),
          kv("Действует до", "30.12.2036")
        ),
        div(
          "card",
          el("div", "t-lg", `ID ${S.profile.id}`),
          kv("Прописка", "Ставрополь, ул. Гагарина"),
          kv("ЭП", "действует до 30.12.2027", "green")
        )
      );
      if (S.garage.length) {
        const card = div("card", el("div", "t-sm semi", "Автомобили"));
        for (const item of S.garage) {
          const car = carById(item.carId);
          card.append(kv(`${car.brand} ${car.model}`, item.plate));
        }
        content.append(card);
      }
      return;
    }
    if (state.mode === "notary") {
      content.append(
        div(
          "card",
          el("div", "t-xl", "Нотариус"),
          el("div", "t", "Заверяет сделку: продавец не кинет, машина без залога."),
          kv("Услуга", money(5000), "amber"),
          button("Заверить сделку", "primary wide", () => {
            if (!pay(5000)) return;
            addXp(15);
            toast("Сделка заверена", "green");
            draw();
          })
        )
      );
      return;
    }
    if (state.mode === "calculator") {
      let garageValue = 0;
      for (const item of S.garage) garageValue += carValue(item.carId, item.wear);
      let realtyValue = 0;
      for (const item of S.realty) realtyValue += flatById(item.flatId).price;
      content.append(
        div(
          "card",
          el("div", "t-xl", "Калькулятор перекупа"),
          kv("Гараж", money(garageValue)),
          kv("Недвижимость", money(realtyValue)),
          kv("Долг", money(S.profile.credit), "red"),
          kv("Капитал", money(netWorth()), "green"),
          el("div", "t-sm", "Прибыль считается по рынку: износ и тюнинг меняют цену машины.")
        )
      );
      return;
    }
    if (state.mode === "safe") {
      content.append(
        div(
          "card",
          el("div", "t-xl", "Сейф"),
          el("div", "t", "Деньги вне счёта: их не видно в банке и не спишут по кредиту."),
          kv("В сейфе", money(S.profile.piggy), "green"),
          row(
            button("Положить 100 тыс", "primary", () => {
              if (!pay(100000)) return;
              S.profile.piggy += 100000;
              save();
              toast("В сейф: 100 000 ₽", "green");
              draw();
            }),
            button("Забрать всё", "ghost", () => {
              if (!S.profile.piggy) return;
              S.profile.money += S.profile.piggy;
              S.profile.piggy = 0;
              touch();
              toast("Сейф открыт", "amber");
              draw();
            })
          )
        )
      );
      return;
    }
    const predictions = [
      "Золото просядет ещё на пару процентов — не покупай на всё.",
      "На АвтоТорге появится Aurus ниже рынка. Смотри утром.",
      "Кейс «Сакура» сегодня злой. Лучше подожди.",
      "Твой следующий аукцион выиграет тот, кто поставит последним.",
    ];
    const text = el("div", "t", pick(predictions));
    content.append(
      div(
        "card",
        el("div", "t-xl", "Оракул"),
        text,
        button("Спросить ещё · 2 000 ₽", "ghost wide", () => {
          if (!pay(2000)) return;
          draw();
        })
      )
    );
  };
  draw();
  return { sub: "Фонд · документы · статистика", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.autoclubs = () => {
  const nodes = [];
  for (const club of CLUBS) {
    const joined = S.joined.includes(club.title);
    const btn = button(joined ? "Вы в клубе" : `Вступить · ${shortMoney(club.price)}`, joined ? "ghost wide" : "primary wide");
    btn.disabled = joined;
    btn.addEventListener("click", () => {
      if (!pay(club.price)) return;
      S.joined.push(club.title);
      addXp(18);
      toast(`Вы в клубе «${club.title}»`, "green");
      render();
    });
    nodes.push(
      div(
        "card",
        el("div", "t-lg", club.title),
        el("div", "t-sm", `${club.city} · ${club.members} участников`),
        btn
      )
    );
  }
  return { sub: "Клубы и встречи", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.vip = () => {
  const nodes = [
    div(
      "card",
      el("div", "t-sm semi", "Статус"),
      el("div", "t-xl", S.profile.vip ? "Активен" : "Не активен"),
      el("div", "t-sm", `Слотов в гараже: ${S.profile.carSlots}`)
    ),
  ];
  for (const tier of [
    { id: "vip", title: "VIP", price: 29000, perks: ["+1 слот в гараже", "+10 % к опыту", "Значок в чате"] },
    { id: "gold", title: "VIP GOLD", price: 99000, perks: ["+2 слота", "+25 % к опыту", "Доступ к Gold Edition"] },
  ]) {
    const card = div("card", el("div", "t-lg", tier.title), el("div", "t-sm", `${money(tier.price)} / 30 дней`));
    for (const perk of tier.perks) card.append(el("div", "t-sm", `· ${perk}`));
    card.append(
      button("Активировать", "primary wide", () => {
        if (!pay(tier.price)) return;
        S.profile.vip = true;
        S.profile.carSlots += tier.id === "gold" ? 2 : 1;
        addXp(50);
        toast("VIP активирован на 30 дней", "amber");
        render();
      })
    );
    nodes.push(card);
  }
  return { sub: "Подписка на 30 игровых дней", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.settings = () => {
  const nodes = [];
  const nameField = el("input", "field");
  nameField.value = S.profile.nickname;
  nodes.push(
    div(
      "card",
      row(
        el("div", "icon", S.profile.nickname[0] || "П"),
        col(el("div", "t-lg", S.profile.nickname), el("div", "t-sm", `ID ${S.profile.id}`)),
        pill(`ур. ${S.profile.level}`, "amber")
      ),
      bar(pct(S.profile.xp, xpNeed()), "amber", 5),
      nameField,
      button("Сохранить имя", "ghost wide", () => {
        const value = nameField.value.trim();
        if (!value) return;
        S.profile.nickname = value.slice(0, 22);
        touch();
        toast("Имя сохранено", "green");
        render();
      })
    )
  );

  const codeField = el("input", "field");
  codeField.placeholder = "Код доступа";
  codeField.type = "password";
  nodes.push(
    div(
      "card",
      el("div", "t-sm semi", "Связь"),
      row(pill(NET.online ? "на связи" : "офлайн", NET.online ? "green" : "red"), el("div", "t-sm", "Сделки, чаты и таблица игроков")),
      div("divider"),
      el("div", "t-sm semi", "Код доступа"),
      el("div", "t-sm", "Код выдаёт администрация. Без кода доступны обычные функции."),
      codeField,
      button("Войти по коду", "primary wide", async () => {
        const ok = await applyCode(codeField.value.trim());
        if (ok) render();
      })
    )
  );

  nodes.push(
    div(
      "card",
      el("div", "t-sm red semi", "Опасная зона"),
      el("div", "t-sm", "Сброс обнуляет деньги, гараж и недвижимость."),
      button("Сбросить прогресс", "danger wide", () => {
        S = newState();
        AUCTION.reset();
        seedMarket();
        save();
        toast("Прогресс сброшен", "red");
        render();
      })
    )
  );

  return { sub: "Профиль · связь · доступ", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.search = () => {
  const nodes = [];
  const field = el("input", "field");
  field.placeholder = "Название приложения";
  const results = el("div", "col");
  nodes.push(field, results);

  const draw = () => {
    results.innerHTML = "";
    const needle = field.value.trim().toLowerCase();
    const ids = [...Object.keys(APPS), ...Object.values(FOLDERS).flat()];
    let shown = 0;
    for (const id of ids) {
      const title = APPS[id]?.title || id;
      if (needle && !title.toLowerCase().includes(needle)) continue;
      const line = el("div", "list-row");
      const icon = iconNode(id);
      icon.style.width = "34px";
      icon.style.height = "34px";
      icon.style.fontSize = "15px";
      line.append(icon, el("div", "t-lg", title), el("div", "flex"), el("div", "t-sm", "›"));
      line.addEventListener("click", () => open(id));
      results.append(line);
      shown += 1;
    }
    if (!shown) results.append(el("div", "empty", "Ничего не нашлось"));
  };
  field.addEventListener("input", draw);
  draw();
  return { sub: "Приложения и разделы", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.admin = () => {
  const nodes = [];
  if (!S.profile.isAdmin) {
    const field = el("input", "field");
    field.placeholder = "Код доступа";
    field.type = "password";
    nodes.push(
      div(
        "card",
        el("div", "t-lg", "Доступ только по коду"),
        el("div", "t-sm", "Доступ есть только у администрации проекта."),
        field,
        button("Войти", "primary wide", async () => {
          if (await applyCode(field.value.trim())) render();
        })
      )
    );
    return { sub: "Служебный раздел", nodes, footer: [button("Домой", "ghost wide", back)] };
  }

  nodes.push(
    div(
      "card",
      el("div", "t-xl", S.profile.isOwner ? "Владелец" : "Админ"),
      el("div", "t-sm", `ID ${S.profile.id} · ${NET.online ? "сервер на связи" : "офлайн"}`),
      button("Загрузить игроков", "ghost wide", async () => {
        await loadUsers();
        render();
      })
    )
  );

  if (S.profile.isOwner) {
    const idField = el("input", "field");
    idField.placeholder = "ID игрока";
    idField.inputMode = "numeric";
    const grantField = el("input", "field");
    grantField.placeholder = "Код для игрока";
    nodes.push(
      div(
        "card",
        el("div", "t-lg", "Выдать админку"),
        el("div", "t-sm", "Игрок вводит этот код в настройках и получает админ-режим."),
        idField,
        grantField,
        button("Выдать", "primary wide", async () => {
          const id = Number(idField.value.trim());
          const code = grantField.value.trim();
          if (!id || code.length < 3) {
            toast("Нужны ID и код", "red");
            return;
          }
          const result = await adminAction({ action: "grant", id, code });
          toast(result.ok ? "Админка выдана" : result.error || "Не вышло", result.ok ? "amber" : "red");
          if (result.ok) await loadUsers();
          grantField.value = "";
        })
      )
    );
  }

  const list = el("div", "card");
  list.append(el("div", "t-sm semi", "Игроки"));
  nodes.push(list);

  const drawUsers = () => {
    list.innerHTML = "";
    list.append(el("div", "t-sm semi", "Игроки"));
    if (!NET.users.length) {
      list.append(el("div", "t-sm", "Пока никого нет."));
      return;
    }
    for (const user of NET.users) {
      const line = row(
        col(el("div", "t", `${user.nickname || "игрок"} · ID ${user.id}`), el("div", "t-sm", `${shortMoney(user.money)} · ${user.role}${user.banned ? " · бан" : ""}`)),
        button("+", "ghost", async () => {
          await adminAction({ action: "money", id: user.id, amount: 100000 });
          await loadUsers();
          drawUsers();
        }),
        button(user.banned ? "разбан" : "бан", "danger", async () => {
          await adminAction({ action: "ban", id: user.id, banned: !user.banned });
          await loadUsers();
          drawUsers();
        })
      );
      list.append(line);
    }
  };

  drawUsers();
  if (!NET.users.length) {
    loadUsers().then(drawUsers);
  }

  return { sub: "Служебный раздел", nodes, footer: [button("Домой", "ghost wide", back)] };
};

SCREENS.folder = () => notReady();


/* ---- папки и псевдонимы разделов ---- */
SCREENS.__folder = () => notReady();

SCREENS.slots = () => SCREENS.azart({ mode: "slots" });
SCREENS.wheel = () => SCREENS.azart({ mode: "wheel" });
SCREENS.upgrader = () => SCREENS.azart({ mode: "upgrade" });
SCREENS.fight = () => SCREENS.street({ mode: "fight" });
SCREENS.blackmarket = () => SCREENS.street({ mode: "blackmarket" });
SCREENS.temki = () => SCREENS.street({ mode: "temki" });
SCREENS.fund = () => SCREENS.services({ mode: "fund" });
SCREENS.documents = () => SCREENS.services({ mode: "documents" });
SCREENS.notary = () => SCREENS.services({ mode: "notary" });
SCREENS.statistics = () => SCREENS.services({ mode: "statistics" });
SCREENS.oracle = () => SCREENS.services({ mode: "oracle" });
SCREENS.calculator = () => SCREENS.services({ mode: "calculator" });
SCREENS.safe = () => SCREENS.services({ mode: "safe" });
SCREENS.mandarin = () => SCREENS.market();
for (const alias of ["moe_delo", "commerce", "diler", "taxopark", "avtobaza", "prigon"]) {
  SCREENS[alias] = () => SCREENS.business();
}

function folderScreen(id) {
  const nodes = [el("div", "note", "Внутри папки — приложения этого раздела.")];
  const grid = el("div", "grid-apps");
  for (const childId of FOLDERS[id]) {
    const cell = el("div", "app-cell");
    cell.append(iconNode(childId), el("span", "", APPS[childId]?.title || childId));
    cell.addEventListener("click", () => open(childId));
    grid.append(cell);
  }
  nodes.push(grid);
  return nodes;
}

/* ============================================================= сервер */

const NET = { online: false, token: localStorage.getItem("perekup.token") || "", users: [] };

async function api(path, options = {}) {
  const headers = { "Content-Type": "application/json" };
  if (NET.token) headers.Authorization = `Bearer ${NET.token}`;
  let response;
  try {
    response = await fetch(path, { ...options, headers });
  } catch {
    NET.online = false;
    return { ok: false, offline: true, error: "нет связи" };
  }
  const data = await response.json().catch(() => null);
  if (data === null) {
    /* Ответ не JSON — значит запрос ушёл не на сервер (статичный хостинг без API). */
    NET.online = false;
    return { ok: false, offline: true, error: "нет связи" };
  }
  if (response.status === 401) {
    NET.token = "";
    localStorage.removeItem("perekup.token");
  }
  return data;
}

async function authServer() {
  const data = await api("/api/auth", {
    method: "POST",
    body: JSON.stringify({ id: S.profile.id, nickname: S.profile.nickname, code: "" }),
  });
  if (data.ok) {
    NET.online = true;
    if (data.token) {
      NET.token = data.token;
      localStorage.setItem("perekup.token", data.token);
    }
    if (data.blob && data.blob.profile) {
      const serverMoney = Number(data.blob.profile.money || 0);
      if (serverMoney > S.profile.money) {
        S = mergeDeep(S, data.blob);
        toast("Прогресс синхронизирован", "green");
        render();
      }
    }
  } else {
    NET.online = false;
  }
}

let pushTimer = null;
function schedulePush() {
  clearTimeout(pushTimer);
  pushTimer = setTimeout(async () => {
    if (!NET.online) return;
    await api("/api/state", {
      method: "POST",
      body: JSON.stringify({ id: S.profile.id, blob: JSON.parse(JSON.stringify(S)) }),
    });
  }, 3000);
}

async function applyCode(code) {
  if (!code) {
    toast("Нужен код доступа", "red");
    return false;
  }
  const data = await api("/api/admin/login", { method: "POST", body: JSON.stringify({ code }) });
  if (!data.ok) {
    toast(data.error || "Код не подходит", "red");
    return false;
  }
  NET.token = data.token;
  localStorage.setItem("perekup.token", data.token);
  NET.online = true;
  S.profile.isAdmin = true;
  S.profile.isOwner = data.role === "owner";
  save();
  toast(data.role === "owner" ? "Открыт полный доступ" : "Админ-доступ открыт", "amber");
  return true;
}

async function loadUsers() {
  const data = await api("/api/admin/users");
  NET.users = data.ok ? data.users || [] : [];
  return NET.users;
}

async function adminAction(payload) {
  const data = await api("/api/admin/action", { method: "POST", body: JSON.stringify(payload) });
  return data;
}

/* ================================================================ часы */

function tickClock() {
  S.minutes += 3;
  while (S.minutes >= 24 * 60) {
    S.minutes -= 24 * 60;
    S.day += 1;
    onNewDay();
  }
  els.clock.textContent = clock(S.minutes);
  const moneyNode = document.getElementById("home-money");
  if (moneyNode) moneyNode.textContent = money(S.profile.money);
  for (const node of document.querySelectorAll("[data-ends]")) {
    const left = Math.max(0, Number(node.dataset.ends) - Date.now());
    const totalSeconds = Math.floor(left / 1000);
    node.textContent = left <= 0 ? "закрыт" : `${Math.floor(totalSeconds / 60)}:${String(totalSeconds % 60).padStart(2, "0")}`;
  }
}

function onNewDay() {
  const rent = S.realty.reduce((sum, item) => sum + item.rent, 0);
  if (rent) {
    S.profile.money += rent;
    toast(`Аренда: +${money(rent)}`, "green");
  }
  const business = S.profile.businesses.reduce((sum, biz) => sum + biz.income, 0);
  if (business) {
    S.profile.money += business;
    toast(`Бизнес: +${money(business)}`, "green");
  }
  if (S.day % 30 === 0) {
    const salary = payroll();
    S.profile.money += salary;
    toast(`Оклад за 30 дней: +${money(salary)}`, "amber");
  }
  for (const stock of STOCKS) {
    const jitter = rnd(-0.04, 0.05);
    stock.price = Math.max(1, Math.round(stock.price * (1 + jitter)));
    stock.delta = Number((jitter * 100).toFixed(1));
  }
  save();
  if (stack.length === 0) render();
}

/* ================================================================ запуск */

function boot() {
  const hadSave = load();
  if (!hadSave) {
    seedMarket();
    save();
  }
  AUCTION.reset();
  els.clock.textContent = clock(S.minutes);
  render();
  setInterval(tickClock, 1000);
  authServer();
}

boot();
