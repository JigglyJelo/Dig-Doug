extends CharacterBody2D
class_name Player

const SPEED: float = 200.0
const JUMP_VELOCITY: float = -400.0
const GRAVITY: float = 1000.0
const BREAK_RANGE: float = 96.0
const MAX_POSITIONS: int = 1000

# Jump control
const COYOTE_TIME: float = 0.1  # seconds
const JUMP_BUFFER_TIME: float = 0.1

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var is_jump_pressed: bool = false

var tile_layer: TileMapLayer
var positions: Array[Vector2i] = []
var last_tile_pos: Vector2i = Vector2i(-9999, -9999)

@export var stamina_loss_per_block : int = 5
var stamina : int = 100: set = update_stamina_bar

var gold: int = 0: set = add_gold
var keys: int = 1

var obtained_chest : bool = false

func _ready() -> void:
	tile_layer = Global.world.tile_map

func _physics_process(delta: float) -> void:
	# === Gravity ===
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		coyote_timer -= delta
	else:
		coyote_timer = COYOTE_TIME  # Reset coyote time when grounded

	# === Jump Buffer ===
	if Input.is_action_just_pressed("Jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0.0  # Consume buffer
		coyote_timer = 0.0       # Prevent double jump

	# === Variable jump height ===
	if Input.is_action_just_released("Jump") and velocity.y < 0.0:
		velocity.y *= 0.5  # Reduce upward speed on release

	# === Horizontal movement ===
	var direction: float = Input.get_action_strength("Move Right") - Input.get_action_strength("Move Left")
	velocity.x = direction * SPEED

	# === Click to break tiles ===
	if Input.is_action_just_pressed("Left Click"):
		clicked()

	move_and_slide()
	track_tile_position()

	# Decrease jump buffer timer
	if jump_buffer_timer > 0.0:
		jump_buffer_timer -= delta

func clicked() -> void:
	if stamina <= 0:
		return

	var mouse_pos: Vector2 = get_global_mouse_position()
	if mouse_pos.distance_squared_to(global_position) > BREAK_RANGE * BREAK_RANGE:
		return
	var cell: Vector2i = tile_layer.local_to_map(tile_layer.to_local(mouse_pos))
	if tile_layer.get_cell_tile_data(cell) == null:
		return
	if is_surrounded(cell):
		return
	tile_layer.erase_cell(cell)
	stamina -= stamina_loss_per_block

func is_surrounded(cell: Vector2i) -> bool:
	var directions: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(-1, 0),
		Vector2i(0, 1), Vector2i(0, -1)
	]
	for offset in directions:
		var neighbor: Vector2i = cell + offset
		if tile_layer.get_cell_tile_data(neighbor) == null:
			return false
	return true

func track_tile_position() -> void:
	var current_tile: Vector2i = tile_layer.local_to_map(tile_layer.to_local(global_position))
	if current_tile != last_tile_pos:
		positions.push_back(current_tile)
		last_tile_pos = current_tile
		if positions.size() > MAX_POSITIONS:
			positions.pop_front()

func update_stamina_bar(new_stamina_value : int):
	stamina = new_stamina_value
	Global.hud.stamina_progress_bar.value = stamina
	if stamina <= 0:
		player_death()
		
func add_gold(gold_increase: int):
	gold += gold_increase
	Global.hud.gold_text.text = str(gold)+"G"
	
func add_key() -> void:
	keys += 1
	Global.hud.key_text.text = "Keys: " + str(keys)
	
func key_used() -> void:
	keys -= 1
	Global.hud.key_text.text = "Keys: " + str(keys)

func reset_stamina_at_surface(new_stamina : int = 100):
	stamina = new_stamina
	obtained_chest = false
	print("reached the surface")

func player_death():
	#do death logic
	pass
	#stamina = 100
