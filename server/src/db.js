// Хранилище: встроенный SQLite из Node 22 (node:sqlite), без нативных зависимостей.
import { DatabaseSync } from "node:sqlite";
import { mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { createHash, randomBytes, timingSafeEqual } from "node:crypto";

const here = dirname(fileURLToPath(import.meta.url));
const dataDir = join(here, "..", "data");
mkdirSync(dataDir, { recursive: true });

export const db = new DatabaseSync(join(dataDir, "perekup.db"));

db.exec(`
  PRAGMA journal_mode = WAL;
  CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY,
    nickname TEXT NOT NULL DEFAULT 'Перекуп',
    role TEXT NOT NULL DEFAULT 'player',
    code_hash TEXT,
    banned INTEGER NOT NULL DEFAULT 0,
    money INTEGER NOT NULL DEFAULT 62971,
    blob TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
  );
  CREATE TABLE IF NOT EXISTS logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    at INTEGER NOT NULL,
    actor TEXT NOT NULL,
    action TEXT NOT NULL,
    target INTEGER,
    detail TEXT
  );
`);

export const OWNER_CODE = process.env.OWNER_CODE || "5750";

const sha = (value) => createHash("sha256").update(String(value)).digest("hex");

export function hashCode(code) {
  return sha(code);
}

export function codeMatches(code, stored) {
  if (!stored) return false;
  const a = Buffer.from(sha(code));
  const b = Buffer.from(stored);
  return a.length === b.length && timingSafeEqual(a, b);
}

export function newToken() {
  return randomBytes(24).toString("hex");
}

export function getUser(id) {
  return db.prepare("SELECT * FROM users WHERE id = ?").get(id);
}

export function listUsers(limit = 200) {
  return db
    .prepare(
      `SELECT id, nickname, role, banned, money, updated_at
       FROM users ORDER BY updated_at DESC LIMIT ?`
    )
    .all(limit);
}

export function upsertPlayer(id, nickname) {
  const now = Date.now();
  const existing = getUser(id);
  if (existing) {
    db.prepare("UPDATE users SET nickname = ?, updated_at = ? WHERE id = ?").run(
      String(nickname || existing.nickname).slice(0, 24),
      now,
      id
    );
    return getUser(id);
  }
  db.prepare(
    `INSERT INTO users (id, nickname, role, money, created_at, updated_at)
     VALUES (?, ?, 'player', 62971, ?, ?)`
  ).run(id, String(nickname || "Перекуп").slice(0, 24), now, now);
  return getUser(id);
}

export function saveBlob(id, blob) {
  const now = Date.now();
  const existing = getUser(id);
  if (!existing) {
    upsertPlayer(id, "Перекуп");
  }
  const json = typeof blob === "string" ? blob : JSON.stringify(blob);
  const money = Number(blob?.profile?.money ?? 0) || 0;
  db.prepare("UPDATE users SET blob = ?, money = ?, updated_at = ? WHERE id = ?").run(
    json,
    money,
    now,
    id
  );
}

export function getBlob(id) {
  const row = getUser(id);
  if (!row?.blob) return null;
  try {
    return JSON.parse(row.blob);
  } catch {
    return null;
  }
}

export function setRole(id, role, codeHash = null) {
  const now = Date.now();
  if (codeHash) {
    db.prepare("UPDATE users SET role = ?, code_hash = ?, updated_at = ? WHERE id = ?").run(
      role,
      codeHash,
      now,
      id
    );
  } else {
    db.prepare("UPDATE users SET role = ?, updated_at = ? WHERE id = ?").run(role, now, id);
  }
  return getUser(id);
}

export function setBanned(id, banned) {
  db.prepare("UPDATE users SET banned = ?, updated_at = ? WHERE id = ?").run(
    banned ? 1 : 0,
    Date.now(),
    id
  );
  return getUser(id);
}

export function addMoney(id, amount) {
  db.prepare("UPDATE users SET money = MAX(0, money + ?), updated_at = ? WHERE id = ?").run(
    Math.trunc(Number(amount) || 0),
    Date.now(),
    id
  );
  const row = getUser(id);
  if (row?.blob) {
    try {
      const blob = JSON.parse(row.blob);
      blob.profile = blob.profile || {};
      blob.profile.money = row.money;
      db.prepare("UPDATE users SET blob = ? WHERE id = ?").run(JSON.stringify(blob), id);
    } catch {
      /* пустой blob — нечего править */
    }
  }
  return row;
}

export function log(actor, action, target, detail) {
  db.prepare("INSERT INTO logs (at, actor, action, target, detail) VALUES (?, ?, ?, ?, ?)").run(
    Date.now(),
    String(actor ?? "system"),
    String(action),
    target == null ? null : Number(target),
    detail == null ? null : String(detail)
  );
}

export function recentLogs(limit = 60) {
  return db
    .prepare("SELECT id, at, actor, action, target, detail FROM logs ORDER BY id DESC LIMIT ?")
    .all(limit)
    .map((row) => ({
      ...row,
      text: `${new Date(row.at).toLocaleString("ru-RU")} · ${row.actor} · ${row.action}${
        row.target ? ` → ${row.target}` : ""
      }${row.detail ? ` (${row.detail})` : ""}`,
    }));
}

export function stats() {
  const row = db
    .prepare(
      `SELECT COUNT(*) AS players,
              SUM(CASE WHEN role != 'player' THEN 1 ELSE 0 END) AS admins,
              SUM(CASE WHEN banned = 1 THEN 1 ELSE 0 END) AS banned,
              SUM(money) AS money
       FROM users`
    )
    .get();
  return {
    players: Number(row.players || 0),
    admins: Number(row.admins || 0),
    banned: Number(row.banned || 0),
    money: Number(row.money || 0),
  };
}
