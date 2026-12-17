extends CharacterBody2D
## Sidescroller platformer controller.
## Move: A / D or Left / Right    Jump: W / Up / Space    Respawn: R

@export_group("Movement")
@export var move_speed := 300.0
@export var ground_acceleration := 2600.0
@export var ground_friction := 3000.0
@export var air_acceleration := 1800.0
@export var air_friction := 500.0

@export_group("Jumping")
@export var gravity := 1800.0
## Falling feels a bit snappier than rising.
@export var fall_gravity_multiplier := 1.25
@export var max_fall_speed := 950.0
@export var jump_velocity := -640.0
## Releasing jump while rising multiplies upward speed by this, so a tap gives a short hop.
@export var jump_cut_multiplier := 0.45
## Grace period after walking off a ledge during which a jump still works.
@export var coyote_time := 0.1
## Pressing jump slightly before landing still triggers a jump on touchdown.
@export var jump_buffer_time := 0.12

@export_group("Respawn")
## Falling below this world Y sends the player back to the last platform they stood on.
@export var respawn_y := 820.0
## How long the player must stay on a platform before it becomes their respawn point.
@export var checkpoint_delay := 0.25

@onready var sprite: Sprite2D = $Sprite
@onready var camera: Camera2D = $Camera

var _spawn_position := Vector2.ZERO
var _respawn_position := Vector2.ZERO
var _ground_timer := 0.0
var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0
var _can_cut_jump := false


func _ready() -> void:
	_spawn_position = global_position
	_respawn_position = global_position


func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()

	# Timers for coyote time and jump buffering.
	_coyote_timer = coyote_time if on_floor else maxf(_coyote_timer - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

	# Horizontal movement.
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		var acceleration := ground_acceleration if on_floor else air_acceleration
		velocity.x = move_toward(velocity.x, direction * move_speed, acceleration * delta)
		sprite.flip_h = direction < 0.0
	else:
		var friction := ground_friction if on_floor else air_friction
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	# Jumping.
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		_can_cut_jump = true
	# Letting go of jump while still rising cuts the jump short (once).
	if _can_cut_jump:
		if velocity.y >= 0.0:
			_can_cut_jump = false
		elif not Input.is_action_pressed("jump"):
			velocity.y *= jump_cut_multiplier
			_can_cut_jump = false

	# Gravity.
	if not on_floor:
		var g := gravity * (fall_gravity_multiplier if velocity.y > 0.0 else 1.0)
		velocity.y = minf(velocity.y + g * delta, max_fall_speed)

	move_and_slide()

	# Remember the last platform we stood on for a moment, for forgiving falls.
	if is_on_floor():
		_ground_timer += delta
		if _ground_timer >= checkpoint_delay:
			_respawn_position = global_position
	else:
		_ground_timer = 0.0

	# R restarts from the very beginning; falling out of the level retries the last platform.
	if Input.is_physical_key_pressed(KEY_R):
		respawn(true)
	elif global_position.y > respawn_y:
		respawn(false)


## Teleports back to the spawn point (to_start = true) or the last safe platform.
func respawn(to_start: bool = false) -> void:
	global_position = _spawn_position if to_start else _respawn_position
	velocity = Vector2.ZERO
	_ground_timer = 0.0
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_can_cut_jump = false
	if camera:
		camera.reset_smoothing()
