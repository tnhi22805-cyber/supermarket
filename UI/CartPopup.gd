extends CanvasLayer
## Popup xem và bỏ bớt sản phẩm trong giỏ hàng (hiển thị icon pixel art + tên × số lượng)

var _list_box: VBoxContainer
var _lbl_total: Label

func _ready() -> void:
	layer = 22
	visible = false
	_build_ui()

func _build_ui() -> void:
	var ov := UIThemeHelper.make_modal_overlay()
	add_child(ov)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(540, 0)
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color("#FFFDF5"), Color("#A66F3E"), 16, 4, 22))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	vbox.add_child(UIThemeHelper.make_label("GIỎ HÀNG CỦA BẠN", 22, Color("#543118"), HORIZONTAL_ALIGNMENT_CENTER))
	vbox.add_child(HSeparator.new())

	_list_box = VBoxContainer.new()
	_list_box.add_theme_constant_override("separation", 8)
	vbox.add_child(_list_box)

	vbox.add_child(HSeparator.new())
	_lbl_total = UIThemeHelper.make_label("", 17, Color("#1B4332"), HORIZONTAL_ALIGNMENT_RIGHT)
	vbox.add_child(_lbl_total)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(btn_row)
	var btn_close := UIThemeHelper.make_button("Đóng", Color("#546E7A"))
	btn_close.pressed.connect(close_popup)
	btn_row.add_child(btn_close)

func open_popup() -> void:
	_rebuild_list()
	visible = true
	GameManager.set_ui_open(true)

func close_popup() -> void:
	visible = false
	GameManager.set_ui_open(false)

func _rebuild_list() -> void:
	for c in _list_box.get_children():
		c.queue_free()

	if CartManager.items.is_empty():
		_list_box.add_child(UIThemeHelper.make_label("Giỏ hàng đang trống. Hãy đến kệ thực phẩm và nhấn [E] để lấy hàng!", 15, Color("#607D8B"), HORIZONTAL_ALIGNMENT_CENTER))
	else:
		for pid in CartManager.items.keys():
			var p := DataManager.get_product(pid)
			var qty: int = int(CartManager.items[pid])
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)

			var icon := TextureRect.new()
			icon.texture = PixelArt.get_product_texture(pid, 2)
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.custom_minimum_size = Vector2(30, 30)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			row.add_child(icon)

			var lbl := UIThemeHelper.make_label("%s × %d  =  %s" % [
				p["name"],
				qty,
				DataManager.format_vnd(int(p["price"]) * qty)
			], 15, Color("#2B1B17"))
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl)

			var btn_rm := UIThemeHelper.make_button("-1", Color("#E53935"), 13)
			btn_rm.pressed.connect(func():
				CartManager.remove_item(pid, 1)
				_rebuild_list()
			)
			row.add_child(btn_rm)
			_list_box.add_child(row)

	_lbl_total.text = "Tổng tạm tính: " + DataManager.format_vnd(CartManager.get_total_price())
