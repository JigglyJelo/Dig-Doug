extends CharacterBody2D
class_name Player

const JUMP_VELOCITIES: Array[float] = [-300,-364,-400,-440,-480, -504]
const MOVEMENT_SPEEDS: Array[float] = [175, 190, 225, 240, 265, 275]
const GRAVITY: float = 1000.0
const TERMINAL_VELOCITY = GRAVITY * 2
const BASE_JETPACK_FUEL: float = 15.0  # Starting fuel at level 1
const JETPACK_FUEL_PER_LEVEL: float = 15.0  # Additional fuel per level
const JETPACK_CONSUMPTION_RATE: float = 30.0
const JETPACK_RECHARGE_RATE: float = 15.0
const JETPACK_FORCE: float = -400.0
const SPAWN_POINT: Vector2 = Vector2(864, -128-1)
var BASE_BREAK_RANGE: float = 54
var break_range: float = BASE_BREAK_RANGE
const MAX_POSITIONS: int = 1000
const MAX_JETPACK_ASCENT_SPEED: float = -225.0
const COYOTE_TIME: float = 0.1
const JUMP_BUFFER_TIME: float = 0.1
const WALL_SLIDE_MAX_SPEED : float = 100.0
const WALL_JUMP_VELOCITY : Vector2 = Vector2(200, -400)
const WALL_JUMP_LOCK_TIME : float = 0.15
const CAN_WALL_JUMP : bool = true #const to debug test if we want wall-jumping or not
const JUMP_SQUASH_X := 1.25
const JUMP_SQUASH_Y := 0.75
const JUMP_STRETCH_X := 0.80
const JUMP_STRETCH_Y := 1.20

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var wall_jump_timer : float = 0.0
var was_in_air: bool = false
var has_jumped: bool = false
var jump_was_released_after_jump: bool = false
var jetpack_started: bool = false
var player_controllable: bool = true

var is_using_jetpack: bool = false
var jetpack_fuel: float = 0.0: set = update_jetpack_bar

var last_wall_normal_x : float = 0.0

var vertical_velocity: float = 0.0
var tile_layer: TileMapLayer

func get_max_jetpack_fuel() -> float:
	return BASE_JETPACK_FUEL + float(jetpack_level - 1) * JETPACK_FUEL_PER_LEVEL
const BASE_STAMINA_LOSS_PER_BLOCK: float = 2
var max_stamina: float = 100: set = update_max_stamina
var stamina : float = max_stamina: set = update_stamina_bar

# Upgrades
var stamina_level: int = 0: set = upgrade_stamina_level
var mining_range_level: int = 0: set = upgrade_mining_range_level
var mobility_level: int = 0: set = upgrade_mobility_level
var can_run: bool = false
var jetpack_level: int = 0
var compass_level: int = 0

var gold: int = 1111110: set = set_gold
var ladders: int = 10: set = update_ladder_count
var platforms: int = 10: set = update_platform_count
var dynamite: int = 3: set = update_dynamite_count

var ladders_array: Array[Node2D]
var platforms_array: Array[Node2D]

var pickaxe_shards_needed_to_upgrade: int = 3
var pickaxe_shards: int = 0: set = update_shard_hud
var pickaxe_strength: int = 0: set = update_strength_hud
const MAX_PICK: int = 3

@onready var pick_top: Sprite2D = $Pickaxe/PickTop
@onready var pickaxe_sprite: Sprite2D = $Pickaxe
@onready var pickaxe_x: float = pickaxe_sprite.position.x
@onready var pickaxe_offset_x: float = pickaxe_sprite.offset.x
@onready var held_ladder: Sprite2D = $Ladder
@onready var held_ladder_x: float = held_ladder.position.x
@onready var held_ladder_offset_x: float = held_ladder.offset.x
@onready var held_platform: Sprite2D = $Platform
@onready var held_platform_x: float = held_platform.position.x
@onready var held_platform_offset_x: float = held_platform.offset.x
@onready var held_dynamite: Sprite2D = $Dynamite
@onready var held_dynamite_x: float = held_dynamite.position.x
@onready var held_dynamite_offset_x: float = held_dynamite.offset.x
var swing_tween: Tween
var jump_tween: Tween

