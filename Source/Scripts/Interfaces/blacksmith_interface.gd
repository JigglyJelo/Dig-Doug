extends Interface

func _ready() -> void:
	super._ready()
	if Global.player.pickaxe_strength < Player.MAX_PICK:
		$PromptLabel.text = "I can upgrade your pick here with those gems you found." if Global.player.pickaxe_shards >= Global.player.pickaxe_shards_needed_to_upgrade else "I suggest you go and dig Doug.\nGo find some treasure and I'll improve that pick of yours."
		$ProgressLabel.text = str(Global.player.pickaxe_shards) + "/" + str(Global.player.pickaxe_shards_needed_to_upgrade) + " Gems"
		$UpgradeButton.disabled = Global.player.pickaxe_shards < Global.player.pickaxe_shards_needed_to_upgrade
	else:
		$PromptLabel.text = "I see you found a real special treasure. Where's my slice?" if World.beat_game else "Sorry Doug, I can't make that pick any stronger."
		$ProgressLabel.text = "Your pickaxe is MAXED out."
		$UpgradeButton.disabled = true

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
			Global.player.pick_top.self_modulate = PICK_COLOR_ZERO
		1:
			const PICK_COLOR_ONE: Color = Color8(255,255,9,255)
			Global.hud.pickaxe_head.self_modulate = PICK_COLOR_ONE
			Global.player.pick_top.self_modulate = PICK_COLOR_ONE
		2:
			var PICK_COLOR_TWO: Color = Color8(0,255,255,255)
			Global.hud.pickaxe_head.self_modulate = PICK_COLOR_TWO
			Global.player.pick_top.self_modulate = PICK_COLOR_TWO
		3:
			const PICK_COLOR_THREE: Color = Color8(0,0,0,255)
			Global.hud.pickaxe_head.self_modulate = PICK_COLOR_THREE
			Global.player.pick_top.self_modulate = PICK_COLOR_THREE
