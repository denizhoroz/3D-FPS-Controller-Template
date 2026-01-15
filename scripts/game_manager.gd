class_name GameManager extends Node3D

signal gui_loaded(current_gui)
signal world_loaded(current_world)

@onready var world: Node3D = $World
@onready var gui: Control = $GUI
var current_world
var current_gui

func _ready() -> void:
	Global.game_manager = self
	
	call_deferred("init_gui")

func init_gui():
	change_gui("res://scenes/GUI_scenes/hud.tscn")
	change_world("res://scenes/test_map.tscn")

func change_gui(new_scene: String, make_previous: String = "default"):
	if current_gui != null:
		match make_previous:
			"delete": current_gui.queue_free()
			"keep": pass
			"keep_running": current_gui.visible = false
			"default": gui.remove_child(current_gui)
	
	if new_scene == "dismiss": 
		emit_signal("gui_loaded", current_gui)
	else:
		var new = load(new_scene).instantiate()
		current_gui = new
		gui.add_child(new)
		
		emit_signal("gui_loaded", current_gui)

func change_world(new_scene: String, make_previous: String = "default"):
	if current_world != null:
		match make_previous:
			"delete": current_world.queue_free()
			"keep": pass
			"keep_running": current_world.visible = false
			"default": world.remove_child(current_world)
				
	
	var new = load(new_scene).instantiate()
	current_world = new
	world.add_child(new)
	
	emit_signal("world_loaded", current_world)
