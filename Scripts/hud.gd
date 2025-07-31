extends CanvasLayer
class_name HUD

var stamina_progress_bar: ProgressBar
var gold_text: Label
var key_text: Label

func _ready() -> void:
	stamina_progress_bar = $ProgressBar
	gold_text = $GoldText
	key_text = $KeyText
	Global.hud = self
