extends Node2D

## Minimal custom-drawn placeholder for the foundation boot preview.
## Phase 2 replaces this with the styled storybook boot title card.

const BACKGROUND_COLOR: Color = Color("2f2a24")
const FRAME_COLOR: Color = Color("f3e6c8")
const SEED_COLOR: Color = Color("b9723f")
const SPROUT_COLOR: Color = Color("7fa650")

const FRAME_MARGIN: float = 24.0
const FRAME_THICKNESS: float = 2.0
const SEED_SIZE: float = 16.0


func _draw() -> void:
	var view_size: Vector2 = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, view_size), BACKGROUND_COLOR, true)
	var frame := Rect2(
		FRAME_MARGIN,
		FRAME_MARGIN,
		view_size.x - FRAME_MARGIN * 2.0,
		view_size.y - FRAME_MARGIN * 2.0
	)
	draw_rect(frame, FRAME_COLOR, false, FRAME_THICKNESS)
	var center := view_size * 0.5
	var seed_origin := Vector2(center.x - SEED_SIZE * 0.5, center.y - SEED_SIZE * 0.25)
	draw_rect(Rect2(seed_origin, Vector2(SEED_SIZE, SEED_SIZE * 1.25)), SEED_COLOR, true)
	var sprout_origin := seed_origin + Vector2(SEED_SIZE * 0.25, -SEED_SIZE * 0.75)
	draw_rect(Rect2(sprout_origin, Vector2(SEED_SIZE * 0.5, SEED_SIZE * 0.75)), SPROUT_COLOR, true)
