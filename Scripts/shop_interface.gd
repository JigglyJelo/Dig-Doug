extends CanvasLayer

func _ready() -> void:
	update_texts()
	if Global.player.stamina_level >= 10: set_stamina_ui_maxxed()
	if Global.player.mining_range_level >= 10: set_range_ui_maxxed()
	if Global.player.jetpack_level >= 10: set_jetpack_ui_maxxed()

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
	if Global.player.gold >= 300 and Global.player.jetpack_level < 10:
		Global.player.jetpack_level += 1
		Global.hud.jetpack_bar.visible = true
		update_texts()
		Global.player.gold -= 300
	if Global.player.jetpack_level >= 10: set_jetpack_ui_maxxed()

func upgrade_mining_range() -> void:
	if Global.player.gold >= 100 and Global.player.mining_range_level < 10:
		Global.player.mining_range_level += 1
		Global.player.gold -= 100
	if Global.player.mining_range_level >= 10: set_range_ui_maxxed()

func upgrade_stamina() -> void:
	if Global.player.gold >= 200 and Global.player.stamina_level < 10:
		Global.player.stamina_level += 1
		Global.player.gold -= 200
	if Global.player.stamina_level >= 10: set_stamina_ui_maxxed()

func upgrade_stamina_per_block() -> void:
	if Global.player.gold >= 500 and Global.player.stamina_block_level < 10:
		Global.player.stamina_block_level += 1
		Global.player.gold -= 500
	if Global.player.stamina_block_level >= 5: set_stamina_block_ui_maxxed()
		
func close_screen() -> void:
	Global.player.player_controllable = true
	queue_free()
	
func set_stamina_ui_maxxed() -> void:
	$UpgradeText/StaminaText/BuyButton.text = "Maxed!"
	$UpgradeText/StaminaText/BuyButton.disabled = true
	
func set_stamina_block_ui_maxxed() -> void:
	$UpgradeText/StaminaBlockText/BuyButton.text = "Maxed!"
	$UpgradeText/StaminaBlockText/BuyButton.disabled = true

func set_range_ui_maxxed() -> void:
	$UpgradeText/RangeText/BuyButton.text = "Maxed!"
	$UpgradeText/RangeText/BuyButton.disabled = true

func set_jetpack_ui_maxxed() -> void:
	$UpgradeText/JumpText/BuyButton.text = "Maxed!"
	$UpgradeText/JumpText/BuyButton.disabled = true

func update_texts() -> void:
	$UpgradeText/JumpText.text = "Jetpack Level: " + str(Global.player.jetpack_level)
