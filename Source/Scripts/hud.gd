extends CanvasLayer
class_name HUD

var stamina_progress_bar  : ProgressBar
var jetpack_bar           : ProgressBar
var gold_text             : Label
var pickaxe_shard_text    : Label
var inventory_slot_selected: int: set = update_selected_slot
var inventory_slots       : Array[InventorySlot]
var pickaxe_head
var pause_menu : CanvasLayer
func _ready() -> void:
	stamina_progress_bar = $ProgressBar
	jetpack_bar = $JetpackBar
	gold_text = $GoldText
	pickaxe_shard_text    = $PickaxeShardText
	pickaxe_head = $InventorySlots/PickaxeSlot/Background/Icon/PickaxeHead
	for node in $InventorySlots.get_children():
		if node is InventorySlot:
			inventory_slots.append(node)
	inventory_slot_selected = 0
	Global.hud = self

func update_selected_slot(new_slot: int) -> void:
	var total := inventory_slots.size()
	if total == 0:
		return

	# Wrap around logic
	if new_slot < 0:
		new_slot = total - 1
	elif new_slot >= total:
		new_slot = 0

	inventory_slot_selected = new_slot

	for i in range(total):
		inventory_slots[i].selected = (i == inventory_slot_selected)
	if Global.player != null:
		Global.player.pickaxe_sprite.visible = inventory_slot_selected == 0
		Global.player.held_ladder.visible = inventory_slot_selected == 1 and Global.player.ladders > 0
		Global.player.held_platform.visible = inventory_slot_selected == 2 and Global.player.platforms > 0
		Global.player.held_dynamite.visible = inventory_slot_selected == 3 and Global.player.dynamite > 0

func start_pause() -> void:
	pause_menu = load("res://Source/Scenes/Interfaces/pause_interface.tscn").instantiate()
	hide()
	pause_menu.visible = true
	add_child(pause_menu)
	get_tree().paused = true

func end_pause() -> void:
	show()
	pause_menu.call_deferred("queue_free")
		
		
