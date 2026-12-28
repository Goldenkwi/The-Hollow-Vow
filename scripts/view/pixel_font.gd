extends RefCounted
## Font piksel proporsional buatan sendiri. Tinggi kapital 7 px, huruf kecil 5 px,
## ekor 2 px. Digambar dari satu atlas, jadi semua teks tetap tajam di 480x270.

const LINE_H: int = 10
const SPACE_W: int = 3
const CELL_H: int = 9

## Baris glyph dipisah "/". Baris yang tidak ditulis dianggap kosong.
const GLYPHS: Dictionary = {
	"A": ".###./#...#/#...#/#####/#...#/#...#/#...#",
	"B": "####./#...#/#...#/####./#...#/#...#/####.",
	"C": ".###./#...#/#..../#..../#..../#...#/.###.",
	"D": "####./#...#/#...#/#...#/#...#/#...#/####.",
	"E": "####/#.../#.../###./#.../#.../####",
	"F": "####/#.../#.../###./#.../#.../#...",
	"G": ".###./#...#/#..../#.###/#...#/#...#/.###.",
	"H": "#...#/#...#/#...#/#####/#...#/#...#/#...#",
	"I": "###/.#./.#./.#./.#./.#./###",
	"J": "..##/...#/...#/...#/...#/#..#/.##.",
	"K": "#...#/#..#./#.#../##.../#.#../#..#./#...#",
	"L": "#.../#.../#.../#.../#.../#.../####",
	"M": "#...#/##.##/#.#.#/#.#.#/#...#/#...#/#...#",
	"N": "#...#/##..#/##..#/#.#.#/#..##/#..##/#...#",
	"O": ".###./#...#/#...#/#...#/#...#/#...#/.###.",
	"P": "####./#...#/#...#/####./#..../#..../#....",
	"Q": ".###./#...#/#...#/#...#/#.#.#/#..#./.##.#",
	"R": "####./#...#/#...#/####./#.#../#..#./#...#",
	"S": ".###/#.../#.../.##./...#/...#/###.",
	"T": "#####/..#../..#../..#../..#../..#../..#..",
	"U": "#...#/#...#/#...#/#...#/#...#/#...#/.###.",
	"V": "#...#/#...#/#...#/#...#/.#.#./.#.#./..#..",
	"W": "#...#/#...#/#...#/#.#.#/#.#.#/##.##/#...#",
	"X": "#...#/#...#/.#.#./..#../.#.#./#...#/#...#",
	"Y": "#...#/#...#/.#.#./..#../..#../..#../..#..",
	"Z": "#####/....#/...#./..#../.#.../#..../#####",
	"a": "..../..../.##./...#/.###/#..#/.###",
	"b": "#.../#.../###./#..#/#..#/#..#/###.",
	"c": "..../..../.###/#.../#.../#.../.###",
	"d": "...#/...#/.###/#..#/#..#/#..#/.###",
	"e": "..../..../.##./#..#/####/#.../.###",
	"f": "..#/.#./###/.#./.#./.#./.#.",
	"g": "..../..../.###/#..#/#..#/#..#/.###/...#/.##.",
	"h": "#.../#.../###./#..#/#..#/#..#/#..#",
	"i": "#/./#/#/#/#/#",
	"j": ".#/../.#/.#/.#/.#/.#/.#/#.",
	"k": "#.../#.../#..#/#.#./##../#.#./#..#",
	"l": "#./#./#./#./#./#./.#",
	"m": "...../...../####./#.#.#/#.#.#/#.#.#/#.#.#",
	"n": "..../..../###./#..#/#..#/#..#/#..#",
	"o": "..../..../.##./#..#/#..#/#..#/.##.",
	"p": "..../..../###./#..#/#..#/#..#/###./#.../#...",
	"q": "..../..../.###/#..#/#..#/#..#/.###/...#/...#",
	"r": ".../.../#.#/##./#../#../#..",
	"s": "..../..../.###/#.../.##./...#/###.",
	"t": ".#./.#./###/.#./.#./.#./..#",
	"u": "..../..../#..#/#..#/#..#/#..#/.###",
	"v": "...../...../#...#/#...#/.#.#./.#.#./..#..",
	"w": "...../...../#...#/#.#.#/#.#.#/#.#.#/.#.#.",
	"x": "..../..../#..#/#..#/.##./#..#/#..#",
	"y": "..../..../#..#/#..#/#..#/#..#/.###/...#/.##.",
	"z": "..../..../####/...#/.##./#.../####",
	"0": ".##./#..#/#..#/#..#/#..#/#..#/.##.",
	"1": ".#./##./.#./.#./.#./.#./###",
	"2": ".##./#..#/...#/..#./.#../#.../####",
	"3": "###./...#/...#/.##./...#/...#/###.",
	"4": "#..#/#..#/#..#/####/...#/...#/...#",
	"5": "####/#.../###./...#/...#/#..#/.##.",
	"6": ".##./#.../#.../###./#..#/#..#/.##.",
	"7": "####/...#/...#/..#./..#./.#../.#..",
	"8": ".##./#..#/#..#/.##./#..#/#..#/.##.",
	"9": ".##./#..#/#..#/.###/...#/...#/.##.",
	".": "././././././#",
	",": "../../../../../.#/.#/#.",
	":": "././#/./././#",
	";": "../../.#/../../.#/.#/#.",
	"!": "#/#/#/#/#/./#",
	"?": ".##./#..#/...#/..#./.#../..../.#..",
	"'": "#/#",
	"\"": "#.#/#.#",
	"(": ".#/#./#./#./#./#./.#",
	")": "#./.#/.#/.#/.#/.#/#.",
	"[": "##/#./#./#./#./#./##",
	"]": "##/.#/.#/.#/.#/.#/##",
	"-": ".../.../.../###",
	"+": "...../...../..#../..#../#####/..#../..#..",
	"/": "...#/...#/..#./..#./.#../#.../#...",
	"%": "##..#/##..#/...#./..#../.#.../#..##/#..##",
	"=": "..../..../..../####/..../####",
	"_": "..../..../..../..../..../..../####",
	"*": ".../#.#/.#./#.#",
	"<": ".../..#/.#./#../.#./..#",
	">": ".../#../.#./..#/.#./#..",
	"&": ".##../#..#./#.#../.#.../#.#.#/#..#./.##.#",
	"#": ".#.#./.#.#./#####/.#.#./#####/.#.#./.#.#.",
}

