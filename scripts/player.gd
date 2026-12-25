extends CharacterBody3D

@export var walk_speed := 6.0
@export var sprint_speed := 10.0
@export var jump_velocity := 5.0
@export var sensitivity := 0.006

var gravity := 18.0
var move_input := Vector2.ZERO
var sprinting := false
var camera_yaw := 0.0
var camera_pitch := -0.18
var touch_look := false
var last_touch := Vector2.ZERO
var hud: CanvasLayer

var camera_pivot: Node3D
var camera: Camera3D

func _ready():
	create_player()
	create_camera()
	create_hud()

func create_player():
	var mesh_instance := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.45
	capsule.height = 1.8
	mesh_instance.mesh = capsule
	mesh_instance.position.y = 0.9
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color("#2876d0")
	mesh_instance.material_override = body_mat
	add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.45
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

func create_camera():
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.5
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.1, 5.5)
	camera.current = true
	camera_pivot.add_child(camera)

func create_hud():
	var hud_script = load("res://scripts/hud.gd")
	hud = CanvasLayer.new()
	hud.set_script(hud_script)
	get_tree().root.add_child.call_deferred(hud)
	hud.set_process(true)
	hud.set_physics_process(true)
	hud.connect("movement_changed", Callable(self, "set_move_input"))
	hud.connect("sprint_changed", Callable(self, "set_sprinting"))
	hud.connect("jump_pressed", Callable(self, "jump"))

func _physics_process(delta):
	var direction := Vector3.ZERO
	direction += -camera_pivot.global_transform.basis.z * move_input.y
	direction += camera_pivot.global_transform.basis.x * move_input.x
	direction.y = 0
	direction = direction.normalized()

	var speed := sprint_speed if sprinting else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0:
		velocity.y = 0

	move_and_slide()

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().size.x * 0.45:
			touch_look = true
			last_touch = event.position
		elif not event.pressed:
			touch_look = false

	if event is InputEventScreenDrag and touch_look:
		var delta_pos := event.position - last_touch
		camera_yaw -= delta_pos.x * sensitivity
		camera_pitch = clamp(camera_pitch - delta_pos.y * sensitivity, -0.8, 0.25)
		camera_pivot.rotation.y = camera_yaw
		camera.rotation.x = camera_pitch
		last_touch = event.position

func set_move_input(value: Vector2):
	move_input = value.limit_length(1.0)

func set_sprinting(value: bool):
	sprinting = value

func jump():
	if is_on_floor():
		velocity.y = jump_velocity
