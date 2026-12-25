extends RefCounted
class_name PixelArt
## Bộ tiện ích vẽ đồ họa Pixel Art ấm cúng (phong cách Stardew Valley) + cache icon thực phẩm 16x16 cho cả bản đồ và UI

const OUTLINE := Color("#2B1B17")
const WOOD_LIGHT := Color("#C99660")
const WOOD_MID := Color("#A66F3E")
const WOOD_DARK := Color("#784A26")
const WOOD_DEEP := Color("#543118")
const CREAM_A := Color("#EFE3C8")
const CREAM_B := Color("#DFCFAF")
const FLOOR_LIGHT := Color("#8DBBB2")
const FLOOR_DARK := Color("#78A69D")
const FLOOR_SHADOW := Color("#5C877F")
const GOLD := Color("#F4C542")
const GOLD_DARK := Color("#C7911F")
const LEAF_LIGHT := Color("#74B95A")
const LEAF_MID := Color("#458742")
const LEAF_DARK := Color("#2B5C2D")
const POT_LIGHT := Color("#D67D6B")
const POT_DARK := Color("#9E483A")

static var _icon_cache: Dictionary = {}

const PRODUCT_PALETTES := {
	"apple": {
		"o": "#2B1B17", "r": "#D93B3B", "d": "#A32229", "h": "#FF8F8F", "w": "#FFE5E5",
		"s": "#6D4127", "g": "#5DB54B", "l": "#2E7D32"
	},
	"milk": {
		"o": "#2B1B17", "w": "#F7FAFC", "s": "#DCE6F0", "b": "#4A9AE8", "d": "#276AB5", "c": "#9BD0FF"
	},
	"bread": {
		"o": "#2B1B17", "l": "#F5C97B", "m": "#DC964A", "d": "#A36124", "s": "#753E14"
	},
	"water": {
		"o": "#2B1B17", "c": "#9CEBF7", "w": "#E3FBFF", "b": "#2196F3", "d": "#1260A8"
	},
	"juice": {
		"o": "#2B1B17", "o1": "#FFAB2E", "o2": "#F07A0E", "o3": "#C45400", "w": "#FFF3C4", "g": "#56B847"
	},
	"carrot": {
		"o": "#2B1B17", "c1": "#FF9838", "c2": "#EB6E1F", "c3": "#B5480D", "g": "#5CB848", "l": "#2E7D32"
	},
	"cheese": {
		"o": "#2B1B17", "y1": "#FFE566", "y2": "#F5BE2E", "y3": "#CC8E12", "h": "#9E6A0A"
	},
	"rice": {
		"o": "#2B1B17", "w": "#F7EFE0", "s": "#DECDB1", "d": "#B89E78", "r": "#D9433B", "g": "#F2C542"
	},
	"egg": {
		"o": "#2B1B17", "w": "#FFF6E5", "s": "#E6CFA8", "c": "#C7A479", "b": "#D99A6C", "e": "#F2C59B"
	},
	"fish": {
		"o": "#2B1B17", "b": "#4DA8DA", "d": "#2B74A8", "l": "#A8E0F9", "w": "#EBF8FF", "f": "#FF9B85"
	},
	"bag": {
		"o": "#2B1B17", "l": "#EED2A3", "m": "#D4AE74", "d": "#A87E45", "r": "#D9433B", "g": "#74B95A"
	},
	"box": {
		"o": "#2B1B17", "l": "#E6C193", "m": "#C8955E", "d": "#966535", "t": "#F7E5C8", "b": "#2E7D32"
	},
	"star_on": {
		"o": "#5C3317", "y": "#FFD43B", "h": "#FFF3A8", "d": "#E69500"
	},
	"star_off": {
		"o": "#6E6259", "g": "#DED7CC", "h": "#EFEAE1", "d": "#BEB5A8"
	}
}

