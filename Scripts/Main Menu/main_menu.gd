extends Control
@onready var menu : Control = get_parent()

func _on_play_button_pressed():
    menu.master.switch_worlds(menu.master.world_id.GAME)

func _on_controls_pressed():
    menu.switch_menu(menu.menu_id.CONTROLS)

func _on_credits_pressed():
    menu.switch_menu(menu.menu_id.CREDITS)