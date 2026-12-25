extends CanvasLayer
## Hướng dẫn đầu ngày do Quản lý Hùng giới thiệu quy trình chơi rõ ràng, ngắn gọn

signal intro_closed

func _ready() -> void:
	layer = 35
	visible = false
	_build_ui()

func _build_ui() -> void:
	var ov := UIThemeHelper.make_modal_overlay()
	add_child(ov)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 0)
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF5"), Color("#1565C0"), 16, 4, 26))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	vbox.add_child(UIThemeHelper.make_label("CHÀO MỪNG NHÂN VIÊN MỚI — QUẢN LÝ HÙNG", 22, Color("#0D47A1"), HORIZONTAL_ALIGNMENT_CENTER))
	vbox.add_child(HSeparator.new())

	var steps_txt := (
		"Chào bạn! Hôm nay cửa hàng giao cho bạn quỹ khởi đầu 200.000đ.\n" +
		"Mỗi ngày có 5 cấp độ từ dễ đến khó (chơi tiếp nhiều ngày với đề bài mới!). Quy trình:\n\n" +
		"1.  Đón khách: Khách bước tới trước Quầy Thanh Toán sẽ tự hiện đơn hàng.\n" +
		"2.  Lấy hàng: Di chuyển (W A S D / mũi tên) tới kệ thực phẩm, nhấn [E] để lấy.\n" +
		"3.  Đóng gói (nếu có): Mang tới Bàn Cân & Đóng Gói [E] xếp đều vào túi/thùng.\n" +
		"4.  Thanh toán: Mang ra Quầy Thanh Toán [E] tính tổng (kể cả phiếu giảm giá %) & tiền thừa.\n" +
		"5.  Kiểm kho & Nhập hàng: Dùng quỹ tại Bàn Kiểm Kho [E] chọn hàng rồi bấm Xác nhận.\n\n" +
		"Bạn có thể gặp tôi (Quản lý Hùng ở góc trên trái) bất cứ lúc nào để xem Nhiệm vụ ngày & Hướng dẫn!"
	)
	vbox.add_child(UIThemeHelper.make_label(steps_txt, 15, Color("#2B1B17")))

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var btn_start := UIThemeHelper.make_button("Đã hiểu! Bắt đầu bán hàng", Color("#2E7D32"), 17)
	btn_start.custom_minimum_size = Vector2(260, 44)
	btn_start.pressed.connect(func():
		SoundManager.play_click()
		visible = false
		GameManager.set_ui_open(false)
		intro_closed.emit()
	)
	btn_row.add_child(btn_start)

func open_intro() -> void:
	visible = true
	GameManager.set_ui_open(true)
