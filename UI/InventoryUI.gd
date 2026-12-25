extends CanvasLayer
## Bàn Kiểm Kho & Nhập Hàng:
## - Chọn số lượng cần nhập (+1 / +5 / −1) vào danh sách chờ nhập (CHƯA trừ tiền ngay!)
## - Bấm "Xác nhận nhập hàng" mới trừ quỹ và cộng tồn kho thực tế.

var _lbl_money: Label
var _quest_panel: PanelContainer
var _lbl_question: Label
var _lbl_q_val: Label
var _lbl_feedback: Label
var _stock_list: VBoxContainer
var _lbl_pending_total: Label
var _btn_confirm: Button
var _btn_qhint: Button

var _pending_orders: Dictionary = {} # product_id -> qty to import
var _quest: Dictionary = {}
var _mistakes_here: int = 0
var _answer_val: int = 0
var _is_money_mode: bool = false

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
	card.custom_minimum_size = Vector2(780, 570)
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF5"), Color("#6A1B9A"), 16, 4, 20))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	card.add_child(vbox)

	var hdr := HBoxContainer.new()
	vbox.add_child(hdr)
	var title := UIThemeHelper.make_label("BÀN KIỂM KHO & NHẬP HÀNG", 21, Color("#4A148C"), HORIZONTAL_ALIGNMENT_LEFT, false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title)
	_lbl_money = UIThemeHelper.make_label("", 16, Color("#2E7D32"), HORIZONTAL_ALIGNMENT_RIGHT, false)
	hdr.add_child(_lbl_money)

	# Khung nhiệm vụ Kiểm kho (chỉ hiện khi có quest type == "inventory")
	_quest_panel = PanelContainer.new()
	_quest_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#F3E5F5"), Color("#8E24AA"), 10, 2, 10))
	vbox.add_child(_quest_panel)
	var qv := VBoxContainer.new()
	qv.add_theme_constant_override("separation", 6)
	_quest_panel.add_child(qv)
	_lbl_question = UIThemeHelper.make_label("", 14, Color("#2B1B17"))
	qv.add_child(_lbl_question)
	var qrow := HBoxContainer.new()
	qrow.alignment = BoxContainer.ALIGNMENT_CENTER
	qrow.add_theme_constant_override("separation", 8)
	qv.add_child(qrow)
	for dv in [-10, -1, 1, 10]:
		var b := UIThemeHelper.make_button("%+d" % dv, Color("#B71C1C") if dv < 0 else Color("#2E7D32"), 13)
		b.pressed.connect(func(): _apply_step(dv))
		qrow.add_child(b)
	_lbl_q_val = UIThemeHelper.make_label("0", 16, Color("#4A148C"), HORIZONTAL_ALIGNMENT_CENTER, false)
	_lbl_q_val.custom_minimum_size = Vector2(140, 0)
	qrow.add_child(_lbl_q_val)
	var btn_qok := UIThemeHelper.make_button("Nộp bài", Color("#6A1B9A"), 13)
	btn_qok.pressed.connect(_on_submit_quest)
	qrow.add_child(btn_qok)
	_btn_qhint = UIThemeHelper.make_button("Gợi ý (0/3)", Color("#90A4AE"), 13)
	_btn_qhint.disabled = true
	_btn_qhint.pressed.connect(_on_hint)
	qrow.add_child(_btn_qhint)
	_lbl_feedback = UIThemeHelper.make_label("", 13, Color("#C62828"))
	qv.add_child(_lbl_feedback)

	vbox.add_child(UIThemeHelper.make_label("Chọn số lượng cần nhập (+1 / +5), sau đó bấm Xác nhận nhập hàng để trừ tiền:", 14, Color("#546E7A")))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 250)
	vbox.add_child(scroll)

	_stock_list = VBoxContainer.new()
	_stock_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stock_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_stock_list)

	# Thanh tổng kết tạm tính & nút Xác nhận nhập hàng
	var footer_card := PanelContainer.new()
	footer_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#F6EEDD"), Color("#A66F3E"), 10, 2, 10))
	vbox.add_child(footer_card)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	footer_card.add_child(footer)

	_lbl_pending_total = UIThemeHelper.make_label("Tạm tính nhập: 0đ", 15, Color("#543118"), HORIZONTAL_ALIGNMENT_LEFT, false)
	_lbl_pending_total.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_lbl_pending_total)

	var btn_clear := UIThemeHelper.make_button("Đặt lại", Color("#8D6E63"), 14)
	btn_clear.pressed.connect(func():
		SoundManager.play_click()
		_pending_orders.clear()
		_refresh_stock_list()
	)
	footer.add_child(btn_clear)

	var btn_close := UIThemeHelper.make_button("Đóng", Color("#607D8B"), 14)
	btn_close.pressed.connect(close_ui)
	footer.add_child(btn_close)

	_btn_confirm = UIThemeHelper.make_button("Xác nhận nhập hàng", Color("#2E7D32"), 15)
	_btn_confirm.pressed.connect(_on_confirm_import)
	footer.add_child(_btn_confirm)

