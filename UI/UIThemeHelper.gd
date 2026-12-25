extends RefCounted
class_name UIThemeHelper
## Tiện ích tạo StyleBoxFlat và Button đồng nhất cho toàn bộ UI

static func make_panel_style(bg: Color = Color("#FFFDF7"), border: Color = Color("#2D6A4F"), radius: int = 16, border_w: int = 3, pad: int = 20) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(border_w)
	st.set_corner_radius_all(radius)
	st.content_margin_left = pad
	st.content_margin_right = pad
	st.content_margin_top = pad
	st.content_margin_bottom = pad
	return st

static func make_button(text: String, bg: Color, font_size: int = 15) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color.WHITE)
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.set_corner_radius_all(9)
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 7
	st.content_margin_bottom = 7
	btn.add_theme_stylebox_override("normal", st)
	var hv := st.duplicate()
	hv.bg_color = bg.lightened(0.12)
	btn.add_theme_stylebox_override("hover", hv)
	var pr := st.duplicate()
	pr.bg_color = bg.darkened(0.12)
	btn.add_theme_stylebox_override("pressed", pr)
	return btn

static func make_label(text: String, size: int = 15, color: Color = Color("#263238"), align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	return l

static func make_modal_overlay() -> ColorRect:
	var ov := ColorRect.new()
	ov.color = Color(0.05, 0.08, 0.12, 0.62)
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	return ov
