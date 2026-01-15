extends Camera3D

var screen_size: Vector2

@onready var sub_viewport: SubViewport = $".."
@export var MAIN_CAMERA: Camera3D

func _ready():
	screen_size = get_window().size
	sub_viewport.size = screen_size

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	global_transform = global_transform.interpolate_with(MAIN_CAMERA.global_transform, 0.7)
