extends Sprite2D

## Bitmap type for the two taglines, shared between the cover and the menu.
const TAGLINES := {
	"tl": "Bawat Kaluluwa, May Kapalit",
	"en": "Every Soul Has a Price",
}

const LETTERS := {
	"A":["...##...","..####..","..#..#..",".##..##.",".##..##.",".######.","##....##","##....##","##....##","##....##"],
	"B":["#######.",".##...##",".##...##",".##...##",".######.",".##...##",".##...##",".##...##",".##...##","#######."],
	"W":["##.......##","##.......##","##.......##","##...#...##",".##.###.##.",".##.###.##.",".##.#.#.##.",".####.####.","..##...##..","..##...##.."],
	"T":["########","##.##.##","#..##..#","...##...","...##...","...##...","...##...","...##...","...##...","..####.."],
	"K":["###...##",".##..##.",".##.##..",".####...",".####...",".#####..",".##.##..",".##..##.",".##..##.","###...##"],
	"L":["####....",".##.....",".##.....",".##.....",".##.....",".##.....",".##.....",".##....#",".##...##","########"],
	"U":["###...###",".##...##.",".##...##.",".##...##.",".##...##.",".##...##.",".##...##.",".##...##.",".##...##.","..#####.."],
	"M":["##......##","###....###","####..####","##.####.##","##..##..##","##..##..##","##......##","##......##","##......##","##......##"],
	"Y":["##....##","##....##",".##..##.",".##..##.","..####..","...##...","...##...","...##...","...##...","..####.."],
	"P":["#######.",".##...##",".##...##",".##...##",".##...##",".######.",".##.....",".##.....",".##.....","####...."],
	"I":["####",".##.",".##.",".##.",".##.",".##.",".##.",".##.",".##.","####"],
	",":["...","...","...","...","...","...","...",".##",".##",".#.","#.."],
	"E":["########",".##...##",".##....#",".##..#..",".#####..",".##..#..",".##.....",".##....#",".##...##","########"],
	"V":["##....##","##....##","##....##",".##..##.",".##..##.",".##..##.",".##..##.","..####..","..####..","...##..."],
	"R":["#######.",".##...##",".##...##",".##...##",".######.",".##.##..",".##..##.",".##..##.",".##..##.","###...##"],
	"S":[".######.","##....##","##......","##......",".#####..","...####.","......##","......##","##....##",".######."],
	"O":["..####..",".##..##.","##....##","##....##","##....##","##....##","##....##","##....##",".##..##.","..####.."],
	"H":["###..###","##....##","##....##","##....##","########","##....##","##....##","##....##","##....##","###..###"],
	"C":["..#####.",".##...##","##.....#","##......","##......","##......","##......","##.....#",".##...##","..#####."]
}

var caption := ""

func _init(compact := false) -> void:
	name = "TitleTagline"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# The mint flourish occupies the lower left, so center under the other letters.
	if compact:
		position = Vector2(265, 144)
		scale = Vector2(0.5, 0.5)
	else:
		position = Vector2(743, 348)

func _ready() -> void:
	refresh()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		refresh()

func refresh() -> void:
	var english := TranslationServer.get_locale().begins_with("en")
	var line: String = TAGLINES.en if english else TAGLINES.tl
	if caption == line:
		return
	caption = line
	texture = draw_caption(line.to_upper(), 6 if english else 4)

func draw_caption(line: String, spacing: int) -> ImageTexture:
	var x := 0
	var bits: Array[Vector2i] = []
	for ch in line:
		if ch == " ":
			x += 12
			continue
		var glyph: Array = LETTERS[ch]
		for y in glyph.size():
			for k in glyph[y].length():
				if glyph[y][k] == "#":
					bits.append(Vector2i(x + k * 2, y * 2))
		x += glyph[0].length() * 2 + spacing
	var img := Image.create(x + 6, 32, false, Image.FORMAT_RGBA8)
	for pt in bits:
		img.fill_rect(Rect2i(pt + Vector2i(0, 2), Vector2i(10, 11)), Color("#020916"))
	for pt in bits:
		img.fill_rect(Rect2i(pt + Vector2i(4, 6), Vector2i(2, 2)), Color("#775435"))
	for pt in bits:
		var ink := Color("#fff4ce").lerp(Color("#f3cd8c"), float(pt.y) / 19.0)
		img.fill_rect(Rect2i(pt + Vector2i(4, 4), Vector2i(2, 2)), ink)
	return ImageTexture.create_from_image(img)
