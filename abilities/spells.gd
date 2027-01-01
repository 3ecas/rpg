class_name Spells
## Every ability in the game, in the order they are learned. Damage follows the
## player's level and weapon, so an early spell stays useful.

## id -> [name, level, effect, cooldown, color, description, other values]
const TABLE := {
	&"dash": ["Dash", 1, AbilityData.Effect.DASH, 2.5, "59C7F2", "Leap in the direction you move. Nothing can hit you meanwhile.", {}],
	&"whirlwind": ["Whirlwind", 1, AbilityData.Effect.WHIRLWIND, 4.0, "F2D973", "Hit everything around you with your weapon.", {"power": 1.3, "radius": 34.0}],
	&"firebolt": ["Firebolt", 2, AbilityData.Effect.BOLT, 1.2, "FF8026", "A bolt of fire that leaves a burn.", {"power": 1.1, "burn": 0.5}],
	&"mend": ["Mend", 3, AbilityData.Effect.HEAL, 14.0, "66E673", "Heal a quarter of your health.", {"power": 0.25}],
	&"frost_shard": ["Frost Shard", 5, AbilityData.Effect.BOLT, 2.5, "8CD9FF", "Three shards that slow what they hit.", {"power": 0.7, "count": 3, "slow_seconds": 3.0}],
	&"ground_slam": ["Ground Slam", 7, AbilityData.Effect.NOVA, 6.0, "C79A5B", "Shake the ground around you and slow everything.", {"power": 1.9, "radius": 55.0, "slow_seconds": 2.0}],
	&"stone_ward": ["Stone Ward", 9, AbilityData.Effect.WARD, 18.0, "B3B8C7", "A shield that takes damage equal to 30% of your health.", {"power": 0.3, "seconds": 10.0}],
	&"chain_lightning": ["Chain Lightning", 11, AbilityData.Effect.CHAIN, 5.0, "B3CCFF", "Lightning that jumps between five enemies.", {"power": 1.4, "count": 5, "distance": 130.0}],
	&"fan_of_knives": ["Fan of Knives", 13, AbilityData.Effect.BOLT, 4.0, "D9D9E0", "Seven knives in a wide fan.", {"power": 0.75, "count": 7, "spread": 11.0, "distance": 110.0}],
	&"blink": ["Blink", 15, AbilityData.Effect.BLINK, 7.0, "CC80FF", "Appear at the mouse, if the way is clear.", {"distance": 130.0}],
	&"meteor": ["Meteor", 18, AbilityData.Effect.BLAST, 9.0, "FF5926", "A falling rock that crushes and burns an area.", {"power": 4.2, "radius": 48.0, "seconds": 0.9, "burn": 1.2, "distance": 190.0}],
	&"battle_cry": ["Battle Cry", 20, AbilityData.Effect.EMPOWER, 30.0, "FF9933", "30% more damage for 10 seconds.", {"power": 0.3, "seconds": 10.0}],
	&"venom_spray": ["Venom Spray", 22, AbilityData.Effect.BOLT, 5.0, "8CD926", "Five drops of strong poison.", {"power": 0.35, "count": 5, "spread": 9.0, "burn": 1.6}],
	&"frost_nova": ["Frost Nova", 25, AbilityData.Effect.NOVA, 10.0, "80E6FF", "A wave of cold that stops almost everything.", {"power": 2.0, "radius": 85.0, "slow_seconds": 5.0}],
	&"spirit_lance": ["Spirit Lance", 28, AbilityData.Effect.BOLT, 3.5, "E6F0FF", "A lance that goes through every enemy.", {"power": 2.4, "pierces": true, "distance": 230.0}],
	&"arrow_rain": ["Arrow Rain", 31, AbilityData.Effect.RAIN, 11.0, "D9BF80", "Ten volleys fall around the mouse.", {"power": 1.1, "count": 10, "radius": 24.0, "seconds": 0.5, "distance": 190.0}],
	&"greater_mend": ["Greater Mend", 34, AbilityData.Effect.HEAL, 22.0, "99FFB3", "Heal half of your health.", {"power": 0.5}],
	&"thunderclap": ["Thunderclap", 37, AbilityData.Effect.NOVA, 8.0, "99B3FF", "Thunder rolls out from where you stand.", {"power": 3.6, "radius": 75.0}],
	&"shadow_bolts": ["Shadow Bolts", 40, AbilityData.Effect.BOLT, 4.0, "804DB3", "Five dark bolts that pass through enemies.", {"power": 1.2, "count": 5, "spread": 8.0, "pierces": true}],
	&"sun_ward": ["Sun Ward", 43, AbilityData.Effect.WARD, 25.0, "FFE073", "A shield that takes damage equal to 60% of your health.", {"power": 0.6, "seconds": 12.0}],
	&"storm_chain": ["Storm Chain", 46, AbilityData.Effect.CHAIN, 7.0, "66E0FF", "Lightning that jumps between ten enemies.", {"power": 2.3, "count": 10, "distance": 160.0}],
	&"blizzard": ["Blizzard", 49, AbilityData.Effect.RAIN, 14.0, "CCF2FF", "Ice falls around the mouse and slows everything.", {"power": 1.5, "count": 14, "radius": 30.0, "seconds": 0.5, "slow_seconds": 3.0, "distance": 200.0}],
	&"dragonfire": ["Dragonfire", 52, AbilityData.Effect.BOLT, 8.0, "FF4D1A", "Nine roaring flames in a wide cone.", {"power": 1.5, "count": 9, "spread": 8.0, "burn": 1.5, "distance": 140.0}],
	&"starfall": ["Starfall", 55, AbilityData.Effect.RAIN, 18.0, "FFB3F2", "Twelve stars crash down around the mouse.", {"power": 2.6, "count": 12, "radius": 36.0, "seconds": 0.7, "distance": 210.0}],
	&"hollow_star": ["Hollow Star", 58, AbilityData.Effect.BLAST, 30.0, "E673FF", "The last shard. It leaves nothing standing.", {"power": 13.0, "radius": 95.0, "seconds": 1.4, "distance": 200.0}],
}

static var _all: Dictionary[StringName, AbilityData] = {}


static func all() -> Array[AbilityData]:
	if _all.is_empty():
		for id: StringName in TABLE:
			var row: Array = TABLE[id]
			var ability := AbilityData.new()
			ability.id = id
			ability.shape = id
			ability.display_name = row[0]
			ability.unlock_level = row[1]
			ability.effect = row[2]
			ability.cooldown = row[3]
			ability.color = Color(row[4])
			ability.description = row[5]
			for field: String in row[6]:
				ability.set(field, row[6][field])
			_all[id] = ability
	return _all.values()


static func find(id: StringName) -> AbilityData:
	all()
	return _all.get(id)
