extends Node
## Мост к серверу: проверка связи, авторизация по ID, синхронизация прогресса,
## админ-запросы. Всё необязательное: игра работает и без сервера.

signal status_changed(is_online: bool)
signal admin_state(role: String)

const DEFAULT_URL := "http://127.0.0.1:8080"

var base_url := DEFAULT_URL
var online := false
var token := ""
var role := "player"
var last_error := ""
var last_sync_day := 0

var _push_timer: Timer


func _ready() -> void:
	_push_timer = Timer.new()
	_push_timer.wait_time = 4.0
	_push_timer.one_shot = true
	_push_timer.timeout.connect(_push_now)
	add_child(_push_timer)


func set_base_url(value: String) -> void:
	base_url = value.strip_edges().trim_suffix("/")


func _set_online(value: bool) -> void:
	if online == value:
		return
	online = value
	status_changed.emit(online)


func _request(path: String, method: int = HTTPClient.METHOD_GET, payload: Dictionary = {}) -> Dictionary:
	var http := HTTPRequest.new()
	http.timeout = 7.0
	add_child(http)
	var headers := PackedStringArray(["Content-Type: application/json"])
	if token != "":
		headers.append("Authorization: Bearer " + token)
	var body := ""
	if method != HTTPClient.METHOD_GET and not payload.is_empty():
		body = JSON.stringify(payload)
	var start := http.request(base_url + path, headers, method, body)
	if start != OK:
		http.queue_free()
		last_error = "Нет связи с сервером"
		_set_online(false)
		return {}
	var response: Array = await http.request_completed
	http.queue_free()
	var code := int(response[1])
	var raw: PackedByteArray = response[3]
	if code == 0:
		last_error = "Сервер не отвечает"
		_set_online(false)
		return {}
	_set_online(true)
	last_error = ""
	var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
	if parsed is Dictionary:
		var dict: Dictionary = parsed
		return dict
	return {}


func ping() -> void:
	var result := await _request("/api/health")
	if not result.is_empty():
		last_error = ""


func login() -> Dictionary:
	var result := await _request("/api/auth", HTTPClient.METHOD_POST, {
		"id": int(State.profile.get("id", 0)),
		"nickname": str(State.profile.get("nickname", "")),
		"code": str(State.profile.get("code", "")),
	})
	if result.has("role"):
		role = str(result["role"])
		admin_state.emit(role)
		if result.has("token"):
			token = str(result["token"])
	if result.has("blob") and result["blob"] is Dictionary:
		var blob: Dictionary = result["blob"]
		if blob.has("profile"):
			State.restore(blob)
	return result


func schedule_push() -> void:
	if not online:
		return
	_push_timer.start()


func _push_now() -> void:
	await _request("/api/state", HTTPClient.METHOD_POST, {
		"id": int(State.profile.get("id", 0)),
		"blob": State.snapshot(),
	})


func admin_login(code: String) -> Dictionary:
	var result := await _request("/api/admin/login", HTTPClient.METHOD_POST, {"code": code})
	if bool(result.get("ok", false)):
		token = str(result.get("token", ""))
		role = str(result.get("role", "player"))
		admin_state.emit(role)
	return result


func admin_users() -> Array:
	var result := await _request("/api/admin/users")
	if result.has("users") and result["users"] is Array:
		return result["users"]
	return []


func admin_action(action: String, payload: Dictionary = {}) -> Dictionary:
	var body := payload.duplicate()
	body["action"] = action
	return await _request("/api/admin/action", HTTPClient.METHOD_POST, body)


func admin_grant(target_id: int, code: String) -> void:
	var result := await admin_action("grant", {"id": target_id, "code": code})
	if bool(result.get("ok", false)):
		State.toast.emit("Админка выдана ID " + str(target_id), Ui.AMBER)
	else:
		State.toast.emit("Сервер отказал: " + str(result.get("error", "нет связи")), Ui.RED)


func admin_set_code(target_id: int, code: String) -> void:
	await admin_action("set_code", {"id": target_id, "code": code})


func admin_money(target_id: int, amount: int) -> void:
	await admin_action("money", {"id": target_id, "amount": amount})


func admin_ban(target_id: int, banned: bool) -> void:
	await admin_action("ban", {"id": target_id, "banned": banned})


func admin_reset(target_id: int) -> void:
	await admin_action("reset", {"id": target_id})


func admin_logs() -> Array:
	var result := await _request("/api/admin/logs")
	if result.has("logs") and result["logs"] is Array:
		return result["logs"]
	return []
