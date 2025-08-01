extends CharacterBody2D
class_name Player

const SPEED: float = 200.0
const JUMP_VELOCITY: float = -400.0
const GRAVITY: float = 1000.0
const BREAK_RANGE: float = 96.0
const MAX_POSITIONS: int = 1000
const TERMINAL_VELOCITY = GRAVITY * 2

# Jump control
const COYOTE_TIME: float = 0.1  # seconds
const JUMP_BUFFER_TIME: float = 0.1

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var is_jump_pressed: bool = false
var was_in_air: bool = false

var vertical_velocity : float

var tile_layer: TileMapLayer

@export var stamina_loss_per_block : int = 5
var stamina : int = 100: set = update_stamina_bar

var gold: int = 0: set = add_gold
var keys: int = 1
var pickaxe_shards   : int = 0: set = update_shard_hud
var pickaxe_strength : int = 1: set = update_strength_hud

var obtained_chest : bool = false

func _ready() -> void:
	tile_layer = Global.world.tile_map

func _physics_process(delta: float) -> void:


	# === Gravity ===
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		coyote_timer -= delta
		was_in_air = true
		vertical_velocity = velocity.y
	else:
		var just_landed: bool = is_on_floor() and was_in_air
		if just_landed:
			print(vertical_velocity)
			handle_fall_damage(vertical_velocity)
			vertical_velocity = 0
		was_in_air = false
		
		coyote_timer = COYOTE_TIME  # Reset coyote time when grounded

	if velocity.y > TERMINAL_VELOCITY:
		velocity.y = TERMINAL_VELOCITY

	# === Jump Buffer ===
	if Input.is_action_just_pressed("Jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0.0  # Consume buffer
		coyote_timer = 0.0	   # Prevent double jump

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

	# Decrease jump buffer timer
	if jump_buffer_timer > 0.0:
		jump_buffer_timer -= delta

func clicked() -> void:
	#print(tile_layer.tile_set.get_source_count())
	if stamina <= 0:
		return

	var mouse_pos: Vector2 = get_global_mouse_position()
	if mouse_pos.distance_squared_to(global_position) > BREAK_RANGE * BREAK_RANGE:
		return
	var cell: Vector2i = tile_layer.local_to_map(tile_layer.to_local(mouse_pos))
	var ore : Vector2i = Global.world.ores.local_to_map(Global.world.ores.to_local(mouse_pos))

	if tile_layer.get_cell_tile_data(cell) == null:
		return
	if is_surrounded(cell):
		return
	if tile_layer.get_cell_source_id(cell) > pickaxe_strength:
		return
	tile_layer.erase_cell(cell)
	if Global.world.ores.get_cell_tile_data(ore) != null and pickaxe_strength >= Global.world.ores.get_cell_source_id(ore):
		if Global.world.ores.get_cell_source_id(ore) == 1: gold += 1
		Global.world.ores.erase_cell(ore)
		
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

func update_stamina_bar(new_stamina_value : int):
	stamina = new_stamina_value
	Global.hud.stamina_progress_bar.value = stamina
	if stamina <= 0:
		player_death()
		
func add_gold(gold_increase: int):
	gold = gold_increase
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

func update_shard_hud(new_pickaxe_shards : int) -> void:
	pickaxe_shards = new_pickaxe_shards
	Global.hud.pickaxe_shard_text.text = "Shards: " + str(pickaxe_shards)

func update_strength_hud(new_strength_level : int) -> void:
	pickaxe_strength = new_strength_level
	Global.hud.pickaxe_strength_text.text = "Strength: " + str(pickaxe_strength)

#TODO: FIX
func handle_fall_damage(falling_velocity : float) -> void:
	if falling_velocity > TERMINAL_VELOCITY * 0.5:
		stamina -= int((falling_velocity / TERMINAL_VELOCITY) * 10)
		return
	

func player_death():
	#do death logic
	print("you have died!")
	#stamina = 100
