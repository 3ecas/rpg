class_name Rarity
## How special a piece of gear is. Better rarities have better numbers.

enum { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

const NAMES: Array[String] = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
const STRENGTH: Array[float] = [1.0, 1.12, 1.25, 1.4, 1.6]
const PRICE: Array[float] = [1.0, 1.6, 2.6, 4.5, 8.0]
const COLORS: Array[Color] = [Color(0.8, 0.8, 0.82), Color(0.4, 0.85, 0.4),
		Color(0.35, 0.6, 1.0), Color(0.75, 0.45, 1.0), Color(1.0, 0.6, 0.2)]


static func roll(luck := 1.0) -> int:
	var number := randf() / luck
	if number < 0.008:
		return EPIC
	if number < 0.07:
		return RARE
	return UNCOMMON if number < 0.35 else COMMON
