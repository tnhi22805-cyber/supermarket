extends Node2D
## Controller chính của màn chơi Supermarket:
## - Bản đồ cozy pixel art
## - Quản lý/Thu ngân đứng sau quầy thu ngân
## - Khách hàng thật đi bộ từ cửa vào mua đồ, chờ phục vụ, thanh toán xong vui vẻ đi ra và khách mới bước vào!

const SupermarketMapScript = preload("res://Scripts/SupermarketMap.gd")
const PlayerScript = preload("res://Scripts/Player.gd")
const NPCScript = preload("res://Scripts/NPC.gd")
const ShelfScript = preload("res://Scripts/Shelf.gd")
const ZoneStationScript = preload("res://Scripts/ZoneStation.gd")

const HUDScript = preload("res://UI/HUD.gd")
const DialogueBoxScript = preload("res://UI/DialogueBox.gd")
const CartPopupScript = preload("res://UI/CartPopup.gd")
const CheckoutUIScript = preload("res://UI/CheckoutUI.gd")
const DiscountUIScript = preload("res://UI/DiscountUI.gd")
const WeighingUIScript = preload("res://UI/WeighingUI.gd")
const InventoryUIScript = preload("res://UI/InventoryUI.gd")
const ManagerBoardUIScript = preload("res://UI/ManagerBoardUI.gd")
const DaySummaryUIScript = preload("res://UI/DaySummaryUI.gd")
const IntroGuideUIScript = preload("res://UI/IntroGuideUI.gd")
const QuestResultUIScript = preload("res://UI/QuestResultUI.gd")

const DOOR_POS := Vector2(540, 675)
const CUSTOMER_WAIT_POS := Vector2(540, 435)

var _hud: CanvasLayer
var _dialogue: CanvasLayer
var _cart_popup: CanvasLayer
var _checkout_ui: CanvasLayer
var _discount_ui: CanvasLayer
var _weighing_ui: CanvasLayer
var _inventory_ui: CanvasLayer
var _manager_board_ui: CanvasLayer
var _day_summary_ui: CanvasLayer
var _intro_guide_ui: CanvasLayer
var _result_ui: CanvasLayer
var _current_customer: Area2D = null

