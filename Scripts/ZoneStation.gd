extends Interactable
## Trạm chức năng phong cách cozy pixel art: Quầy thu ngân gỗ + máy tính tiền vàng, Bàn cân, Quầy Sale, Bàn kiểm kho

signal station_interacted(zone_type: String)

@export var zone_type: String = "checkout"
@export var title_label: String = "Quầy Thanh Toán"
@export var accent_color: Color = Color("#A66F3E")

func _ready() -> void:
	super._ready()
	prompt_text = "[E] Mở " + title_label
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(142, 92)
	shape.shape = rect
	add_child(shape)

	var body := StaticBody2D.new()
	body.collision_layer = 1
	var bshape := CollisionShape2D.new()
	var brect := RectangleShape2D.new()
	brect.size = Vector2(118, 56)
	bshape.shape = brect
	body.add_child(bshape)
	add_child(body)
	queue_redraw()

func get_prompt_text() -> String:
	return "[E] " + title_label

func interact(_player: Node) -> void:
	station_interacted.emit(zone_type)

func _draw() -> void:
	# Bóng đổ
	draw_rect(Rect2(-58, -22, 120, 58), Color(0.14, 0.10, 0.08, 0.25), true)
	# Mặt bàn gỗ ấm giống ảnh mẫu
	PixelArt.box(self, Rect2(-60, -28, 120, 56), PixelArt.WOOD_MID, PixelArt.OUTLINE, 3.0)
	PixelArt.box(self, Rect2(-54, -22, 108, 28), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.0)

	match zone_type:
		"checkout":
			# Máy tính tiền màu vàng nổi bật + bảng đen menu (đúng ảnh mẫu!)
			PixelArt.box(self, Rect2(-44, -26, 28, 34), Color("#2D3A3C"), PixelArt.OUTLINE, 2.5)
			draw_line(Vector2(-38, -16), Vector2(-22, -16), Color("#DDE7E0"), 2.0)
			draw_line(Vector2(-38, -9), Vector2(-25, -9), Color("#DDE7E0"), 2.0)
			draw_line(Vector2(-38, -2), Vector2(-22, -2), Color("#DDE7E0"), 2.0)
			# Máy tính tiền vàng
			PixelArt.box(self, Rect2(-6, -24, 38, 22), PixelArt.GOLD, PixelArt.OUTLINE, 2.5)
			PixelArt.box(self, Rect2(2, -32, 22, 12), Color("#E3A824"), PixelArt.OUTLINE, 2.0)
			draw_rect(Rect2(6, -29, 14, 6), Color("#5D8E7A"), true)
			# Sổ ghi chép & bút
			PixelArt.box(self, Rect2(38, -14, 16, 16), Color("#FAF5E8"), PixelArt.OUTLINE, 1.8)
		"discount":
			PixelArt.box(self, Rect2(-40, -24, 80, 28), Color("#D64545"), PixelArt.OUTLINE, 2.5)
			draw_string(ThemeDB.fallback_font, Vector2(-40, -5), "SALE %", HORIZONTAL_ALIGNMENT_CENTER, 80, 14, Color("#FFF7E0"))
		"weighing":
			# Cân treo/để bàn màu xám bạc kiểu pixel art giống ảnh mẫu
			PixelArt.box(self, Rect2(-22, -34, 44, 24), Color("#CFD8DC"), PixelArt.OUTLINE, 2.5)
			draw_circle(Vector2(0, -22), 9, Color("#F8F4EC"))
			draw_arc(Vector2(0, -22), 9, 0, TAU, 16, PixelArt.OUTLINE, 2.0)
			draw_line(Vector2(0, -22), Vector2(4, -27), Color("#D64545"), 2.0)
			PixelArt.box(self, Rect2(-26, -6, 52, 10), Color("#78909C"), PixelArt.OUTLINE, 2.0)
		"inventory":
			# Các thùng gỗ kiểm kho xếp gọn
			PixelArt.box(self, Rect2(-42, -26, 36, 28), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.5)
			draw_line(Vector2(-42, -12), Vector2(-6, -12), PixelArt.WOOD_DARK, 2.0)
			PixelArt.box(self, Rect2(4, -26, 38, 28), Color("#C9A57C"), PixelArt.OUTLINE, 2.5)
			draw_line(Vector2(4, -12), Vector2(42, -12), PixelArt.WOOD_DARK, 2.0)

	# Bảng tên trạm gọn đẹp
	PixelArt.box(self, Rect2(-64, 30, 128, 20), Color("#FFFDF7"), PixelArt.OUTLINE, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(-64, 44), title_label, HORIZONTAL_ALIGNMENT_CENTER, 128, 11, PixelArt.OUTLINE)
