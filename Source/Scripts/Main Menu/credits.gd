extends Control

@onready var menu : Control = get_parent()
@onready var license_button: Button = $CreditsButton
@onready var scroll_container: ScrollContainer = $MarginContainer/ScrollContainer
@onready var credits_label: Label = $MarginContainer/ScrollContainer/VBoxContainer/DigDougCreditsLabel
@onready var attribution_label: Label = $MarginContainer/ScrollContainer/VBoxContainer/AttributionCreditsLabel
@onready var first_party_label: Label = $MarginContainer/ScrollContainer/VBoxContainer/GPLLabel
@onready var godot_label: Label = $MarginContainer/ScrollContainer/VBoxContainer/GodotCreditsLabel
@onready var third_party_label: Label = $MarginContainer/ScrollContainer/VBoxContainer/ThirdPartyLabel

func _on_back_button_pressed() -> void:
	menu.switch_menu(menu.menu_id.MAIN_MENU)

func _on_credits_button_pressed() -> void:
	show_licenses()

static var first_credits_string: String = _get_first_licenses_string()
static var godot_credits_string: String = _get_godot_licenses_string()
static var third_credits_string: String = _get_third_licenses_string()
static var attribution_credits_string: String = _get_attribution_string()

func _ready() -> void:
	godot_label.text = godot_credits_string
	attribution_label.text = attribution_credits_string
	update_credits()
	
func update_credits() -> void:
	scroll_container.scroll_vertical = 0
	license_button.text = "Licenses"
	credits_label.visible = true
	first_party_label.visible = false
	godot_label.visible = false
	attribution_label.visible = false
	third_party_label.visible = false
		
func show_licenses() -> void:
	scroll_container.scroll_vertical = 0
	if credits_label.visible:
		license_button.text = "Credits"
		credits_label.visible = false
		first_party_label.visible = true
		godot_label.visible = true
		attribution_label.visible = true
		third_party_label.visible = true
		if(first_party_label.text == ""):
			first_party_label.text = first_credits_string
			godot_label.text = godot_credits_string
			attribution_label.text = attribution_credits_string
			third_party_label.text = third_credits_string
	else:
		update_credits()
	
static func _get_first_licenses_string() -> String:
	var full_text: String = ""
	full_text += "========================================\n"
	full_text += "Dig Doug LICENSE\n"
	full_text += "========================================\n\n"
	full_text += FileAccess.get_file_as_string("res://LICENSE")
	return full_text
	
static func _get_godot_licenses_string() -> String:
	var full_text: String = ""
	full_text += "========================================\n"
	full_text += "GODOT ENGINE LICENSE\n"
	full_text += "========================================\n\n"
	full_text += Engine.get_license_text() + "\n\n\n"
	return full_text

static func _get_third_licenses_string() -> String:
	var full_text: String = ""
	full_text += "========================================\n"
	full_text += "THIRD-PARTY LICENSES\n"
	full_text += "========================================\n\n"
	
	var licenses: Dictionary = Engine.get_license_info()
	for license_name in licenses.keys():
		full_text += "--- " + license_name + " ---\n"
		full_text += str(licenses[license_name]) + "\n\n"
	return full_text

static func _get_attribution_string() -> String:
	var full_text: String = ""
	full_text += "========================================\n"
	full_text += "COPYRIGHT ATTRIBUTIONS\n"
	full_text += "========================================\n\n"
	
	var copyrights: Array = Engine.get_copyright_info()
	for component in copyrights:
		full_text += "Component: " + str(component["name"]) + "\n"
		
		for part in component["parts"]:
			full_text += "  License: " + str(part["license"]) + "\n"
			full_text += "  Copyright Holders: \n"
			
			for cp in part["copyright"]:
				full_text += "    - " + str(cp) + "\n"
				
		full_text += "----------------------------------------\n"
		
	return full_text
