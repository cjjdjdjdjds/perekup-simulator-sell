"""Перекуп Симулятор — сервер на Flask.

Что делает:
  • регистрирует игрока и выдаёт ему постоянный ID (по нему владелец выдаёт админку);
  • хранит прогресс в Turso (или в локальном SQLite, если переменные окружения не заданы);
  • отдаёт админ-панель и API для неё;
  • новых игроков создаёт с балансом 0.

Переменные окружения:
  URL / TURSO_URL      адрес базы Turso
  TOKEN / TURSO_TOKEN  токен базы
  OWNER_CODE           код владельца админки (по умолчанию 5750)
  PORT                 порт, по умолчанию 5000
"""

from __future__ import annotations

import hashlib
import json
import os
import random
import secrets
import time
from pathlib import Path

from flask import Flask, jsonify, request, send_from_directory

from database import get_database, turso_credentials

BASE_DIR = Path(__file__).resolve().parent
PUBLIC_DIR = BASE_DIR / "public"

OWNER_CODE = os.environ.get("OWNER_CODE", "5750").strip() or "5750"
SESSION_TTL = 60 * 60 * 24 * 30

app = Flask(__name__, static_folder=None)
SESSIONS: dict[str, dict] = {}


# ------------------------------------------------------------------ утилиты

def now_ms() -> int:
    return int(time.time() * 1000)


def hash_code(code: str) -> str:
    return hashlib.sha256(code.encode("utf-8")).hexdigest()


def code_matches(code: str, stored: str | None) -> bool:
    if not code or not stored:
        return False
    return secrets.compare_digest(hash_code(code), stored)


def issue_token(user_id: int, role: str) -> str:
    token = secrets.token_hex(24)
    SESSIONS[token] = {"userId": user_id, "role": role, "at": now_ms()}
    return token


def session_role() -> str | None:
    token = (request.headers.get("Authorization") or "").removeprefix("Bearer ").strip()
    session = SESSIONS.get(token)
    if not session:
        return None
    if now_ms() - session["at"] > SESSION_TTL * 1000:
        SESSIONS.pop(token, None)
        return None
    return session["role"]


def session_user_id() -> int:
    token = (request.headers.get("Authorization") or "").removeprefix("Bearer ").strip()
    session = SESSIONS.get(token) or {}
    return int(session.get("userId") or 0)


def body_json() -> dict:
    return request.get_json(silent=True) or {}


def log(actor: str, action: str, target: int | None, detail: str | None = None) -> None:
    get_database().execute(
        "INSERT INTO logs (at, actor, action, target, detail) VALUES (?, ?, ?, ?, ?)",
        (now_ms(), actor, action, target, detail),
    )


# ------------------------------------------------------------------ игроки

def get_user(user_id: int) -> dict | None:
    rows = get_database().query("SELECT * FROM users WHERE id = ?", (user_id,))
    return rows[0] if rows else None


def unique_player_id() -> int:
    """Свободный девятизначный ID — тот самый, по которому выдают админку."""
    database = get_database()
    for _ in range(50):
        candidate = random.randint(100_000_000, 999_999_999)
        if not database.query("SELECT id FROM users WHERE id = ?", (candidate,)):
            return candidate
    return int(time.time() * 1000) % 1_000_000_000


def create_user(user_id: int, nickname: str = "Перекуп") -> dict:
    stamp = now_ms()
    get_database().execute(
        """INSERT INTO users (id, nickname, role, banned, money, level, code_hash, blob, created_at, updated_at)
           VALUES (?, ?, 'player', 0, 0, 1, NULL, NULL, ?, ?)""",
        (user_id, nickname, stamp, stamp),
    )
    return get_user(user_id) or {}


def save_blob(user_id: int, blob) -> None:
    text = blob if isinstance(blob, str) else json.dumps(blob)
    try:
        parsed = json.loads(text)
    except (TypeError, ValueError):
        parsed = {}
    profile = parsed.get("profile") or {}
    money = int(profile.get("money") or 0)
    level = int(profile.get("level") or 1)
    get_database().execute(
        "UPDATE users SET blob = ?, money = ?, level = ?, updated_at = ? WHERE id = ?",
        (text, money, level, now_ms(), user_id),
    )


