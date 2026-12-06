extends CharacterBody2D

@export_category("Movement")
@export var speed: float = 400.0
@export var num_jumps: int = 2
@export var gravity_force: float = 65.0
@export var terminal_velocity: float = 500.0
@export var jump_force: float = -1000.0

@export_category("Wall Mounting")
@export var time_to_cling: float = 0.2
@export var wall_jump_multiplier: float = 5.0
@export var gravity_scale_cling: float = 0.9

# private variables

var _jumps: int = 0
var _drop_from_wall_time: float = 0.0
var _just_wall_jumped_time: float = 0.0
var _just_wall_jumped_dir: float = 0.0

func apply_gravity(gravity_scale: float) -> void:
  velocity.y = min(velocity.y + gravity_force * gravity_scale, terminal_velocity)

func jump() -> void:
  velocity.y = jump_force
  _jumps += 1

# This function is when attempting to jump while clinging to a wall
func jump_from_wall(direction: float) -> void:
  _drop_from_wall_time = 0
  velocity.y = jump_force
  velocity.x = direction * speed * wall_jump_multiplier
  _just_wall_jumped_time = 5.0
  _just_wall_jumped_dir = direction

func wall_mount() -> void:
  velocity.x = -get_wall_normal().x
  velocity.y = 0.0
  if Input.is_action_just_pressed("jump"):
    jump_from_wall(get_wall_normal().x)
  apply_gravity(gravity_scale_cling)

func _ready() -> void:
  pass
  
func _process(delta: float) -> void:
  var direction = Input.get_axis("move_left", "move_right")
  
  _drop_from_wall_time = max(_drop_from_wall_time - delta, 0.0)
  _just_wall_jumped_time = max(_just_wall_jumped_time - delta, 0.0)

  if _just_wall_jumped_time == 0.0:
    _just_wall_jumped_dir = 0

  if direction == 0:
    velocity.x *= 0.85
  elif direction < 0 and _just_wall_jumped_dir != direction:
    velocity.x = max(-speed, velocity.x + direction * speed)
  elif direction > 0:
    if _just_wall_jumped_time == 0 and _just_wall_jumped_dir != direction:
      velocity.x = min(velocity.x + direction * speed * 0.5, speed)
    else:
      velocity.x = min(velocity.x + direction * speed * 0.5, speed)

  if is_on_floor():
    _jumps = 0
    if Input.is_action_just_pressed("jump"):
      velocity.y = jump_force
  elif is_on_wall_only() and direction != get_wall_normal().x:
    wall_mount()
  else:
    if _jumps < num_jumps:
      if Input.is_action_just_pressed("jump"):
        jump()
    apply_gravity(1.0)

func _physics_process(_delta: float) -> void:
  move_and_slide()