func open_inventory() -> void:
	_pending_orders.clear()
	_quest = GameManager.get_active_quest()
	var has_q: bool = (not _quest.is_empty() and str(_quest.get("type", "")) == "inventory")
	_quest_panel.visible = has_q
	if has_q:
		_mistakes_here = 0
		_answer_val = 0
		_is_money_mode = (str(_quest.get("unit_label", "")) == "đồng")
		_lbl_question.text = "NHIỆM VỤ KIỂM KHO: " + str(_quest.get("question", ""))
		_lbl_feedback.text = ""
		_refresh_qhint_btn()
		_update_q_val()

	_refresh_stock_list()
	visible = true
	GameManager.set_ui_open(true)

func _get_pending_cost() -> int:
	var total := 0
	for pid in _pending_orders.keys():
		var p := DataManager.get_product(pid)
		total += int(p.get("cost", 5000)) * int(_pending_orders[pid])
	return total

func _refresh_stock_list() -> void:
	_lbl_money.text = "Quỹ nhập hàng: " + DataManager.format_vnd(GameManager.money)
	var pending_cost := _get_pending_cost()
	_lbl_pending_total.text = "Tạm tính nhập: " + DataManager.format_vnd(pending_cost)
	_lbl_pending_total.add_theme_color_override("font_color", Color("#C62828") if pending_cost > GameManager.money else Color("#543118"))

	for c in _stock_list.get_children():
		c.queue_free()

	for p in DataManager.get_all_products():
		var pid: String = str(p["id"])
		var stock := int(p.get("stock", 0))
		var cost := int(p.get("cost", 5000))
		var queued := int(_pending_orders.get(pid, 0))

		var row_card := PanelContainer.new()
		var bg := Color("#E8F5E9") if queued > 0 else (Color("#FFEBEE") if stock <= 5 else Color("#F6EEDD"))
		row_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(bg, Color("#2E7D32") if queued > 0 else (Color("#D32F2F") if stock <= 5 else Color("#A66F3E")), 8, 1, 8))
		_stock_list.add_child(row_card)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 8)
		row_card.add_child(hbox)

		var icon := TextureRect.new()
		icon.texture = PixelArt.get_product_texture(pid, 2)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(30, 30)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hbox.add_child(icon)

		var info_txt := "%s (Còn: %d %s)" % [p["name"], stock, p["unit"]]
		if queued > 0:
			info_txt += "  =>  Sẽ nhập +%d" % queued
		var nm := UIThemeHelper.make_label(info_txt, 14, Color("#2E7D32") if queued > 0 else (Color("#C62828") if stock <= 5 else Color("#2B1B17")), HORIZONTAL_ALIGNMENT_LEFT, false)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(nm)

		hbox.add_child(UIThemeHelper.make_label(DataManager.format_vnd(cost), 13, Color("#6D4C41"), HORIZONTAL_ALIGNMENT_RIGHT, false))

		var btn_m := UIThemeHelper.make_button("−1", Color("#B71C1C"), 13)
		btn_m.pressed.connect(func(): _change_pending(pid, -1))
		hbox.add_child(btn_m)

		var btn1 := UIThemeHelper.make_button("+1", Color("#2E7D32"), 13)
		btn1.pressed.connect(func(): _change_pending(pid, 1))
		hbox.add_child(btn1)

		var btn5 := UIThemeHelper.make_button("+5", Color("#1565C0"), 13)
		btn5.pressed.connect(func(): _change_pending(pid, 5))
		hbox.add_child(btn5)

