class_name Pillars
extends StaticBody2D
## A broken ring of stones around a lair or ruin.

## Free ground between a stone and a road.
const ROAD_ROOM := 4.0

var radius := 120.0
var color := Color.GRAY

var _stones: Array[Vector3] = []


func setup(site: Site) -> void:
	position = site.position()
	radius = site.size() * FlatTiles.SIZE * 0.78
	color = site.region.rock.lightened(0.12)
	var random := RandomNumberGenerator.new()
	random.seed = hash(site.cell)
	var count := roundi(radius / 11.0)
	for i in count:
		var angle := i * TAU / count
		if random.randf() < 0.25:
			continue
		var at := Vector2.from_angle(angle) * radius * random.randf_range(0.93, 1.07)
		var thick := random.randf_range(5.0, 9.0)
		if site.road_gap(Vector2(site.cell) + at / FlatTiles.SIZE) * FlatTiles.SIZE > thick + ROAD_ROOM:
			_stones.append(Vector3(at.x, at.y, thick))


func _ready() -> void:
	collision_layer = Player.WORLD_MASK
	collision_mask = 0
	for stone in _stones:
		var shape := CollisionShape2D.new()
		shape.shape = CircleShape2D.new()
		shape.shape.radius = stone.z
		shape.position = Vector2(stone.x, stone.y)
		add_child(shape)
		# The smaller half of them is broken.
		var pillar := Models.stand("places/pillar" if stone.z > 7.0 else "places/pillar_broken", "", color, color.lightened(0.2))
		pillar.rotation.y = stone.x
		pillar.scale = Vector3.ONE * stone.z / 6.5
		pillar.position = Stage.place(position + shape.position)
		pillar.set_instance_shader_parameter(&"hides", 1.0)
		add_child(pillar)
