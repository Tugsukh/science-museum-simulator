extends CharacterBody3D
# First-person walker: WASD + mouse, Shift to run, Space to jump, F flashlight.

var cam: Camera3D
var torch: SpotLight3D
var yaw := 0.0
var pitch := 0.0
var enabled := true
var fly := false
var auto_target = null     # Vector3: walk there by itself (walking test)
const SPEED := 2.6
const RUN := 5.2
const SENS := 0.0022

func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28; cap.height = 1.7
	cs.shape = cap; cs.position = Vector3(0, 0.85, 0)
	add_child(cs)
	cam = Camera3D.new()
	cam.position = Vector3(0, 1.6, 0)
	cam.fov = 72.0
	cam.near = 0.05; cam.far = 300.0
	add_child(cam)
	cam.current = true
	torch = SpotLight3D.new()
	torch.spot_range = 12.0; torch.spot_angle = 28.0; torch.light_energy = 6.0
	torch.shadow_enabled = true; torch.visible = false
	cam.add_child(torch)
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = 0.35
	collision_mask = 1

func look(rel: Vector2) -> void:
	yaw -= rel.x * SENS
	pitch = clamp(pitch - rel.y * SENS, -1.5, 1.5)
	rotation.y = yaw
	cam.rotation.x = pitch

func set_view(pos: Vector3, yaw_deg: float, pitch_deg: float) -> void:
	position = pos
	yaw = deg_to_rad(yaw_deg); pitch = deg_to_rad(pitch_deg)
	rotation.y = yaw; cam.rotation.x = pitch
	velocity = Vector3.ZERO

func _physics_process(dt: float) -> void:
	if not enabled:
		return
	var dir := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): dir.z -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): dir.z += 1
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): dir.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): dir.x += 1
	var sp := RUN if Input.is_physical_key_pressed(KEY_SHIFT) else SPEED
	var auto := Vector3.ZERO
	if auto_target != null:
		auto = auto_target - position
		auto.y = 0.0
		if auto.length() < 0.2:
			auto_target = null
			auto = Vector3.ZERO
		else:
			auto = auto.normalized()
			yaw = atan2(-auto.x, -auto.z)
			rotation.y = yaw
	if fly:
		var b := cam.global_transform.basis
		var v := (b * dir).normalized() * sp * 1.5
		position += v * dt
		return
	dir = (Basis(Vector3.UP, yaw) * dir).normalized()
	if auto != Vector3.ZERO: dir = auto
	velocity.x = move_toward(velocity.x, dir.x * sp, 30.0 * dt)
	velocity.z = move_toward(velocity.z, dir.z * sp, 30.0 * dt)
	if is_on_floor():
		if Input.is_physical_key_pressed(KEY_SPACE): velocity.y = 3.6
	else:
		velocity.y -= 9.8 * dt
	move_and_slide()
	if position.y < -8.0:
		position = Vector3(5.3, 0.1, 2.3); velocity = Vector3.ZERO
