class_name TilePropertiesPanel
extends PanelContainer

signal word_changed(word: int)

var _word := 0
var _flag_boxes: Dictionary[TileProperties.Flag, CheckBox]
var _event_boxes: Dictionary[TileProperties.Event, CheckBox]
var _fight_boxes: Dictionary[TileProperties.Fight, CheckBox]
var _all_boxes: Array[CheckBox]

@onready var _no_walk: CheckBox = %NoWalk
@onready var _no_canoe: CheckBox = %NoCanoe
@onready var _no_ship: CheckBox = %NoShip
@onready var _no_airship: CheckBox = %NoAirship
@onready var _forest: CheckBox = %Forest
@onready var _dock: CheckBox = %Dock
@onready var _event_none: CheckBox = %EventNone
@onready var _event_chime: CheckBox = %EventChime
@onready var _event_caravan: CheckBox = %EventCaravan
@onready var _event_airship: CheckBox = %EventAirship
@onready var _fight_none: CheckBox = %FightNone
@onready var _fight_land: CheckBox = %FightLand
@onready var _fight_river: CheckBox = %FightRiver
@onready var _fight_ocean: CheckBox = %FightOcean
@onready var _teleport: CheckBox = %Teleport


func _ready() -> void:
	_flag_boxes = {
		TileProperties.Flag.NO_WALK: _no_walk,
		TileProperties.Flag.NO_CANOE: _no_canoe,
		TileProperties.Flag.NO_SHIP: _no_ship,
		TileProperties.Flag.NO_AIRSHIP: _no_airship,
		TileProperties.Flag.FOREST: _forest,
		TileProperties.Flag.DOCK: _dock,
	}
	_event_boxes = {
		TileProperties.Event.NONE: _event_none,
		TileProperties.Event.CHIME: _event_chime,
		TileProperties.Event.CARAVAN: _event_caravan,
		TileProperties.Event.AIRSHIP: _event_airship,
	}
	_fight_boxes = {
		TileProperties.Fight.LAND: _fight_land,
		TileProperties.Fight.RIVER: _fight_river,
		TileProperties.Fight.OCEAN: _fight_ocean,
	}
	_all_boxes.append_array(_flag_boxes.values())
	_all_boxes.append_array(_event_boxes.values())
	_all_boxes.append_array(_fight_boxes.values())
	_all_boxes.append_array([_fight_none, _teleport])
	_set_enabled(false)


func show_tile(word: int) -> void:
	_word = word
	for flag in _flag_boxes:
		_flag_boxes[flag].set_pressed_no_signal(TileProperties.has_flag(word, flag))
	var event := TileProperties.event(word)
	for value in _event_boxes:
		_event_boxes[value].set_pressed_no_signal(value == event)
	var is_fight := TileProperties.is_fight(word)
	var fight := TileProperties.fight(word)
	_fight_none.set_pressed_no_signal(not is_fight)
	for value in _fight_boxes:
		_fight_boxes[value].set_pressed_no_signal(is_fight and value == fight)
	_teleport.set_pressed_no_signal(TileProperties.is_teleport(word))
	_set_enabled(true)


func _set_enabled(enabled: bool) -> void:
	for box in _all_boxes:
		box.disabled = not enabled
	var fight_enabled := enabled and not TileProperties.is_teleport(_word)
	_fight_none.disabled = not fight_enabled
	for box in _fight_boxes.values():
		box.disabled = not fight_enabled


func _on_edited() -> void:
	var word := _word
	for flag in _flag_boxes:
		word = TileProperties.with_flag(word, flag, _flag_boxes[flag].button_pressed)
	for value in _event_boxes:
		if _event_boxes[value].button_pressed:
			word = TileProperties.with_event(word, value)
	if _teleport.button_pressed != TileProperties.is_teleport(word):
		word = TileProperties.with_teleport(word, _teleport.button_pressed)
	for value in _fight_boxes:
		if _fight_boxes[value].button_pressed:
			word = TileProperties.with_fight(word, value, true)
	if _fight_none.button_pressed:
		word = TileProperties.with_fight(word, TileProperties.Fight.LAND, false)
	show_tile(word)
	word_changed.emit(word)
