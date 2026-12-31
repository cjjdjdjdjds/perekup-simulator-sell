extends Node
## Навигация между приложениями: экран просит открыть приложение, оболочка телефона слушает.

signal open_requested(app_id: String)


func open(app_id: String) -> void:
	open_requested.emit(app_id)
