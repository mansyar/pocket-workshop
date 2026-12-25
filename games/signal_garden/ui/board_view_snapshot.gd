extends RefCounted

## Render snapshot builder for SgBoardView (FR-5, AC-16).

const Sg := preload("res://games/signal_garden/core/sg_types.gd")
const BoardArt := preload("res://games/signal_garden/ui/board_view_art.gd")
const BoardPainter := preload("res://games/signal_garden/ui/board_view_painter.gd")


static func build(view: SgBoardView) -> Dictionary:
	var layout: Dictionary = BoardArt.compute_layout(view._grid_size, view.size)
	var flowers: Dictionary = {}
	if view._board != null:
		for flower: Sg.FlowerFixture in view._board.get_flowers():
			var bloomed: bool = bool(view._bloomed_by_cell.get(flower.cell, false))
			var accumulated: int = int(view._accumulated_by_cell.get(flower.cell, Sg.CHANNEL_NONE))
			var flourish_frame: int = -1
			var glow: int = -1
			if view._flourishes.has(flower.cell):
				var flourish = view._flourishes[flower.cell]
				flourish_frame = BoardArt.flourish_frame_for_elapsed(
					flourish.elapsed, flourish.frame_durations_ms
				)
				glow = view._glow_frame_for(flourish.elapsed)
			flowers[flower.cell] = BoardArt.flower_art_info(
				flower.required_channels, accumulated, bloomed, flourish_frame
			)
			flowers[flower.cell]["glow_frame"] = glow
	var tiles: Dictionary = {}
	var locked_cells: Array[Vector2i] = []
	var tile_markers: Dictionary = {}
	if view._board != null:
		for cell: Vector2i in view._board.get_tile_cells():
			var tile: Sg.TileState = view._board.get_tile(cell)
			if tile == null:
				continue
			var gate_active: bool = bool(view._active_gates.get(cell, false))
			var info: Dictionary = BoardArt.tile_art_info(tile.tile_type, tile, gate_active)
			info["rotation"] = tile.rotation
			info["rotation_radians"] = BoardArt.rotation_radians(tile.rotation)
			info["locked"] = tile.locked
			info["gate_active"] = gate_active
			info["valve_open"] = tile.valve_open
			info["filter_channel"] = tile.filter_channel
			tiles[cell] = info
			if tile.locked:
				locked_cells.append(cell)
				tile_markers[cell] = BoardArt.LOCKED_MARKER_PATH
				info["locked_marker_rect"] = BoardPainter.locked_marker_rect(
					BoardArt.cell_rect(cell, layout)
				)
	var sources: Array[Dictionary] = []
	if view._board != null:
		for source: Sg.SourceFixture in view._board.get_sources():
			(
				sources
				. append(
					{
						"cell": source.cell,
						"channel": source.channel,
						"path": BoardArt.source_texture_path(source.channel),
						"sides": source.sides,
						"side_marker_color": BoardArt.side_marker_color(source.channel),
					}
				)
			)
	var pulses: Array[Dictionary] = []
	for pulse in view._pulses:
		var pulse_frame: int = 0
		if not pulse.static_marker:
			pulse_frame = clampi(int(floor(pulse.progress * 4.0)), 0, 3)
		var from_center: Vector2 = BoardArt.cell_center(pulse.from_cell, layout)
		var target_center: Vector2 = BoardArt.cell_center(pulse.target_cell, layout)
		var pulse_pos: Vector2 = from_center.lerp(target_center, pulse.progress)
		(
			pulses
			. append(
				{
					"from_cell": pulse.from_cell,
					"target_cell": pulse.target_cell,
					"channel": pulse.channel,
					"direction": pulse.direction,
					"progress": pulse.progress,
					"static_marker": pulse.static_marker,
					"path": BoardArt.pulse_sheet_path(pulse.channel),
					"frame": pulse_frame,
					"pulse_rect": BoardPainter.pulse_draw_rect(pulse_pos, layout),
					"wobble_offset": Vector2.ZERO,
				}
			)
		)
	var blocks: Array[Dictionary] = []
	for block in view._blocks:
		var wobble: Vector2 = Vector2.ZERO
		var block_frame: int = 0
		if not block.static_marker:
			var t: float = clampf(block.elapsed / maxf(block.duration, 0.001), 0.0, 0.999)
			block_frame = clampi(int(floor(t * 4.0)), 0, 3)
			wobble = Vector2(sin(t * TAU * 1.5) * 2.0, 0.0)
		(
			blocks
			. append(
				{
					"cell": block.cell,
					"from_cell": block.from_cell,
					"reason": block.reason,
					"channel": block.channel,
					"frame": block_frame,
					"path": BoardArt.BLOCKED_PUFF_PATH,
					"reason_icon_path": BoardArt.block_reason_icon_path(block.reason),
					"reason_icon_frame":
					BoardArt.block_reason_icon_frame(block.reason, block.channel),
					"reason_text_key": BoardArt.block_reason_label_key(block.reason),
					"static_marker": block.static_marker,
					"wobble_offset": wobble,
				}
			)
		)
	var cues: Array[Dictionary] = []
	for cue in view._cues:
		(
			cues
			. append(
				{
					"cell": cue.cell,
					"kind": cue.kind,
					"text_key": cue.text_key,
					"text": view.tr(cue.text_key),
					"channel": cue.channel,
					"icon_path": cue.icon_path,
					"frame": cue.frame,
				}
			)
		)
	var flourishes: Dictionary = {}
	for cell: Vector2i in view._flourishes.keys():
		var flourish = view._flourishes[cell]
		flourishes[cell] = BoardArt.flourish_frame_for_elapsed(
			flourish.elapsed, flourish.frame_durations_ms
		)
	var blocked_cells: Array[Vector2i] = []
	var flower_cells: Array[Vector2i] = []
	var source_cells: Array[Vector2i] = []
	if view._board != null:
		blocked_cells = view._board.get_blocked_cells()
		for flower: Sg.FlowerFixture in view._board.get_flowers():
			flower_cells.append(flower.cell)
		for source: Sg.SourceFixture in view._board.get_sources():
			source_cells.append(source.cell)
	return {
		"layout": layout,
		"is_sandbox": view.is_sandbox,
		"frame_path": BoardPainter.board_frame_path(view.is_sandbox),
		"grid_size": view._grid_size,
		"blocked_cells": blocked_cells,
		"flower_cells": flower_cells,
		"source_cells": source_cells,
		"flowers": flowers,
		"tiles": tiles,
		"locked_cells": locked_cells,
		"tile_markers": tile_markers,
		"sources": sources,
		"selection": {"active": view._has_selection, "cell": view._selected_cell},
		"editing_enabled": view._editing_enabled,
		"tray_tile": view._tray_tile,
		"reduced_motion": view._reduced_motion,
		"signal_labels": view._signal_labels,
		"animation_paused": view._animation_paused,
		"allowed_cells": view._allowed_cells(),
		"disabled_cells": view._disabled_cells(),
		"pulses": pulses,
		"blocks": blocks,
		"flourishes": flourishes,
		"cues": cues,
		"static_bloom_highlights": view._static_bloom_highlights.keys(),
		"nudge":
		{
			"active": view._nudge.active,
			"cell": view._nudge.cell,
			"offset": view._nudge_offset(),
			"static_marker": view._nudge.static_marker,
		},
		"has_transient": view.has_transient(),
	}
