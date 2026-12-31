// Админ-панель: вход по коду, игроки, выдача админки, журнал.
const TOKEN_KEY = "perekup.admin.token";
const ROLE_KEY = "perekup.admin.role";

const el = (id) => document.getElementById(id);
const state = { users: [], stats: null, query: "" };

const money = (value) =>
  new Intl.NumberFormat("ru-RU").format(Math.trunc(Number(value) || 0)) + " ₽";

const when = (ms) => {
  if (!ms) return "—";
  const diff = Date.now() - ms;
  if (diff < 60_000) return "только что";
  if (diff < 3_600_000) return `${Math.floor(diff / 60_000)} мин назад`;
  if (diff < 86_400_000) return `${Math.floor(diff / 3_600_000)} ч назад`;
  return new Date(ms).toLocaleDateString("ru-RU");
};

async function api(path, options = {}) {
  const token = localStorage.getItem(TOKEN_KEY) || "";
  const headers = { "Content-Type": "application/json" };
  if (token) headers.Authorization = `Bearer ${token}`;
  const response = await fetch(path, { ...options, headers });
  const data = await response.json().catch(() => ({}));
  if (response.status === 401) {
    logout();
  }
  return { status: response.status, data };
}

function logout() {
  localStorage.removeItem(TOKEN_KEY);
  localStorage.removeItem(ROLE_KEY);
  el("panel").hidden = true;
  el("login").hidden = false;
  el("who").innerHTML = '<span class="muted">доступ по коду</span>';
}

function showPanel(role) {
  el("login").hidden = true;
  el("panel").hidden = false;
  const label = role === "owner" ? "владелец · все права" : "админ";
  el("who").innerHTML = `
    <span class="role ${role === "owner" ? "owner" : "admin"}">${label}</span>
    <button class="small" id="logout" type="button">Выйти</button>
  `;
  el("logout").addEventListener("click", logout);
  refreshUsers();
  refreshLogs();
}

async function login(code) {
  const { status, data } = await api("/api/admin/login", {
    method: "POST",
    body: JSON.stringify({ code }),
  });
  if (status === 200 && data.ok) {
    localStorage.setItem(TOKEN_KEY, data.token);
    localStorage.setItem(ROLE_KEY, data.role);
    el("login-error").textContent = "";
    showPanel(data.role);
    return true;
  }
  el("login-error").textContent = data.error || "код не подходит";
  return false;
}

async function refreshUsers() {
  const { data } = await api("/api/admin/users");
  if (!data.ok) return;
  state.users = data.users || [];
  state.stats = data.stats || null;
  renderStats();
  renderUsers();
}

async function refreshLogs() {
  const { data } = await api("/api/admin/logs");
  if (!data.ok) return;
  const list = el("logs");
  list.innerHTML = "";
  const entries = data.logs || [];
  if (!entries.length) {
    list.innerHTML = '<li class="empty">Пока пусто: действий ещё не было.</li>';
    return;
  }
  for (const entry of entries) {
    const item = document.createElement("li");
    item.textContent = entry.text;
    list.append(item);
  }
}

function renderStats() {
  if (!state.stats) return;
  el("stat-players").textContent = state.stats.players;
  el("stat-admins").textContent = state.stats.admins;
  el("stat-banned").textContent = state.stats.banned;
  el("stat-money").textContent = money(state.stats.money);
}

function renderUsers() {
  const body = el("users");
  body.innerHTML = "";
  const query = state.query.trim().toLowerCase();
  const rows = state.users.filter((user) => {
    if (!query) return true;
    return (
      String(user.id).includes(query) || String(user.nickname || "").toLowerCase().includes(query)
    );
  });
  if (!rows.length) {
    body.innerHTML = '<tr><td colspan="6" class="empty">Игроков не нашлось.</td></tr>';
    return;
  }
  for (const user of rows) {
    const tr = document.createElement("tr");
    const roleClass =
      user.role === "owner" ? "owner" : user.role === "admin" ? "admin" : "";
    const roleText =
      user.role === "owner" ? "владелец" : user.role === "admin" ? "админ" : "игрок";
    tr.innerHTML = `
      <td>${user.id}</td>
      <td>${escapeHtml(user.nickname || "—")}</td>
      <td>
        <span class="role ${roleClass}">${roleText}</span>
        ${user.banned ? '<span class="role banned">бан</span>' : ""}
      </td>
      <td class="num">${money(user.money)}</td>
      <td>${when(user.updated_at)}</td>
      <td class="actions"></td>
    `;
    const actions = tr.querySelector(".actions");
    actions.append(
      button("+100 тыс", () => act({ action: "money", id: user.id, amount: 100000 })),
      button("Выдать код", () => quickGrant(user.id)),
      ...(user.role !== "player"
        ? [button("Снять админку", () => act({ action: "revoke", id: user.id }), true)]
        : []),
      button(user.banned ? "Разбанить" : "Забанить", () =>
        act({ action: "ban", id: user.id, banned: !user.banned })
      , true),
      button("Сброс", () => act({ action: "reset", id: user.id }), true)
    );
    body.append(tr);
  }
}

function button(label, onClick, danger = false) {
  const node = document.createElement("button");
  node.type = "button";
  node.className = danger ? "small danger" : "small";
  node.textContent = label;
  node.addEventListener("click", onClick);
  return node;
}

function escapeHtml(value) {
  return String(value).replace(/[&<>"']/g, (char) => {
    const map = { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" };
    return map[char];
  });
}

async function act(payload) {
  const { data } = await api("/api/admin/action", {
    method: "POST",
    body: JSON.stringify(payload),
  });
  if (!data.ok) {
    el("grant-hint").textContent = data.error || "сервер отказал";
    el("grant-hint").style.color = "var(--bad)";
    return false;
  }
  el("grant-hint").textContent = "Готово.";
  el("grant-hint").style.color = "var(--good)";
  refreshUsers();
  refreshLogs();
  return true;
}

async function quickGrant(userId) {
  const code = window.prompt(`Код админа для ID ${userId} (минимум 3 символа)`);
  if (!code) return;
  await act({ action: "grant", id: userId, code });
}

el("login-form").addEventListener("submit", async (event) => {
  event.preventDefault();
  await login(el("code").value.trim());
});

el("grant-form").addEventListener("submit", async (event) => {
  event.preventDefault();
  const id = Number(el("grant-id").value.trim());
  const code = el("grant-code").value.trim();
  if (!Number.isFinite(id) || id <= 0) {
    el("grant-hint").textContent = "Нужен числовой ID игрока.";
    el("grant-hint").style.color = "var(--bad)";
    return;
  }
  if (code.length < 3) {
    el("grant-hint").textContent = "Код минимум 3 символа.";
    el("grant-hint").style.color = "var(--bad)";
    return;
  }
  await act({ action: "grant", id, code });
  el("grant-code").value = "";
});

el("search").addEventListener("input", (event) => {
  state.query = event.target.value;
  renderUsers();
});

el("reload").addEventListener("click", refreshUsers);
el("reload-log").addEventListener("click", refreshLogs);

const savedToken = localStorage.getItem(TOKEN_KEY);
if (savedToken) {
  api("/api/admin/users").then(({ data }) => {
    if (data.ok) {
      showPanel(localStorage.getItem(ROLE_KEY) || "admin");
    } else {
      logout();
    }
  });
}
