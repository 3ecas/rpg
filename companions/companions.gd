class_name Companions
extends Node
## The creatures the player has caught, and which of them walk along.

signal changed

## Companions reappear this far from the player.
const APPEAR_DISTANCE := 18.0

var all: Array[Companion] = []

var _player: Player
var _heal := 0.0


func _init(player: Player) -> void:
	_player = player


func _process(delta: float) -> void:
	for companion in all:
		if companion.rest_left > 0.0:
			companion.rest_left -= delta
			if companion.rest_left <= 0.0:
				companion.health = companion.max_health()
				_player.said.emit("%s is ready to fight again." % companion.title())
				_update_bodies()
	# The ones left behind get better while they wait.
	_heal += delta
	if _heal >= 1.0:
		_heal = 0.0
		for companion in all:
			if companion.body == null and companion.rest_left <= 0.0:
				companion.health = mini(companion.health + ceili(companion.max_health() * 0.03), companion.max_health())


## How many can walk along at the player's level.
func places() -> int:
	return Scaling.BALANCE.companion_levels.filter(func(level: int) -> bool: return level <= _player.experience.level).size()


func chosen() -> Array[Companion]:
	return all.filter(func(companion: Companion) -> bool: return companion.is_chosen)


func has_room() -> bool:
	return all.size() < Scaling.BALANCE.companion_room


func add(enemy: Enemy) -> void:
	var companion := Companion.new(enemy.data, enemy.level, enemy.is_elite)
	# The fight that caught it has left its marks.
	@warning_ignore("integer_division")
	companion.health = companion.max_health() / 2
	companion.experience.leveled_up.connect(_on_leveled_up.bind(companion))
	all.append(companion)
	if chosen().size() < places():
		choose(companion, true, enemy.global_position)
	else:
		_player.said.emit("%s waits in your Companions tab." % companion.title())
	changed.emit()


## One from a saved game.
func restore(kind: EnemyData, saved: Dictionary) -> void:
	var companion := Companion.new(kind, saved.level, saved.elite)
	companion.experience.points = saved.points
	companion.experience.leveled_up.connect(_on_leveled_up.bind(companion))
	companion.health = mini(saved.health, companion.max_health())
	companion.rest_left = saved.rest
	companion.is_chosen = saved.chosen
	all.append(companion)
	_update_bodies()


## Takes one along or leaves it behind. Returns false if there is no place.
func choose(companion: Companion, along: bool, at := Vector2.INF) -> bool:
	if along and not companion.is_chosen and chosen().size() >= places():
		_player.said.emit("%d can walk with you at your level." % places())
		return false
	companion.is_chosen = along
	_update_bodies(at)
	return true


## Calls everyone who should walk along, or sends them all away.
func toggle() -> void:
	if all.is_empty():
		_player.said.emit("You have no companions yet. Weaken a creature and use a snare on it.")
	elif chosen().is_empty():
		for companion in all.slice(0, places()):
			companion.is_chosen = true
	else:
		for companion in all:
			companion.is_chosen = false
	_update_bodies()


func release(companion: Companion) -> void:
	companion.is_chosen = false
	_update_bodies()
	all.erase(companion)
	changed.emit()


## They learn as much as the player, but never outgrow them.
func gain_experience(amount: int) -> void:
	for companion in chosen():
		if companion.rest_left > 0.0:
			continue
		if companion.experience.level < _player.experience.level:
			companion.experience.add(mini(amount, companion.experience.needed()))
		elif companion.experience.points < companion.experience.needed() - 1:
			companion.experience.points = mini(companion.experience.points + amount, companion.experience.needed() - 1)
	changed.emit()


func heal_all(share: float) -> bool:
	var helped := false
	for companion in chosen():
		if companion.rest_left > 0.0:
			companion.rest_left = 0.0
			companion.health = 0
		if companion.health < companion.max_health():
			companion.health = mini(companion.health + roundi(companion.max_health() * share), companion.max_health())
			helped = true
	_update_bodies()
	return helped


func on_defeated(companion: Companion) -> void:
	companion.rest_left = Scaling.BALANCE.companion_rest
	companion.health = 0
	_player.said.emit("%s is down and needs %d seconds of rest." % [companion.title(), roundi(companion.rest_left)])
	_update_bodies()


## After the player moved a long way at once.
func follow_jump() -> void:
	for companion in chosen():
		if companion.body != null:
			companion.body.jump_to_player()


func _on_leveled_up(level: int, companion: Companion) -> void:
	companion.health = companion.max_health()
	if companion.body != null:
		companion.body.update_label()
	_player.said.emit("%s is now level %d!" % [companion.title(), level])


func _update_bodies(at := Vector2.INF) -> void:
	for companion in all:
		var is_out := companion.is_chosen and companion.rest_left <= 0.0 and companion.health > 0
		if is_out and companion.body == null:
			companion.body = CompanionBody.new(companion, _player, self)
			companion.body.position = at if at != Vector2.INF else _player.position
			_player.get_parent().add_child(companion.body)
		elif not is_out and companion.body != null:
			companion.body.queue_free()
			companion.body = null
	changed.emit()
