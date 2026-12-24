extends Interface

var jetpack_prices: Array[int] = [300, 500, 600, 700, 800, 1000, 1300, 1700, 1900, 2000]
var range_prices: Array[int] = [50, 200, 300, 500, 1000]
var stamina_prices: Array[int] = [100, 175, 250, 400, 600, 800, 1000, 1250, 1500, 2000]
var stamina_block_prices: Array[int] = [200, 400, 700, 1000, 1500]

@onready var stamina_buy_button: Button = $HBoxContainer/UpgradesContainer/BuyStaminaButton
@onready var stamina_mine_buy_button: Button = $HBoxContainer/UpgradesContainer/MineStaminaButton
@onready var range_buy_button: Button = $HBoxContainer/UpgradesContainer/BuyRangeButton
@onready var jetpack_buy_button: Button = $HBoxContainer/UpgradesContainer/JetpackButton

func _ready() -> void:
	super._ready()
	update_texts()
	if Global.player.stamina_level >= 10:
		set_stamina_ui_maxxed()
	if Global.player.mining_range_level >= 10:
		set_range_ui_maxxed()
	if Global.player.jetpack_level >= 10:
		set_jetpack_ui_maxxed()

func buy_ladder(amount: int = 1) -> void:
	var cost: int = amount * 10
	if Global.player.gold >= cost:
		Global.player.ladders += amount
		Global.player.gold -= cost

func buy_platform(amount: int = 1) -> void:
	var cost: int = amount * 10
	if Global.player.gold >= cost:
		Global.player.platforms += amount
		Global.player.gold -= cost

func buy_dynamite(amount: int = 1) -> void:
	var cost: int = amount * 50
	if Global.player.gold >= cost:
		Global.player.dynamite += amount
		Global.player.gold -= cost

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
	if Global.player.mining_range_level < 5:
		var price: int = range_prices[Global.player.mining_range_level]
		if Global.player.gold >= price:
			Global.player.gold -= price
			Global.player.mining_range_level += 1
			update_texts()
			if Global.player.mining_range_level >= 5:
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

func set_stamina_ui_maxxed() -> void:
	stamina_buy_button.text = "Maxed!"
	stamina_buy_button.disabled = true

func set_stamina_block_ui_maxxed() -> void:
	stamina_mine_buy_button.text = "Maxed!"
	stamina_mine_buy_button.disabled = true

func set_range_ui_maxxed() -> void:
	range_buy_button.text = "Maxed!"
	range_buy_button.disabled = true

func set_jetpack_ui_maxxed() -> void:
	jetpack_buy_button.text = "Maxed!"
	jetpack_buy_button.disabled = true

func update_texts() -> void:
	# Jetpack
	$HBoxContainer/UpgradesContainer/JetpackText.text = "Jetpack Level: " + str(Global.player.jetpack_level)
	if Global.player.jetpack_level < 10:
		var price: int = jetpack_prices[Global.player.jetpack_level]
		jetpack_buy_button.text = "Buy (" + str(price) + "G)"
	else:
		set_jetpack_ui_maxxed()

	# Mining Range
	$HBoxContainer/UpgradesContainer/RangeText.text = "Range Level: " + str(Global.player.mining_range_level)
	if Global.player.mining_range_level < 5:
		var price: int = range_prices[Global.player.mining_range_level]
		range_buy_button.text = "Buy (" + str(price) + "G)"
	else:
		set_range_ui_maxxed()

	# Stamina
	$HBoxContainer/UpgradesContainer/StaminaText.text = "Stamina Level: " + str(Global.player.stamina_level)
	if Global.player.stamina_level < 10:
		var price: int = stamina_prices[Global.player.stamina_level]
		stamina_buy_button.text = "Buy (" + str(price) + "G)"
	else:
		set_stamina_ui_maxxed()

	# Stamina per Block
	$HBoxContainer/UpgradesContainer/StaminaBlockText.text = "Less stamina to mine\nLevel: " + str(Global.player.stamina_block_level)
	if Global.player.stamina_block_level < 5:
		var price: int = stamina_block_prices[Global.player.stamina_block_level]
		stamina_mine_buy_button.text = "Buy (" + str(price) + "G)"
	else:
		set_stamina_block_ui_maxxed()
