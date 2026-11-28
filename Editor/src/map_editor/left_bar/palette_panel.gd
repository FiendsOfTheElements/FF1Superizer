class_name PalettePanel
extends PanelContainer

signal tile_selected(tile: int)

@onready var _palette_grid: PaletteGrid = %PaletteGrid


func show_atlas(atlas: Texture2D) -> void:
	_palette_grid.show_atlas(atlas)


func _on_grid_tile_selected(tile: int) -> void:
	tile_selected.emit(tile)