func _ready() -> void:
	# 1. Bản đồ siêu thị cozy pixel art
	var map_node := Node2D.new()
	map_node.set_script(SupermarketMapScript)
	add_child(map_node)

	# 2. Các kệ thực phẩm xếp thành 2 cụm ngay ngắn, khoảng cách thoáng, không đè nhau
	var shelf_layout := [
		# Cụm trái (Rau củ, Sữa & Bánh)
		{"id": "apple", "pos": Vector2(140, 405)},
		{"id": "carrot", "pos": Vector2(268, 405)},
		{"id": "milk", "pos": Vector2(140, 528)},
		{"id": "bread", "pos": Vector2(268, 528)},
		# Cụm giữa phải (Nước uống, Phô mai, Gạo, Trứng & Cá)
		{"id": "water", "pos": Vector2(735, 240)},
		{"id": "juice", "pos": Vector2(863, 240)},
		{"id": "cheese", "pos": Vector2(735, 415)},
		{"id": "rice", "pos": Vector2(863, 415)},
		{"id": "egg", "pos": Vector2(735, 540)},
		{"id": "fish", "pos": Vector2(863, 540)}
	]
	for info in shelf_layout:
		var shelf := Area2D.new()
		shelf.set_script(ShelfScript)
		shelf.product_id = info["id"]
		shelf.position = info["pos"]
		add_child(shelf)

	# 3. Các trạm chức năng đặt đúng góc gọn gàng (đã bỏ Quầy Giảm Giá rời — phiếu giảm giá gắn thẳng vào đơn hàng!)
	_add_station("weighing", "Bàn Cân & Đóng Gói", Color("#00838F"), Vector2(140, 240))
	_add_station("checkout", "Quầy Thanh Toán", PixelArt.WOOD_MID, Vector2(540, 332))
	_add_station("inventory", "Bàn Kiểm Kho", Color("#6A1B9A"), Vector2(1090, 420))

	# 4. Quản lý Hùng đứng cạnh Bàn Cân & Đóng Gói để phát túi / thùng và giao Nhiệm Vụ Ngày!
	var manager := Area2D.new()
	manager.set_script(NPCScript)
	manager.npc_name = "Quản lý Hùng"
	manager.role = "manager"
	manager.shirt_color = Color("#DCE5EB")
	manager.hair_color = Color("#E0B153")
	manager.skin_color = Color("#F5C9A6")
	manager.is_bun = false
	manager.position = Vector2(265, 240)
	manager.npc_interacted.connect(_on_npc_interacted)
	add_child(manager)

	# 5. Nhân vật người chơi đứng cạnh quầy thu ngân
	var player := CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.position = Vector2(415, 335)
	var pshape := CollisionShape2D.new()
	var prect := CircleShape2D.new()
	prect.radius = 12.0
	pshape.shape = prect
	player.add_child(pshape)
	add_child(player)

	# 6. Giao diện UI
	_hud = CanvasLayer.new()
	_hud.set_script(HUDScript)
	_hud.cart_pressed.connect(func(): _cart_popup.open_popup())
	_hud.menu_pressed.connect(func():
		GameManager.set_ui_open(false)
		GameManager.save_game()
		get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
	)
	add_child(_hud)

	_dialogue = CanvasLayer.new()
	_dialogue.set_script(DialogueBoxScript)
	add_child(_dialogue)

	_cart_popup = CanvasLayer.new()
	_cart_popup.set_script(CartPopupScript)
	add_child(_cart_popup)

	_checkout_ui = CanvasLayer.new()
	_checkout_ui.set_script(CheckoutUIScript)
	add_child(_checkout_ui)

	_discount_ui = CanvasLayer.new()
	_discount_ui.set_script(DiscountUIScript)
	add_child(_discount_ui)

	_weighing_ui = CanvasLayer.new()
	_weighing_ui.set_script(WeighingUIScript)
	add_child(_weighing_ui)

	_inventory_ui = CanvasLayer.new()
	_inventory_ui.set_script(InventoryUIScript)
	add_child(_inventory_ui)

	_manager_board_ui = CanvasLayer.new()
	_manager_board_ui.set_script(ManagerBoardUIScript)
	_manager_board_ui.guide_requested.connect(func(): _intro_guide_ui.open_intro())
	add_child(_manager_board_ui)

	_day_summary_ui = CanvasLayer.new()
	_day_summary_ui.set_script(DaySummaryUIScript)
	_day_summary_ui.next_day_pressed.connect(func():
		GameManager.advance_to_next_day()
		GameManager.show_toast("Chào mừng sang Ngày %d! Hãy kiểm tra kệ hàng hoặc đón khách mới." % GameManager.current_day, false)
		_spawn_customer_for_next_quest()
	)
	_day_summary_ui.replay_pressed.connect(func():
		GameManager.start_new_game("primary")
		get_tree().change_scene_to_file("res://Scenes/Supermarket.tscn")
	)
	_day_summary_ui.menu_pressed.connect(func():
		GameManager.save_game()
		get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
	)
	add_child(_day_summary_ui)

	_result_ui = CanvasLayer.new()
	_result_ui.set_script(QuestResultUIScript)
	_result_ui.result_closed.connect(func(day_done: bool):
		if day_done:
			_day_summary_ui.open_summary(GameManager.get_day_summary())
	)
	add_child(_result_ui)

	_intro_guide_ui = CanvasLayer.new()
	_intro_guide_ui.set_script(IntroGuideUIScript)
	_intro_guide_ui.intro_closed.connect(func():
		if _current_customer == null:
			_spawn_customer_for_next_quest()
	)
	add_child(_intro_guide_ui)

	GameManager.quest_completed.connect(_on_quest_completed)

	# 7. Ngày 1 lúc mới vào: Quản lý Hùng giới thiệu quy trình chơi trước, xong mới gọi khách đầu tiên!
	if GameManager.current_day == 1 and GameManager.completed_quests.is_empty() and GameManager.active_quest_id == "":
		_intro_guide_ui.open_intro()
	else:
		_spawn_customer_for_next_quest()

