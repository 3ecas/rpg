class_name View
## What the player can see right now.

## Extra room around the screen, in world pixels, so nothing pops in at the edge.
const MARGIN := 40.0


static func shows(source: CanvasItem, at: Vector2) -> bool:
	var screen := source.get_viewport().get_visible_rect()
	var seen := source.get_canvas_transform().affine_inverse() * screen
	return seen.grow(MARGIN).has_point(at)
