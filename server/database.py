"""Слой базы данных: Turso (libSQL по HTTP) с откатом на локальный SQLite.

Переменные окружения (как просили — короткие имена, длинные тоже понимаем):

    URL   / TURSO_URL    адрес базы Turso, например libsql://perekup-name.turso.io
    TOKEN / TURSO_TOKEN  токен доступа к базе

Если переменные не заданы — работает локальный файл server/data/perekup.db. Это удобно для
разработки: код один и тот же, различается только транспорт.
"""

from __future__ import annotations

import json
import os
import sqlite3
import threading
import urllib.error
import urllib.request
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
LOCAL_DB = DATA_DIR / "perekup.db"

SCHEMA = [
    """CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY,
        nickname TEXT NOT NULL DEFAULT 'Перекуп',
        role TEXT NOT NULL DEFAULT 'player',
        banned INTEGER NOT NULL DEFAULT 0,
        money INTEGER NOT NULL DEFAULT 0,
        level INTEGER NOT NULL DEFAULT 1,
        code_hash TEXT,
        blob TEXT,
        created_at INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL DEFAULT 0
    )""",
    """CREATE TABLE IF NOT EXISTS logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        at INTEGER NOT NULL DEFAULT 0,
        actor TEXT NOT NULL DEFAULT '',
        action TEXT NOT NULL DEFAULT '',
        target INTEGER,
        detail TEXT
    )""",
]


def turso_credentials() -> tuple[str, str]:
    url = os.environ.get("URL") or os.environ.get("TURSO_URL") or ""
    token = os.environ.get("TOKEN") or os.environ.get("TURSO_TOKEN") or ""
    return url.strip().rstrip("/"), token.strip()


def _encode(value):
    if value is None:
        return {"type": "null"}
    if isinstance(value, bool):
        return {"type": "integer", "value": "1" if value else "0"}
    if isinstance(value, int):
        return {"type": "integer", "value": str(value)}
    if isinstance(value, float):
        return {"type": "float", "value": value}
    return {"type": "text", "value": str(value)}


def _decode(cell):
    kind = cell.get("type")
    value = cell.get("value")
    if kind == "null":
        return None
    if kind == "integer":
        return int(value)
    if kind == "float":
        return float(value)
    return value


class TursoDatabase:
    """Доступ к Turso по HTTP-протоколу /v2/pipeline (без внешних зависимостей)."""

    def __init__(self, url: str, token: str) -> None:
        self.endpoint = f"{url}/v2/pipeline"
        self.token = token

    def _pipeline(self, statements: list[tuple[str, tuple]]) -> list[dict]:
        payload = {
            "requests": [
                {"type": "execute", "stmt": {"sql": sql, "args": [_encode(v) for v in args]}}
                for sql, args in statements
            ]
            + [{"type": "close"}]
        }
        request = urllib.request.Request(
            self.endpoint,
            data=json.dumps(payload).encode("utf-8"),
            headers={
                "Content-Type": "application/json",
                "Authorization": f"Bearer {self.token}",
            },
            method="POST",
        )
        with urllib.request.urlopen(request, timeout=20) as response:
            body = json.loads(response.read().decode("utf-8"))

        out: list[dict] = []
        for item in body.get("results", []):
            if item.get("type") != "ok":
                raise RuntimeError(f"turso: {item.get('error')}")
            result = item["response"]["result"]
            columns = [col.get("name") for col in result.get("cols", [])]
            rows = [
                {columns[i]: _decode(cell) for i, cell in enumerate(row)}
                for row in result.get("rows", [])
            ]
            out.append(
                {
                    "rows": rows,
                    "affected": result.get("affected_row_count", 0),
                    "lastrowid": int(result.get("last_insert_rowid") or 0),
                }
            )
        return out

    def query(self, sql: str, args: tuple = ()) -> list[dict]:
        return self._pipeline([(sql, args)])[0]["rows"]

    def execute(self, sql: str, args: tuple = ()) -> dict:
        return self._pipeline([(sql, args)])[0]

    def init_schema(self) -> None:
        self._pipeline([(statement, ()) for statement in SCHEMA])

    @property
    def label(self) -> str:
        return "turso"


class LocalDatabase:
    """Тот же интерфейс поверх локального SQLite-файла."""

    def __init__(self, path: Path = LOCAL_DB) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        self.path = path
        self._local = threading.local()

    @property
    def connection(self) -> sqlite3.Connection:
        conn = getattr(self._local, "conn", None)
        if conn is None:
            conn = sqlite3.connect(self.path, timeout=10)
            conn.row_factory = sqlite3.Row
            conn.execute("PRAGMA journal_mode=WAL")
            self._local.conn = conn
        return conn

    def query(self, sql: str, args: tuple = ()) -> list[dict]:
        cursor = self.connection.execute(sql, args)
        rows = [dict(row) for row in cursor.fetchall()]
        cursor.close()
        self.connection.commit()
        return rows

    def execute(self, sql: str, args: tuple = ()) -> dict:
        cursor = self.connection.execute(sql, args)
        result = {
            "rows": [dict(row) for row in cursor.fetchall()],
            "affected": cursor.rowcount if cursor.rowcount >= 0 else 0,
            "lastrowid": cursor.lastrowid or 0,
        }
        cursor.close()
        self.connection.commit()
        return result

    def init_schema(self) -> None:
        for statement in SCHEMA:
            self.connection.execute(statement)
        self.connection.commit()

    @property
    def label(self) -> str:
        return f"sqlite:{self.path.name}"


_database = None
_lock = threading.Lock()


def get_database():
    global _database
    with _lock:
        if _database is None:
            url, token = turso_credentials()
            if url and token:
                _database = TursoDatabase(url, token)
            else:
                _database = LocalDatabase()
            _database.init_schema()
        return _database


def reset_database_for_tests(database) -> None:
    global _database
    with _lock:
        _database = database
