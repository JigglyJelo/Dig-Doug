extends CanvasLayer

func _ready() -> void:
	update_texts()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Escape"):
		close_screen()

func buy_ladder() -> void:
	if Global.player.gold >= 10:
		Global.player.ladders += 1
		Global.player.gold -= 10

func buy_platform() -> void:
	if Global.player.gold >= 10:
		Global.player.platforms += 1
		Global.player.gold -= 10

func buy_dynamite() -> void:
	if Global.player.gold >= 50:
		Global.player.dynamite += 1
		Global.player.gold -= 50

func upgrade_jump() -> void:
	if Global.player.gold >= 300:
		Global.player.jetpack_level += 1
		Global.hud.jetpack_bar.visible = true
		update_texts()
		Global.player.gold -= 300

func upgrade_mining_range() -> void:
	if Global.player.gold >= 300:
		Global.player.gold -= 300
		Global.player.break_range += 100

func upgrade_stamina() -> void:
	if Global.player.gold >= 300 and Global.player.stamina_level < 10:
		Global.player.stamina_level += 1
		Global.player.gold -= 300

func close_screen() -> void:
	Global.player.player_controllable = true
	queue_free()
	
func update_texts() -> void:
	$UpgradeText/JumpText.text = "Jetpack Level: " + str(Global.player.jetpack_level)
