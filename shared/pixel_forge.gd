class_name PixelForge
## Turns rough patterns into shaded pixel art: smooths the steps, lights the top
## left edges, darkens the bottom right and adds an outline.

const EMPTY := 46
const WARM := Color(1.0, 0.96, 0.86)
const COLD := Color(0.05, 0.03, 0.09)


## A grid of letters. "." is empty.
class Cells:
	var w := 0
	var h := 0
	var data := PackedByteArray()

	func _init(width: int, height: int) -> void:
		w = width
		h = height
		data.resize(w * h)
		data.fill(EMPTY)

	func at(x: int, y: int) -> int:
		return data[y * w + x] if x >= 0 and y >= 0 and x < w and y < h else EMPTY


static func from_rows(rows: Array) -> Cells:
	var cells := Cells.new(String(rows[0]).length(), rows.size())
	for y in cells.h:
		for x in cells.w:
			cells.data[y * cells.w + x] = String(rows[y]).unicode_at(x)
	return cells


## The rows are the left half, and the right half mirrors them.
static func from_half(rows: Array) -> Cells:
	return from_rows(rows.map(func(row: String) -> String: return row + row.reverse()))


## Asks the function for the letter of every pixel. 0 is empty.
static func from_shape(width: int, height: int, letter: Callable) -> Cells:
	var cells := Cells.new(width, height)
	for y in height:
		for x in width:
			var found: int = letter.call(x, y)
			if found != 0:
				cells.data[y * width + x] = found
	return cells


## Twice the size, with the corners of the steps rounded off.
static func smooth(from: Cells) -> Cells:
	var cells := Cells.new(from.w * 2, from.h * 2)
	for y in from.h:
		for x in from.w:
			var here := from.at(x, y)
			var up := from.at(x, y - 1)
			var right := from.at(x + 1, y)
			var left := from.at(x - 1, y)
			var down := from.at(x, y + 1)
			var i := y * 2 * cells.w + x * 2
			cells.data[i] = up if left == up and left != down and up != right else here
			cells.data[i + 1] = right if up == right and up != left and right != down else here
			cells.data[i + cells.w] = left if down == left and down != right and left != up else here
			cells.data[i + cells.w + 1] = down if right == down and right != up and down != left else here
	return cells


## One pixel larger on every side, for the outline.
static func paint(cells: Cells, colors: Dictionary[int, Color], outline: Color) -> Image:
	var image := Image.create_empty(cells.w + 2, cells.h + 2, false, Image.FORMAT_RGBA8)
	for y in range(-1, cells.h + 1):
		for x in range(-1, cells.w + 1):
			var here := cells.at(x, y)
			if here == EMPTY:
				if cells.at(x - 1, y) != EMPTY or cells.at(x + 1, y) != EMPTY or cells.at(x, y - 1) != EMPTY or cells.at(x, y + 1) != EMPTY:
					image.set_pixel(x + 1, y + 1, outline)
				continue
			image.set_pixel(x + 1, y + 1, shade(colors.get(here, Color.MAGENTA), _light(cells, x, y, here)))
	return image


## From -1, dark, to 1, bright.
static func shade(color: Color, light: float) -> Color:
	var shaded := color.lerp(WARM, light) if light > 0.0 else color.lerp(COLD, -light)
	shaded.a = color.a
	return shaded


static func grain(x: int, y: int) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233) * 43758.5453, 1.0) - 0.5


static func _light(cells: Cells, x: int, y: int, here: int) -> float:
	var light := (0.5 - float(y) / cells.h) * 0.14 + grain(x, y) * 0.07
	if cells.at(x, y - 1) == EMPTY or cells.at(x - 1, y) == EMPTY:
		light += 0.36
	elif cells.at(x, y - 2) == EMPTY or cells.at(x - 2, y) == EMPTY:
		light += 0.14
	if cells.at(x, y + 1) == EMPTY or cells.at(x + 1, y) == EMPTY:
		light -= 0.4
	elif cells.at(x, y + 2) == EMPTY or cells.at(x + 2, y) == EMPTY:
		light -= 0.16
	if cells.at(x, y - 1) != here and cells.at(x, y - 1) != EMPTY:
		light -= 0.16
	return light
