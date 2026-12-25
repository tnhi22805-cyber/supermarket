extends CanvasLayer
## Bảng Nhiệm Vụ Ngày & Báo Cáo Doanh Thu của Quản lý Hùng!

signal guide_requested

var _lbl_summary: Label
var _tasks_box: VBoxContainer

func _ready() -> void:
	layer = 24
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
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF5"), Color("#1565C0"), 16, 4, 24))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	vbox.add_child(UIThemeHelper.make_label("QUẢN LÝ HÙNG — NHIỆM VỤ & BÁO CÁO NGÀY", 22, Color("#0D47A1"), HORIZONTAL_ALIGNMENT_CENTER))
	vbox.add_child(HSeparator.new())

	_lbl_summary = UIThemeHelper.make_label("", 15, Color("#2B1B17"), HORIZONTAL_ALIGNMENT_CENTER)
	vbox.add_child(_lbl_summary)

	vbox.add_child(UIThemeHelper.make_label("Mục tiêu thưởng thêm hôm nay (hoàn thành để nhận lương thưởng!):", 15, Color("#543118")))

	_tasks_box = VBoxContainer.new()
	_tasks_box.add_theme_constant_override("separation", 8)
	vbox.add_child(_tasks_box)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 10)
	vbox.add_child(footer)
	var btn_guide := UIThemeHelper.make_button("Xem hướng dẫn", Color("#1976D2"))
	btn_guide.pressed.connect(func():
		close_board()
		guide_requested.emit()
	)
	footer.add_child(btn_guide)
	var btn_close := UIThemeHelper.make_button("Đóng", Color("#607D8B"))
	btn_close.pressed.connect(close_board)
	footer.add_child(btn_close)

func open_board() -> void:
	_refresh()
	visible = true
	GameManager.set_ui_open(true)

func _refresh() -> void:
	var low_cnt := DataManager.get_low_stock_count(5)
	_lbl_summary.text = "Khách đã phục vụ: %d   |   Doanh thu: %s   |   Kệ sắp hết (≤5): %d" % [
		GameManager.customers_served,
		DataManager.format_vnd(GameManager.total_revenue),
		low_cnt
	]

	for c in _tasks_box.get_children():
		c.queue_free()

	for t in GameManager.get_manager_daily_tasks():
		var prog: int = mini(int(t["progress"]), int(t["target"]))
		var done: bool = prog >= int(t["target"])
		var claimed: bool = bool(t["claimed"])

		var row_card := PanelContainer.new()
		var bg := Color("#E8F5E9") if claimed else (Color("#FFF8E1") if done else Color("#F6EEDD"))
		row_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(bg, Color("#1976D2") if done and not claimed else Color("#A66F3E"), 10, 2, 10))
		_tasks_box.add_child(row_card)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 12)
		row_card.add_child(hbox)

		var txt := "%s\nTiến độ: %d / %d  •  Thưởng: +%s & +%d XP" % [
			t["title"], prog, int(t["target"]),
			DataManager.format_vnd(int(t["reward_money"])), int(t["reward_xp"])
		]
		var lbl := UIThemeHelper.make_label(txt, 14, Color("#2B1B17"))
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(lbl)

		if claimed:
			var l_done := UIThemeHelper.make_label("Đã nhận ✓", 14, Color("#2E7D32"), HORIZONTAL_ALIGNMENT_RIGHT, false)
			hbox.add_child(l_done)
		elif done:
			var tid: String = t["id"]
			var btn := UIThemeHelper.make_button("Nhận thưởng!", Color("#2E7D32"), 14)
			btn.pressed.connect(func():
				GameManager.claim_manager_task(tid)
				_refresh()
			)
			hbox.add_child(btn)
		else:
			var l_wait := UIThemeHelper.make_label("Đang làm...", 13, Color("#78909C"), HORIZONTAL_ALIGNMENT_RIGHT, false)
			hbox.add_child(l_wait)

func close_board() -> void:
	visible = false
	GameManager.set_ui_open(false)
