extends CanvasLayer

var jetpack_prices: Array[int] = [300, 500, 600, 700, 800, 1000, 1300, 1700, 1900, 2000]
var range_prices: Array[int] = [20, 50, 100, 200, 400, 500, 600, 700, 800, 1000]
var stamina_prices: Array[int] = [100, 175, 250, 400, 600, 800, 1000, 1250, 1500, 2000]
var stamina_block_prices: Array[int] = [300, 800, 1500, 3000, 4000]

func _ready() -> void:
	update_texts()
	if Global.player.stamina_level >= 10:
		set_stamina_ui_maxxed()
	if Global.player.mining_range_level >= 10:
		set_range_ui_maxxed()
	if Global.player.jetpack_level >= 10:
		set_jetpack_ui_maxxed()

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
	if Global.player.jetpack_level < 10:
		var price: int = jetpack_prices[Global.player.jetpack_level]
		if Global.player.gold >= price:
			Global.player.gold -= price
			Global.player.jetpack_level += 1
			Global.hud.jetpack_bar.visible = true
			update_texts()
			if Global.player.jetpack_level >= 10:
				set_jetpack_ui_maxxed()

func upgrade_mining_range() -> void:
	if Global.player.mining_range_level < 10:
		var price: int = range_prices[Global.player.mining_range_level]
		if Global.player.gold >= price:
			Global.player.gold -= price
			Global.player.mining_range_level += 1
			update_texts()
			if Global.player.mining_range_level >= 10:
				set_range_ui_maxxed()

func upgrade_stamina() -> void:
	if Global.player.stamina_level < 10:
		var price: int = stamina_prices[Global.player.stamina_level]
		if Global.player.gold >= price:
			Global.player.gold -= price
			Global.player.stamina_level += 1
			update_texts()
			if Global.player.stamina_level >= 10:
				set_stamina_ui_maxxed()

func upgrade_stamina_per_block() -> void:
	if Global.player.stamina_block_level < 5:
		var price: int = stamina_block_prices[Global.player.stamina_block_level]
		if Global.player.gold >= price:
			Global.player.gold -= price
			Global.player.stamina_block_level += 1
			update_texts()
			if Global.player.stamina_block_level >= 5:
				set_stamina_block_ui_maxxed()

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
	# Jetpack
	$UpgradeText/JumpText.text = "Jetpack Level: " + str(Global.player.jetpack_level)
	if Global.player.jetpack_level < 10:
		var price: int = jetpack_prices[Global.player.jetpack_level]
		$UpgradeText/JumpText/BuyButton.text = "Buy (" + str(price) + "G)"
	else:
		set_jetpack_ui_maxxed()

	# Mining Range
	$UpgradeText/RangeText.text = "Range Level: " + str(Global.player.mining_range_level)
	if Global.player.mining_range_level < 10:
		var price: int = range_prices[Global.player.mining_range_level]
		$UpgradeText/RangeText/BuyButton.text = "Buy (" + str(price) + "G)"
	else:
		set_range_ui_maxxed()

	# Stamina
	$UpgradeText/StaminaText.text = "Stamina Level: " + str(Global.player.stamina_level)
	if Global.player.stamina_level < 10:
		var price: int = stamina_prices[Global.player.stamina_level]
		$UpgradeText/StaminaText/BuyButton.text = "Buy (" + str(price) + "G)"
	else:
		set_stamina_ui_maxxed()

	# Stamina per Block
	$UpgradeText/StaminaBlockText.text = "Less stamina to mine\nLevel: " + str(Global.player.stamina_block_level)
	if Global.player.stamina_block_level < 5:
		var price: int = stamina_block_prices[Global.player.stamina_block_level]
		$UpgradeText/StaminaBlockText/BuyButton.text = "Buy (" + str(price) + "G)"
	else:
		set_stamina_block_ui_maxxed()
