extends CanvasLayer
## Giao diện Quầy Thanh Toán: Kết hợp CẢ nút [ − ] / [ + ] (bước .000đ) VÀ tự gõ số trực tiếp từ bàn phím!

var _items_box: VBoxContainer
var _lbl_paid: Label
var _input_total: LineEdit
var _input_change: LineEdit
var _lbl_feedback: Label
var _btn_hint: Button

var _entered_total: int = 0 # Lưu theo giá trị đầy đủ (đồng), ví dụ 45000
var _selected_change: int = 0
var _expected_total: int = 0
var _customer_paid: int = 0
var _mistakes_here: int = 0

const UNIT_STEP := 1000

func _ready() -> void:
	layer = 25
	visible = false
	_build_ui()

func _build_ui() -> void:
	var ov := UIThemeHelper.make_modal_overlay()
	add_child(ov)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(700, 0)
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF5"), Color("#784A26"), 16, 4, 24))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	vbox.add_child(UIThemeHelper.make_label("QUẦY THANH TOÁN", 23, Color("#543118"), HORIZONTAL_ALIGNMENT_CENTER))
	vbox.add_child(HSeparator.new())

	_items_box = VBoxContainer.new()
	_items_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_items_box)

	_lbl_paid = UIThemeHelper.make_label("", 17, Color("#1565C0"), HORIZONTAL_ALIGNMENT_CENTER)
	vbox.add_child(_lbl_paid)

	# --- 1. TỔNG HÓA ĐƠN: [ − ]  [ Ô gõ số ]  [ + ]  [ 0 ] ---
	var total_card := PanelContainer.new()
	total_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#F6EEDD"), Color("#A66F3E"), 12, 2, 12))
	vbox.add_child(total_card)

	var trow := HBoxContainer.new()
	trow.alignment = BoxContainer.ALIGNMENT_CENTER
	trow.add_theme_constant_override("separation", 12)
	total_card.add_child(trow)

	var tl := UIThemeHelper.make_label("TỔNG TIỀN:", 16, Color("#543118"), HORIZONTAL_ALIGNMENT_LEFT, false)
	tl.custom_minimum_size = Vector2(128, 0)
	trow.add_child(tl)

	var btn_tm := UIThemeHelper.make_button("  −  ", Color("#B71C1C"), 22)
	btn_tm.custom_minimum_size = Vector2(60, 44)
	btn_tm.pressed.connect(func():
		SoundManager.play_click()
		_entered_total = maxi(0, _parse_vnd(_input_total.text) - UNIT_STEP)
		_update_labels()
	)
	trow.add_child(btn_tm)

	_input_total = _make_money_input(Color("#C62828"))
	_input_total.text_submitted.connect(func(_t): _sync_from_inputs())
	_input_total.focus_exited.connect(_sync_from_inputs)
	trow.add_child(_input_total)
	trow.add_child(UIThemeHelper.make_label(".000đ", 20, Color("#C62828"), HORIZONTAL_ALIGNMENT_LEFT, false))

	var btn_tp := UIThemeHelper.make_button("  +  ", Color("#2E7D32"), 22)
	btn_tp.custom_minimum_size = Vector2(60, 44)
	btn_tp.pressed.connect(func():
		SoundManager.play_click()
		_entered_total = _parse_vnd(_input_total.text) + UNIT_STEP
		_update_labels()
	)
	trow.add_child(btn_tp)

	var btn_tr := UIThemeHelper.make_button("0", Color("#8D6E63"), 14)
	btn_tr.tooltip_text = "Đặt lại về 0đ"
	btn_tr.pressed.connect(func():
		SoundManager.play_click()
		_entered_total = 0
		_update_labels()
	)
	trow.add_child(btn_tr)

	# --- 2. TIỀN THỪA: [ − ]  [ Ô gõ số ]  [ + ]  [ 0 ] ---
	var change_card := PanelContainer.new()
	change_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#EEF5F3"), Color("#4E8077"), 12, 2, 12))
	vbox.add_child(change_card)

	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	crow.add_theme_constant_override("separation", 12)
	change_card.add_child(crow)

	var cl := UIThemeHelper.make_label("TIỀN THỪA:", 16, Color("#1B4332"), HORIZONTAL_ALIGNMENT_LEFT, false)
	cl.custom_minimum_size = Vector2(128, 0)
	crow.add_child(cl)

	var btn_cm := UIThemeHelper.make_button("  −  ", Color("#B71C1C"), 22)
	btn_cm.custom_minimum_size = Vector2(60, 44)
	btn_cm.pressed.connect(func():
		SoundManager.play_click()
		_selected_change = maxi(0, _parse_vnd(_input_change.text) - UNIT_STEP)
		_update_labels()
	)
	crow.add_child(btn_cm)

	_input_change = _make_money_input(Color("#E65100"))
	_input_change.text_submitted.connect(func(_t): _sync_from_inputs())
	_input_change.focus_exited.connect(_sync_from_inputs)
	crow.add_child(_input_change)
	crow.add_child(UIThemeHelper.make_label(".000đ", 20, Color("#E65100"), HORIZONTAL_ALIGNMENT_LEFT, false))

	var btn_cp := UIThemeHelper.make_button("  +  ", Color("#2E7D32"), 22)
	btn_cp.custom_minimum_size = Vector2(60, 44)
	btn_cp.pressed.connect(func():
		SoundManager.play_click()
		_selected_change = _parse_vnd(_input_change.text) + UNIT_STEP
		_update_labels()
	)
	crow.add_child(btn_cp)

	var btn_cr := UIThemeHelper.make_button("0", Color("#8D6E63"), 14)
	btn_cr.tooltip_text = "Đặt lại về 0đ"
	btn_cr.pressed.connect(func():
		SoundManager.play_click()
		_selected_change = 0
		_update_labels()
	)
	crow.add_child(btn_cr)

	vbox.add_child(UIThemeHelper.make_label("Mẹo: Đơn vị mặc định là .000đ — chỉ cần gõ số ngắn (vd: 45 hoặc 5) hoặc bấm − / +.", 13, Color("#607D8B"), HORIZONTAL_ALIGNMENT_CENTER))

	_lbl_feedback = UIThemeHelper.make_label("", 14, Color("#C62828"))
	vbox.add_child(_lbl_feedback)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_END
	btns.add_theme_constant_override("separation", 10)
	vbox.add_child(btns)

	_btn_hint = UIThemeHelper.make_button("Gợi ý (0/3)", Color("#90A4AE"))
	_btn_hint.disabled = true
	_btn_hint.pressed.connect(_on_hint)
	btns.add_child(_btn_hint)

	var btn_close := UIThemeHelper.make_button("Đóng", Color("#607D8B"))
	btn_close.pressed.connect(close_ui)
	btns.add_child(btn_close)

	var btn_submit := UIThemeHelper.make_button("Xác nhận thanh toán", Color("#2E7D32"), 16)
	btn_submit.pressed.connect(_on_submit)
	btns.add_child(btn_submit)