# Ladder climbing
const LADDER_REACH := Vector2(16, 20)
var on_ladder: bool = false
var camera_move_speed: float = 200.0
var camera_offset: Vector2 = Vector2.ZERO
@onready var body: Sprite2D = $Body
@onready var hat: Sprite2D = $Hat
@onready var arrow: Sprite2D = $Arrow
@onready var jetpack_sprite: AnimatedSprite2D = $Jetpack
@onready var jetpack_sprite_x: float = jetpack_sprite.position.x

func _ready() -> void:
	global_position = SPAWN_POINT
	tile_layer = Global.world.tile_map
	Global.hud.inventory_slots[1].counter.text = str(ladders)
	Global.hud.inventory_slots[2].counter.text = str(platforms)
	Global.hud.inventory_slots[3].counter.text = str(dynamite)

func swing(sprite_swung: Sprite2D, wind_up: float, strike: float) -> void:
	if swing_tween:
		swing_tween.kill()
		sprite_swung.rotation_degrees = 0

	var dir := -1.0 if hat.flip_h else 1.0
	sprite_swung.rotation_degrees = 0.0
	swing_tween = create_tween()

	# wind up
	swing_tween.tween_property(sprite_swung, "rotation_degrees", wind_up * dir, 0.07)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# strike
	swing_tween.tween_property(sprite_swung, "rotation_degrees", strike * dir, 0.06)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# impact pausewall_jump_enabled
	swing_tween.tween_interval(0.04)
	# recover
	swing_tween.tween_property(sprite_swung, "rotation_degrees", 0.0, 0.1)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func handle_camera_movement(delta: float) -> void:
	var cam_input := Input.get_vector("CameraLeft", "CameraRight", "CameraUp", "CameraDown")
	if cam_input != Vector2.ZERO:
		camera_offset += cam_input * camera_move_speed * delta
		$Camera2D.offset = camera_offset
	if Input.is_action_just_pressed("DEBUGCameraZoomOut") and OS.is_debug_build():
		$Camera2D.zoom *= .1
	if Input.is_action_just_pressed("DEBUGCameraZoomIn") and OS.is_debug_build():
		$Camera2D.zoom *= 10