func _spawn_customer_for_next_quest() -> void:
	var q := GameManager.get_active_quest()
	if q.is_empty():
		q = GameManager.get_next_available_quest()
	if q.is_empty():
		return

	var raw_npc: String = str(q.get("npc", "Khách hàng"))
	var display_name := raw_npc.split(" (")[0]
	# Không spawn bản sao Quản lý Hùng nếu nhiệm vụ do chính Quản lý giao (dùng Quản lý Hùng đứng trong góc!)
	if display_name == "Quản lý Hùng" or str(q.get("type", "")) == "inventory":
		GameManager.show_toast("Quản lý Hùng (góc trên trái) có nhiệm vụ kiểm kho mới cho bạn!", false)
		await get_tree().create_timer(0.4).timeout
		if not GameManager.is_ui_open:
			_dialogue.open_for_npc("Quản lý Hùng")
		return

	var palette := _pick_customer_style(display_name)

	var cust := Area2D.new()
	cust.set_script(NPCScript)
	cust.npc_name = display_name
	cust.role = "customer"
	cust.shirt_color = palette["shirt"]
	cust.hair_color = palette["hair"]
	cust.skin_color = palette["skin"]
	cust.is_bun = palette["bun"]
	cust.position = DOOR_POS
	cust.npc_interacted.connect(_on_npc_interacted)
	cust.finished_arriving.connect(_on_customer_arrived)
	cust.finished_leaving.connect(_on_customer_left)
	add_child(cust)
	_current_customer = cust
	cust.walk_to(CUSTOMER_WAIT_POS, false)
	GameManager.show_toast("%s đang bước vào cửa hàng..." % display_name, false)

func _on_customer_arrived(node: Node) -> void:
	if node == _current_customer and not GameManager.is_ui_open:
		_dialogue.open_for_npc(_current_customer.npc_name)

func _pick_customer_style(name_str: String) -> Dictionary:
	var styles := [
		{"shirt": Color("#3F7CAC"), "hair": Color("#3B2219"), "skin": Color("#F2C4A0"), "bun": true},
		{"shirt": Color("#4C956C"), "hair": Color("#2A2624"), "skin": Color("#E5AF87"), "bun": false},
		{"shirt": Color("#D97A6C"), "hair": Color("#6B3E26"), "skin": Color("#F6D0B4"), "bun": true},
		{"shirt": Color("#7B68A6"), "hair": Color("#4E342E"), "skin": Color("#EBC09D"), "bun": false}
	]
	var idx := absi(name_str.hash()) % styles.size()
	return styles[idx]

func _on_quest_completed(_res: Dictionary) -> void:
	if _current_customer != null and is_instance_valid(_current_customer):
		_current_customer.walk_to(DOOR_POS, true)

func _on_customer_left(node: Node) -> void:
	if node == _current_customer:
		_current_customer = null
	node.queue_free()
	await get_tree().create_timer(0.8).timeout
	_spawn_customer_for_next_quest()

func _add_station(ztype: String, label: String, color: Color, pos: Vector2) -> void:
	var st := Area2D.new()
	st.set_script(ZoneStationScript)
	st.zone_type = ztype
	st.title_label = label
	st.accent_color = color
	st.position = pos
	st.station_interacted.connect(_on_station_interacted)
	add_child(st)

func _on_npc_interacted(npc_name: String, role: String) -> void:
	if role == "manager":
		_manager_board_ui.open_board()
	else:
		_dialogue.open_for_npc(npc_name)

func _on_station_interacted(zone_type: String) -> void:
	match zone_type:
		"checkout": _checkout_ui.open_checkout()
		"discount": _discount_ui.open_discount()
		"weighing": _weighing_ui.open_weighing()
		"inventory": _inventory_ui.open_inventory()
