extends Node2D
# لودر پیشرفته نقشه اصلی ۱:۱ (9000×6000) با بارگذاری پس‌زمینه (Threaded) مخصوص Godot 4 موبایل
# تایل‌های GPU-بهینه 1024×1024 با فرمت WEBP + ادغام خودکار تایل‌های تکراری!
# پوشه tiles، فایل JSON و شیدر water_animated.gdshader را در res://assets/maps/arena_map_1/ قرار دهید.

@export var map_folder := "res://assets/maps/arena_map_1"
@export var map_data_path := "res://assets/maps/arena_map_1/arena_map_1_tiled_1024_9000x6000_data.json"
@export var target_camera: Camera2D
@export var stream_margin := 700.0
@export var prefetch_margin := 1400.0
@export var unload_far_tiles := true

var spawn_point := Vector2.ZERO
var _tile_entries: Array = []
var _tex_cache: Dictionary = {} # اشتراک‌گذاری یک بافت واحد بین تایل‌های تکراری (کاهش شدید VRAM)
var _pending_paths: Dictionary = {}
var _tiles_root: Node2D

func _ready() -> void:
	if not FileAccess.file_exists(map_data_path):
		push_warning("Map JSON not found: " + map_data_path)
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(map_data_path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	_tiles_root = Node2D.new()
	_tiles_root.name = "MapTiles"
	_tiles_root.z_index = -10
	add_child(_tiles_root)

	var grid: Dictionary = parsed.get("meta", {}).get("tileGrid", {})
	for t in grid.get("tiles", []):
		_tile_entries.append({
			"rect": Rect2(float(t["x"]), float(t["y"]), float(t["w"]), float(t["h"])),
			"path": map_folder + "/" + str(t["file"]),
			"sprite": null,
		})

	_build_collisions(parsed)
	_update_visible_tiles(true)

func _process(_delta: float) -> void:
	_update_visible_tiles(false)

func _get_view_rect(margin: float) -> Rect2:
	var cam := target_camera if target_camera != null else get_viewport().get_camera_2d()
	if cam == null:
		return Rect2(spawn_point - Vector2(1200, 900), Vector2(2400, 1800)).grow(margin)
	var vp_size := get_viewport_rect().size / cam.zoom
	var center := cam.get_screen_center_position()
	return Rect2(center - vp_size * 0.5, vp_size).grow(margin)

func _spawn_tile_sprite(entry: Dictionary, tex: Texture2D) -> void:
	var spr := Sprite2D.new()
	spr.centered = false
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	spr.position = entry["rect"].position.round()
	_tiles_root.add_child(spr)
	entry["sprite"] = spr

func _update_visible_tiles(sync_initial: bool) -> void:
	var active_rect := _get_view_rect(stream_margin)
	var prefetch_rect := _get_view_rect(prefetch_margin)
	var in_use_paths: Dictionary = {}

	for entry in _tile_entries:
		var tile_rect: Rect2 = entry["rect"]
		var path: String = entry["path"]
		var spr: Sprite2D = entry["sprite"]

		if active_rect.intersects(tile_rect):
			in_use_paths[path] = true
			if spr != null:
				spr.visible = true
			elif _tex_cache.has(path):
				_spawn_tile_sprite(entry, _tex_cache[path])
			elif sync_initial:
				var tex_now: Texture2D = load(path)
				if tex_now != null:
					_tex_cache[path] = tex_now
					_spawn_tile_sprite(entry, tex_now)
			else:
				_ensure_threaded_load(path)
				var status := ResourceLoader.load_threaded_get_status(path)
				if status == ResourceLoader.THREAD_LOAD_LOADED:
					var tex_async: Texture2D = ResourceLoader.load_threaded_get(path)
					_pending_paths.erase(path)
					if tex_async != null:
						_tex_cache[path] = tex_async
						_spawn_tile_sprite(entry, tex_async)
		elif prefetch_rect.intersects(tile_rect):
			in_use_paths[path] = true
			if not _tex_cache.has(path):
				_ensure_threaded_load(path)
		elif spr != null:
			if unload_far_tiles:
				spr.queue_free()
				entry["sprite"] = null
			else:
				spr.visible = false

	if unload_far_tiles:
		for cached_path in _tex_cache.keys():
			if not in_use_paths.has(cached_path):
				_tex_cache.erase(cached_path)

func _ensure_threaded_load(path: String) -> void:
	if not _pending_paths.has(path):
		var err := ResourceLoader.load_threaded_request(path, "Texture2D")
		if err == OK:
			_pending_paths[path] = true

func _build_collisions(parsed: Dictionary) -> void:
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
		
		
	# Build shore, bridge rail and world boundary collisions
	var boundaries: Dictionary = parsed.get("boundaries", {})
	for wall in boundaries.get("walls", []):
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()

		shape.size = Vector2(
			max(2.0, float(wall.get("w", 2.0))),
			max(2.0, float(wall.get("h", 2.0)))
		)

		cs.shape = shape
		cs.position = Vector2(
			float(wall.get("x", 0.0)),
			float(wall.get("y", 0.0))
		)
		cs.rotation = float(wall.get("angle", 0.0))

		body.add_child(cs)
