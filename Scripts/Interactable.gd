extends Area2D
class_name Interactable
## Lớp cơ sở cho mọi đối tượng có thể tương tác bằng phím E (NPC, Kệ hàng, Quầy thu ngân, Cân, Kho...)

@export var prompt_text: String = "[E] Tương tác"

var _prompt_label: Label

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	monitoring = true
	monitorable = true

	_prompt_label = Label.new()
	_prompt_label.text = prompt_text
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.position = Vector2(-95, -56)
	_prompt_label.size = Vector2(190, 26)
	_prompt_label.z_index = 20
	_prompt_label.visible = false

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.14, 0.22, 0.92)
	style.border_color = Color(1.0, 0.85, 0.25, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	_prompt_label.add_theme_stylebox_override("normal", style)
	_prompt_label.add_theme_font_size_override("font_size", 13)
	_prompt_label.add_theme_color_override("font_color", Color(1, 0.97, 0.85))
	add_child(_prompt_label)

func set_highlighted(active: bool) -> void:
	if _prompt_label:
		_prompt_label.text = get_prompt_text()
		_prompt_label.visible = active

func get_prompt_text() -> String:
	return prompt_text

func interact(_player: Node) -> void:
	pass
