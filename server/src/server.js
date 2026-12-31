// HTTP-сервер без зависимостей: игра, админ-панель и API.
import { createServer } from "node:http";
import { readFile, stat } from "node:fs/promises";
import { extname, join, normalize, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import {
  OWNER_CODE,
  addMoney,
  codeMatches,
  getBlob,
  getUser,
  hashCode,
  listUsers,
  log,
  newToken,
  recentLogs,
  saveBlob,
  setBanned,
  setRole,
  stats,
  upsertPlayer,
} from "./db.js";

const here = dirname(fileURLToPath(import.meta.url));
const publicDir = join(here, "..", "public");
try {
  process.loadEnvFile(new URL("../.env", import.meta.url).pathname);
} catch {
  /* файла .env нет — работаем на значениях по умолчанию */
}

const PORT = Number(process.env.PORT || 8080);
const HOST = process.env.HOST || "0.0.0.0";

const sessions = new Map(); // token -> { userId, role, expires }
const SESSION_TTL = 1000 * 60 * 60 * 12;

const MIME = {
  ".html": "text/html; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".svg": "image/svg+xml",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".ttf": "font/ttf",
  ".woff2": "font/woff2",
  ".ico": "image/x-icon",
};

function issueToken(userId, role) {
  const token = newToken();
  sessions.set(token, { userId, role, expires: Date.now() + SESSION_TTL });
  return token;
}

function sessionFrom(req) {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : "";
  const found = sessions.get(token);
  if (!found) return null;
  if (found.expires < Date.now()) {
    sessions.delete(token);
    return null;
  }
  return { token, ...found };
}

function send(res, status, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    "Cache-Control": "no-store",
  });
  res.end(body);
}

async function readJson(req) {
  let raw = "";
  for await (const chunk of req) {
    raw += chunk;
    if (raw.length > 2_000_000) throw new Error("payload too large");
  }
  if (!raw) return {};
  try {
    return JSON.parse(raw);
  } catch {
    return {};
  }
}

function roleOfSession(session) {
  if (!session) return "player";
  return session.role;
}

async function serveStatic(res, urlPath) {
  const clean = normalize(decodeURIComponent(urlPath)).replace(/^(\.\.[/\\])+/, "");
  let filePath = join(publicDir, clean);
  if (!filePath.startsWith(publicDir)) {
    send(res, 403, { error: "forbidden" });
    return;
  }
  try {
    const info = await stat(filePath);
    if (info.isDirectory()) filePath = join(filePath, "index.html");
  } catch {
    send(res, 404, { error: "not found" });
    return;
  }
  try {
    const data = await readFile(filePath);
    res.writeHead(200, {
      "Content-Type": MIME[extname(filePath)] || "application/octet-stream",
      "Cache-Control": "no-cache",
    });
    res.end(data);
  } catch {
    send(res, 404, { error: "not found" });
  }
}

