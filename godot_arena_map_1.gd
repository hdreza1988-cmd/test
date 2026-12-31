extends Node2D
# لودر خودکار نقشه گودوت ۴ برای: چهارراه بیشه زمرد (arena_map_1)
# فایل PNG نقشه و JSON برخوردها را در res://assets/maps/ قرار دهید.

@export var map_texture: Texture2D # arena_map_1_2400x1600.png
@export var map_data_path := "res://assets/maps/arena_map_1_2400x1600_data.json"

var spawn_point := Vector2.ZERO

func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.texture = map_texture
	sprite.z_index = -10
	add_child(sprite)
	_build_collisions()

func _build_collisions() -> void:
	if not FileAccess.file_exists(map_data_path):
		push_warning("Map JSON not found: " + map_data_path)
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(map_data_path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	var sp: Dictionary = parsed.get("spawnCenter", {})
	spawn_point = Vector2(float(sp.get("x", 0)), float(sp.get("y", 0)))

	var body := StaticBody2D.new()
	body.name = "MapObstacles"
	add_child(body)

	var col: Dictionary = parsed.get("collisions", {})
	for c in col.get("circles", []):
		var cs := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = max(1.0, float(c["r"]))
		cs.shape = shape
		cs.position = Vector2(float(c["x"]), float(c["y"]))
		body.add_child(cs)

	for b in col.get("boxes", []):
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(max(2.0, float(b["w"])), max(2.0, float(b["h"])))
		cs.shape = shape
		cs.position = Vector2(float(b["x"]), float(b["y"]))
		cs.rotation = float(b.get("angle", 0.0))
		body.add_child(cs)