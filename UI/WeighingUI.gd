extends CanvasLayer
## Bàn Cân & Đóng Gói: Quản lý đưa sẵn số Túi / Thùng (có icon pixel art),
## người chơi xếp ĐỀU thực phẩm đã lấy trên kệ vào từng túi/thùng!

var _lbl_question: Label
var _lbl_pool: Label
var _pool_icons: HBoxContainer
var _containers_box: HBoxContainer
var _lbl_feedback: Label
var _btn_hint: Button

var _quest: Dictionary = {}
var _mistakes_here: int = 0
var _pack_item: String = "apple"
var _pack_icon: String = "bag"
var _container_label: String = "Túi"
var _num_containers: int = 3
var _total_items: int = 6
var _target_per_container: int = 2
var _unit_weight_g: int = 250
var _counts: Array[int] = []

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
	card.custom_minimum_size = Vector2(780, 0)
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF5"), Color("#00838F"), 16, 4, 24))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	vbox.add_child(UIThemeHelper.make_label("BÀN CÂN & ĐÓNG GÓI", 22, Color("#006064"), HORIZONTAL_ALIGNMENT_CENTER))
	vbox.add_child(HSeparator.new())

	_lbl_question = UIThemeHelper.make_label("", 15, Color("#2B1B17"), HORIZONTAL_ALIGNMENT_CENTER)
	vbox.add_child(_lbl_question)

	# Khay đồ chưa xếp (còn lại trên bàn)
	var pool_card := PanelContainer.new()
	pool_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#F6EEDD"), Color("#A66F3E"), 10, 2, 10))
	vbox.add_child(pool_card)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 6)
	pool_card.add_child(pv)
	_lbl_pool = UIThemeHelper.make_label("", 15, Color("#543118"), HORIZONTAL_ALIGNMENT_CENTER)
	pv.add_child(_lbl_pool)
	_pool_icons = HBoxContainer.new()
	_pool_icons.alignment = BoxContainer.ALIGNMENT_CENTER
	_pool_icons.custom_minimum_size = Vector2(0, 36)
	_pool_icons.add_theme_constant_override("separation", 8)
	pv.add_child(_pool_icons)

	# Hàng các Túi / Thùng Quản lý đưa sẵn
	_containers_box = HBoxContainer.new()
	_containers_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_containers_box.add_theme_constant_override("separation", 16)
	vbox.add_child(_containers_box)

	_lbl_feedback = UIThemeHelper.make_label("", 14, Color("#C62828"), HORIZONTAL_ALIGNMENT_CENTER)
	vbox.add_child(_lbl_feedback)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_END
	btns.add_theme_constant_override("separation", 10)
	vbox.add_child(btns)

	_btn_hint = UIThemeHelper.make_button("Gợi ý (0/3)", Color("#90A4AE"))
	_btn_hint.disabled = true
	_btn_hint.pressed.connect(_on_hint)
	btns.add_child(_btn_hint)

	var btn_reset := UIThemeHelper.make_button("Xếp lại", Color("#8D6E63"))
	btn_reset.pressed.connect(func():
		SoundManager.play_click()
		for i in range(_counts.size()):
			_counts[i] = 0
		_rebuild_visuals()
	)
	btns.add_child(btn_reset)

	var btn_close := UIThemeHelper.make_button("Đóng", Color("#607D8B"))
	btn_close.pressed.connect(close_ui)
	btns.add_child(btn_close)

	var btn_ok := UIThemeHelper.make_button("Đóng gói & Dán tem!", Color("#00838F"), 16)
	btn_ok.pressed.connect(_on_submit)
	btns.add_child(btn_ok)

func open_weighing() -> void:
	_quest = GameManager.get_active_quest()
	if _quest.is_empty() or str(_quest.get("type", "")) != "weighing":
		GameManager.show_toast("Chưa có đơn đóng gói. Khi có khách cần đóng túi/thùng, hãy quay lại đây nhé!", true)
		return
	if GameManager.current_packing_done:
		GameManager.show_toast("Bạn đã đóng gói xong rồi! Hãy mang ra Quầy Thanh Toán [E] để tính tiền.", false)
		return

	# Bắt buộc lấy đủ thực phẩm trên kệ trước!
	if not CartManager.is_quest_cart_complete(_quest):
		var miss := CartManager.get_missing_summary(_quest)
		GameManager.show_toast("Hãy lấy đủ hàng trên kệ trước khi đóng gói! Còn thiếu: " + miss, true)
		return

	_mistakes_here = 0
	_pack_item = str(_quest.get("pack_item", "apple"))
	_pack_icon = str(_quest.get("pack_icon", "bag"))
	_container_label = str(_quest.get("container_label", "Túi"))
	_num_containers = int(_quest.get("num_containers", 3))
	_target_per_container = int(_quest.get("items_per_container", 2))
	_total_items = _num_containers * _target_per_container
	_unit_weight_g = int(_quest.get("unit_weight_g", 0))

	_counts.clear()
	for i in range(_num_containers):
		_counts.append(0)

	_lbl_question.text = str(_quest.get("question", ""))
	_lbl_feedback.text = ""
	_refresh_hint_btn()
	_rebuild_visuals()

	visible = true
	GameManager.set_ui_open(true)

func _get_used_count() -> int:
	var s := 0
	for c in _counts:
		s += c
	return s