def public_user(row: dict) -> dict:
    return {
        "id": row["id"],
        "nickname": row.get("nickname") or "Перекуп",
        "role": row.get("role") or "player",
        "banned": bool(row.get("banned")),
        "money": int(row.get("money") or 0),
        "level": int(row.get("level") or 1),
        "updated_at": int(row.get("updated_at") or 0),
    }


# ------------------------------------------------------------------ игра

@app.get("/api/health")
def health():
    database = get_database()
    url, _ = turso_credentials()
    players = database.query("SELECT COUNT(*) AS total FROM users")[0]["total"]
    return jsonify(
        ok=True,
        service="perekup-flask",
        storage=database.label,
        turso=bool(url),
        players=int(players),
        time=now_ms(),
    )


@app.post("/api/auth")
def auth():
    payload = body_json()
    raw_id = payload.get("id")
    code = str(payload.get("code") or "").strip()
    nickname = str(payload.get("nickname") or "").strip()[:24]

    is_new = False
    if raw_id in (None, "", 0, "0"):
        user_id = unique_player_id()
        player = create_user(user_id, nickname or "Перекуп")
        is_new = True
        log(f"id:{user_id}", "register", user_id, "первый запуск")
    else:
        try:
            user_id = int(raw_id)
        except (TypeError, ValueError):
            return jsonify(ok=False, error="bad id"), 400
        if user_id <= 0:
            return jsonify(ok=False, error="bad id"), 400
        player = get_user(user_id)
        if not player:
            player = create_user(user_id, nickname or "Перекуп")
            is_new = True
            log(f"id:{user_id}", "register", user_id, "id с клиента")
        elif nickname and nickname != player.get("nickname"):
            get_database().execute(
                "UPDATE users SET nickname = ?, updated_at = ? WHERE id = ?",
                (nickname, now_ms(), user_id),
            )
            player["nickname"] = nickname

    role = "player"
    if code and code == OWNER_CODE:
        role = "owner"
        get_database().execute(
            "UPDATE users SET role = 'owner', code_hash = ?, updated_at = ? WHERE id = ?",
            (hash_code(code), now_ms(), user_id),
        )
        log(f"id:{user_id}", "owner-login", user_id, "код владельца")
    elif code and player.get("role", "player") != "player" and code_matches(code, player.get("code_hash")):
        role = player["role"]

    blob = None
    if player.get("blob"):
        try:
            blob = json.loads(player["blob"])
        except (TypeError, ValueError):
            blob = None

    token = issue_token(user_id, role)
    return jsonify(
        ok=True,
        id=user_id,
        role=role,
        banned=bool(player.get("banned")),
        money=int(player.get("money") or 0),
        level=int(player.get("level") or 1),
        token=token,
        blob=blob,
        isNew=is_new,
    )


@app.post("/api/state")
def push_state():
    payload = body_json()
    try:
        user_id = int(payload.get("id") or 0)
    except (TypeError, ValueError):
        return jsonify(ok=False, error="bad id"), 400
    if user_id <= 0:
        return jsonify(ok=False, error="bad id"), 400

    role = session_role()
    if role is None:
        return jsonify(ok=False, error="нужен вход"), 401
    if role == "player" and session_user_id() != user_id:
        return jsonify(ok=False, error="token mismatch"), 403

    if not get_user(user_id):
        create_user(user_id, "Перекуп")
    save_blob(user_id, payload.get("blob") or {})
    row = get_user(user_id) or {}
    return jsonify(ok=True, money=int(row.get("money") or 0), level=int(row.get("level") or 1))


