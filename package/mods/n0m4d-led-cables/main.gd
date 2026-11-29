extends Node
var api: Node

func start(loader: Node) -> void:
	api = loader
	api.set_lighting_enabled(true)

func stop() -> void:
	api.set_lighting_enabled(false)