func _make_money_input(text_col: Color) -> LineEdit:
	var le := LineEdit.new()
	le.custom_minimum_size = Vector2(115, 44)
	le.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	le.placeholder_text = ""
	le.add_theme_font_size_override("font_size", 22)
	le.add_theme_color_override("font_color", text_col)
	var st := StyleBoxFlat.new()
	st.bg_color = Color.WHITE
	st.border_color = Color("#A66F3E")
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.content_margin_right = 10
	le.add_theme_stylebox_override("normal", st)
	le.add_theme_stylebox_override("focus", st)
	return le

func _parse_vnd(raw: String) -> int:
	var cleaned := raw.strip_edges().to_lower().replace(".", "").replace(",", "").replace("đ", "").replace("d", "").replace(" ", "")
	if cleaned == "" or not cleaned.is_valid_int():
		return 0
	var num := maxi(0, int(cleaned))
	# Nếu người chơi nhập số ngắn như 5 hoặc 45 -> tự nhân 1.000đ
	if num < 1000:
		return num * 1000
	return num

func _sync_from_inputs() -> void:
	_entered_total = _parse_vnd(_input_total.text)
	_selected_change = _parse_vnd(_input_change.text)
	_update_labels()

func open_checkout() -> void:
	var q := GameManager.get_active_quest()
	if q.is_empty():
		GameManager.show_toast("Chưa có đơn thanh toán. Hãy nhấn [E] hỏi khách hàng nhé!", true)
		return
	var q_type: String = str(q.get("type", ""))
	if q_type != "shopping_checkout" and q_type != "weighing":
		GameManager.show_toast("Nhiệm vụ hiện tại không phải thanh toán ở quầy này.", true)
		return
	if not CartManager.is_quest_cart_complete(q):
		var miss := CartManager.get_missing_summary(q)
		GameManager.show_toast("Bạn chưa lấy đủ hàng! Còn thiếu: " + miss, true)
		return
	if q_type == "weighing" and not GameManager.current_packing_done:
		GameManager.show_toast("Hãy xếp hàng vào túi/thùng ở Bàn Cân & Đóng Gói trước khi thanh toán!", true)
		return

	var raw_subtotal: int = CartManager.get_total_price()
	var disc_pct: int = int(q.get("discount_percent", 0))
	var disc_amount: int = int((raw_subtotal * disc_pct) / 100.0)
	_expected_total = raw_subtotal - disc_amount
	_customer_paid = int(q.get("customer_paid", _expected_total))
	_entered_total = 0
	_selected_change = 0
	_mistakes_here = 0
	_lbl_feedback.text = ""
	_refresh_hint_btn()

	for c in _items_box.get_children():
		c.queue_free()

	for pid in CartManager.items.keys():
		var p := DataManager.get_product(pid)
		var qty: int = int(CartManager.items[pid])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var icon := TextureRect.new()
		icon.texture = PixelArt.get_product_texture(pid, 2)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(28, 28)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)
		var lbl := UIThemeHelper.make_label("%s × %d" % [p["name"], qty], 15, Color("#2B1B17"), HORIZONTAL_ALIGNMENT_LEFT, false)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		row.add_child(UIThemeHelper.make_label("%s/%s" % [DataManager.format_vnd(int(p["price"])), p["unit"]], 14, Color("#8D5B32"), HORIZONTAL_ALIGNMENT_RIGHT, false))
		_items_box.add_child(row)

	if disc_pct > 0:
		var coupon := PanelContainer.new()
		coupon.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFEBEE"), Color("#C62828"), 8, 2, 6))
		coupon.add_child(UIThemeHelper.make_label("PHIẾU GIẢM GIÁ: -%d%% (Hãy tự trừ %d%% trên tổng hóa đơn!)" % [disc_pct, disc_pct], 14, Color("#B71C1C"), HORIZONTAL_ALIGNMENT_CENTER))
		_items_box.add_child(coupon)

	_lbl_paid.text = "Khách hàng đưa: " + DataManager.format_vnd(_customer_paid)
	_update_labels()

	visible = true
	GameManager.set_ui_open(true)