@app.get("/api/state/<int:user_id>")
def pull_state(user_id: int):
    role = session_role()
    if role is None:
        return jsonify(ok=False, error="нужен вход"), 401
    if role == "player" and session_user_id() != user_id:
        return jsonify(ok=False, error="token mismatch"), 403
    row = get_user(user_id)
    if not row:
        return jsonify(ok=False, error="нет игрока"), 404
    blob = None
    if row.get("blob"):
        try:
            blob = json.loads(row["blob"])
        except (TypeError, ValueError):
            blob = None
    return jsonify(ok=True, player=public_user(row), blob=blob)


# ------------------------------------------------------------------ админка

@app.post("/api/admin/login")
def admin_login():
    code = str(body_json().get("code") or "").strip()
    if not code:
        return jsonify(ok=False, error="нужен код"), 400
    if code == OWNER_CODE:
        log("owner", "admin-login", None, "вход владельца")
        return jsonify(ok=True, role="owner", token=issue_token(0, "owner"))

    for row in get_database().query("SELECT id, role, code_hash FROM users WHERE role != 'player'"):
        if code_matches(code, row.get("code_hash")):
            log(f"id:{row['id']}", "admin-login", row["id"], "вход админа")
            return jsonify(ok=True, role="admin", token=issue_token(int(row["id"]), "admin"))

    log("unknown", "admin-login-failed", None, "неверный код")
    return jsonify(ok=False, error="код не подходит"), 401


def require_admin() -> str | None:
    role = session_role()
    return role if role in ("owner", "admin") else None


@app.get("/api/admin/users")
def admin_users():
    if not require_admin():
        return jsonify(ok=False, error="нужен вход по коду"), 401
    database = get_database()
    rows = database.query("SELECT * FROM users ORDER BY updated_at DESC LIMIT 200")
    totals = database.query(
        """SELECT COUNT(*) AS players,
                  SUM(CASE WHEN banned = 1 THEN 1 ELSE 0 END) AS banned,
                  SUM(money) AS money
           FROM users"""
    )[0]
    return jsonify(
        ok=True,
        users=[public_user(row) for row in rows],
        stats={
            "players": int(totals.get("players") or 0),
            "banned": int(totals.get("banned") or 0),
            "money": int(totals.get("money") or 0),
        },
    )


@app.get("/api/admin/logs")
def admin_logs():
    if not require_admin():
        return jsonify(ok=False, error="нужен вход по коду"), 401
    rows = get_database().query("SELECT * FROM logs ORDER BY id DESC LIMIT 60")
    items = []
    for row in rows:
        stamp = time.strftime("%d.%m.%Y, %H:%M:%S", time.localtime((row.get("at") or 0) / 1000))
        detail = row.get("detail") or ""
        items.append(
            {
                "id": row["id"],
                "at": row.get("at"),
                "actor": row.get("actor"),
                "action": row.get("action"),
                "target": row.get("target"),
                "detail": detail,
                "text": f"{stamp} · {row.get('actor')} · {row.get('action')} → {row.get('target') or '—'} ({detail})",
            }
        )
    return jsonify(ok=True, logs=items)


