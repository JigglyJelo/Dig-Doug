extends CanvasLayer
class_name HUD

var stamina_progress_bar  : ProgressBar
var gold_text             : Label
var key_text              : Label
var pickaxe_strength_text : Label
var pickaxe_shard_text    : Label

func _ready() -> void:
	stamina_progress_bar = $ProgressBar
	gold_text = $GoldText
	key_text = $KeyText
	pickaxe_strength_text = $PickaxeStrengthText
	pickaxe_shard_text    = $PickaxeShardText
	Global.hud = self
