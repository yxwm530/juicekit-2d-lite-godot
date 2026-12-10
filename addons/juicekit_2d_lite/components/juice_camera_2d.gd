class_name JuiceCamera2D
extends Camera2D

## Drop-in Camera2D with trauma-squared simplex noise shake, directional kick,
## punch zoom, and micro-roll. Auto-registers with the Juice autoload when enabled.

@export_group("Registration")
@export var auto_register: bool = true

@export_group("Trauma Shake")
@export var max_offset: Vector2 = Vector2(22.0, 16.0)
@export var max_roll_degrees: float = 3.2
@export var trauma_decay: float = 2.4
@export var noise_speed: float = 34.0
@export var enable_rotation: bool = true

@export_group("Directional Kick & Punch Zoom")
@export var kick_strength: float = 14.0
@export var kick_decay: float = 16.0
@export var punch_zoom_amount: float = 0.06
@export var punch_zoom_decay: float = 10.5

var _noise: FastNoiseLite = FastNoiseLite.new()
var _trauma: float = 0.0
var _noise_time: float = 0.0
var _kick_offset: Vector2 = Vector2.ZERO
var _zoom_punch: float = 0.0

var _applied_offset: Vector2 = Vector2.ZERO
var _applied_rotation: float = 0.0
var _applied_zoom_delta: Vector2 = Vector2.ZERO
var _last_ticks_usec: int = 0


func _ready() -> void:
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.seed = int(get_instance_id() & 0x7FFFFFFF)
	_noise.frequency = 0.55
	_last_ticks_usec = Time.get_ticks_usec()

	if enable_rotation:
		ignore_rotation = false

	if auto_register and not Engine.is_editor_hint():
		_register_with_juice()


func _exit_tree() -> void:
	reset_shake()
	if not Engine.is_editor_hint():
		var juice: Node = get_node_or_null(^"/root/Juice")
		if juice != null and juice.has_method(&"unregister_camera"):
			juice.call(&"unregister_camera", self)


func _register_with_juice() -> void:
	var juice: Node = get_node_or_null(^"/root/Juice")
	if juice != null and juice.has_method(&"register_camera"):
		juice.call(&"register_camera", self)


func add_trauma(amount: float, direction: Vector2 = Vector2.ZERO) -> void:
	if amount <= 0.0:
		return
	_trauma = clampf(_trauma + amount, 0.0, 1.0)
	if direction.length_squared() > 0.0001:
		_kick_offset += direction.normalized() * kick_strength * clampf(amount, 0.1, 1.5)


func punch_zoom(amount: float = -1.0) -> void:
	var delta_zoom: float = punch_zoom_amount if amount < 0.0 else amount
	_zoom_punch = clampf(_zoom_punch + delta_zoom, -0.35, 0.35)


func reset_shake() -> void:
	offset -= _applied_offset
	rotation -= _applied_rotation
	zoom -= _applied_zoom_delta
	_applied_offset = Vector2.ZERO
	_applied_rotation = 0.0
	_applied_zoom_delta = Vector2.ZERO
	_trauma = 0.0
	_kick_offset = Vector2.ZERO
	_zoom_punch = 0.0


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return

	var now_usec: int = Time.get_ticks_usec()
	var real_dt: float = clampf(float(now_usec - _last_ticks_usec) / 1_000_000.0, 0.0, 0.05)
	_last_ticks_usec = now_usec

	var has_activity: bool = (
		_trauma > 0.0005
		or _kick_offset.length_squared() > 0.0025
		or absf(_zoom_punch) > 0.0005
	)

	var base_offset: Vector2 = offset - _applied_offset
	var base_rotation: float = rotation - _applied_rotation
	var base_zoom: Vector2 = zoom - _applied_zoom_delta

	if not has_activity:
		if _applied_offset != Vector2.ZERO or _applied_rotation != 0.0 or _applied_zoom_delta != Vector2.ZERO:
			offset = base_offset
			rotation = base_rotation
			zoom = base_zoom
			_applied_offset = Vector2.ZERO
			_applied_rotation = 0.0
			_applied_zoom_delta = Vector2.ZERO
		_trauma = 0.0
		_kick_offset = Vector2.ZERO
		_zoom_punch = 0.0
		return

	_noise_time += real_dt * noise_speed
	var shake_power: float = _trauma * _trauma

	var nx: float = _noise.get_noise_2d(17.3, _noise_time)
	var ny: float = _noise.get_noise_2d(91.7, _noise_time)
	var nr: float = _noise.get_noise_2d(213.1, _noise_time)

	var next_offset: Vector2 = Vector2(nx * max_offset.x, ny * max_offset.y) * shake_power + _kick_offset
	var next_rotation: float = 0.0
	if enable_rotation and not ignore_rotation:
		next_rotation = deg_to_rad(max_roll_degrees) * nr * shake_power
	var next_zoom_delta: Vector2 = base_zoom * _zoom_punch

	offset = base_offset + next_offset
	rotation = base_rotation + next_rotation
	zoom = (base_zoom + next_zoom_delta).clamp(Vector2(0.1, 0.1), Vector2(10.0, 10.0))

	_applied_offset = offset - base_offset
	_applied_rotation = rotation - base_rotation
	_applied_zoom_delta = zoom - base_zoom

	_trauma = maxf(0.0, _trauma - trauma_decay * real_dt)
	_kick_offset = _kick_offset.lerp(Vector2.ZERO, 1.0 - exp(-kick_decay * real_dt))
	_zoom_punch = lerpf(_zoom_punch, 0.0, 1.0 - exp(-punch_zoom_decay * real_dt))
