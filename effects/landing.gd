class_name Landing
## What is seen where a spell or a heavy blow lands. See EffectTheme.

## Things that fall are seen this long before they land.
const FALL_SECONDS := 0.45
const FALLS_FROM := Vector3(-2.6, 9.5, -2.2)
const ARROWS := 5


## For what comes from above. Called when the place is chosen.
static func announce(theme: EffectTheme, at: Vector2, radius: float, color: Color, delay: float) -> void:
	if Stage.current == null or not View.shows(at):
		return
	match theme.landing:
		EffectTheme.Landing.METEOR:
			var rock := Models.stand("nature/rock", "", Color(0.34, 0.22, 0.2), Color(1.0, 0.4, 0.1))
			rock.scale = Vector3.ONE * radius / 26.0
			_drop(_burning(rock, color, radius / 30.0), at, delay, FALLS_FROM)
		EffectTheme.Landing.STAR:
			var star := Models.stand("places/star", "", color, color.lightened(0.5))
			star.scale = Vector3.ONE * radius / 60.0
			_drop(_burning(star, color, radius / 45.0), at, delay, FALLS_FROM)
		EffectTheme.Landing.ICE:
			for i in 2:
				_drop(Bolt.create(theme, color, radius * 0.2), at + Vector2.from_angle(i * 2.4) * radius * 0.35, delay, FALLS_FROM * 0.7)
		EffectTheme.Landing.ARROWS:
			for i in ARROWS:
				_drop(Bolt.create(theme, color, 3.0), at + Vector2.from_angle(i * 2.4) * radius * sqrt(float(i) / ARROWS) * 0.9, delay, FALLS_FROM * randf_range(0.65, 0.9))


static func show(theme: EffectTheme, at: Vector2, radius: float, color: Color) -> void:
	if Stage.current == null or not View.shows(at):
		return
	var size := radius / 40.0
	match theme.landing:
		EffectTheme.Landing.FIRE, EffectTheme.Landing.METEOR:
			Effects.wave(at, radius * 1.15, color)
			Effects.burst(&"flames", at, 0.3, color, size * 1.4)
			Effects.burst(&"embers", at, 0.3, color, size * 1.3)
			Effects.burst(&"poof", at, 0.4, Color(0.28, 0.24, 0.26), size * 1.3)
			Effects.spot(at, radius * 0.8, Color(0.08, 0.05, 0.05, 0.75), 4.0)
			Effects.flash(at, Color(1.0, 0.55, 0.2), 6.0, radius / 6.0, 0.45)
			if theme.landing == EffectTheme.Landing.METEOR:
				Effects.burst(&"rocks", at, 0.3, Color(0.3, 0.22, 0.2), size)
				Effects.shake(at, 0.7)
		EffectTheme.Landing.ICE:
			Effects.wave(at, radius * 1.1, color)
			Effects.burst(&"frost", at, 0.3, color, size * 1.5)
			Effects.burst(&"snowburst", at, 0.3, Color.WHITE, size)
			Effects.spot(at, radius * 0.9, Color(0.75, 0.92, 1.0, 0.5), 3.0)
			_grow_ice(at, radius, color)
		EffectTheme.Landing.ARROWS:
			Effects.burst(&"dust", at, 0.1, Color(0.7, 0.62, 0.5), size)
			Effects.burst(&"spark", at, 0.2, color, 0.6)
		EffectTheme.Landing.STAR:
			Effects.wave(at, radius * 1.2, color)
			Effects.burst(&"star", at, 0.4, color, size * 1.6)
			Effects.pillar(at, radius / 40.0, 6.0, color, 0.5)
			Effects.flash(at, color, 5.0, radius / 6.0, 0.4)
			Effects.shake(at, 0.25)
		EffectTheme.Landing.ROCKS:
			Effects.wave(at, radius * 1.1, color)
			Effects.burst(&"rocks", at, 0.1, color, size * 1.2)
			Effects.burst(&"dust", at, 0.1, color.lightened(0.25), size * 1.5)
			Effects.spot(at, radius * 0.85, Color(0.12, 0.08, 0.05, 0.6), 3.5)
			Effects.shake(at, 0.5)
		EffectTheme.Landing.THUNDER:
			Effects.wave(at, radius * 1.15, color, 0.3)
			for i in 5:
				var to := at + Vector2.from_angle(i * TAU / 5.0 + randf()) * radius * randf_range(0.5, 0.95)
				Effects.lightning(PackedVector2Array([at, to]), color, 0.5)
			Effects.bolt_from_sky(at, color)
			Effects.flash(at, color, 8.0, radius / 5.0, 0.25)
			Effects.shake(at, 0.5)
		EffectTheme.Landing.LIGHT:
			Effects.wave(at, radius * 1.1, color)
			Effects.pillar(at, radius / 26.0, 7.0, color, 0.7)
			Effects.burst(&"motes", at, 0.4, color, size * 1.4)
			Effects.flash(at, color, 5.0, radius / 6.0, 0.5)
		EffectTheme.Landing.VOID:
			Effects.wave(at, radius * 1.2, color, 0.6)
			Effects.pillar(at, radius / 22.0, 5.0, color.darkened(0.2), 0.9)
			Effects.burst(&"dark", at, 0.5, color, size * 1.7)
			Effects.spot(at, radius, Color(0.1, 0.02, 0.16, 0.8), 3.0)
			Effects.shake(at, 0.5 * size)
		_:
			Effects.wave(at, radius * 1.1, color)
			Effects.burst(theme.land, at, 0.3, color, size * 1.3)
			Effects.burst(&"dust", at, 0.1, color.lightened(0.3), size)
			Effects.shake(at, 0.3)


static func _burning(thing: Node3D, color: Color, size: float) -> Node3D:
	var holder := Node3D.new()
	holder.add_child(thing)
	var fire := Burst.create(BurstData.find(&"burning"), color, size * 2.0)
	holder.add_child(fire)
	return holder


static func _drop(thing: Node3D, at: Vector2, delay: float, from: Vector3) -> void:
	var goal := Stage.place(at, 0.2)
	thing.position = goal + from
	Stage.current.add_child(thing)
	thing.look_at(goal, Vector3.UP, true)
	thing.visible = delay <= FALL_SECONDS
	var tween := thing.create_tween()
	if delay > FALL_SECONDS:
		tween.tween_interval(delay - FALL_SECONDS)
		tween.tween_callback(thing.show)
	tween.tween_property(thing, "position", goal, minf(delay, FALL_SECONDS)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(thing.queue_free)


## Spikes of ice that shoot up and sink away.
static func _grow_ice(at: Vector2, radius: float, color: Color) -> void:
	for i in clampi(roundi(radius / 7.0), 4, 12):
		var spike := Models.stand("nature/small", "spike", color, color)
		spike.position = Stage.place(at + Vector2.from_angle(i * 2.4) * radius * sqrt((i + 1) / 13.0) * 0.95)
		spike.rotation.y = i * 1.7
		var size := Vector3.ONE * randf_range(1.3, 2.3)
		spike.scale = Vector3(size.x, 0.01, size.z)
		Stage.current.add_child(spike)
		var tween := spike.create_tween()
		tween.tween_property(spike, "scale", size, 0.1).set_ease(Tween.EASE_OUT)
		tween.tween_interval(randf_range(0.5, 0.9))
		tween.tween_property(spike, "scale", Vector3(size.x * 0.5, 0.01, size.z * 0.5), 0.3)
		tween.tween_callback(spike.queue_free)