func _change_pending(pid: String, delta: int) -> void:
	SoundManager.play_click()
	var next_q := maxi(0, int(_pending_orders.get(pid, 0)) + delta)
	if next_q == 0:
		_pending_orders.erase(pid)
	else:
		_pending_orders[pid] = next_q
	_refresh_stock_list()

func _on_confirm_import() -> void:
	if _pending_orders.is_empty():
		GameManager.show_toast("Bạn chưa chọn mặt hàng nào để nhập!", true)
		return
	var total_cost := _get_pending_cost()
	if total_cost > GameManager.money:
		GameManager.show_toast("Không đủ quỹ để nhập (%s)! Hãy giảm bớt số lượng." % DataManager.format_vnd(total_cost), true)
		return

	var total_items := 0
	for pid in _pending_orders.keys():
		var qty := int(_pending_orders[pid])
		GameManager.restock_product(pid, qty)
		total_items += qty
	_pending_orders.clear()
	SoundManager.play_success()
	GameManager.show_toast("Đã nhập thành công %d sản phẩm (-%s)!" % [total_items, DataManager.format_vnd(total_cost)], false)
	_refresh_stock_list()

func _apply_step(base_step: int) -> void:
	SoundManager.play_click()
	var mult := 5000 if _is_money_mode else 1
	_answer_val = maxi(0, _answer_val + base_step * mult)
	_update_q_val()

func _update_q_val() -> void:
	if _is_money_mode:
		_lbl_q_val.text = DataManager.format_vnd(_answer_val)
	else:
		_lbl_q_val.text = "%d %s" % [_answer_val, _quest.get("unit_label", "")]

func _on_submit_quest() -> void:
	if _answer_val == int(_quest.get("answer", -1)):
		close_ui()
		GameManager.complete_active_quest()
	else:
		_mistakes_here += 1
		GameManager.record_mistake()
		_refresh_qhint_btn()
		SoundManager.play_error()
		_lbl_feedback.add_theme_color_override("font_color", Color("#C62828"))
		if _mistakes_here >= 3:
			_lbl_feedback.text = "Chưa đúng (sai %d lần). Đã mở khóa nút Xem gợi ý!" % _mistakes_here
		else:
			_lbl_feedback.text = "Chưa đúng rồi! Hãy tính lại nhé (sai %d/3)." % _mistakes_here

func _refresh_qhint_btn() -> void:
	if _btn_qhint == null:
		return
	if _mistakes_here >= 3:
		_btn_qhint.disabled = false
		_btn_qhint.text = "Xem gợi ý"
	else:
		_btn_qhint.disabled = true
		_btn_qhint.text = "Gợi ý (%d/3)" % _mistakes_here

func _on_hint() -> void:
	if _mistakes_here < 3:
		return
	GameManager.record_hint()
	_lbl_feedback.add_theme_color_override("font_color", Color("#E65100"))
	_lbl_feedback.text = "Gợi ý: " + str(_quest.get("hint", ""))

func close_ui() -> void:
	_pending_orders.clear()
	visible = false
	GameManager.set_ui_open(false)
