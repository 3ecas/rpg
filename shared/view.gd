class_name View
## What the player can see right now.


static func shows(at: Vector2) -> bool:
	return Stage.current != null and Stage.current.shows(at)
