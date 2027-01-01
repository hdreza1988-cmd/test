extends CharacterBody2D
# حالت 32 جهت پیشرفته (گام زاویه 11.25° — پوشش کامل ۳۶۰° بدون فاصله)
# چون شیت جامع از سقف بافت GPU گودوت (16384px) بزرگ‌تر است، شیت‌های جداگانه پوشه /sheets بارگذاری می‌شوند.

@onready var sprite: Sprite2D = $Sprite2D

@export var tex_idle: Texture2D # sheets/celestial_idle_32dir_128px.png (36x32)
@export var tex_walk: Texture2D # sheets/celestial_walk_32dir_128px.png (40x32)
@export var tex_shoot: Texture2D # sheets/celestial_shoot_32dir_128px.png (32x32)
@export var tex_reload: Texture2D # sheets/celestial_reload_32dir_128px.png (48x32)
@export var tex_hit: Texture2D # sheets/celestial_hit_32dir_128px.png (28x32)
@export var tex_death: Texture2D # sheets/celestial_death_32dir_128px.png (40x32)

const DIR_COUNT := 32
const SPEED := 240.0
const DIRS := ["S", "SbE", "SSE", "SEbS", "SE", "SEbE", "ESE", "EbS", "E", "EbN", "ENE", "NEbE", "NE", "NEbN", "NNE", "NbE", "N", "NbW", "NNW", "NWbN", "NW", "NWbW", "WNW", "WbN", "W", "WbS", "WSW", "SWbW", "SW", "SWbS", "SSW", "SbW"]

var anim_data := {}
var current_anim := "idle"
var facing := Vector2.DOWN
var anim_time := 0.0

func _ready() -> void:
	anim_data = {
  "idle": { "tex": tex_idle, "cols": 36, "fps": 36.0 },
  "walk": { "tex": tex_walk, "cols": 40, "fps": 44.0 },
  "shoot": { "tex": tex_shoot, "cols": 32, "fps": 48.0 },
  "reload": { "tex": tex_reload, "cols": 48, "fps": 44.0 },
  "hit": { "tex": tex_hit, "cols": 28, "fps": 44.0 },
  "death": { "tex": tex_death, "cols": 40, "fps": 40.0 },
	}

# تبدیل پیوسته هر زاویه ۳۶۰ درجه به نزدیک‌ترین ردیف (صفر نقطه کور بین بالا و بالا-چپ!)
func angle_to_row(dir: Vector2) -> int:
	var step := TAU / float(DIR_COUNT)
	var idx := roundi((PI * 0.5 - dir.angle()) / step)
	return posmod(idx, DIR_COUNT)

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_dir * SPEED
	move_and_slide()

	if input_dir != Vector2.ZERO:
		facing = input_dir.normalized()
		current_anim = "walk"
	else:
		current_anim = "idle"

	var meta: Dictionary = anim_data[current_anim]
	var tex: Texture2D = meta["tex"]
	if tex == null:
		return
	if sprite.texture != tex:
		sprite.texture = tex
		sprite.hframes = meta["cols"]
		sprite.vframes = DIR_COUNT

	var row := angle_to_row(facing)
	anim_time += delta * float(meta["fps"])
	var frame_i := int(anim_time) % int(meta["cols"])
	sprite.frame = row * int(meta["cols"]) + frame_i
