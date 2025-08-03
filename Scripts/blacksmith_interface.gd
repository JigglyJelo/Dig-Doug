extends CanvasLayer

func _ready() -> void:
	$PromptLabel.text = "You can upgrade your pickaxe here with those gems you found." if Global.player.pickaxe_shards >= Global.player.pickaxe_shards_needed_to_upgrade else "You do not have enough gems.\nI suggest you go dig for chests Doug"
	$ProgressLabel.text = str(Global.player.pickaxe_shards) + "/" + str(Global.player.pickaxe_shards_needed_to_upgrade) + " Gems"
	$UpgradeButton.disabled = Global.player.pickaxe_shards < Global.player.pickaxe_shards_needed_to_upgrade

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Escape"):
		_on_close_button_pressed()

func _on_close_button_pressed() -> void:
	Global.player.player_controllable = true
	queue_free()

func _on_upgrade_button_pressed() -> void:
	if Global.player.pickaxe_shards >= Global.player.pickaxe_shards_needed_to_upgrade:
		Global.player.pickaxe_shards = 0
		print("Player has upgraded their pickaxe!")
		Global.player.pickaxe_strength += 1
		Global.player.pickaxe_shards_needed_to_upgrade += 1
		upgrade_pickaxe_level_visual()
		Global.player.player_controllable = true
		queue_free()

func upgrade_pickaxe_level_visual() -> void:
	match Global.player.pickaxe_strength:
		0:
			Global.hud.pickaxe_head.self_modulate = Color8(255,255,255,255)
		1:
			Global.hud.pickaxe_head.self_modulate = Color8(255,255,9,255)
		2:
			Global.hud.pickaxe_head.self_modulate = Color8(0,255,255,255)
		3:
			Global.hud.pickaxe_head.self_modulate = Color8(0,0,0,255)
