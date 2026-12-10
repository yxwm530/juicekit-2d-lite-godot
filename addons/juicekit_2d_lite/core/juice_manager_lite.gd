extends Node

## JuiceKit 2D Lite Autoload Singleton ("Juice").
## Provides stack-safe Hitstop freeze frames and trauma-based Camera2D shake
## with directional kick, punch zoom, and global intensity/accessibility controls.

var enabled: bool = true
var intensity: float = 1.0
var hitstop_enabled: bool = true
var shake_enabled: bool = true

var _camera: JuiceCamera2D

# Hitstop state (unscaled wall-clock microseconds so rapid hits never stick)
var _hitstop_active: bool = false
var _hitstop_end_usec: int = 0
var _hitstop_time_scale: float = 1.0

# Fallback shake state when using a plain Camera2D instead of JuiceCamera2D
var _fallback_cam: Camera2D
var _fallback_trauma: float = 0.0
var _fallback_kick: Vector2 = Vector2.ZERO
var _fallback_applied_offset: Vector2 = Vector2.ZERO
var _fallback_noise: FastNoiseLite = FastNoiseLite.new()
var _fallback_noise_time: float = 0.0

var _last_ticks_usec: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_last_ticks_usec = Time.get_ticks_usec()
	_fallback_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_fallback_noise.seed = 202604
	_fallback_noise.frequency = 0.55


func _exit_tree() -> void:
	_restore_hitstop_immediate()
	_restore_fallback_camera()


func set_enabled(v: bool) -> void:
	enabled = v
	if not enabled:
		_restore_hitstop_immediate()
		_restore_fallback_camera()
		if is_instance_valid(_camera):
			_camera.reset_shake()


func set_intensity(scale: float) -> void:
	intensity = clampf(scale, 0.0, 2.5)


func register_camera(cam: JuiceCamera2D) -> void:
	if is_instance_valid(cam):
		_camera = cam


func unregister_camera(cam: JuiceCamera2D) -> void:
	if _camera == cam:
		_camera = null


func hitstop(duration: float = 0.06, time_scale: float = 0.05) -> void:
	if not enabled or not hitstop_enabled or intensity <= 0.0:
		return
	var eff_duration: float = duration * clampf(intensity, 0.0, 2.0)
	if eff_duration <= 0.001:
		return

	var clamped_scale: float = clampf(time_scale, 0.0, 1.0)
	var now_usec: int = Time.get_ticks_usec()
	var end_usec: int = now_usec + int(eff_duration * 1_000_000.0)

	if _hitstop_active:
		_hitstop_end_usec = maxi(_hitstop_end_usec, end_usec)
		_hitstop_time_scale = minf(_hitstop_time_scale, clamped_scale)
	else:
		_hitstop_active = true
		_hitstop_end_usec = end_usec
		_hitstop_time_scale = clamped_scale

	Engine.time_scale = _hitstop_time_scale


func shake(trauma: float = 0.5, direction: Vector2 = Vector2.ZERO) -> void:
	if not enabled or not shake_enabled or intensity <= 0.0:
		return
	var eff_trauma: float = clampf(trauma * clampf(intensity, 0.0, 2.0), 0.0, 1.0)
	if eff_trauma <= 0.0:
		return

	if is_instance_valid(_camera) and _camera.is_inside_tree():
		_camera.add_trauma(eff_trauma, direction)
		if eff_trauma >= 0.55:
			_camera.punch_zoom()
		return

	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var active_cam: Camera2D = vp.get_camera_2d()
	if active_cam == null or not is_instance_valid(active_cam):
		return

	if active_cam is JuiceCamera2D:
		_camera = active_cam as JuiceCamera2D
		_camera.add_trauma(eff_trauma, direction)
		if eff_trauma >= 0.55:
			_camera.punch_zoom()
		return

	if _fallback_cam != active_cam:
		_restore_fallback_camera()
		_fallback_cam = active_cam

	_fallback_trauma = clampf(_fallback_trauma + eff_trauma, 0.0, 1.0)
	if direction.length_squared() > 0.0001:
		_fallback_kick += direction.normalized() * 12.0 * eff_trauma


func _process(_delta: float) -> void:
	var now_usec: int = Time.get_ticks_usec()
	var real_dt: float = clampf(float(now_usec - _last_ticks_usec) / 1_000_000.0, 0.0, 0.05)
	_last_ticks_usec = now_usec

	if _hitstop_active:
		if now_usec >= _hitstop_end_usec:
			_restore_hitstop_immediate()
		elif absf(Engine.time_scale - _hitstop_time_scale) > 0.0001:
			Engine.time_scale = _hitstop_time_scale

	_process_fallback_camera(real_dt)


func _restore_hitstop_immediate() -> void:
	if _hitstop_active or absf(Engine.time_scale - 1.0) > 0.0001:
		Engine.time_scale = 1.0
	_hitstop_active = false
	_hitstop_end_usec = 0
	_hitstop_time_scale = 1.0


func _process_fallback_camera(real_dt: float) -> void:
	if _fallback_cam == null or not is_instance_valid(_fallback_cam):
		_fallback_cam = null
		_fallback_trauma = 0.0
		_fallback_kick = Vector2.ZERO
		_fallback_applied_offset = Vector2.ZERO
		return

	var has_activity: bool = _fallback_trauma > 0.0005 or _fallback_kick.length_squared() > 0.0025
	var base_offset: Vector2 = _fallback_cam.offset - _fallback_applied_offset
	if not has_activity:
		if _fallback_applied_offset != Vector2.ZERO:
			_fallback_cam.offset = base_offset
			_fallback_applied_offset = Vector2.ZERO
		_fallback_trauma = 0.0
		_fallback_kick = Vector2.ZERO
		return

	_fallback_noise_time += real_dt * 34.0
	var power: float = _fallback_trauma * _fallback_trauma
	var nx: float = _fallback_noise.get_noise_2d(13.7, _fallback_noise_time)
	var ny: float = _fallback_noise.get_noise_2d(79.3, _fallback_noise_time)
	var next_offset: Vector2 = Vector2(nx * 18.0, ny * 14.0) * power + _fallback_kick
	_fallback_cam.offset = base_offset + next_offset
	_fallback_applied_offset = _fallback_cam.offset - base_offset

	_fallback_trauma = maxf(0.0, _fallback_trauma - 2.4 * real_dt)
	_fallback_kick = _fallback_kick.lerp(Vector2.ZERO, 1.0 - exp(-16.0 * real_dt))


func _restore_fallback_camera() -> void:
	if _fallback_cam != null and is_instance_valid(_fallback_cam):
		_fallback_cam.offset -= _fallback_applied_offset
	_fallback_cam = null
	_fallback_trauma = 0.0
	_fallback_kick = Vector2.ZERO
	_fallback_applied_offset = Vector2.ZERO
