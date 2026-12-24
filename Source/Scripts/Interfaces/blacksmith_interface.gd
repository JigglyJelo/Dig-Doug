extends Interface

func _ready() -> void:
	super._ready()
	$PromptLabel.text = "You can upgrade your pickaxe here with those gems you found." if Global.player.pickaxe_shards >= Global.player.pickaxe_shards_needed_to_upgrade else "You do not have enough gems.\nI suggest you go dig for chests Doug"
	$ProgressLabel.text = str(Global.player.pickaxe_shards) + "/" + str(Global.player.pickaxe_shards_needed_to_upgrade) + " Gems"
	$UpgradeButton.disabled = Global.player.pickaxe_shards < Global.player.pickaxe_shards_needed_to_upgrade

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
			const PICK_COLOR_ZERO: Color = Color8(255,255,255,255)
			Global.hud.pickaxe_head.self_modulate = PICK_COLOR_ZERO
			Player.player_node.pick_top.self_modulate = PICK_COLOR_ZERO
		1:
			const PICK_COLOR_ONE: Color = Color8(255,255,9,255)
			Global.hud.pickaxe_head.self_modulate = PICK_COLOR_ONE
			Player.player_node.pick_top.self_modulate = PICK_COLOR_ONE
		2:
			var PICK_COLOR_TWO: Color = Color8(0,255,255,255)
			Global.hud.pickaxe_head.self_modulate = PICK_COLOR_TWO
			Player.player_node.pick_top.self_modulate = PICK_COLOR_TWO
		3:
			const PICK_COLOR_THREE: Color = Color8(0,0,0,255)
			Global.hud.pickaxe_head.self_modulate = PICK_COLOR_THREE
			Player.player_node.pick_top.self_modulate = PICK_COLOR_THREE
