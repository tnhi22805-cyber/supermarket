extends CanvasLayer
## Bảng Tổng Kết Doanh Thu Ngày (hiện sau khi xong 5 cấp của Ngày 1 hoặc 5 cấp của Ngày 2)

signal next_day_pressed
signal replay_pressed
signal menu_pressed

var _lbl_title: Label
var _lbl_body: Label
var _btn_primary: Button
var _is_final: bool = false

func _ready() -> void:
	layer = 32
	visible = false
	_build_ui()

func _build_ui() -> void:
	var ov := UIThemeHelper.make_modal_overlay()
	add_child(ov)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(580, 0)
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF5"), Color("#FFB703"), 18, 4, 28))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	_lbl_title = UIThemeHelper.make_label("", 24, Color("#543118"), HORIZONTAL_ALIGNMENT_CENTER)
	vbox.add_child(_lbl_title)

	vbox.add_child(HSeparator.new())

	_lbl_body = UIThemeHelper.make_label("", 16, Color("#2B1B17"), HORIZONTAL_ALIGNMENT_CENTER)
	vbox.add_child(_lbl_body)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 12)
	vbox.add_child(btns)

	var btn_menu := UIThemeHelper.make_button("Về Menu", Color("#607D8B"), 15)
	btn_menu.pressed.connect(func():
		visible = false
		GameManager.set_ui_open(false)
		menu_pressed.emit()
	)
	btns.add_child(btn_menu)

	_btn_primary = UIThemeHelper.make_button("Bắt đầu Ngày 2 >>", Color("#2E7D32"), 16)
	_btn_primary.pressed.connect(func():
		visible = false
		GameManager.set_ui_open(false)
		if _is_final:
			replay_pressed.emit()
		else:
			next_day_pressed.emit()
	)
	btns.add_child(_btn_primary)

func open_summary(summary: Dictionary) -> void:
	_is_final = bool(summary.get("is_final_day", false))
	var day_num: int = int(summary.get("day", 1))
	_lbl_title.text = "TỔNG KẾT DOANH THU NGÀY %d" % day_num
	var extra := "\n\nChúc mừng bạn đã hoàn thành toàn bộ 10 cấp độ!" if _is_final else "\n\nHãy dùng số quỹ này để nhập thêm hàng ở Bàn Kiểm Kho cho Ngày %d!" % (day_num + 1)
	_lbl_body.text = (
		"Doanh thu bán hàng:   +%s\n" % DataManager.format_vnd(int(summary.get("sales", 0))) +
		"Thưởng hoàn thành:    +%s\n" % DataManager.format_vnd(int(summary.get("bonus", 0))) +
		"Chi phí nhập kho:     -%s\n" % DataManager.format_vnd(int(summary.get("restock_cost", 0))) +
		"--------------------------\n" +
		"Lợi nhuận ròng hôm nay: %s\n" % DataManager.format_vnd(int(summary.get("net", 0))) +
		"Quỹ siêu thị hiện có:   %s" % DataManager.format_vnd(int(summary.get("balance", 0))) +
		extra
	)
	_btn_primary.text = "Chơi lại từ đầu" if _is_final else ("Bắt đầu Ngày %d >>" % (day_num + 1))
	visible = true
	GameManager.set_ui_open(true)
