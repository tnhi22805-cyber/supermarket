extends Node
## GameManager (Autoload): Quản lý trạng thái, cấp độ, XP, tiền thưởng, nhiệm vụ và Lưu/Tải JSON (TC08-TC10)

signal state_changed
signal quest_changed
signal toast_requested(message: String, is_error: bool)
signal quest_completed(result: Dictionary)
signal day_completed(summary: Dictionary)
signal ui_open_changed(is_open: bool)

const SAVE_PATH := "user://savegame.json"
const STARTING_MONEY := 200000
# Không giới hạn số ngày: Ngày 1-2 cố định trong JSON, từ Ngày 3 trở đi tự sinh đề mới mỗi ngày!

var difficulty: String = "primary"
var current_day: int = 1
var level: int = 1
var xp: int = 0
var money: int = STARTING_MONEY
var completed_quests: Array[String] = []
var unlocked_zones: Array[String] = ["reception", "shopping", "checkout", "weighing", "inventory"]
var active_quest_id: String = ""
var current_mistakes: int = 0
var current_hints_used: int = 0
var current_packing_done: bool = false
var is_ui_open: bool = false

# Chỉ số Siêu thị sống & Doanh thu từng ngày
var customers_served: int = 0
var total_revenue: int = 0
var restock_count: int = 0
var day_sales_revenue: int = 0
var day_restock_cost: int = 0
var day_bonus_earned: int = 0
var manager_tasks_claimed: Array[String] = []

func set_ui_open(open: bool) -> void:
	is_ui_open = open
	if not open and get_viewport() != null:
		get_viewport().gui_release_focus()
	ui_open_changed.emit(open)

func start_new_game(_selected_difficulty: String = "primary") -> void:
	difficulty = "primary"
	current_day = 1
	level = 1
	xp = 0
	money = STARTING_MONEY
	completed_quests.clear()
	active_quest_id = ""
	current_mistakes = 0
	current_hints_used = 0
	current_packing_done = false
	customers_served = 0
	total_revenue = 0
	restock_count = 0
	day_sales_revenue = 0
	day_restock_cost = 0
	day_bonus_earned = 0
	manager_tasks_claimed.clear()
	DataManager.load_products()
	CartManager.clear_cart()
	save_game()
	state_changed.emit()
	quest_changed.emit()

func get_next_available_quest() -> Dictionary:
	var list := DataManager.get_quests_for_day(current_day)
	for q in list:
		if not completed_quests.has(q["id"]):
			return q
	return {}

func get_day_summary() -> Dictionary:
	return {
		"day": current_day,
		"is_final_day": false,
		"sales": day_sales_revenue,
		"restock_cost": day_restock_cost,
		"bonus": day_bonus_earned,
		"net": day_sales_revenue + day_bonus_earned - day_restock_cost,
		"balance": money
	}

func advance_to_next_day() -> void:
	current_day += 1
	day_sales_revenue = 0
	day_restock_cost = 0
	day_bonus_earned = 0
	active_quest_id = ""
	current_packing_done = false
	CartManager.clear_cart()
	save_game()
	state_changed.emit()
	quest_changed.emit()

func get_active_quest() -> Dictionary:
	if active_quest_id == "":
		return {}
	return DataManager.get_quest_by_id(active_quest_id)

func accept_quest(quest_id: String) -> void:
	active_quest_id = quest_id
	current_mistakes = 0
	current_hints_used = 0
	current_packing_done = false
	CartManager.clear_cart()
	quest_changed.emit()
	var q := get_active_quest()
	if not q.is_empty():
		show_toast("Đã nhận nhiệm vụ: " + q["title"], false)

func mark_packing_done() -> void:
	current_packing_done = true
	SoundManager.play_success()
	quest_changed.emit()
	show_toast("Đóng gói xong! Hãy mang ra Quầy Thanh Toán [E] để tính tiền cho khách!", false)

func record_mistake() -> void:
	current_mistakes += 1

func record_hint() -> void:
	current_hints_used += 1

func complete_active_quest() -> Dictionary:
	var q := get_active_quest()
	if q.is_empty():
		return {}

	var stars := 3
	if current_mistakes >= 2 or current_hints_used >= 2:
		stars = 1
	elif current_mistakes == 1 or current_hints_used == 1:
		stars = 2

	var qid: String = q["id"]
	if not completed_quests.has(qid):
		completed_quests.append(qid)

	var r_xp: int = int(q.get("reward_xp", 50))
	var r_money: int = int(q.get("reward_money", 20000))
	xp += r_xp
	money += r_money
	day_bonus_earned += r_money
	customers_served += 1
	total_revenue += r_money
	level = 1 + int(xp / 120)

	var is_day_finished := get_next_available_quest().is_empty()
	var result := {
		"title": q["title"],
		"stars": stars,
		"reward_xp": r_xp,
		"reward_money": r_money,
		"mistakes": current_mistakes,
		"hints": current_hints_used,
		"day_done": is_day_finished,
		"all_done": false
	}

	active_quest_id = ""
	current_mistakes = 0
	current_hints_used = 0
	current_packing_done = false
	CartManager.clear_cart()
	save_game()
	state_changed.emit()
	quest_changed.emit()
	SoundManager.play_success()
	quest_completed.emit(result)
	return result

func show_toast(msg: String, is_error: bool = false) -> void:
	toast_requested.emit(msg, is_error)
	if is_error:
		SoundManager.play_error()
	else:
		SoundManager.play_pickup()

