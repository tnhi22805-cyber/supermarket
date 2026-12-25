extends Interactable
## NPC Khách hàng (biết đi bộ vào cửa, đứng chờ mua hàng, vui vẻ khi thanh toán xong và đi ra!) & Quản lý

signal npc_interacted(npc_name: String, role: String)
signal finished_arriving(npc_node: Node)
signal finished_leaving(npc_node: Node)

@export var npc_name: String = "Cô Lan"
@export var role: String = "customer" # "manager" hoặc "customer"
@export var shirt_color: Color = Color("#3F7CAC")
@export var hair_color: Color = Color("#3E2723")
@export var skin_color: Color = Color("#F1C29B")
@export var is_bun: bool = true

var target_position: Vector2 = Vector2.ZERO
var is_moving: bool = false
var is_leaving: bool = false
var move_speed: float = 115.0
var walk_time: float = 0.0
var facing_dir: Vector2 = Vector2.UP

func _ready() -> void:
	super._ready()
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 48.0
	shape.shape = circle
	add_child(shape)

func walk_to(pos: Vector2, leaving: bool = false) -> void:
	target_position = pos
	is_moving = true
	is_leaving = leaving

func get_prompt_text() -> String:
	var active_q := GameManager.get_active_quest()
	var next_q := GameManager.get_next_available_quest()
	if role == "customer":
		if active_q.is_empty() and not next_q.is_empty():
			return "[E] Nhận đơn từ " + npc_name
		return "[E] Xem đơn của " + npc_name
	return "[E] Nhiệm vụ ngày — " + npc_name

func interact(_player: Node) -> void:
	npc_interacted.emit(npc_name, role)

func _process(delta: float) -> void:
	if is_moving:
		var diff := target_position - global_position
		if diff.length() <= 4.0:
			global_position = target_position
			is_moving = false
			walk_time = 0.0
			facing_dir = Vector2.UP
			if is_leaving:
				finished_leaving.emit(self)
			else:
				finished_arriving.emit(self)
		else:
			var dir := diff.normalized()
			facing_dir = dir
			global_position += dir * move_speed * delta
			walk_time += delta * 10.0
	queue_redraw()

func _draw() -> void:
	var bob := sin(walk_time) * 2.5 if is_moving else 0.0
	PixelArt.draw_chibi_character(
		self,
		Vector2.ZERO,
		skin_color,
		hair_color,
		shirt_color,
		Color("#455A64"),
		Color("#D67D6B"),
		false,
		role == "manager",
		bob,
		facing_dir,
		walk_time if is_moving else 0.0,
		is_bun
	)

	# Cảnh báo đỏ nhấp nháy trên đầu Quản lý Hùng khi có kệ hàng tồn kho <= 5
	var show_low_stock_alert := (role == "manager" and DataManager.get_low_stock_count(5) > 0)
	if show_low_stock_alert:
		var bounce_m := sin(Time.get_ticks_msec() / 140.0) * 4.0
		PixelArt.box(self, Rect2(-13, -56 + bounce_m, 26, 20), Color("#D32F2F"), PixelArt.OUTLINE, 2.2)
		draw_string(ThemeDB.fallback_font, Vector2(-13, -41 + bounce_m), "!", HORIZONTAL_ALIGNMENT_CENTER, 26, 15, Color.WHITE)

	# Dấu chấm than vàng khi khách có đơn hàng mới chưa nhận
	var show_bang := role == "customer" and not is_leaving and not is_moving and GameManager.get_active_quest().is_empty() and not GameManager.get_next_available_quest().is_empty()
	if show_bang:
		var bounce := sin(Time.get_ticks_msec() / 180.0) * 4.0
		PixelArt.box(self, Rect2(-11, -54 + bounce, 22, 20), PixelArt.GOLD, PixelArt.OUTLINE, 2.2)
		draw_string(ThemeDB.fallback_font, Vector2(-11, -39 + bounce), "!", HORIZONTAL_ALIGNMENT_CENTER, 22, 14, PixelArt.OUTLINE)

	# Biểu tượng trái tim khi rời cửa hàng vui vẻ
	if is_leaving:
		var bounce := sin(Time.get_ticks_msec() / 160.0) * 3.0
		PixelArt.box(self, Rect2(-14, -54 + bounce, 28, 18), Color("#E57373"), PixelArt.OUTLINE, 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(-14, -40 + bounce), "OK!", HORIZONTAL_ALIGNMENT_CENTER, 28, 10, Color.WHITE)

	# Tên NPC
	PixelArt.box(self, Rect2(-44, 20, 88, 17), Color(1, 0.99, 0.95, 0.92), PixelArt.OUTLINE, 1.5)
	draw_string(ThemeDB.fallback_font, Vector2(-44, 33), npc_name, HORIZONTAL_ALIGNMENT_CENTER, 88, 10, PixelArt.OUTLINE)