const PRODUCT_GRIDS := {
	"apple": [
		".......oo.oo....",
		"......osogggo...",
		".....osoglggo...",
		"...oo.osogoo....",
		"..orrrooorrro...",
		".orhwrrrrrrrrdo.",
		".orwrrrrrrrrrdo.",
		".orrrrrrrrrrrdo.",
		".orrrrrrrrrrrdo.",
		".orrrrrrrrrrrdo.",
		".odrrrrrrrrrdo..",
		"..odrrrrrrrddo..",
		"..oodrroorrdo...",
		"...ooooooooo....",
		"................",
		"................"
	],
	"milk": [
		".....oooooo.....",
		"....obbbbddo....",
		"...obccccccbo...",
		"..oowwwwwwwsso..",
		"..owwwwwwwwwso..",
		"..owbbbbbbbbso..",
		"..owbddbdbbdso..",
		"..owbbbwwbbbso..",
		"..owbbwwwwbbso..",
		"..owbbbwwbbbso..",
		"..owbbbbbbbbso..",
		"..owwwwwwwwwso..",
		"..osssssssssso..",
		"..oooooooooooo..",
		"................",
		"................"
	],
	"bread": [
		"................",
		"...oooooooooo...",
		"..olllllllllmo..",
		".ollslmlslmlmmo.",
		".olllsmllsmllmo.",
		".ollllllllllmmo.",
		".ommmmmmmmmmmdo.",
		".ommmmmmmmmmmdo.",
		".odddddddddddso.",
		".osssssssssssso.",
		"..oooooooooooo..",
		"................",
		"................",
		"................",
		"................",
		"................"
	],
	"water": [
		"......oooo......",
		"......obbo......",
		"......oddo......",
		".....ooccco.....",
		"....ocwcccco....",
		"....ocwcccco....",
		"....obbbbbbo....",
		"....obwccwbo....",
		"....obbbbbbo....",
		"....ocwcccco....",
		"....occcccco....",
		"....occcccdo....",
		"....oddddddo....",
		".....oooooo.....",
		"................",
		"................"
	],
	"juice": [
		"......ogg.......",
		".....ooggoo.....",
		"....oowwwwooo...",
		"...o11111111oo..",
		"...o111111122o..",
		"...o1wwwwww22o..",
		"...o1w2222w22o..",
		"...o1w2112w22o..",
		"...o1w2222w22o..",
		"...o1wwwwww22o..",
		"...o222222233o..",
		"...o222222233o..",
		"...o333333333o..",
		"...ooooooooooo..",
		"................",
		"................"
	],
	"carrot": [
		"........ogogo...",
		".......oglglo...",
		"......ooglggoo..",
		".......oolloo...",
		"......o11122o...",
		".....o113112o...",
		"....o1111222o...",
		"...o1122232o....",
		"...o112222o.....",
		"..o122322o......",
		"..o22223o.......",
		".o22322o........",
		".o233oo.........",
		"..ooo...........",
		"................",
		"................"
	],
	"cheese": [
		"................",
		"......ooooooo...",
		"....oo111111oo..",
		"...o11h1111111o.",
		"..o1111111h111o.",
		".o222222222222o.",
		".o22hh22222223o.",
		".o22hh2222h223o.",
		".o222222222223o.",
		".o2222h2222223o.",
		".o333333333333o.",
		".oooooooooooooo.",
		"................",
		"................",
		"................",
		"................"
	],
	"rice": [
		".....oooooo.....",
		"....owwssswo....",
		".....orrrro.....",
		"....owwssswo....",
		"...owwwwwwwso...",
		"..owwggggggwso..",
		"..owgwwggwwgso..",
		"..owwwwwwwwwso..",
		"..owwwddddwwso..",
		"..owssssssssso..",
		"..osssddddssso..",
		"...osssssssso...",
		"...oooooooooo...",
		"................",
		"................",
		"................"
	],
	"egg": [
		"................",
		"................",
		"....ooo..ooo....",
		"...owweoowweo...",
		"..owwbeoowwbeo..",
		"..owbbeoowbbeo..",
		".oooooooooooooo.",
		".osssssssssssso.",
		".oscsscsscscsso.",
		".occcccccccccco.",
		".osssssssssssso.",
		".occcccccccccco.",
		"..oooooooooooo..",
		"................",
		"................",
		"................"
	],
	"fish": [
		"................",
		"................",
		"......ooooo..oo.",
		"....oobllldoobo.",
		"..oobllwwldddbo.",
		".ooblbbwwfdddbo.",
		".oolblwwffdddbo.",
		".ooblbbwwfdddbo.",
		"..oobbbbbddoobo.",
		"...ooodddoo..oo.",
		"....ooooo.......",
		"................",
		"................",
		"................",
		"................",
		"................"
	],
	"bag": [
		".....oooooo.....",
		"....olllldlo....",
		"....olmmmdlo....",
		".....orrrro.....",
		"...oolllllloo...",
		"..ollmmmmmmmdo..",
		"..olmmggggmmdo..",
		"..olmmgllgmmdo..",
		"..olmmggggmmdo..",
		"..olmmmmmmmmdo..",
		"..oddddddddddo..",
		"..odmmmmmmmmdo..",
		"...oddddddddo...",
		"....oooooooo....",
		"................",
		"................"
	],
	"box": [
		"................",
		"..oooooooooooo..",
		".ollltttttllllo.",
		".olltttttttlllo.",
		".oooooooooooooo.",
		".ommmtttttmmmmo.",
		".ommmtbbbttmmmo.",
		".ommmmmmmmmmmmo.",
		".odmmmmmmmmmmdo.",
		".oddddddddddddo.",
		".oddddddddddddo.",
		"..oooooooooooo..",
		"................",
		"................",
		"................",
		"................"
	],
	"star_on": [
		".......oo.......",
		"......ohyo......",
		"......ohyo......",
		".....ohyyyo.....",
		".oooohyyyyyoooo.",
		"oyhhyyyyyyyyyyoo",
		".oyhyyyyyyyyddo.",
		"..oyyyyyyyyyddo.",
		"...oyyyyyyyddo..",
		"...oyyyddyyyoo..",
		"..oyyyo..odddo..",
		"..oyyo....oddo..",
		".oyyo......oddo.",
		".ooo........ooo.",
		"................",
		"................"
	],
	"star_off": [
		".......oo.......",
		"......ohgo......",
		"......ohgo......",
		".....ohgggo.....",
		".oooohgggggoooo.",
		"oghhggggggggggoo",
		".oghggggggggddo.",
		"..ogggggggggddo.",
		"...ogggggggddo..",
		"...ogggddgggoo..",
		"..ogggo..odddo..",
		"..oggo....oddo..",
		".oggo......oddo.",
		".ooo........ooo.",
		"................",
		"................"
	]
}

