extends CanvasLayer
## Thanh HUD phía trên + thông báo Toast nổi

signal cart_pressed
signal menu_pressed

var _lbl_stats: Label
var _lbl_quest: Label
var _btn_cart: Button
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: Timer

func _ready() -> void:
	layer = 10
	_build_hud()
	_build_toast()
	GameManager.state_changed.connect(_refresh)
	GameManager.quest_changed.connect(_refresh)
	CartManager.cart_updated.connect(_refresh)
	GameManager.toast_requested.connect(_show_toast)
	_refresh()

func _build_hud() -> void:
	var bar := PanelContainer.new()
	bar.position = Vector2(0, 0)
	bar.size = Vector2(1280, 62)
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#1B4332")
	st.border_color = Color("#FFB703")
	st.border_width_bottom = 3
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	bar.add_theme_stylebox_override("panel", st)
	add_child(bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	bar.add_child(hbox)

	_lbl_stats = UIThemeHelper.make_label("", 14, Color("#FFFDF7"), HORIZONTAL_ALIGNMENT_LEFT, false)
	_lbl_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(_lbl_stats)

	_lbl_quest = UIThemeHelper.make_label("", 13, Color("#FFE082"), HORIZONTAL_ALIGNMENT_CENTER, true)
	_lbl_quest.custom_minimum_size = Vector2(430, 0)
	hbox.add_child(_lbl_quest)

	_btn_cart = UIThemeHelper.make_button("Giỏ hàng (0)", Color("#F57C00"), 14)
	_btn_cart.pressed.connect(func(): cart_pressed.emit())
	hbox.add_child(_btn_cart)

	var btn_save := UIThemeHelper.make_button("Lưu", Color("#219EBC"), 14)
	btn_save.pressed.connect(func():
		var ok := GameManager.save_game()
		GameManager.show_toast("Đã lưu tiến trình trò chơi!" if ok else "Lỗi khi lưu game.", not ok)
	)
	hbox.add_child(btn_save)

	var btn_menu := UIThemeHelper.make_button("Menu", Color("#546E7A"), 14)
	btn_menu.pressed.connect(func(): menu_pressed.emit())
	hbox.add_child(btn_menu)

func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.position = Vector2(310, 74)
	_toast_panel.custom_minimum_size = Vector2(660, 40)
	_toast_panel.visible = false
	_toast_label = UIThemeHelper.make_label("", 15, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_toast_panel.add_child(_toast_label)
	add_child(_toast_panel)

	_toast_timer = Timer.new()
	_toast_timer.one_shot = true
	_toast_timer.wait_time = 2.8
	_toast_timer.timeout.connect(func(): _toast_panel.visible = false)
	add_child(_toast_timer)

func _show_toast(msg: String, is_error: bool) -> void:
	var bg := Color("#C62828") if is_error else Color("#2E7D32")
	_toast_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(bg, Color.WHITE, 10, 2, 10))
	_toast_label.text = msg
	_toast_panel.visible = true
	_toast_timer.start()

func _refresh() -> void:
	_lbl_stats.text = "Ngày %d  |  Cấp %d (%s)  |  XP: %d  |  Quỹ: %s" % [
		GameManager.current_day,
		GameManager.level,
		GameManager.get_rank_title(),
		GameManager.xp,
		DataManager.format_vnd(GameManager.money)
	]
	_btn_cart.text = "Giỏ hàng (%d)" % CartManager.get_total_count()

	var q := GameManager.get_active_quest()
	if q.is_empty():
		var next_q := GameManager.get_next_available_quest()
		if next_q.is_empty():
			_lbl_quest.text = "Chúc mừng! Bạn đã phục vụ xong toàn bộ khách hàng!"
		else:
			_lbl_quest.text = "Khách hàng đang chờ trước quầy — Nhấn [E] để nhận đơn!"
	else:
		var q_type: String = str(q.get("type", ""))
		if q_type == "shopping_checkout":
			var missing := CartManager.get_missing_summary(q)
			if missing == "":
				_lbl_quest.text = "%s — Đã đủ hàng! Đến Quầy Thanh Toán [E]" % q["title"]
			else:
				_lbl_quest.text = "%s — Cần lấy: %s" % [q["title"], missing]
		elif q_type == "weighing":
			var missing := CartManager.get_missing_summary(q)
			if missing != "":
				_lbl_quest.text = "%s — Cần lấy: %s" % [q["title"], missing]
			elif not GameManager.current_packing_done:
				_lbl_quest.text = "%s — Đã đủ hàng! Đến Bàn Cân & Đóng Gói [E]" % q["title"]
			else:
				_lbl_quest.text = "%s — Đã đóng gói! Đến Quầy Thanh Toán [E]" % q["title"]
		else:
			_lbl_quest.text = "%s — %s" % [q["title"], _zone_hint(q.get("zone", ""))]

func _zone_hint(z: String) -> String:
	match z:
		"discount": return "Đến Khu Giảm Giá [E]"
		"weighing": return "Đến Khu Cân & Đóng Gói [E]"
		"inventory": return "Đến Khu Kho Hàng [E]"
		_: return "Đến Quầy Thanh Toán [E]"
