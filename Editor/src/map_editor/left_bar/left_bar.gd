class_name LeftBar
extends VBoxContainer

signal tile_selected(tile: int)
signal tile_properties_changed(tile: int, word: int)

var _selected_tile := 0

@onready var _palette_panel: PalettePanel = %PalettePanel
@onready var _tile_properties_panel: TilePropertiesPanel = %TilePropertiesPanel


func show_atlas(atlas: Texture2D) -> void:
	_selected_tile = 0
	_palette_panel.show_atlas(atlas)


func show_tile_properties(tile: int, word: int) -> void:
	_selected_tile = tile
	_tile_properties_panel.show_tile(word)


func _on_palette_tile_selected(tile: int) -> void:
	tile_selected.emit(tile)


func _on_properties_word_changed(word: int) -> void:
	tile_properties_changed.emit(_selected_tile, word)