async function handleApi(req, res, pathname) {
  const session = sessionFrom(req);

  if (pathname === "/api/health") {
    send(res, 200, { ok: true, service: "perekup-server", version: 1, time: Date.now() });
    return true;
  }

  if (pathname === "/api/auth" && req.method === "POST") {
    const body = await readJson(req);
    const id = Number(body.id);
    if (!Number.isFinite(id) || id <= 0) {
      send(res, 400, { ok: false, error: "bad id" });
      return true;
    }
    const player = upsertPlayer(id, body.nickname);
    let role = "player";
    const code = String(body.code || "").trim();
    if (code && code === OWNER_CODE) {
      role = "owner";
      setRole(id, "owner", hashCode(code));
      log(`id:${id}`, "owner-login", id, "код владельца");
    } else if (player.role !== "player" && code && codeMatches(code, player.code_hash)) {
      role = player.role;
    }
    const token = issueToken(id, role);
    send(res, 200, {
      ok: true,
      role,
      banned: Boolean(player.banned),
      token,
      blob: getBlob(id),
    });
    return true;
  }

  if (pathname === "/api/state" && req.method === "POST") {
    const body = await readJson(req);
    const id = Number(body.id);
    if (!Number.isFinite(id) || id <= 0) {
      send(res, 400, { ok: false, error: "bad id" });
      return true;
    }
    if (session && session.userId !== id && roleOfSession(session) === "player") {
      send(res, 403, { ok: false, error: "token mismatch" });
      return true;
    }
    saveBlob(id, body.blob);
    send(res, 200, { ok: true });
    return true;
  }

  if (pathname === "/api/admin/login" && req.method === "POST") {
    const body = await readJson(req);
    const code = String(body.code || "").trim();
    if (!code) {
      send(res, 400, { ok: false, error: "нужен код" });
      return true;
    }
    if (code === OWNER_CODE) {
      const token = issueToken(0, "owner");
      log("owner", "admin-login", null, "вход владельца");
      send(res, 200, { ok: true, role: "owner", token });
      return true;
    }
    const found = listUsers(500).find((user) => {
      const row = getUser(user.id);
      return row.role !== "player" && codeMatches(code, row.code_hash);
    });
    if (!found) {
      log("unknown", "admin-login-failed", null, "неверный код");
      send(res, 401, { ok: false, error: "код не подходит" });
      return true;
    }
    const token = issueToken(found.id, "admin");
    log(`id:${found.id}`, "admin-login", found.id, "вход админа");
    send(res, 200, { ok: true, role: "admin", token });
    return true;
  }

  if (pathname.startsWith("/api/admin/")) {
    const role = roleOfSession(session);
    if (role !== "owner" && role !== "admin") {
      send(res, 401, { ok: false, error: "нужен вход по коду" });
      return true;
    }
    const actor = role === "owner" ? "owner" : `id:${session.userId}`;

    if (pathname === "/api/admin/users") {
      send(res, 200, { ok: true, users: listUsers(200), stats: stats() });
      return true;
    }

    if (pathname === "/api/admin/logs") {
      send(res, 200, { ok: true, logs: recentLogs(60) });
      return true;
    }

    if (pathname === "/api/admin/action" && req.method === "POST") {
      const body = await readJson(req);
      const action = String(body.action || "");
      const target = Number(body.id);

      if (action === "grant") {
        if (role !== "owner") {
          send(res, 403, { ok: false, error: "выдавать админку может только владелец" });
          return true;
        }
        if (!Number.isFinite(target) || target <= 0) {
          send(res, 400, { ok: false, error: "нужен ID" });
          return true;
        }
        const code = String(body.code || "").trim();
        if (code.length < 3) {
          send(res, 400, { ok: false, error: "код минимум 3 символа" });
          return true;
        }
        if (!getUser(target)) upsertPlayer(target, "Новый игрок");
        setRole(target, "admin", hashCode(code));
        log(actor, "grant-admin", target, "выдан код");
        send(res, 200, { ok: true });
        return true;
      }

      if (action === "set_code") {
        if (role !== "owner") {
          send(res, 403, { ok: false, error: "менять код может только владелец" });
          return true;
        }
        const code = String(body.code || "").trim();
        if (!Number.isFinite(target) || code.length < 3) {
          send(res, 400, { ok: false, error: "нужны ID и код" });
          return true;
        }
        const row = getUser(target);
        if (!row) {
          send(res, 404, { ok: false, error: "игрок не найден" });
          return true;
        }
        setRole(target, row.role === "player" ? "admin" : row.role, hashCode(code));
        log(actor, "set-code", target, "код обновлён");
        send(res, 200, { ok: true });
        return true;
      }

      if (action === "money") {
        if (!Number.isFinite(target)) {
          send(res, 400, { ok: false, error: "нужен ID" });
          return true;
        }
        const amount = Math.trunc(Number(body.amount) || 0);
        if (!getUser(target)) upsertPlayer(target, "Новый игрок");
        const row = addMoney(target, amount);
        log(actor, "money", target, `${amount > 0 ? "+" : ""}${amount}`);
        send(res, 200, { ok: true, money: row.money });
        return true;
      }

      if (action === "ban") {
        if (!Number.isFinite(target)) {
          send(res, 400, { ok: false, error: "нужен ID" });
          return true;
        }
        setBanned(target, Boolean(body.banned));
        log(actor, body.banned ? "ban" : "unban", target, null);
        send(res, 200, { ok: true });
        return true;
      }

      if (action === "reset") {
        if (role !== "owner") {
          send(res, 403, { ok: false, error: "сброс — только владелец" });
          return true;
        }
        saveBlob(target, {});
        log(actor, "reset", target, null);
        send(res, 200, { ok: true });
        return true;
      }

      send(res, 400, { ok: false, error: "неизвестное действие" });
      return true;
    }
  }

  return false;
}

const server = createServer(async (req, res) => {
  const url = new URL(req.url || "/", `http://${req.headers.host || "localhost"}`);
  const pathname = url.pathname;

  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
  res.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
  if (req.method === "OPTIONS") {
    res.writeHead(204);
    res.end();
    return;
  }

  try {
    if (pathname.startsWith("/api/")) {
      const handled = await handleApi(req, res, pathname);
      if (!handled) send(res, 404, { ok: false, error: "unknown endpoint" });
      return;
    }
    if (pathname === "/") {
      res.writeHead(302, { Location: "/game/" });
      res.end();
      return;
    }
    await serveStatic(res, pathname);
  } catch (error) {
    send(res, 500, { ok: false, error: String(error?.message || error) });
  }
});

server.listen(PORT, HOST, () => {
  console.log(`Игра: http://${HOST}:${PORT}/game/`);
  console.log(`Админ-панель: http://${HOST}:${PORT}/admin/`);
  if (!process.env.OWNER_CODE) {
    console.log("Код владельца не задан в окружении — используется значение по умолчанию.");
  }
});
