extends Interactable
## Kệ gỗ trưng bày sản phẩm pixel art có bảng giá vàng & icon sản phẩm rõ nét

@export var product_id: String = "milk"

var _product: Dictionary = {}

func _ready() -> void:
	super._ready()
	_product = DataManager.get_product(product_id)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(106, 78)
	shape.shape = rect
	add_child(shape)

	var body := StaticBody2D.new()
	body.collision_layer = 1
	var bshape := CollisionShape2D.new()
	var brect := RectangleShape2D.new()
	brect.size = Vector2(92, 48)
	bshape.shape = brect
	body.add_child(bshape)
	add_child(body)
	queue_redraw()

func get_prompt_text() -> String:
	if _product.is_empty():
		return "[E] Kệ trống"
	return "[E] Lấy %s (%s)" % [_product["name"], DataManager.format_vnd(int(_product["price"]))]

func interact(_player: Node) -> void:
	var res := CartManager.add_item_with_quest_check(product_id, 1)
	GameManager.show_toast(res["message"], not res["ok"])

func _draw() -> void:
	# Bóng kệ
	draw_rect(Rect2(-44, -18, 92, 50), Color(0.14, 0.10, 0.08, 0.25), true)
	# Thùng gỗ kệ hàng có viền nâu đậm kiểu Stardew
	PixelArt.box(self, Rect2(-46, -24, 92, 52), PixelArt.WOOD_MID, PixelArt.OUTLINE, 3.0)
	PixelArt.box(self, Rect2(-41, -19, 82, 34), PixelArt.WOOD_DEEP, PixelArt.OUTLINE, 2.0)

	# 3 icon thực phẩm pixel art sắc nét xếp trên kệ gỗ
	for col in range(3):
		var px := -28.0 + col * 28.0
		PixelArt.draw_product_icon(self, product_id, Vector2(px, -3.0), 26.0)

	# Thanh bảng giá màu vàng giống ảnh mẫu
	PixelArt.box(self, Rect2(-40, 14, 80, 14), PixelArt.GOLD, PixelArt.OUTLINE, 2.0)
	var price_short := "%dk" % int(int(_product.get("price", 0)) / 1000)
	draw_string(ThemeDB.fallback_font, Vector2(-40, 25), price_short, HORIZONTAL_ALIGNMENT_CENTER, 80, 10, PixelArt.OUTLINE)

	# Tên sản phẩm phía dưới kệ
	PixelArt.box(self, Rect2(-46, 30, 92, 18), Color("#FFFDF7"), PixelArt.OUTLINE, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(-46, 43), _product.get("name", product_id), HORIZONTAL_ALIGNMENT_CENTER, 92, 11, PixelArt.OUTLINE)
