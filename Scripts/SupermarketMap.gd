extends Node2D
## Bản đồ siêu thị phong cách Cozy Pixel Art (giống ảnh mẫu: tường sọc kem, nền gạch thoi xanh ngọc, kệ gỗ, chậu hoa, lịch, chổi, phòng kho)

const MAP_W := 1280
const MAP_H := 720

func _ready() -> void:
	_build_walls()
	queue_redraw()

func _build_walls() -> void:
	var wall_rects := [
		Rect2(0, 62, MAP_W, 118),            # Tường trên (có sọc kem + ốp gỗ)
		Rect2(0, MAP_H - 22, MAP_W, 24),     # Tường dưới
		Rect2(0, 62, 40, MAP_H - 62),        # Tường trái
		Rect2(MAP_W - 40, 62, 40, MAP_H - 62), # Tường phải
		Rect2(920, 62, 320, 210)             # Vách phòng kho phía trên phải
	]
	for r in wall_rects:
		var body := StaticBody2D.new()
		body.collision_layer = 1
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = r.size
		shape.shape = rect
		body.position = r.position + r.size * 0.5
		body.add_child(shape)
		add_child(body)

func _draw() -> void:
	# 1. Nền gỗ khung ngoài ấm áp
	draw_rect(Rect2(0, 62, MAP_W, MAP_H - 62), PixelArt.WOOD_DEEP, true)

	# 2. Nền gạch thoi xanh ngọc - xám dịu (diamond tiles giống ảnh mẫu)
	var floor_rect := Rect2(40, 178, MAP_W - 80, MAP_H - 200)
	draw_rect(floor_rect, PixelArt.FLOOR_LIGHT, true)
	var step := 44
	for gy in range(int(floor_rect.position.y) - step, int(floor_rect.end.y) + step, step):
		for gx in range(int(floor_rect.position.x) - step, int(floor_rect.end.x) + step, step):
			var idx := (int((gx) / step) + int((gy) / step)) % 2
			if idx == 0:
				var cx := float(gx) + step * 0.5
				var cy := float(gy) + step * 0.5
				var pts := PackedVector2Array([
					Vector2(cx, cy - step * 0.5),
					Vector2(cx + step * 0.5, cy),
					Vector2(cx, cy + step * 0.5),
					Vector2(cx - step * 0.5, cy)
				])
				draw_colored_polygon(pts, PixelArt.FLOOR_DARK)
				draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), PixelArt.FLOOR_SHADOW, 1.0)

	# Đổ bóng nhẹ chân tường lên sàn
	draw_rect(Rect2(40, 178, MAP_W - 80, 16), Color(0.15, 0.22, 0.20, 0.22), true)

	# 3. Tường trên có giấy dán sọc kem + ốp gỗ wainscoting
	draw_rect(Rect2(40, 62, MAP_W - 80, 116), PixelArt.CREAM_A, true)
	for sx in range(40, MAP_W - 40, 28):
		draw_rect(Rect2(sx, 62, 14, 72), PixelArt.CREAM_B, true)
	# Ốp gỗ chân tường
	PixelArt.box(self, Rect2(40, 134, MAP_W - 80, 44), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.5)
	draw_rect(Rect2(40, 134, MAP_W - 80, 8), PixelArt.WOOD_MID, true)
	draw_rect(Rect2(40, 168, MAP_W - 80, 10), PixelArt.WOOD_DARK, true)

	# 4. Phòng kho bên trên phải (đúng bố cục ảnh mẫu!)
	PixelArt.box(self, Rect2(920, 62, 320, 210), PixelArt.WOOD_MID, PixelArt.OUTLINE, 3.0)
	draw_rect(Rect2(928, 92, 304, 110), PixelArt.CREAM_A, true)
	for sx in range(928, 1232, 28):
		draw_rect(Rect2(sx, 92, 14, 110), PixelArt.CREAM_B, true)
	PixelArt.box(self, Rect2(928, 200, 304, 62), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.5)
	draw_rect(Rect2(928, 248, 304, 14), PixelArt.WOOD_DARK, true)
	# Cửa phòng kho
	PixelArt.box(self, Rect2(1045, 165, 68, 96), PixelArt.WOOD_MID, PixelArt.OUTLINE, 3.0)
	PixelArt.box(self, Rect2(1053, 174, 52, 76), PixelArt.WOOD_DARK, PixelArt.OUTLINE, 2.0)
	PixelArt.box(self, Rect2(1092, 216, 8, 12), PixelArt.GOLD, PixelArt.OUTLINE, 1.5)
	# Bảng hiệu nhỏ trên cửa kho
	PixelArt.box(self, Rect2(1058, 136, 42, 16), Color("#4A7A76"), PixelArt.OUTLINE, 2.0)
	# Túi rác & thùng hàng & cây chổi cạnh cửa kho
	PixelArt.box(self, Rect2(1002, 224, 34, 36), Color("#5B6E73"), PixelArt.OUTLINE, 2.5)
	PixelArt.box(self, Rect2(1118, 226, 38, 36), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.5)
	draw_line(Vector2(1182, 248), Vector2(1222, 198), PixelArt.WOOD_DEEP, 5.0)
	PixelArt.box(self, Rect2(1170, 242, 22, 16), PixelArt.GOLD, PixelArt.OUTLINE, 2.0)

	# 5. Trang trí tường trên: Tranh rau củ, Lịch treo tường có dấu X đỏ, Cửa gỗ, Kệ lọ nhỏ
	# Tranh trái
	PixelArt.box(self, Rect2(95, 76, 80, 42), Color("#C75B5B"), PixelArt.OUTLINE, 2.5)
	draw_rect(Rect2(101, 82, 68, 30), Color("#F2E5C6"), true)
	draw_circle(Vector2(120, 98), 8, Color("#E67E22"))
	draw_circle(Vector2(145, 97), 8, Color("#458742"))
	# Lịch treo tường (giống ảnh mẫu!)
	PixelArt.box(self, Rect2(310, 74, 62, 68), Color("#F8F4EC"), PixelArt.OUTLINE, 2.5)
	draw_rect(Rect2(310, 74, 62, 14), Color("#D64545"), true)
	for row in range(3):
		for col in range(4):
			var cx := 318 + col * 13
			var cy := 96 + row * 14
			draw_rect(Rect2(cx, cy, 8, 8), Color("#E0D5C0"), true)
	draw_string(ThemeDB.fallback_font, Vector2(319, 118), "X", HORIZONTAL_ALIGNMENT_CENTER, 10, 12, Color("#D64545"))
	draw_string(ThemeDB.fallback_font, Vector2(345, 132), "X", HORIZONTAL_ALIGNMENT_CENTER, 10, 12, Color("#D64545"))

	# Cửa chính phía trên
	PixelArt.box(self, Rect2(440, 76, 78, 102), PixelArt.WOOD_MID, PixelArt.OUTLINE, 3.0)
	PixelArt.box(self, Rect2(449, 86, 60, 82), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.0)
	PixelArt.box(self, Rect2(494, 130, 9, 12), PixelArt.GOLD, PixelArt.OUTLINE, 1.5)
	# Thảm nhỏ trước cửa trên
	PixelArt.box(self, Rect2(448, 186, 62, 28), Color("#4A5D5E"), PixelArt.OUTLINE, 2.5)

	# Thảm vàng nhạt dưới khu thu ngân
	PixelArt.box(self, Rect2(454, 282, 172, 108), Color("#CBB58A"), PixelArt.WOOD_MID, 2.5)

	# Thảm cửa ra vào căn thẳng hàng với quầy thanh toán
	PixelArt.box(self, Rect2(465, 558, 150, 96), Color("#4A5B5E"), PixelArt.OUTLINE, 3.0)
	draw_rect(Rect2(477, 570, 126, 72), Color("#364547"), true)

	# Lối vào cửa gỗ phía dưới
	PixelArt.box(self, Rect2(492, 690, 96, 30), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(492, 710), "LỐI VÀO", HORIZONTAL_ALIGNMENT_CENTER, 96, 12, PixelArt.OUTLINE)

	# 6. Chậu hoa & cây cảnh trang trí (giống dãy chậu hoa dưới cùng trong ảnh mẫu!)
	# Dãy hoa góc dưới trái
	PixelArt.box(self, Rect2(90, 628, 165, 34), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.5)
	PixelArt.draw_potted_plant(self, Vector2(118, 624), Color("#D64545"))
	PixelArt.draw_potted_plant(self, Vector2(156, 624))
	PixelArt.draw_potted_plant(self, Vector2(194, 624), Color("#F4C542"))
	PixelArt.draw_potted_plant(self, Vector2(232, 624))

	# Dãy hoa góc dưới phải
	PixelArt.box(self, Rect2(860, 628, 195, 34), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.5)
	PixelArt.draw_potted_plant(self, Vector2(890, 624), Color("#E0565B"))
	PixelArt.draw_potted_plant(self, Vector2(936, 624), Color("#F8F4EC"))
	PixelArt.draw_potted_plant(self, Vector2(982, 624), Color("#D64545"))
	PixelArt.draw_potted_plant(self, Vector2(1028, 624), Color("#F4C542"))

	# Cây lớn góc phải dưới & cạnh quầy
	PixelArt.draw_potted_plant(self, Vector2(1185, 625))
	PixelArt.draw_potted_plant(self, Vector2(1140, 636), Color("#B388FF"))
	PixelArt.draw_potted_plant(self, Vector2(612, 168))

	# 7. Khung gỗ viền ngoài bản đồ + cột dầm giống ảnh mẫu
	draw_rect(Rect2(0, 62, 40, MAP_H - 62), PixelArt.WOOD_MID, true)
	draw_rect(Rect2(MAP_W - 40, 62, 40, MAP_H - 62), PixelArt.WOOD_MID, true)
	draw_rect(Rect2(0, MAP_H - 22, MAP_W, 22), PixelArt.WOOD_MID, true)
	draw_rect(Rect2(40, 62, MAP_W - 80, MAP_H - 84), PixelArt.OUTLINE, false, 4.0)
	for py in [210, 410, 610]:
		PixelArt.box(self, Rect2(22, py, 20, 18), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.0)
		PixelArt.box(self, Rect2(MAP_W - 42, py, 20, 18), PixelArt.WOOD_LIGHT, PixelArt.OUTLINE, 2.0)