@app.post("/api/admin/action")
def admin_action():
    role = require_admin()
    if not role:
        return jsonify(ok=False, error="нужен вход по коду"), 401

    payload = body_json()
    action = str(payload.get("action") or "")
    actor = "owner" if role == "owner" else f"id:{session_user_id()}"
    database = get_database()

    try:
        target = int(payload.get("id") or 0)
    except (TypeError, ValueError):
        target = 0

    if action == "grant":
        if role != "owner":
            return jsonify(ok=False, error="выдавать админку может только владелец"), 403
        code = str(payload.get("code") or "").strip()
        if target <= 0:
            return jsonify(ok=False, error="нужен ID"), 400
        if len(code) < 3:
            return jsonify(ok=False, error="код минимум 3 символа"), 400
        if not get_user(target):
            create_user(target, "Новый игрок")
        database.execute(
            "UPDATE users SET role = 'admin', code_hash = ?, updated_at = ? WHERE id = ?",
            (hash_code(code), now_ms(), target),
        )
        log(actor, "grant-admin", target, "выдан код")
        return jsonify(ok=True)

    if action == "set_code":
        if role != "owner":
            return jsonify(ok=False, error="менять код может только владелец"), 403
        code = str(payload.get("code") or "").strip()
        row = get_user(target) if target else None
        if not row or len(code) < 3:
            return jsonify(ok=False, error="нужны ID и код"), 400
        next_role = row["role"] if row.get("role") != "player" else "admin"
        database.execute(
            "UPDATE users SET role = ?, code_hash = ?, updated_at = ? WHERE id = ?",
            (next_role, hash_code(code), now_ms(), target),
        )
        log(actor, "set-code", target, "код обновлён")
        return jsonify(ok=True)

    if action == "revoke":
        if role != "owner":
            return jsonify(ok=False, error="снимать админку может только владелец"), 403
        if not get_user(target):
            return jsonify(ok=False, error="игрок не найден"), 404
        database.execute(
            "UPDATE users SET role = 'player', code_hash = NULL, updated_at = ? WHERE id = ?",
            (now_ms(), target),
        )
        log(actor, "revoke-admin", target, None)
        return jsonify(ok=True)

    if action == "money":
        if target <= 0:
            return jsonify(ok=False, error="нужен ID"), 400
        amount = int(payload.get("amount") or 0)
        if not get_user(target):
            create_user(target, "Новый игрок")
        row = get_user(target) or {}
        money = max(0, int(row.get("money") or 0) + amount)
        # держим баланс синхронным и в колонке, и в сейве игрока
        blob_update = row.get("blob")
        if blob_update:
            try:
                parsed = json.loads(blob_update)
                parsed.setdefault("profile", {})["money"] = money
                blob_update = json.dumps(parsed)
            except (TypeError, ValueError):
                blob_update = row.get("blob")
        database.execute(
            "UPDATE users SET money = ?, blob = ?, updated_at = ? WHERE id = ?",
            (money, blob_update, now_ms(), target),
        )
        log(actor, "money", target, f"{amount:+d}")
        return jsonify(ok=True, money=money)

    if action == "ban":
        if target <= 0:
            return jsonify(ok=False, error="нужен ID"), 400
        if not get_user(target):
            create_user(target, "Новый игрок")
        banned = 1 if payload.get("banned") else 0
        database.execute(
            "UPDATE users SET banned = ?, updated_at = ? WHERE id = ?", (banned, now_ms(), target)
        )
        log(actor, "ban" if banned else "unban", target, None)
        return jsonify(ok=True)

    if action == "reset":
        if role != "owner":
            return jsonify(ok=False, error="сброс — только владелец"), 403
        if not get_user(target):
            return jsonify(ok=False, error="игрок не найден"), 404
        database.execute(
            "UPDATE users SET blob = NULL, money = 0, level = 1, updated_at = ? WHERE id = ?",
            (now_ms(), target),
        )
        log(actor, "reset", target, None)
        return jsonify(ok=True)

    return jsonify(ok=False, error="неизвестное действие"), 400


# ------------------------------------------------------------------ статика

@app.get("/")
def index():
    return send_from_directory(PUBLIC_DIR / "admin", "index.html")


@app.get("/admin/")
@app.get("/admin/<path:filename>")
def admin_panel(filename: str = "index.html"):
    return send_from_directory(PUBLIC_DIR / "admin", filename)


@app.get("/fonts/<path:filename>")
def fonts(filename: str):
    return send_from_directory(PUBLIC_DIR / "fonts", filename)


@app.after_request
def cors(response):
    response.headers["Access-Control-Allow-Origin"] = "*"
    response.headers["Access-Control-Allow-Headers"] = "Content-Type, Authorization"
    response.headers["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS"
    response.headers["Cache-Control"] = "no-store"
    return response


if __name__ == "__main__":
    database = get_database()
    port = int(os.environ.get("PORT", "5000"))
    print(f"Перекуп: база {database.label}, админка http://0.0.0.0:{port}/admin/")
    if not os.environ.get("OWNER_CODE"):
        print("OWNER_CODE не задан — используется код по умолчанию.")
    app.run(host="0.0.0.0", port=port, threaded=True)