func _physics_process(delta: float) -> void:
	handle_camera_movement(delta)
	if not player_controllable:
		return
	if wall_jump_timer > 0.0:
		wall_jump_timer -= delta
	if is_on_wall_only():
		last_wall_normal_x = get_wall_normal().x

	on_ladder = is_touching_ladder()

	if Input.is_action_just_pressed("Escape") and player_controllable:
		Global.hud.start_pause()

	var jump_pressed := Input.is_action_pressed("Jump")
	var jump_just_pressed := Input.is_action_just_pressed("Jump")
	var jump_just_released := Input.is_action_just_released("Jump")

	if not is_on_floor():
		coyote_timer -= delta
		was_in_air = true
		vertical_velocity = velocity.y
	else:
		if was_in_air:
			print("Landing velocity:", vertical_velocity)
			handle_fall_damage(vertical_velocity)
			play_jump_land(vertical_velocity)
			has_jumped = false
			jump_was_released_after_jump = false
			jetpack_started = false
		was_in_air = false
		coyote_timer = COYOTE_TIME

	if jump_just_pressed:
		jump_buffer_timer = JUMP_BUFFER_TIME
	
	var is_wall_sliding : bool = (CAN_WALL_JUMP and not is_on_floor() and not on_ladder and not is_using_jetpack and is_on_wall() and velocity.y > 0.0)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0 and not on_ladder:
		velocity.y = JUMP_VELOCITIES[mobility_level]
		jump_buffer_timer = 0.0
		has_jumped = true
		jump_was_released_after_jump = false
		jetpack_started = false
		coyote_timer = 0.0
		play_jump_start()
	elif CAN_WALL_JUMP and jump_buffer_timer > 0.0 and not is_on_floor() and not on_ladder and is_on_wall():
		var wall_normal := get_wall_normal()
		var push_dir := wall_normal.x if absf(wall_normal.x) > 0.01 else last_wall_normal_x
		if push_dir == 0.0:
			push_dir = -1.0 if hat.flip_h else 1.0
		velocity.x = push_dir * WALL_JUMP_VELOCITY.x
		velocity.y = minf(WALL_JUMP_VELOCITY.y, JUMP_VELOCITIES[mobility_level])
		wall_jump_timer = WALL_JUMP_LOCK_TIME
		jump_buffer_timer = 0.0
		has_jumped = true
		jump_was_released_after_jump = false
		jetpack_started = false

	if has_jumped and jump_just_released:
		jump_was_released_after_jump = true

	var released_or_fell_off := jump_was_released_after_jump or (!has_jumped and !is_on_floor())

	var can_jetpack := (
		jetpack_level > 0 and
		!is_on_floor() and
		jump_pressed and
		released_or_fell_off and
		!jetpack_started and
		jetpack_fuel > 0.0
	)
	if can_jetpack:
		jetpack_started = true

	is_using_jetpack = false

	if jetpack_started and jump_pressed and jetpack_fuel > 0.0:
		is_using_jetpack = true
		if jetpack_sprite.animation != "flight":
			jetpack_sprite.play("flight")
		velocity.y += JETPACK_FORCE * delta
		if velocity.y < MAX_JETPACK_ASCENT_SPEED:
			velocity.y = MAX_JETPACK_ASCENT_SPEED
		update_jetpack_bar(jetpack_fuel - JETPACK_CONSUMPTION_RATE * delta)
	else:
		if jetpack_sprite.animation != "default":
			jetpack_sprite.play("default")
		if is_on_floor():
			var max_fuel: float = get_max_jetpack_fuel()
			if jetpack_fuel < max_fuel:
				update_jetpack_bar(jetpack_fuel + JETPACK_RECHARGE_RATE * delta)

	if on_ladder:
		velocity.y = 0.0
		if Input.is_action_pressed("Up"):
			velocity.y = -MOVEMENT_SPEEDS[0]
		elif Input.is_action_pressed("Down"):
			velocity.y = MOVEMENT_SPEEDS[0]
	else:
		if not is_on_floor() and not is_using_jetpack:
			velocity.y += GRAVITY * delta

	if velocity.y > TERMINAL_VELOCITY:
		velocity.y = TERMINAL_VELOCITY
	
	if is_wall_sliding and velocity.y > WALL_SLIDE_MAX_SPEED:
		velocity.y = WALL_SLIDE_MAX_SPEED

	if jump_just_released and velocity.y < 0.0 and !jetpack_started:
		velocity.y *= 0.5

	var speed: float = MOVEMENT_SPEEDS[mobility_level]
	var direction := 0.0

	if Input.is_action_pressed("Move Left"):
		direction = -1.0
	elif Input.is_action_pressed("Move Right"):
		direction = 1.0

	if wall_jump_timer <= 0.0:
		if direction != 0.0:
			if velocity.x * direction < -speed / 2:
				velocity.x = -direction * speed / 2
			velocity.x = clamp(velocity.x + direction * speed * 0.1, -speed, speed)
		else:
			velocity.x = move_toward(velocity.x, 0, speed * 0.1)
	
	if Input.is_action_pressed("Down"):
		drop_through()

	if Input.is_action_just_released("Scroll Up"):
		Global.hud.inventory_slot_selected += 1
	elif Input.is_action_just_released("Scroll Down"):
		Global.hud.inventory_slot_selected -= 1
	
	if Input.is_action_just_pressed("One"): Global.hud.inventory_slot_selected = 0
	elif Input.is_action_just_pressed("Two"): Global.hud.inventory_slot_selected = 1
	elif Input.is_action_just_pressed("Three"): Global.hud.inventory_slot_selected = 2
	elif Input.is_action_just_pressed("Four"): Global.hud.inventory_slot_selected = 3
	if Input.is_action_just_pressed("Left Click"):
		match Global.hud.inventory_slot_selected:
			0:
				pickaxe_click()
			1:
				if ladders > 0:
					place_ladder()
			2:
				if platforms > 0:
					place_platform()
			3:
				if dynamite > 0:
					place_dynamite()
	move_and_slide()

	if jump_buffer_timer > 0.0:
		jump_buffer_timer -= delta
	#Flip player visuals
	if velocity.x != 0:
		var left := velocity.x < 0
		if left != hat.flip_h and swing_tween:
			swing_tween.kill()
			pickaxe_sprite.rotation = 0
			held_dynamite.rotation = 0
			held_platform.rotation = 0
			held_ladder.rotation = 0
		body.flip_h = left
		hat.flip_h = left
		pickaxe_sprite.flip_h = left
		pick_top.flip_h = left
		jetpack_sprite.flip_h = left
		held_ladder.flip_h = left
		held_platform.flip_h = left
		held_dynamite.flip_h = left
		var side := -1.0 if left else 1.0
		pickaxe_sprite.position.x = pickaxe_x * side
		pickaxe_sprite.offset.x = pickaxe_offset_x * side
		pick_top.offset.x = pickaxe_offset_x * side
		held_ladder.position.x = held_ladder_x * side
		held_ladder.offset.x = held_ladder_offset_x * side
		held_platform.position.x = held_platform_x * side
		held_platform.offset.x = held_platform_offset_x * side
		held_dynamite.position.x = held_dynamite_x * side
		held_dynamite.offset.x = held_dynamite_offset_x * side
		jetpack_sprite.position.x = jetpack_sprite_x * side
	arrow_point_to_nearest_chest()

