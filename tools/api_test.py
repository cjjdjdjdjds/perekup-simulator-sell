"""Сквозной тест API Перекуп-сервера.

Запуск:  python3 tools/api_test.py http://127.0.0.1:5000
Проверяет: регистрацию с выдачей ID, баланс 0, синхронизацию прогресса, закрытость чужого сейва,
вход владельца, выдачу админки по ID, деньги, бан, сброс и журнал.
"""

import json, sys, urllib.request

BASE = sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:5055"
fails = []

def call(path, data=None, token=None, method=None):
    req = urllib.request.Request(BASE + path, method=method or ("POST" if data is not None else "GET"))
    req.add_header("Content-Type", "application/json")
    if token:
        req.add_header("Authorization", f"Bearer {token}")
    body = json.dumps(data).encode() if data is not None else None
    try:
        with urllib.request.urlopen(req, body, timeout=15) as r:
            return r.status, json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read().decode() or "{}")

def check(name, cond, extra=""):
    print(("  ok   " if cond else "  FAIL ") + name + (f"  {extra}" if extra else ""))
    if not cond: fails.append(name)

# 1. здоровье и турso
st, health = call("/api/health")
check("health 200", st == 200, str(health.get("storage")))
storage = str(health.get("storage") or "")
if len(sys.argv) > 2:
    check("база как ожидали (" + sys.argv[2] + ")", storage.startswith(sys.argv[2]), storage)
else:
    check("база определена", storage != "", storage)
check("игроков пока 0", health.get("players") == 0, str(health.get("players")))

# 2. первый запуск: сервер сам выдаёт ID
st, a = call("/api/auth", {})
player_id = a.get("id")
check("регистрация без ID", st == 200 and a.get("ok") and a.get("isNew") is True)
check("ID девятизначный", isinstance(player_id, int) and 100_000_000 <= player_id <= 999_999_999, str(player_id))
check("баланс нового = 0", a.get("money") == 0, str(a.get("money")))
check("сейва ещё нет", a.get("blob") is None)
token = a["token"]

# 3. второй запуск с тем же ID
st, again = call("/api/auth", {"id": player_id})
check("повторный вход по ID", again.get("id") == player_id and again.get("isNew") is False)

# 4. сохранение прогресса
st, saved = call("/api/state", {"id": player_id, "blob": {"profile": {"money": 5000, "level": 3}, "day": 640}}, token=token)
check("прогресс сохранён", st == 200 and saved.get("ok"), str(saved))
st, pulled = call(f"/api/state/{player_id}", token=token)
check("деньги из базы", pulled.get("blob", {}).get("profile", {}).get("money") == 5000)
check("уровень из базы", pulled["player"]["level"] == 3, str(pulled["player"]))

# 5. чужой токен не пускает
st, _ = call(f"/api/state/{player_id}", token="bad-token")
check("чужой прогресс закрыт", st == 401, str(st))
st2, _ = call(f"/api/state/{player_id}", token=token)
check("свой прогресс открыт", st2 == 200, str(st2))

# 6. админка
st, _ = call("/api/admin/users")
check("без токена 401", st == 401, str(st))
st, owner = call("/api/admin/login", {"code": "5750"})
ot = owner.get("token")
check("вход владельца", st == 200 and owner.get("role") == "owner")
st, wrong = call("/api/admin/login", {"code": "0000"})
check("неверный код 401", st == 401)

st, users = call("/api/admin/users", token=ot)
me = [u for u in users["users"] if u["id"] == player_id]
check("игрок в списке", len(me) == 1 and me[0]["money"] == 5000, str(me[:1]))

# 7. выдача админки по ID
st, granted = call("/api/admin/action", {"action": "grant", "id": player_id, "code": "7711"}, token=ot)
check("выдана админка по ID", st == 200 and granted.get("ok"))
st, admin_in = call("/api/admin/login", {"code": "7711"})
at = admin_in.get("token")
check("вход по выданному коду", st == 200 and admin_in.get("role") == "admin")
st, _ = call("/api/admin/action", {"action": "grant", "id": 123, "code": "9999"}, token=at)
check("админ не выдаёт админку (403)", st == 403, str(st))

# 8. деньги, бан, сброс
st, money = call("/api/admin/action", {"action": "money", "id": player_id, "amount": 100000}, token=ot)
check("начисление денег", st == 200 and money.get("money") == 105000, str(money))
st, pulled = call(f"/api/state/{player_id}", token=ot)
check("деньги доехали в сейв", pulled["blob"]["profile"]["money"] == 105000, str(pulled["blob"]["profile"]["money"]))
st, _ = call("/api/admin/action", {"action": "ban", "id": player_id, "banned": True}, token=ot)
st, users = call("/api/admin/users", token=ot)
check("бан отмечен", [u for u in users["users"] if u["id"] == player_id][0]["banned"] is True)
st, _ = call("/api/admin/action", {"action": "reset", "id": player_id}, token=ot)
st, pulled = call(f"/api/state/{player_id}", token=ot)
check("сброс прогресса", pulled.get("blob") is None and pulled["player"]["money"] == 0, str(pulled.get("blob")))

# 9. журнал
st, logs = call("/api/admin/logs", token=ot)
actions = [l["action"] for l in logs["logs"]]
check("журнал пишется", "reset" in actions and "money" in actions and "grant-admin" in actions, str(actions[:6]))

print("\nпровалов:", len(fails), fails)
sys.exit(1 if fails else 0)
