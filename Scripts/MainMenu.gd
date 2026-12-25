extends Control
## Màn hình chính: Gọn đẹp, chỉ giữ 1 lộ trình Tiểu học (10 cấp / 2 Ngày), dùng nền bản đồ phòng trống SupermarketMap.gd

const SupermarketMapScript = preload("res://Scripts/SupermarketMap.gd")

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()

func _build_ui() -> void:
	var top_bg := ColorRect.new()
	top_bg.color = Color("#1B4332")
	top_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(top_bg)

	var map_bg := Node2D.new()
	map_bg.set_script(SupermarketMapScript)
	var sy := 720.0 / 658.0
	map_bg.scale = Vector2(1.0, sy)
	map_bg.position = Vector2(0, -62.0 * sy)
	add_child(map_bg)

	var tint := ColorRect.new()
	tint.color = Color(0.10, 0.08, 0.05, 0.22)
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(tint)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var outer := PanelContainer.new()
	var outer_style := StyleBoxFlat.new()
	outer_style.bg_color = Color("#A66F3E")
	outer_style.border_color = Color("#2B1B17")
	outer_style.set_border_width_all(4)
	outer_style.set_corner_radius_all(6)
	outer_style.content_margin_left = 8
	outer_style.content_margin_right = 8
	outer_style.content_margin_top = 8
	outer_style.content_margin_bottom = 8
	outer_style.shadow_color = Color(0.12, 0.08, 0.04, 0.42)
	outer_style.shadow_size = 10
	outer.add_theme_stylebox_override("panel", outer_style)
	center.add_child(outer)

	var card := PanelContainer.new()
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("#F8F1E1")
	card_style.border_color = Color("#543118")
	card_style.set_border_width_all(3)
	card_style.set_corner_radius_all(4)
	card_style.content_margin_left = 36
	card_style.content_margin_right = 36
	card_style.content_margin_top = 28
	card_style.content_margin_bottom = 26
	card.add_theme_stylebox_override("panel", card_style)
	card.custom_minimum_size = Vector2(600, 0)
	outer.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	card.add_child(vbox)

	var title_row := HBoxContainer.new()
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	title_row.add_theme_constant_override("separation", 14)
	vbox.add_child(title_row)

	title_row.add_child(_make_pixel_icon("apple"))
	title_row.add_child(_make_pixel_icon("milk"))

	var title := Label.new()
	title.text = "SIÊU THỊ PHIÊU LƯU"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("#543118"))
	title_row.add_child(title)

	title_row.add_child(_make_pixel_icon("bread"))
	title_row.add_child(_make_pixel_icon("carrot"))

	var subtitle := Label.new()
	subtitle.text = "SUPERMARKET ADVENTURE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color("#2D6A4F"))
	vbox.add_child(subtitle)

	vbox.add_child(HSeparator.new())

	var start_btn := _make_button("BẮT ĐẦU CHƠI MỚI", Color("#D96236"))
	start_btn.custom_minimum_size = Vector2(0, 52)
	start_btn.add_theme_font_size_override("font_size", 20)
	start_btn.pressed.connect(_on_start_new)
	vbox.add_child(start_btn)

	if GameManager.has_save_file():
		var cont_btn := _make_button("TIẾP TỤC TIẾN TRÌNH ĐÃ LƯU", Color("#219EBC"))
		cont_btn.custom_minimum_size = Vector2(0, 46)
		cont_btn.pressed.connect(_on_continue)
		vbox.add_child(cont_btn)

	var guide := Label.new()
	guide.text = "Di chuyển: W A S D / Phím mũi tên   •   Tương tác: Phím E"
	guide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guide.add_theme_font_size_override("font_size", 14)
	guide.add_theme_color_override("font_color", Color("#5D4037"))
	vbox.add_child(guide)

func _make_pixel_icon(product_id: String) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = PixelArt.get_product_texture(product_id, 3)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.custom_minimum_size = Vector2(36, 36)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return tr

func _on_start_new() -> void:
	SoundManager.play_click()
	GameManager.start_new_game("primary")
	get_tree().change_scene_to_file("res://Scenes/Supermarket.tscn")

func _on_continue() -> void:
	SoundManager.play_click()
	if GameManager.load_game():
		get_tree().change_scene_to_file("res://Scenes/Supermarket.tscn")

func _make_button(text: String, bg_col: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", Color.WHITE)
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = Color("#2B1B17")
	st.set_border_width_all(3)
	st.set_corner_radius_all(4)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	btn.add_theme_stylebox_override("normal", st)
	var hv := st.duplicate()
	hv.bg_color = bg_col.lightened(0.12)
	btn.add_theme_stylebox_override("hover", hv)
	var pr := st.duplicate()
	pr.bg_color = bg_col.darkened(0.12)
	btn.add_theme_stylebox_override("pressed", pr)
	return btn