func is_touching_ladder() -> bool:
	for ladder in ladders_array:
		var gap: Vector2 = (ladder.global_position - global_position).abs()
		if gap.x < LADDER_REACH.x and gap.y < LADDER_REACH.y:
			return true
	return false

const ONEWAY_LAYER = 2
func drop_through():
	set_collision_mask_value(ONEWAY_LAYER, false)
	await get_tree().create_timer(0.2).timeout
	set_collision_mask_value(ONEWAY_LAYER, true)

# -- Tile breaking and placing --

func is_block_within_range(cell_world_pos: Vector2) -> bool:
	return cell_world_pos.distance_squared_to(global_position) <= break_range * break_range

func pickaxe_click() -> void:
	if stamina <= BASE_STAMINA_LOSS_PER_BLOCK:
		return
	swing(pickaxe_sprite,-4,110)
	var mouse_pos: Vector2 = get_global_mouse_position()
	var cell: Vector2i = tile_layer.local_to_map(tile_layer.to_local(mouse_pos))
	var ore: Vector2i = Global.world.ores.local_to_map(Global.world.ores.to_local(mouse_pos))
	var cell_world_pos: Vector2 = tile_layer.to_global(tile_layer.map_to_local(cell))

	if not is_block_within_range(cell_world_pos):
		return

	for ladder in ladders_array:
		if ladder.position.distance_to(cell_world_pos) < 1.0:
			ladders_array.erase(ladder)
			ladder.queue_free()
			return

	for platform in platforms_array:
		if platform.position.distance_to(cell_world_pos) < 1.0:
			platforms_array.erase(platform)
			platform.queue_free()
			return

	if tile_layer.get_cell_tile_data(cell) == null:
		return

	var cella := tile_layer.local_to_map(tile_layer.to_local(get_global_mouse_position()))
	var source := tile_layer.get_cell_source_id(cell)
	print("Tile at", cella, "has source ID:", source)

	if is_surrounded(cell):
		return
	if tile_layer.get_cell_source_id(cell) > pickaxe_strength:
		return

	tile_layer.erase_cell(cell)
	if Global.world.ores.get_cell_tile_data(ore) == null:
		gold += 1
	elif pickaxe_strength >= Global.world.ores.get_cell_source_id(ore):
		if Global.world.ores.get_cell_source_id(ore) == World.GOLD_ORE_SOURCE_ID:
			gold += World.get_gold_value(cell)
		Global.world.ores.erase_cell(ore)
	stamina -= BASE_STAMINA_LOSS_PER_BLOCK

func place_ladder() -> void:
	var mouse_pos: Vector2 = get_global_mouse_position()
	var cell: Vector2i = tile_layer.local_to_map(tile_layer.to_local(mouse_pos))
	var cell_world_pos: Vector2 = tile_layer.to_global(tile_layer.map_to_local(cell))

	if not is_block_within_range(cell_world_pos):
		return
	if tile_layer.get_cell_tile_data(cell) != null:
		return
	for node in ladders_array:
		if node.position.distance_to(cell_world_pos) < 1.0:
			return
	swing(held_ladder,-4,75)
	var ladder: Node2D = load("res://Source/Scenes/ladder.tscn").instantiate()
	ladder.global_position = cell_world_pos
	ladders_array.push_back(ladder)
	tile_layer.get_parent().add_child(ladder)
	ladders -= 1
	if ladders <= 0:
		held_ladder.visible = false

