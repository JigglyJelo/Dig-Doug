extends CanvasLayer



func buy_ladder() -> void:
	if Global.player.gold >= 10:
		Global.player.ladders += 1
		Global.player.gold -= 10

func buy_platform() -> void:
	if Global.player.gold >= 10:
		Global.player.platforms += 1
		Global.player.gold -= 10

func upgrade_jump() -> void:
	if Global.player.gold >= 300:
		if Global.player.jump_upgrade != Player.JUMP_UPGRADE.Jetpack:
			Global.player.jump_upgrade += 1
			if Global.player.jump_upgrade == Player.JUMP_UPGRADE.Jetpack:
				Global.hud.jetpack_bar.visible = true
				$UpgradeText/JumpText.text = "MAXED OUT"
			elif Global.player.jump_upgrade == Player.JUMP_UPGRADE.Double:
				$UpgradeText/JumpText.text = "Jetpack"
			Global.player.gold -= 300

func upgrade_mining_range() -> void:
	if Global.player.gold >= 300:
		Global.player.gold -= 300
		Global.player.break_range += 100

func upgrade_stamina() -> void:
	if Global.player.gold >= 300:
		Global.player.gold -= 300
		Global.player.max_stamina += 10

func close_screen() -> void:
	Global.player.player_controllable = true
	queue_free()