static func get_product_texture(product_id: String, scale: int = 2) -> ImageTexture:
	var key := "%s_%d" % [product_id, scale]
	if _icon_cache.has(key):
		return _icon_cache[key]

	var grid: Array = PRODUCT_GRIDS.get(product_id, PRODUCT_GRIDS["apple"])
	var pal: Dictionary = PRODUCT_PALETTES.get(product_id, PRODUCT_PALETTES["apple"])
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	for y in range(mini(grid.size(), 16)):
		var row: String = grid[y]
		for x in range(mini(row.length(), 16)):
			var ch := row[x]
			if ch == ".":
				continue
			var col_hex: String = _lookup_pal(pal, ch, product_id)
			img.set_pixel(x, y, Color(col_hex))

	if scale > 1:
		img.resize(16 * scale, 16 * scale, Image.INTERPOLATE_NEAREST)
	var tex := ImageTexture.create_from_image(img)
	_icon_cache[key] = tex
	return tex

static func _lookup_pal(pal: Dictionary, ch: String, product_id: String) -> String:
	if pal.has(ch):
		return pal[ch]
	if product_id == "juice":
		if ch == "1": return pal["o1"]
		if ch == "2": return pal["o2"]
		if ch == "3": return pal["o3"]
	if product_id == "carrot":
		if ch == "1": return pal["c1"]
		if ch == "2": return pal["c2"]
		if ch == "3": return pal["c3"]
	if product_id == "cheese":
		if ch == "1": return pal["y1"]
		if ch == "2": return pal["y2"]
		if ch == "3": return pal["y3"]
	return "#FFFFFF"

static func draw_product_icon(canvas: CanvasItem, product_id: String, pos: Vector2, draw_size: float = 26.0) -> void:
	var tex := get_product_texture(product_id, 2)
	canvas.draw_texture_rect(tex, Rect2(pos.x - draw_size * 0.5, pos.y - draw_size * 0.5, draw_size, draw_size), false)

static func box(canvas: CanvasItem, rect: Rect2, fill: Color, border: Color = OUTLINE, border_w: float = 2.5) -> void:
	canvas.draw_rect(rect, fill, true)
	if border_w > 0.0:
		canvas.draw_rect(rect, border, false, border_w)

