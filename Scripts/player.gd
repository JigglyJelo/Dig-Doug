extends CharacterBody2D
class_name Player

const SPEED: float = 200.0
const JUMP_VELOCITY: float = -400.0
const GRAVITY: float = 1000.0
const TERMINAL_VELOCITY = GRAVITY * 2
const MAX_JETPACK_FUEL: float = 100.0
const JETPACK_CONSUMPTION_RATE: float = 30.0
const JETPACK_RECHARGE_RATE: float = 15.0
const JETPACK_FORCE: float = -600.0

var break_range: float = 96.0
const MAX_POSITIONS: int = 1000

# Jump logic
const COYOTE_TIME: float = 0.1
const JUMP_BUFFER_TIME: float = 0.1
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var was_in_air: bool = false
var has_jumped: bool = false
var jump_was_released_after_jump: bool = false
var jetpack_started: bool = false
var has_double_jumped: bool = false
var player_controllable: bool = true

# Jetpack
var is_using_jetpack: bool = false
var jetpack_fuel: float = MAX_JETPACK_FUEL: set = update_jetpack_bar

# Movement & state
var vertical_velocity: float = 0.0  # SAVES velocity before landing
var tile_layer: TileMapLayer

@export var stamina_loss_per_block : int = 5
var stamina : int = 100: set = update_stamina_bar

var gold: int = 600: set = add_gold
var keys: int = 1
var ladders: int = 0
var platforms: int = 0
enum JUMP_UPGRADE {Single, Double, Jetpack}
var jump_upgrade: JUMP_UPGRADE = JUMP_UPGRADE.Single
var pickaxe_shards : int = 0: set = update_shard_hud
var pickaxe_strength : int = 1: set = update_strength_hud
var obtained_chest : bool = false

func _ready() -> void:
	tile_layer = Global.world.tile_map

func _physics_process(delta: float) -> void:
	var jump_pressed := Input.is_action_pressed("Jump")
	var jump_just_pressed := Input.is_action_just_pressed("Jump")
	var jump_just_released := Input.is_action_just_released("Jump")

	# Track coyote time and air state and save vertical velocity while in air
	if not is_on_floor():
		coyote_timer -= delta
		was_in_air = true
		vertical_velocity = velocity.y  # SAVE velocity before landing
	else:
		if was_in_air:
			print("Landing velocity:", vertical_velocity)
			handle_fall_damage(vertical_velocity)
			has_jumped = false
			jump_was_released_after_jump = false
			jetpack_started = false
			has_double_jumped = false
		was_in_air = false
		coyote_timer = COYOTE_TIME

	# === Input handling ===
	if jump_just_pressed:
		jump_buffer_timer = JUMP_BUFFER_TIME

	if jump_buffer_timer > 0.0:
		var can_jump := coyote_timer > 0.0 or (jump_upgrade == JUMP_UPGRADE.Double and not has_double_jumped)
		if can_jump:
			velocity.y = JUMP_VELOCITY
			jump_buffer_timer = 0.0
			has_jumped = true
			jump_was_released_after_jump = false
			jetpack_started = false
			if coyote_timer <= 0.0:
				has_double_jumped = true
			coyote_timer = 0.0

	# === Release tracking for jetpack trigger ===
	if has_jumped and jump_just_released:
		jump_was_released_after_jump = true

	# === Jetpack trigger logic ===
	var can_jetpack := (
		jump_upgrade == JUMP_UPGRADE.Jetpack and
		!is_on_floor() and
		jump_pressed and
		jump_was_released_after_jump and
		!jetpack_started and
		jetpack_fuel > 0.0
	)
	if can_jetpack:
		jetpack_started = true

	is_using_jetpack = false

	# === Jetpack use ===
	if jetpack_started and jump_pressed and jetpack_fuel > 0.0:
		is_using_jetpack = true
		velocity.y += JETPACK_FORCE * delta  # Apply upward force
		update_jetpack_bar(jetpack_fuel - JETPACK_CONSUMPTION_RATE * delta)
	else:
		if is_on_floor() and jetpack_fuel < MAX_JETPACK_FUEL:
			update_jetpack_bar(jetpack_fuel + JETPACK_RECHARGE_RATE * delta)

	# === Apply gravity only when not using jetpack ===
	if not is_on_floor() and not is_using_jetpack:
		velocity.y += GRAVITY * delta

	# Cap falling speed
	if velocity.y > TERMINAL_VELOCITY:
		velocity.y = TERMINAL_VELOCITY

	# Variable jump height (short hop)
	if jump_just_released and velocity.y < 0.0 and !jetpack_started:
		velocity.y *= 0.5

	# Horizontal movement
	var direction := Input.get_action_strength("Move Right") - Input.get_action_strength("Move Left")
	velocity.x = direction * SPEED

	if Input.is_action_just_pressed("Left Click"):
		clicked()

	move_and_slide()

	if jump_buffer_timer > 0.0:
		jump_buffer_timer -= delta

# -- Tile breaking --
func clicked() -> void:
	if stamina <= 0:
		return
	var mouse_pos: Vector2 = get_global_mouse_position()
	if mouse_pos.distance_squared_to(global_position) > break_range * break_range:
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
		if Global.world.ores.get_cell_source_id(ore) == 1:
			gold += 1
		Global.world.ores.erase_cell(ore)
	stamina -= stamina_loss_per_block

func is_surrounded(cell: Vector2i) -> bool:
	var directions = [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]
	for offset in directions:
		var neighbor = cell + offset
		if tile_layer.get_cell_tile_data(neighbor) == null:
			return false
	return true

# -- UI and state updates --
func update_stamina_bar(new_stamina: int):
	stamina = new_stamina
	Global.hud.stamina_progress_bar.value = stamina
	if stamina <= 0:
		player_death()

func update_jetpack_bar(new_fuel: float):
	jetpack_fuel = clamp(new_fuel, 0.0, MAX_JETPACK_FUEL)
	Global.hud.jetpack_bar.value = jetpack_fuel

func add_gold(gold_increase: int):
	gold = gold_increase
	Global.hud.gold_text.text = str(gold)+"G"

func add_key():
	keys += 1
	Global.hud.key_text.text = "Keys: " + str(keys)

func key_used():
	keys -= 1
	Global.hud.key_text.text = "Keys: " + str(keys)

func reset_stamina_at_surface(new_stamina: int = 100):
	stamina = new_stamina
	obtained_chest = false
	print("reached the surface")

func update_shard_hud(new_shards: int):
	pickaxe_shards = new_shards
	Global.hud.pickaxe_shard_text.text = "Shards: " + str(pickaxe_shards)

func update_strength_hud(new_strength: int):
	pickaxe_strength = new_strength
	Global.hud.pickaxe_strength_text.text = "Strength: " + str(pickaxe_strength)

func handle_fall_damage(falling_velocity: float):
	const THRESHOLD: float = 600.0
	if falling_velocity > THRESHOLD:
		stamina -= int(((falling_velocity - THRESHOLD) / (TERMINAL_VELOCITY - THRESHOLD)) * 100)
		print("Fall damage taken:", stamina, "Velocity:", falling_velocity)

func player_death():
	print("you have died!")
