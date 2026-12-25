extends CanvasLayer
## Màn hình chúc mừng hoàn thành nhiệm vụ + đánh giá 1-3 sao pixel art (TC08)

signal result_closed(day_done: bool)

var _lbl_title: Label
var _stars_row: HBoxContainer
var _lbl_detail: Label
var _last_day_done: bool = false

func _ready() -> void:
	layer = 30
	visible = false
	_build_ui()
	GameManager.quest_completed.connect(show_result)

func _build_ui() -> void:
	var ov := UIThemeHelper.make_modal_overlay()
	add_child(ov)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(540, 0)
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF7"), Color("#FFB703"), 18, 4, 28))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	_lbl_title = UIThemeHelper.make_label("", 24, Color("#1B4332"), HORIZONTAL_ALIGNMENT_CENTER)
	vbox.add_child(_lbl_title)

	_stars_row = HBoxContainer.new()
	_stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_stars_row.add_theme_constant_override("separation", 16)
	_stars_row.custom_minimum_size = Vector2(0, 64)
	vbox.add_child(_stars_row)

	_lbl_detail = UIThemeHelper.make_label("", 16, Color("#263238"), HORIZONTAL_ALIGNMENT_CENTER)
	vbox.add_child(_lbl_detail)

	var btn_ok := UIThemeHelper.make_button("Tiếp tục", Color("#2E7D32"), 17)
	btn_ok.pressed.connect(func():
		visible = false
		GameManager.set_ui_open(false)
		result_closed.emit(_last_day_done)
	)
	vbox.add_child(btn_ok)

func show_result(res: Dictionary) -> void:
	_last_day_done = bool(res.get("day_done", false))
	_lbl_title.text = "HOÀN THÀNH: " + res.get("title", "")

	for c in _stars_row.get_children():
		c.queue_free()
	var s := clampi(int(res.get("stars", 3)), 0, 3)
	for i in range(3):
		var star := TextureRect.new()
		star.texture = PixelArt.get_product_texture("star_on" if i < s else "star_off", 4)
		star.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		star.custom_minimum_size = Vector2(56, 56)
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_stars_row.add_child(star)

	var extra := "\n\nBạn đã xong toàn bộ nhiệm vụ hôm nay! Xem bảng tổng kết doanh thu nhé!" if _last_day_done else "\n\nKhách hàng vui vẻ rời đi — một khách hàng mới đang bước vào!"
	_lbl_detail.text = "Phần thưởng: +%d XP  •  +%s\nSố lần nhầm: %d  •  Gợi ý đã dùng: %d%s" % [
		int(res.get("reward_xp", 0)),
		DataManager.format_vnd(int(res.get("reward_money", 0))),
		int(res.get("mistakes", 0)),
		int(res.get("hints", 0)),
		extra
	]
	visible = true
	GameManager.set_ui_open(true)
