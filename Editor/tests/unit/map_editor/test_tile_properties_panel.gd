extends GutTest

const PANEL_SCENE := preload("res://src/map_editor/left_bar/tile_properties_panel.tscn")

var _panel: TilePropertiesPanel


func before_each() -> void:
	_panel = add_child_autofree(PANEL_SCENE.instantiate())
	watch_signals(_panel)


func _box(unique_name: String) -> CheckBox:
	return _panel.get_node("%" + unique_name)


func _click(unique_name: String) -> void:
	var box := _box(unique_name)
	box.button_pressed = not box.button_pressed
	box.pressed.emit()


func test_disabled_until_a_tile_is_shown() -> void:
	assert_true(_box("NoWalk").disabled)
	_panel.show_tile(0)
	assert_false(_box("NoWalk").disabled)


func test_reflects_word() -> void:
	_panel.show_tile(TileProperties.Flag.DOCK | TileProperties.Event.CHIME | TileProperties.Fight.RIVER)
	assert_true(_box("Dock").button_pressed)
	assert_false(_box("Forest").button_pressed)
	assert_true(_box("EventChime").button_pressed)
	assert_true(_box("FightRiver").button_pressed)
	assert_false(_box("FightNone").button_pressed)


func test_toggling_a_flag_emits_the_new_word() -> void:
	_panel.show_tile(TileProperties.Fight.LAND)
	_click("NoWalk")
	assert_signal_emitted_with_parameters(_panel, "word_changed", [TileProperties.Fight.LAND | TileProperties.Flag.NO_WALK])


func test_teleport_clears_fight_and_disables_it() -> void:
	_panel.show_tile(TileProperties.Fight.OCEAN | TileProperties.Flag.DOCK)
	_click("Teleport")
	assert_signal_emitted_with_parameters(_panel, "word_changed", [TileProperties.TELEPORT_BIT | TileProperties.Flag.DOCK])
	assert_true(_box("FightLand").disabled)
	assert_true(_box("FightNone").button_pressed)
