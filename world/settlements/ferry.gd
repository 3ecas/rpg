class_name Ferry
extends Station
## Takes the player to any other harbor, for coins.

var site: Site
var map: WorldMap


func place_at(from: Site, in_map: WorldMap) -> void:
	site = from
	map = in_map
	size = 46.0
	kind = &"ferry"
	region = from.region
	title = "Ferry"
	_color = Color(0.35, 0.6, 0.75)


func open_window() -> StationWindow:
	return FerryWindow.new()


## Further costs more.
func price_to(harbor: Site) -> int:
	return roundi(5.0 + Vector2(site.cell).distance_to(harbor.cell) * 0.02)