func _rebuild_visuals() -> void:
	var left := _total_items - _get_used_count()
	var prod := DataManager.get_product(_pack_item)
	var p_name: String = str(prod.get("name", _pack_item))
	if _unit_weight_g > 0:
		_lbl_pool.text = "Chưa xếp: %d %s %s  (mỗi %s = %d g)" % [left, prod.get("unit", ""), p_name, prod.get("unit", ""), _unit_weight_g]
	else:
		_lbl_pool.text = "Chưa xếp: %d %s %s" % [left, prod.get("unit", ""), p_name]

	for c in _pool_icons.get_children():
		c.queue_free()
	if left == 0:
		var done_lbl := UIThemeHelper.make_label("Đã xếp hết hàng vào %s! Kiểm tra lại rồi bấm Đóng gói." % _container_label.to_lower(), 14, Color("#2E7D32"), HORIZONTAL_ALIGNMENT_CENTER, false)
		done_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_pool_icons.add_child(done_lbl)
	else:
		for i in range(left):
			var tr := TextureRect.new()
			tr.texture = PixelArt.get_product_texture(_pack_item, 2)
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tr.custom_minimum_size = Vector2(32, 32)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_pool_icons.add_child(tr)

	for c in _containers_box.get_children():
		c.queue_free()

	for idx in range(_num_containers):
		var cur_cnt: int = _counts[idx]
		var is_right: bool = (cur_cnt == _target_per_container)
		var border_col := Color("#2E7D32") if is_right else (Color("#C62828") if cur_cnt > _target_per_container else Color("#00838F"))
		var bg_col := Color("#E8F5E9") if is_right else Color("#F9FCFC")

		var box_card := PanelContainer.new()
		box_card.custom_minimum_size = Vector2(180, 0)
		box_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(bg_col, border_col, 12, 3, 12))
		_containers_box.add_child(box_card)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 6)
		box_card.add_child(cv)

		cv.add_child(UIThemeHelper.make_label("%s %d" % [_container_label, idx + 1], 16, border_col, HORIZONTAL_ALIGNMENT_CENTER))

		# Icon pixel art Túi / Thùng to rõ
		var c_icon := TextureRect.new()
		c_icon.texture = PixelArt.get_product_texture(_pack_icon, 4)
		c_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		c_icon.custom_minimum_size = Vector2(64, 64)
		c_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		c_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cv.add_child(c_icon)

		# Các món đang nằm trong túi/thùng
		var inside_row := HBoxContainer.new()
		inside_row.alignment = BoxContainer.ALIGNMENT_CENTER
		inside_row.custom_minimum_size = Vector2(0, 28)
		inside_row.add_theme_constant_override("separation", 4)
		for k in range(cur_cnt):
			var it := TextureRect.new()
			it.texture = PixelArt.get_product_texture(_pack_item, 2)
			it.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			it.custom_minimum_size = Vector2(24, 24)
			it.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			it.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			inside_row.add_child(it)
		cv.add_child(inside_row)

		var stat_txt := "%d %s" % [cur_cnt, prod.get("unit", "")]
		if _unit_weight_g > 0:
			stat_txt += " (%dg)" % (cur_cnt * _unit_weight_g)
		cv.add_child(UIThemeHelper.make_label(stat_txt, 14, Color("#2B1B17"), HORIZONTAL_ALIGNMENT_CENTER))

		var brow := HBoxContainer.new()
		brow.alignment = BoxContainer.ALIGNMENT_CENTER
		brow.add_theme_constant_override("separation", 8)
		cv.add_child(brow)

		var btn_m := UIThemeHelper.make_button("−", Color("#B71C1C"), 16)
		btn_m.custom_minimum_size = Vector2(44, 34)
		btn_m.pressed.connect(func():
			if _counts[idx] > 0:
				SoundManager.play_click()
				_counts[idx] -= 1
				_rebuild_visuals()
		)
		brow.add_child(btn_m)

		var btn_p := UIThemeHelper.make_button("+", Color("#2E7D32"), 16)
		btn_p.custom_minimum_size = Vector2(44, 34)
		btn_p.pressed.connect(func():
			if _get_used_count() < _total_items:
				SoundManager.play_click()
				_counts[idx] += 1
				_rebuild_visuals()
		)
		brow.add_child(btn_p)

func _on_submit() -> void:
	if _get_used_count() < _total_items:
		_lbl_feedback.add_theme_color_override("font_color", Color("#C62828"))
		_lbl_feedback.text = "Vẫn còn đồ chưa xếp vào %s! Hãy xếp hết rồi đóng gói nhé." % _container_label.to_lower()
		SoundManager.play_error()
		return

	var all_equal := true
	for c in _counts:
		if c != _target_per_container:
			all_equal = false
			break

	if all_equal:
		GameManager.mark_packing_done()
		close_ui()
	else:
		_mistakes_here += 1
		GameManager.record_mistake()
		_refresh_hint_btn()
		SoundManager.play_error()
		_lbl_feedback.add_theme_color_override("font_color", Color("#C62828"))
		if _mistakes_here >= 3:
			_lbl_feedback.text = "Các %s chưa đều (sai %d lần). Đã mở khóa nút Xem gợi ý!" % [_container_label.to_lower(), _mistakes_here]
		else:
			_lbl_feedback.text = "Các %s chưa đều nhau! Hãy chia lại nhé (sai %d/3)." % [_container_label.to_lower(), _mistakes_here]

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
	_lbl_feedback.add_theme_color_override("font_color", Color("#E65100"))
	_lbl_feedback.text = "Gợi ý: " + str(_quest.get("hint", ""))

func close_ui() -> void:
	visible = false
	GameManager.set_ui_open(false)
