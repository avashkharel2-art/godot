extends Node2D

var speed = 200
var direction = Vector2(1, 0)
var screen_size = Vector2()
var window_size = Vector2()
var idle_timer = 0.0
var is_idling = false
var is_dragging = false
var drag_offset = Vector2()
var menu = PopupMenu.new()
var actions = ["Sleep", "Cuddle", "Drown", "Idle", "Jump", "Sit", "Sit_Again", "Stop", "Walk_Right", "Stand", "Stretch"]

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var area = $Area2D


func _ready():
	screen_size = Vector2(DisplayServer.screen_get_size())
	window_size = Vector2(DisplayServer.window_get_size())
	animated_sprite_2d.play("Walk_Right")
	area.input_event.connect(_on_area_input)

	get_viewport().gui_embed_subwindows = false
	var holder = Node.new()  # a plain Node has no scale
	add_child(holder)
	holder.add_child(menu)
	for action in actions:
		menu.add_item(action)
	menu.id_pressed.connect(_on_menu_selected)


func _on_area_input(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			is_dragging = true
			var mouse_pos = Vector2(DisplayServer.mouse_get_position())
			var win_pos = Vector2(DisplayServer.window_get_position())
			drag_offset = mouse_pos - win_pos
		else:
			is_dragging = false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		menu.position = DisplayServer.mouse_get_position()
		menu.popup()


func _physics_process(delta: float) -> void:
	if is_dragging:
		var mouse_pos = Vector2(DisplayServer.mouse_get_position())
		DisplayServer.window_set_position(Vector2i(mouse_pos - drag_offset))
		return

	if is_idling:
		idle_timer -= delta
		if idle_timer <= 0:
			is_idling = false
			speed = 200
			animated_sprite_2d.play("Walk_Right")
		return

	var window_position = Vector2(DisplayServer.window_get_position())
	window_position += direction * speed * delta
	var max_pos = screen_size - window_size
	window_position.x = clamp(window_position.x, 0, max_pos.x)
	window_position.y = clamp(window_position.y, 0, max_pos.y)
	DisplayServer.window_set_position(Vector2i(window_position))

	if window_position.x <= 0 or window_position.x >= max_pos.x:
		direction.x *= -1
		animated_sprite_2d.flip_h = direction.x < 0
		maybe_idle()

	if direction.y != 0 and (window_position.y <= 0 or window_position.y >= max_pos.y):
		direction.y *= -1
		maybe_idle()


func maybe_idle():
	if randf() < 0.3:
		is_idling = true
		idle_timer = randf_range(1.0, 3.0)
		speed = 0
		animated_sprite_2d.play("Idle")




func _on_menu_selected(id):
	var action = actions[id]

	if action == "Walk_Right":
		direction.x = 1
		animated_sprite_2d.flip_h = false
		is_idling = false
		speed = 200
		animated_sprite_2d.play(action)
		return

	is_idling = true
	speed = 0

	if action in ["Sleep", "Sit", "Sit_Again", "Stop", "Stand"]:
		idle_timer = INF
	else:
		idle_timer = 3.0

	if action == "Stop" and not animated_sprite_2d.sprite_frames.has_animation("Stop"):
		animated_sprite_2d.play("Idle")
	else:
		animated_sprite_2d.play(action)