func place_platform() -> void:
	var mouse_pos: Vector2 = get_global_mouse_position()
	var cell: Vector2i = tile_layer.local_to_map(tile_layer.to_local(mouse_pos))
	var cell_world_pos: Vector2 = tile_layer.to_global(tile_layer.map_to_local(cell))

	if not is_block_within_range(cell_world_pos):
		return
	if tile_layer.get_cell_tile_data(cell) != null:
		return
	for node in platforms_array:
		if node.position.distance_to(cell_world_pos) < 1.0:
			return
	swing(held_platform,-4,75)
	var platform: Node2D = load("res://Source/Scenes/platform.tscn").instantiate()
	platform.global_position = cell_world_pos
	platforms_array.push_back(platform)
	tile_layer.get_parent().add_child(platform)
	platforms -= 1
	if platforms <= 0:
		held_platform.visible = false

func place_dynamite() -> void:
	swing(held_dynamite,-4,75)
	var new_dynamite: RigidBody2D = load("res://Source/Scenes/dynamite.tscn").instantiate()
	new_dynamite.linear_velocity = ((get_global_mouse_position() - Global.player.global_position) * 3.0).limit_length(800)
	new_dynamite.global_position = global_position
	tile_layer.get_parent().add_child(new_dynamite)
	dynamite -= 1
	if dynamite <= 0:
		held_dynamite.visible = false
	
func update_platform_count(new_platform_count: int) -> void:
	platforms = new_platform_count
	Global.hud.inventory_slots[2].counter.text = str(platforms)

func arrow_point_to_nearest_chest() -> void:
	var closest_chest : Vector2i = Vector2i(10000, 10000)
	var min_distance_sq : float = INF

	var player_position_vec2 : Vector2 = Global.world.tile_map.local_to_map(Global.world.tile_map.to_local(global_position))
	var player_position_vec2i : Vector2i = Vector2i(round(player_position_vec2.x), round(player_position_vec2.y))

	if Global.world.chest_positions.is_empty():
		print("No chests found in the world.")
		arrow.visible = false
		return

	for chest_pos in Global.world.chest_positions:
		var current_distance_sq : float = player_position_vec2i.distance_squared_to(chest_pos)

		if current_distance_sq < min_distance_sq:
			min_distance_sq = current_distance_sq
			closest_chest = chest_pos
	
	var closest_chest_vec2 : Vector2 = Vector2(closest_chest)
	var direction_to_chest : Vector2 = (closest_chest_vec2 - player_position_vec2).normalized()
	
	var target_angle : float = direction_to_chest.angle()
	
	arrow.rotation = target_angle + deg_to_rad(90)


func update_ladder_count(new_ladder_count: int) -> void:
	ladders = new_ladder_count
	Global.hud.inventory_slots[1].counter.text = str(ladders)

func update_dynamite_count(new_dynamite_count: int) -> void:
	dynamite = new_dynamite_count
	Global.hud.inventory_slots[3].counter.text = str(dynamite)

func is_surrounded(cell: Vector2i) -> bool:
	var directions = [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]
	for offset in directions:
		var neighbor = cell + offset
		if tile_layer.get_cell_tile_data(neighbor) == null:
			return false
	return true

func update_max_stamina(new_max: float) -> void:
	max_stamina = new_max
	Global.hud.stamina_progress_bar.max_value = max_stamina
	stamina = max_stamina

func update_stamina_bar(new_stamina: float) -> void:
	stamina = new_stamina
	Global.hud.stamina_progress_bar.value = stamina
	Global.hud.stamina_progress_bar.max_value = max_stamina
	if stamina <= 0:
		player_death()

func update_jetpack_bar(new_fuel: float) -> void:
	var max_fuel: float = get_max_jetpack_fuel()
	jetpack_fuel = clamp(new_fuel, 0.0, max_fuel)
	Global.hud.jetpack_bar.max_value = max_fuel
	Global.hud.jetpack_bar.value = jetpack_fuel

func set_gold(new_gold: int) -> void:
	gold = new_gold
	Global.hud.gold_text.text = str(gold) + "G"

