extends CanvasLayer
## Giao diện Khu Giảm Giá (Discount Area): Tính phần trăm khuyến mãi & so sánh giá

var _lbl_question: Label
var _lbl_visual: Label
var _lbl_feedback: Label
var _options_box: GridContainer
var _quest: Dictionary = {}
var _mistakes_here: int = 0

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
	card.custom_minimum_size = Vector2(680, 0)
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF7"), Color("#C62828"), 16, 4, 24))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	vbox.add_child(UIThemeHelper.make_label("KHU GIẢM GIÁ — THỬ THÁCH PHẦN TRĂM (%)", 22, Color("#B71C1C"), HORIZONTAL_ALIGNMENT_CENTER))
	vbox.add_child(HSeparator.new())

	_lbl_visual = UIThemeHelper.make_label("", 18, Color("#E65100"), HORIZONTAL_ALIGNMENT_CENTER)
	vbox.add_child(_lbl_visual)

	_lbl_question = UIThemeHelper.make_label("", 16, Color("#263238"))
	vbox.add_child(_lbl_question)

	_options_box = GridContainer.new()
	_options_box.columns = 2
	_options_box.add_theme_constant_override("h_separation", 14)
	_options_box.add_theme_constant_override("v_separation", 12)
	vbox.add_child(_options_box)

	_lbl_feedback = UIThemeHelper.make_label("", 14, Color("#C62828"))
	vbox.add_child(_lbl_feedback)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_END
	btns.add_theme_constant_override("separation", 10)
	vbox.add_child(btns)

	var btn_hint := UIThemeHelper.make_button("Xem gợi ý", Color("#FB8C00"))
	btn_hint.pressed.connect(_on_hint)
	btns.add_child(btn_hint)

	var btn_close := UIThemeHelper.make_button("Đóng", Color("#607D8B"))
	btn_close.pressed.connect(close_ui)
	btns.add_child(btn_close)

func open_discount() -> void:
	_quest = GameManager.get_active_quest()
	if _quest.is_empty() or _quest.get("type", "") != "discount":
		GameManager.show_toast("Hiện chưa có nhiệm vụ Giảm giá. Hãy gặp Quản lý Hùng [E] để xem nhiệm vụ nhé!", true)
		return

	_mistakes_here = 0
	_lbl_feedback.text = ""
	_lbl_visual.text = "Giá gốc: %s   |   Khuyến mãi: -%d%%" % [
		DataManager.format_vnd(int(_quest.get("original_price", 0))),
		int(_quest.get("discount_percent", 0))
	]
	_lbl_question.text = _quest.get("question", "")

	for c in _options_box.get_children():
		c.queue_free()

	for opt in _quest.get("options", []):
		var val := int(opt)
		var btn := UIThemeHelper.make_button(DataManager.format_vnd(val), Color("#C62828"), 16)
		btn.custom_minimum_size = Vector2(280, 48)
		btn.pressed.connect(func(): _check_answer(val))
		_options_box.add_child(btn)

	visible = true
	GameManager.set_ui_open(true)

func _check_answer(val: int) -> void:
	if val == int(_quest.get("answer", -1)):
		close_ui()
		GameManager.complete_active_quest()
	else:
		_mistakes_here += 1
		GameManager.record_mistake()
		SoundManager.play_error()
		_lbl_feedback.add_theme_color_override("font_color", Color("#C62828"))
		if _mistakes_here >= 2:
			_lbl_feedback.text = "Chưa chính xác! Lời giải từng bước:\n" + _quest.get("solution", "")
		else:
			_lbl_feedback.text = "Chưa đúng rồi. Gợi ý: " + _quest.get("hint", "")

func _on_hint() -> void:
	GameManager.record_hint()
	_lbl_feedback.add_theme_color_override("font_color", Color("#E65100"))
	_lbl_feedback.text = "Gợi ý: " + _quest.get("hint", "")

func close_ui() -> void:
	visible = false
	GameManager.set_ui_open(false)
