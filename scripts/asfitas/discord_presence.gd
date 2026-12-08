class_name DiscordPresence
extends Node
## Discord Rich Presence opcional — sem Application ID inventado.
##
## Toggle: env DREAMMAZE_DISCORD=1 ou argumento --discord (padrão: desligado).
## App ID: lido de DISCORD_APP_ID. Sem ID => no-op documentado, sem warning
## repetido e sem rede.
##
## Transporte: este repositório não traz o Discord Game SDK/GDExtension.
## Se um singleton compatível estiver instalado (DiscordRPC/DiscordSDK/
## discord_rpc/Discord) e expuser initialize(app_id)/set_activity(dict),
## a presença é enviada; caso contrário, status "no_transport" e no-op.
## Nada de IPC caseiro/named pipe: não é testável aqui e não deve derrubar
## o jogo.

signal status_changed(status: String)

const APP_ID_ENV := "DISCORD_APP_ID"
const TOGGLE_ENV := "DREAMMAZE_DISCORD"
const SINGLETON_NAMES := ["DiscordRPC", "DiscordSDK", "discord_rpc", "Discord"]

var enabled := false
var status := "disabled"
var app_id := ""
var transport := ""
var _rpc: Object = null
var _started_unix := 0
var _warned_no_id := false
var _warned_no_transport := false


func _ready() -> void:
	_started_unix = int(Time.get_unix_time_from_system())
	enabled = _toggle_enabled()
	refresh()


func _toggle_enabled() -> bool:
	if OS.get_cmdline_user_args().has("--discord"):
		return true
	var value := OS.get_environment(TOGGLE_ENV).strip_edges().to_lower()
	return value in ["1", "true", "on", "yes"]


func set_enabled(on: bool) -> void:
	enabled = on
	refresh()


func set_activity(details: String, state: String, large_text := "DreamMaze") -> bool:
	if not _ready_for_rpc():
		return false
	var activity := {
		"details": details,
		"state": state,
		"timestamps": {"start": _started_unix},
		"assets": {"large_image": "dreammaze", "large_text": large_text},
	}
	if _rpc.has_method("set_activity"):
		_rpc.call("set_activity", activity)
		status = "active"
		status_changed.emit(status)
		return true
	return false


func clear_activity() -> void:
	if _rpc != null and _rpc.has_method("clear_activity"):
		_rpc.call("clear_activity")
	status = "ready" if _rpc != null else "no_transport"
	status_changed.emit(status)


func refresh() -> String:
	app_id = OS.get_environment(APP_ID_ENV).strip_edges()
	if not enabled:
		status = "disabled"
		status_changed.emit(status)
		return status
	if app_id == "":
		status = "no_app_id"
		if not _warned_no_id:
			_warned_no_id = true
			print("[DISCORD] Rich Presence desligado: DISCORD_APP_ID não definido (no-op).")
		status_changed.emit(status)
		return status
	if _rpc == null:
		_find_transport()
	if _rpc == null:
		status = "no_transport"
		if not _warned_no_transport:
			_warned_no_transport = true
			push_warning("DiscordPresence: DISCORD_APP_ID presente, mas nenhum singleton DiscordRPC/DiscordSDK instalado. Rich Presence fica no-op.")
		status_changed.emit(status)
		return status
	if _rpc.has_method("initialize"):
		_rpc.call("initialize", app_id)
		status = "ready"
	else:
		status = "no_transport"
	status_changed.emit(status)
	return status


func _ready_for_rpc() -> bool:
	if not enabled or app_id == "" or _rpc == null:
		return false
	return _rpc.has_method("set_activity")


func _find_transport() -> void:
	for singleton_name in SINGLETON_NAMES:
		if Engine.has_singleton(singleton_name):
			_rpc = Engine.get_singleton(singleton_name)
			transport = singleton_name
			return


func snapshot() -> Dictionary:
	return {
		"enabled": enabled,
		"status": status,
		"app_id_present": app_id != "",
		"transport": transport,
	}