func _update_labels() -> void:
	_input_total.text = "" if _entered_total <= 0 else str(int(_entered_total / 1000))
	_input_change.text = "" if _selected_change <= 0 else str(int(_selected_change / 1000))

func _refresh_hint_btn() -> void:
	if _btn_hint == null:
		return
	if _mistakes_here >= 3:
		_btn_hint.disabled = false
		_btn_hint.text = "Xem gợi ý"
	else:
		_btn_hint.disabled = true
		_btn_hint.text = "Gợi ý (%d/3)" % _mistakes_here

func _on_hint() -> void:
	if _mistakes_here < 3:
		return
	GameManager.record_hint()
	var q := GameManager.get_active_quest()
	_lbl_feedback.add_theme_color_override("font_color", Color("#E65100"))
	_lbl_feedback.text = "Gợi ý: " + q.get("hint", "")

func _on_submit() -> void:
	_sync_from_inputs()
	if _customer_paid < _expected_total:
		_lbl_feedback.add_theme_color_override("font_color", Color("#C62828"))
		_lbl_feedback.text = "Giao dịch chưa đủ điều kiện: Khách đưa ít hơn tổng hóa đơn!"
		SoundManager.play_error()
		return

	var expected_change := _customer_paid - _expected_total
	if _entered_total != _expected_total:
		_mistakes_here += 1
		GameManager.record_mistake()
		_refresh_hint_btn()
		SoundManager.play_error()
		_lbl_feedback.add_theme_color_override("font_color", Color("#C62828"))
		if _mistakes_here >= 3:
			_lbl_feedback.text = "Tổng tiền chưa đúng (sai %d lần). Đã mở khóa nút Xem gợi ý!" % _mistakes_here
		else:
			_lbl_feedback.text = "Tổng hóa đơn chưa chính xác! Hãy kiểm tra lại phép tính nhé (sai %d/3)." % _mistakes_here
		return

	if _selected_change != expected_change:
		_mistakes_here += 1
		GameManager.record_mistake()
		_refresh_hint_btn()
		SoundManager.play_error()
		_lbl_feedback.add_theme_color_override("font_color", Color("#C62828"))
		if _mistakes_here >= 3:
			_lbl_feedback.text = "Tiền thừa chưa đúng (sai %d lần). Đã mở khóa nút Xem gợi ý!" % _mistakes_here
		else:
			_lbl_feedback.text = "Tiền thừa chưa chính xác! Hãy tính lại tiền khách đưa trừ tổng hóa đơn (sai %d/3)." % _mistakes_here
		return

	# Trừ tồn kho thực tế và ghi nhận doanh thu
	GameManager.record_sale(CartManager.items, _expected_total)
	close_ui()
	GameManager.complete_active_quest()

func close_ui() -> void:
	visible = false
	GameManager.set_ui_open(false)