func record_sale(sold_items: Dictionary, revenue: int) -> void:
	var low_names: Array[String] = []
	for pid in sold_items.keys():
		var left := DataManager.adjust_stock(pid, -int(sold_items[pid]))
		if left <= 5:
			var p := DataManager.get_product(pid)
			low_names.append("%s (còn %d)" % [p.get("name", pid), left])
	day_sales_revenue += revenue
	total_revenue += revenue
	if not low_names.is_empty():
		show_toast("BÁO ĐỘNG KHO (<=5): " + ", ".join(low_names) + " — Hãy nhập thêm ở Bàn Kiểm Kho!", true)
	state_changed.emit()

func restock_product(product_id: String, qty: int) -> Dictionary:
	var p := DataManager.get_product(product_id)
	if p.is_empty():
		return {"ok": false, "message": "Sản phẩm không tồn tại!"}
	var unit_cost := int(p.get("cost", 5000))
	var total_cost := unit_cost * qty
	if money < total_cost:
		return {
			"ok": false,
			"message": "Không đủ tiền trong quỹ để nhập (%s)! Hãy phục vụ thêm khách nhé." % DataManager.format_vnd(total_cost)
		}
	money -= total_cost
	day_restock_cost += total_cost
	DataManager.adjust_stock(product_id, qty)
	restock_count += 1
	save_game()
	state_changed.emit()
	return {
		"ok": true,
		"message": "Đã nhập +%d %s %s (-%s)" % [qty, p["unit"], p["name"], DataManager.format_vnd(total_cost)]
	}

func get_manager_daily_tasks() -> Array:
	return [
		{
			"id": "m_task_serve",
			"title": "Phục vụ 2 khách hàng",
			"progress": customers_served,
			"target": 2,
			"reward_money": 30000,
			"reward_xp": 50,
			"claimed": manager_tasks_claimed.has("m_task_serve")
		},
		{
			"id": "m_task_restock",
			"title": "Nhập thêm hàng ở Bàn Kiểm Kho (1 lần)",
			"progress": restock_count,
			"target": 1,
			"reward_money": 25000,
			"reward_xp": 40,
			"claimed": manager_tasks_claimed.has("m_task_restock")
		},
		{
			"id": "m_task_rev",
			"title": "Đạt tổng doanh thu 100.000đ",
			"progress": total_revenue,
			"target": 100000,
			"reward_money": 50000,
			"reward_xp": 80,
			"claimed": manager_tasks_claimed.has("m_task_rev")
		}
	]

func claim_manager_task(task_id: String) -> bool:
	for t in get_manager_daily_tasks():
		if t["id"] == task_id and not t["claimed"] and int(t["progress"]) >= int(t["target"]):
			manager_tasks_claimed.append(task_id)
			money += int(t["reward_money"])
			xp += int(t["reward_xp"])
			level = 1 + int(xp / 120)
			save_game()
			state_changed.emit()
			SoundManager.play_success()
			show_toast("Nhận thưởng thành công: +%s & +%d XP!" % [DataManager.format_vnd(int(t["reward_money"])), int(t["reward_xp"])], false)
			return true
	return false

# TC09: Lưu trò chơi dưới dạng JSON vào user://
func save_game() -> bool:
	var data := {
		"difficulty": difficulty,
		"current_day": current_day,
		"level": level,
		"xp": xp,
		"money": money,
		"completed_quests": completed_quests,
		"unlocked_zones": unlocked_zones,
		"active_quest_id": active_quest_id,
		"customers_served": customers_served,
		"total_revenue": total_revenue,
		"restock_count": restock_count,
		"day_sales_revenue": day_sales_revenue,
		"day_restock_cost": day_restock_cost,
		"day_bonus_earned": day_bonus_earned,
		"manager_tasks_claimed": manager_tasks_claimed
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Không thể ghi file lưu game: " + SAVE_PATH)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

# TC10: Tải trò chơi từ JSON
func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	difficulty = "primary"
	current_day = int(parsed.get("current_day", 1))
	level = int(parsed.get("level", 1))
	xp = int(parsed.get("xp", 0))
	money = int(parsed.get("money", STARTING_MONEY))
	completed_quests.clear()
	for qid in parsed.get("completed_quests", []):
		completed_quests.append(str(qid))
	active_quest_id = str(parsed.get("active_quest_id", ""))
	customers_served = int(parsed.get("customers_served", 0))
	total_revenue = int(parsed.get("total_revenue", 0))
	restock_count = int(parsed.get("restock_count", 0))
	day_sales_revenue = int(parsed.get("day_sales_revenue", 0))
	day_restock_cost = int(parsed.get("day_restock_cost", 0))
	day_bonus_earned = int(parsed.get("day_bonus_earned", 0))
	manager_tasks_claimed.clear()
	for tid in parsed.get("manager_tasks_claimed", []):
		manager_tasks_claimed.append(str(tid))
	state_changed.emit()
	quest_changed.emit()
	return true

func get_rank_title() -> String:
	match level:
		1: return "Nhân viên mới"
		2: return "Thu ngân tập sự"
		3: return "Chuyên gia mua sắm"
		4: return "Bậc thầy giảm giá"
		_: return "Quản lý siêu thị"

func get_difficulty_label() -> String:
	return "Tiểu học" if difficulty == "primary" else "THCS"
