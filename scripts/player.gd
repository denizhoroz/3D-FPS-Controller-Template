extends CharacterBody3D

@onready var camera_mount: Node3D = $CameraMount
@onready var camera: Camera3D = $CameraMount/Camera3D
@onready var aim_ray: RayCast3D = $CameraMount/Camera3D/AimRay
@onready var bodymodel: MeshInstance3D = $BodyModel/bodymodel
@onready var collisionmodel: CollisionShape3D = $collisionmodel

# Inventory variables
var inv_open: bool = false

# Movement variables
const JUMP_VELOCITY = 8.0
const SENSITIVITY = 0.0001 * 50
var pitch
const BASE_SPEED = 6.0
var speed = BASE_SPEED
var controlling_enabled: bool = true
var player_physics_enabled: bool = true


func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	bodymodel.visible = false
	
func _input(event):
	# Handle camera rotation
	if event is InputEventMouseMotion and controlling_enabled:
		camera_mount.rotate_y(-event.relative.x * SENSITIVITY)
		pitch = -event.relative.y * SENSITIVITY
		camera.rotate_x(pitch)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-89), deg_to_rad(89))
		
	# Handle inventory
	if Input.is_action_just_pressed("open_inventory") and not inv_open:
		Global.game_manager.change_gui("res://scenes/GUI_scenes/inventory.tscn")
		inv_open = true
		controlling_enabled = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif Input.is_action_just_pressed("open_inventory") and inv_open:
		Global.game_manager.change_gui("res://scenes/GUI_scenes/hud.tscn")
		inv_open = false
		controlling_enabled = true
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		
func _process(delta: float) -> void:
	
	if aim_ray.is_colliding():
		var col = aim_ray.get_collider()
		if col and col.is_in_group("pickable"):
			if Input.is_action_just_pressed("pick_up"):
				col.queue_free()

func _physics_process(delta: float) -> void:
	# Handle gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if controlling_enabled:
		process_movement()
	else:
		velocity.x = lerp(velocity.x, 0.0, 0.5)
		velocity.z = lerp(velocity.z, 0.0, 0.5)

	if player_physics_enabled:
		move_and_slide()

func process_movement():
	# Handle jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Handle movement
	var input_dir := Input.get_vector("walk_left", "walk_right", "walk_forward", "walk_backward")
	var direction := (camera_mount.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	
	# Handle sprinting
	if Input.is_action_pressed("sprint"):
		speed = BASE_SPEED * 1.5
	elif Input.is_action_just_released("sprint"):
		speed = BASE_SPEED
		
	# Handle crouching
	if Input.is_action_pressed("crouch"):
		bodymodel.mesh.height = 1.0
		collisionmodel.shape.height = 1.0
		speed = BASE_SPEED * 0.5
	elif Input.is_action_just_released("crouch"):
		bodymodel.mesh.height = 2.0
		collisionmodel.shape.height = 2.0
		speed = BASE_SPEED
