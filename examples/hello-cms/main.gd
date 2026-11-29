extends Node
var observed_count := 0
var api: Node

func start(loader: Node) -> void:
	api = loader
	if not api.cable_prepared.is_connected(_on_cable_prepared):
		api.cable_prepared.connect(_on_cable_prepared)

func stop() -> void:
	if is_instance_valid(api) and api.cable_prepared.is_connected(_on_cable_prepared):
		api.cable_prepared.disconnect(_on_cable_prepared)

func _on_cable_prepared(cable: Node) -> void:
	observed_count += 1
	print("Example mod observed a prepared cable: ", cable.name)
