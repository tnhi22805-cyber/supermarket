extends CanvasLayer
## Hộp hội thoại khách hàng: hiển thị rõ [Icon sản phẩm] + Tên sản phẩm × Số lượng

var _root: Control
var _lbl_speaker: Label
var _lbl_body: Label
var _items_box: VBoxContainer
var _lbl_reward: Label
var _btn_accept: Button
var _pending_quest_id: String = ""

func _ready() -> void:
	layer = 20
	visible = false
	_build_ui()

func _build_ui() -> void:
	_root = UIThemeHelper.make_modal_overlay()
	add_child(_root)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(620, 0)
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF5"), Color("#784A26"), 16, 4, 24))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	_lbl_speaker = UIThemeHelper.make_label("", 22, Color("#543118"))
	vbox.add_child(_lbl_speaker)

	_lbl_body = UIThemeHelper.make_label("", 15, Color("#2B1B17"))
	vbox.add_child(_lbl_body)

	# Khu vực hiển thị danh sách sản phẩm yêu cầu: [Icon] Tên × Số lượng
	_items_box = VBoxContainer.new()
	_items_box.add_theme_constant_override("separation", 8)
	vbox.add_child(_items_box)

	_lbl_reward = UIThemeHelper.make_label("", 14, Color("#2E7D32"))
	vbox.add_child(_lbl_reward)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_END
	btns.add_theme_constant_override("separation", 12)
	vbox.add_child(btns)

	var btn_close := UIThemeHelper.make_button("Đóng", Color("#607D8B"))
	btn_close.pressed.connect(close_dialogue)
	btns.add_child(btn_close)

	_btn_accept = UIThemeHelper.make_button("Nhận đơn hàng!", Color("#2E7D32"))
	_btn_accept.pressed.connect(_on_accept)
	btns.add_child(_btn_accept)

func _populate_items(quest: Dictionary) -> void:
	for c in _items_box.get_children():
		c.queue_free()

	var req_items: Dictionary = quest.get("items", {})
	var disc: int = int(quest.get("discount_percent", 0))
	if req_items.is_empty():
		_items_box.visible = false
		return

	_items_box.visible = true
	if disc > 0:
		var badge := PanelContainer.new()
		badge.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFEBEE"), Color("#C62828"), 8, 2, 8))
		var blbl := UIThemeHelper.make_label("PHIẾU GIẢM GIÁ KÈM ĐƠN:  GIẢM %d%% TỔNG HÓA ĐƠN!" % disc, 15, Color("#B71C1C"), HORIZONTAL_ALIGNMENT_CENTER)
		badge.add_child(blbl)
		_items_box.add_child(badge)
	for pid in req_items.keys():
		var p := DataManager.get_product(pid)
		if p.is_empty():
			continue
		var qty: int = int(req_items[pid])

		var row_card := PanelContainer.new()
		row_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#F6EEDD"), Color("#A66F3E"), 10, 2, 8))
		_items_box.add_child(row_card)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 12)
		row_card.add_child(hbox)

		var icon := TextureRect.new()
		icon.texture = PixelArt.get_product_texture(pid, 3)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(36, 36)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hbox.add_child(icon)

		var lbl_name := UIThemeHelper.make_label("%s  ×  %d %s" % [p["name"], qty, p["unit"]], 17, Color("#2B1B17"), HORIZONTAL_ALIGNMENT_LEFT, false)
		lbl_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(lbl_name)

		var lbl_price := UIThemeHelper.make_label(DataManager.format_vnd(int(p["price"])) + "/" + p["unit"], 14, Color("#8D5B32"), HORIZONTAL_ALIGNMENT_RIGHT, false)
		hbox.add_child(lbl_price)

func open_for_npc(npc_name: String) -> void:
	var active_q := GameManager.get_active_quest()
	var next_q := GameManager.get_next_available_quest()

	if active_q.is_empty():
		if next_q.is_empty():
			_lbl_speaker.text = npc_name
			_lbl_body.text = "Xuất sắc! Bạn đã hoàn thành tất cả 10 cấp độ của cả 2 ngày!"
			_items_box.visible = false
			_lbl_reward.text = ""
			_btn_accept.visible = false
			_pending_quest_id = ""
		else:
			_lbl_speaker.text = "%s  —  %s" % [npc_name, next_q["title"]]
			_lbl_body.text = next_q["description"]
			_populate_items(next_q)
			_lbl_reward.text = "Phần thưởng: +%d XP  •  +%s" % [
				int(next_q["reward_xp"]),
				DataManager.format_vnd(int(next_q["reward_money"]))
			]
			_pending_quest_id = next_q["id"]
			_btn_accept.visible = true
	else:
		_lbl_speaker.text = npc_name + " (Đang chờ phục vụ)"
		_lbl_body.text = active_q["description"]
		_populate_items(active_q)
		_lbl_reward.text = "Gợi ý: " + active_q.get("hint", "")
		_btn_accept.visible = false
		_pending_quest_id = ""

	visible = true
	GameManager.set_ui_open(true)

func _on_accept() -> void:
	if _pending_quest_id != "":
		GameManager.accept_quest(_pending_quest_id)
	close_dialogue()

func close_dialogue() -> void:
	visible = false
	GameManager.set_ui_open(false)
