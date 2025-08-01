extends CanvasLayer
class_name HUD

var stamina_progress_bar  : ProgressBar
var jetpack_bar           : ProgressBar
var gold_text             : Label
var key_text              : Label
var pickaxe_strength_text : Label
var pickaxe_shard_text    : Label
var inventory_slot_selected: int: set = update_selected_slot
var inventory_slots       : Array[InventorySlot]

func _ready() -> void:
	stamina_progress_bar = $ProgressBar
	jetpack_bar = $JetpackBar
	gold_text = $GoldText
	key_text = $KeyText
	pickaxe_strength_text = $PickaxeStrengthText
	pickaxe_shard_text    = $PickaxeShardText
	for node in $InventorySlots.get_children():
		if node is InventorySlot:
			inventory_slots.append(node)
	inventory_slot_selected = 0
	Global.hud = self

func update_selected_slot(new_slot: int) -> void:
	inventory_slot_selected = new_slot
	for i in range(inventory_slots.size()):
		inventory_slots[i].selected = i == inventory_slot_selected