static func pixel_shadow(canvas: CanvasItem, pos: Vector2, rx: float = 16.0, ry: float = 7.0) -> void:
	canvas.draw_set_transform(pos, 0.0, Vector2(1.0, ry / maxf(rx, 1.0)))
	canvas.draw_circle(Vector2.ZERO, rx, Color(0.14, 0.10, 0.08, 0.28))
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func draw_potted_plant(canvas: CanvasItem, pos: Vector2, flower_color: Color = Color.TRANSPARENT) -> void:
	pixel_shadow(canvas, pos + Vector2(0, 12), 14, 6)
	box(canvas, Rect2(pos.x - 11, pos.y - 2, 22, 16), POT_DARK, OUTLINE, 2.5)
	box(canvas, Rect2(pos.x - 13, pos.y - 7, 26, 7), POT_LIGHT, OUTLINE, 2.5)
	canvas.draw_rect(Rect2(pos.x - 9, pos.y - 5, 18, 3), WOOD_DEEP, true)
	canvas.draw_rect(Rect2(pos.x - 2, pos.y - 24, 4, 19), LEAF_DARK, true)
	box(canvas, Rect2(pos.x - 12, pos.y - 21, 10, 8), LEAF_MID, OUTLINE, 2.0)
	box(canvas, Rect2(pos.x + 2, pos.y - 23, 10, 8), LEAF_MID, OUTLINE, 2.0)
	box(canvas, Rect2(pos.x - 6, pos.y - 31, 12, 10), LEAF_LIGHT, OUTLINE, 2.0)
	if flower_color != Color.TRANSPARENT:
		box(canvas, Rect2(pos.x - 5, pos.y - 37, 10, 10), flower_color, OUTLINE, 2.0)
		canvas.draw_rect(Rect2(pos.x - 2, pos.y - 34, 4, 4), GOLD, true)

static func draw_chibi_character(
	canvas: CanvasItem,
	origin: Vector2,
	skin: Color,
	hair: Color,
	shirt: Color,
	pants: Color,
	hat_color: Color,
	has_hat: bool,
	has_apron: bool,
	bob: float,
	facing: Vector2,
	walk_phase: float,
	is_bun: bool = false
) -> void:
	var p := origin + Vector2(0, bob)
	pixel_shadow(canvas, origin + Vector2(0, 16), 15, 6.5)

	var step := sin(walk_phase) * 3.5 if walk_phase != 0.0 else 0.0
	box(canvas, Rect2(p.x - 9, p.y + 8 + step * 0.4, 7, 9), pants, OUTLINE, 2.0)
	box(canvas, Rect2(p.x + 2, p.y + 8 - step * 0.4, 7, 9), pants, OUTLINE, 2.0)

	box(canvas, Rect2(p.x - 11, p.y - 8, 22, 18), shirt, OUTLINE, 2.5)
	box(canvas, Rect2(p.x - 15, p.y - 6, 5, 11), shirt.darkened(0.1), OUTLINE, 2.0)
	box(canvas, Rect2(p.x + 10, p.y - 6, 5, 11), shirt.darkened(0.1), OUTLINE, 2.0)
	if has_apron:
		box(canvas, Rect2(p.x - 7, p.y - 3, 14, 13), Color("#FAF5E8"), OUTLINE, 1.8)
		canvas.draw_rect(Rect2(p.x + 2, p.y - 6, 5, 3), GOLD, true)

	if is_bun:
		box(canvas, Rect2(p.x - 7, p.y - 36, 14, 10), hair, OUTLINE, 2.0)
	box(canvas, Rect2(p.x - 15, p.y - 29, 30, 22), hair, OUTLINE, 2.5)

	box(canvas, Rect2(p.x - 11, p.y - 27, 22, 19), skin, OUTLINE, 2.5)
	canvas.draw_rect(Rect2(p.x - 11, p.y - 27, 22, 6), hair, true)
	canvas.draw_rect(Rect2(p.x - 11, p.y - 22, 4, 5), hair, true)
	canvas.draw_rect(Rect2(p.x + 7, p.y - 22, 4, 5), hair, true)

	canvas.draw_rect(Rect2(p.x - 9, p.y - 14, 4, 3), Color(0.95, 0.52, 0.50, 0.55), true)
	canvas.draw_rect(Rect2(p.x + 5, p.y - 14, 4, 3), Color(0.95, 0.52, 0.50, 0.55), true)

	var ex := clampf(facing.x, -1.0, 1.0) * 1.5
	canvas.draw_rect(Rect2(p.x - 6 + ex, p.y - 19, 3, 5), OUTLINE, true)
	canvas.draw_rect(Rect2(p.x + 3 + ex, p.y - 19, 3, 5), OUTLINE, true)
	canvas.draw_rect(Rect2(p.x - 5 + ex, p.y - 19, 1, 2), Color.WHITE, true)
	canvas.draw_rect(Rect2(p.x + 4 + ex, p.y - 19, 1, 2), Color.WHITE, true)

	if has_hat:
		box(canvas, Rect2(p.x - 18, p.y - 29, 36, 6), hat_color, OUTLINE, 2.5)
		box(canvas, Rect2(p.x - 12, p.y - 36, 24, 9), hat_color.lightened(0.08), OUTLINE, 2.5)
		canvas.draw_rect(Rect2(p.x - 11, p.y - 30, 22, 3), Color("#6D3F2E"), true)