func update_shard_hud(new_shards: int) -> void:
	pickaxe_shards = new_shards
	Global.hud.pickaxe_shard_text.text = "Pickaxe Gems: " + str(pickaxe_shards)

func update_strength_hud(new_strength: int) -> void:
	pickaxe_strength = new_strength
	
func upgrade_mobility_level(_new_mobility_level : int) -> void:
	mobility_level += 1
	print("Mobility Level is now " + str(stamina_level))

func upgrade_stamina_level(_new_stamina_level : int) -> void:
	stamina_level += 1
	max_stamina = 100 + stamina_level * 10
	print("Stamaina Level is now " + str(stamina_level))

func upgrade_mining_range_level(_new_mining_level : int ) -> void:
	mining_range_level += 1
	var range_distance_increase := 0
	match mining_range_level:
		1:
			range_distance_increase = 32
		2:
			range_distance_increase = 64
		3:
			range_distance_increase = 100
		4:
			range_distance_increase = 168
		5:
			range_distance_increase = 400
		
	break_range = BASE_BREAK_RANGE + range_distance_increase
	print("Mining Level is now " + str(mining_range_level))

func handle_fall_damage(falling_velocity: float) -> void:
	const THRESHOLD: float = 600.0
	if falling_velocity > THRESHOLD:
		stamina -= int(((falling_velocity - THRESHOLD) / (TERMINAL_VELOCITY - THRESHOLD)) * 100)
		print("Fall damage taken:", stamina, "Velocity:", falling_velocity)

func player_death() -> void:
	print("you have died!")
	Global.world.add_child(load("res://Source/Scenes/Interfaces/death_interface.tscn").instantiate())
	stamina = max_stamina
	Global.world.reset_chests()
	Global.music.play_song(Music.MusicEnum.None)
	gold /= 2

func player_respawn() -> void:
	Global.player.get_node("Camera2D").position = Vector2.ZERO
	global_position = SPAWN_POINT
	velocity = Vector2.ZERO
	Global.music.play_song(Music.MusicEnum.Spawn)

func get_held_visual() -> Node2D:
	match Global.hud.inventory_slot_selected:
		0:
			return pickaxe_sprite
		1:
			return held_ladder if ladders > 0 else null
		2:
			return held_platform if platforms > 0 else null
		3:
			return held_dynamite if dynamite > 0 else null
		_:
			return null


func play_jump_start() -> void:
	if jump_tween and jump_tween.is_valid(): jump_tween.kill()

	var held := get_held_visual()
	var squash_vec := Vector2(JUMP_SQUASH_X, JUMP_SQUASH_Y)
	var stretch_vec := Vector2(JUMP_STRETCH_X, JUMP_STRETCH_Y)

	body.scale = squash_vec
	hat.scale = squash_vec
	if held != null: held.scale = squash_vec

	jump_tween = create_tween()
	jump_tween.set_parallel(true)
	jump_tween.tween_property(body, "scale", stretch_vec, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	jump_tween.tween_property(hat, "scale", stretch_vec, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if held != null: jump_tween.tween_property(held, "scale", stretch_vec, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	jump_tween.set_parallel(false)
	jump_tween.tween_interval(0.08)
	jump_tween.set_parallel(true)
	jump_tween.tween_property(body, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	jump_tween.tween_property(hat, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if held != null: jump_tween.tween_property(held, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func play_jump_land(impact_speed: float = 300.0) -> void:
	if jump_tween and jump_tween.is_valid(): jump_tween.kill()

	const MIN_SPEED := 150.0
	const MAX_SPEED := TERMINAL_VELOCITY
	var t_ratio := clampf((impact_speed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED), 0.0, 1.0)
	var squash_vec := Vector2(lerpf(1.08, 1.45, t_ratio), lerpf(0.92, 0.58, t_ratio))
	var duration := lerpf(0.10, 0.24, t_ratio)
	var held := get_held_visual()

	body.scale = squash_vec
	hat.scale = squash_vec
	if held != null: held.scale = squash_vec

	jump_tween = create_tween()
	jump_tween.set_parallel(true)
	jump_tween.tween_property(body, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	jump_tween.tween_property(hat, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if held != null: jump_tween.tween_property(held, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
