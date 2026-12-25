extends CharacterBody3D

@export var walk_speed := 7.0
@export var jump_velocity := 6.0
@export var look_sensitivity := 0.0025
@export var break_distance := 5.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var look_touch_id := -1
var pitch := 0.0

@onready var pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D

func _ready() -> void:
    # Desktop testing: mouse look. Android: drag on the right half of the screen.
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().size.x * 0.45:
            look_touch_id = event.index
        elif not event.pressed and event.index == look_touch_id:
            look_touch_id = -1
    elif event is InputEventScreenDrag and event.index == look_touch_id:
        _look(event.relative)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _look(delta: Vector2) -> void:
    rotate_y(-delta.x * look_sensitivity)
    pitch = clampf(pitch - delta.y * look_sensitivity, deg_to_rad(-85), deg_to_rad(85))
    pivot.rotation.x = pitch

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    var input_dir := Vector2.ZERO
    if Input.is_key_pressed(KEY_A): input_dir.x -= 1.0
    if Input.is_key_pressed(KEY_D): input_dir.x += 1.0
    if Input.is_key_pressed(KEY_W): input_dir.y -= 1.0
    if Input.is_key_pressed(KEY_S): input_dir.y += 1.0
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    if direction:
        velocity.x = direction.x * walk_speed
        velocity.z = direction.z * walk_speed
    else:
        velocity.x = move_toward(velocity.x, 0, walk_speed)
        velocity.z = move_toward(velocity.z, 0, walk_speed)
    if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
        velocity.y = jump_velocity
    if Input.is_key_just_pressed(KEY_E):
        break_target_block()
    move_and_slide()

func break_target_block() -> void:
    var query := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * break_distance)
    query.exclude = [self]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty():
        return
    var collider: Object = hit.get("collider")
    if collider is StaticBody3D and collider.has_method("queue_free") and collider.get_script() != null:
        if collider.get_script().resource_path.ends_with("voxel_block.gd"):
            collider.queue_free()