static var _atlas: ImageTexture = null
static var _slots: Dictionary = {}


static func _ensure() -> void:
	if _atlas != null:
		return
	var total: int = 1
	for glyph: String in GLYPHS:
		total += _glyph_width(glyph) + 1
	var image: Image = Image.create_empty(total, CELL_H, false, Image.FORMAT_RGBA8)
	image.fill(Color(1.0, 1.0, 1.0, 0.0))
	var x: int = 0
	for glyph: String in GLYPHS:
		var rows: PackedStringArray = str(GLYPHS[glyph]).split("/")
		var width: int = _glyph_width(glyph)
		for y: int in mini(rows.size(), CELL_H):
			for i: int in rows[y].length():
				if rows[y][i] == "#":
					image.set_pixel(x + i, y, Color.WHITE)
		_slots[glyph] = Rect2(x, 0, width, CELL_H)
		x += width + 1
	_atlas = ImageTexture.create_from_image(image)


static func _glyph_width(glyph: String) -> int:
	return str(GLYPHS[glyph]).get_slice("/", 0).length()


## Melepas tekstur saat game ditutup supaya tidak dilaporkan bocor.
static func release() -> void:
	_atlas = null
	_slots.clear()


static func has_glyph(symbol: String) -> bool:
	return symbol == " " or GLYPHS.has(symbol)


static func width_of(text: String, zoom: int = 1) -> int:
	var width: int = 0
	for symbol: String in text:
		if symbol == " ":
			width += SPACE_W + 1
		else:
			width += _glyph_width(symbol if GLYPHS.has(symbol) else "?") + 1
	return maxi(0, width - 1) * zoom


static func write(ci: CanvasItem, at: Vector2, text: String, color: Color, zoom: int = 1) -> void:
	_ensure()
	var x: float = floorf(at.x)
	var y: float = floorf(at.y)
	for symbol: String in text:
		if symbol == " ":
			x += float((SPACE_W + 1) * zoom)
			continue
		var slot: Rect2 = _slots[symbol if _slots.has(symbol) else "?"]
		ci.draw_texture_rect_region(_atlas, Rect2(Vector2(x, y), slot.size * float(zoom)), slot, color)
		x += (slot.size.x + 1.0) * float(zoom)


## Teks dengan bayangan satu piksel. Dipakai di atas dunia game.
static func write_shadowed(ci: CanvasItem, at: Vector2, text: String, color: Color, zoom: int = 1) -> void:
	var shade: Color = Color(0.043, 0.039, 0.063, color.a)
	var offset: float = float(zoom)
	write(ci, at + Vector2(offset, offset), text, shade, zoom)
	write(ci, at + Vector2(-offset, 0.0), text, shade, zoom)
	write(ci, at + Vector2(offset, 0.0), text, shade, zoom)
	write(ci, at, text, color, zoom)


static func write_centered(ci: CanvasItem, at: Vector2, text: String, color: Color, zoom: int = 1) -> void:
	write_shadowed(ci, at - Vector2(floorf(width_of(text, zoom) * 0.5), 0.0), text, color, zoom)


static func write_right(ci: CanvasItem, at: Vector2, text: String, color: Color, zoom: int = 1) -> void:
	write_shadowed(ci, at - Vector2(float(width_of(text, zoom)), 0.0), text, color, zoom)


## Sengaja tidak bernama wrap(): fungsi global dengan nama itu selalu menang.
static func split_lines(text: String, max_width: int) -> Array[String]:
	var lines: Array[String] = []
	var line: String = ""
	for word: String in text.split(" ", false):
		var trial: String = word if line == "" else line + " " + word
		if line != "" and width_of(trial) > max_width:
			lines.append(line)
			line = word
		else:
			line = trial
	if line != "":
		lines.append(line)
	return lines


## Menulis paragraf dan mengembalikan y setelah baris terakhir.
static func write_block(ci: CanvasItem, at: Vector2, text: String, color: Color, max_width: int) -> float:
	var y: float = at.y
	for line: String in split_lines(text, max_width):
		write(ci, Vector2(at.x, y), line, color)
		y += float(LINE_H)
	return y
