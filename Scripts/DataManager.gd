extends Node
## Quản lý dữ liệu sản phẩm và nhiệm vụ từ các tệp JSON trong res://Data/

var products: Dictionary = {} # product_id -> Dictionary
var quests_data: Dictionary = {} # "primary" / "middle" -> Array

func _ready() -> void:
	load_products()
	load_quests()

func load_products() -> void:
	var file := FileAccess.open("res://Data/products.json", FileAccess.READ)
	if file == null:
		push_error("Không thể mở Data/products.json")
		return
	var json_text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(json_text)
	if typeof(parsed) == TYPE_ARRAY:
		products.clear()
		for item in parsed:
			products[item["id"]] = item
	else:
		push_error("Lỗi định dạng JSON trong Data/products.json")

func load_quests() -> void:
	var file := FileAccess.open("res://Data/quests.json", FileAccess.READ)
	if file == null:
		push_error("Không thể mở Data/quests.json")
		return
	var json_text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(json_text)
	if typeof(parsed) == TYPE_DICTIONARY:
		quests_data = parsed
	else:
		push_error("Lỗi định dạng JSON trong Data/quests.json")

func get_product(product_id: String) -> Dictionary:
	return products.get(product_id, {})

func get_all_products() -> Array:
	return products.values()

func adjust_stock(product_id: String, delta: int) -> int:
	if not products.has(product_id):
		return 0
	var cur := int(products[product_id].get("stock", 0))
	var updated := maxi(0, cur + delta)
	products[product_id]["stock"] = updated
	return updated

func get_stock(product_id: String) -> int:
	if not products.has(product_id):
		return 0
	return int(products[product_id].get("stock", 0))

func get_low_stock_count(threshold: int = 10) -> int:
	var c := 0
	for p in products.values():
		if int(p.get("stock", 0)) <= threshold:
			c += 1
	return c

var _generated_days: Dictionary = {} # day_num -> Array of generated quests

func get_quests_for_day(day_num: int) -> Array:
	var key := "day_%d" % day_num
	if quests_data.has(key):
		return quests_data[key]
	if _generated_days.has(day_num):
		return _generated_days[day_num]
	var gen := _generate_quests_for_day(day_num)
	_generated_days[day_num] = gen
	return gen

func _generate_quests_for_day(day_num: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = day_num * 9187 + 1337
	var customer_names := ["Cô Lan", "Chú Minh", "Bạn Mai", "Bác Tư", "Cô Hoa", "Anh Khoa", "Bạn Nam", "Chị Linh", "Chú Hùng", "Cô Thảo"]
	var prod_ids := ["milk", "bread", "water", "apple", "juice", "carrot", "cheese", "rice", "egg", "fish"]
	var quests: Array = []

	# Cấp 1: Đơn đơn giản 2-3 món
	var items1 := _pick_random_items(rng, prod_ids, 2 + (day_num % 2), 1, 2)
	var sum1 := _calc_items_total(items1)
	var paid1 := int(ceil(float(sum1 + 5000) / 10000.0)) * 10000
	quests.append({
		"id": "d%d_q1" % day_num,
		"day": day_num,
		"level": (day_num - 1) * 5 + 1,
		"zone": "checkout",
		"type": "shopping_checkout",
		"title": "Ngày %d • Cấp %d: Đơn hàng buổi sáng" % [day_num, (day_num - 1) * 5 + 1],
		"npc": customer_names[rng.randi() % customer_names.size()] + " (Khách hàng)",
		"description": "Khách cần mua các thực phẩm dưới đây. Lấy xong hãy đến Quầy Thanh Toán nhé!",
		"items": items1,
		"discount_percent": 0,
		"customer_paid": paid1,
		"reward_xp": 65 + day_num * 5,
		"reward_money": 25000 + day_num * 5000,
		"hint": "Cộng giá từng món × số lượng = %s. Tiền thừa = %s - tổng hóa đơn." % [format_vnd(sum1), format_vnd(paid1)]
	})

	# Cấp 2: Đơn nhiều hơn 3 món
	var items2 := _pick_random_items(rng, prod_ids, 3, 1, 2)
	var sum2 := _calc_items_total(items2)
	var paid2 := int(ceil(float(sum2 + 10000) / 20000.0)) * 20000
	quests.append({
		"id": "d%d_q2" % day_num,
		"day": day_num,
		"level": (day_num - 1) * 5 + 2,
		"zone": "checkout",
		"type": "shopping_checkout",
		"title": "Ngày %d • Cấp %d: Giỏ hàng gia đình" % [day_num, (day_num - 1) * 5 + 2],
		"npc": customer_names[rng.randi() % customer_names.size()] + " (Khách hàng)",
		"description": "Lấy đủ thực phẩm cho khách rồi mang ra Quầy Thanh Toán tính tiền.",
		"items": items2,
		"discount_percent": 0,
		"customer_paid": paid2,
		"reward_xp": 80 + day_num * 5,
		"reward_money": 35000 + day_num * 5000,
		"hint": "Tổng hóa đơn = %s. Tiền thừa = %s - %s." % [format_vnd(sum2), format_vnd(paid2), format_vnd(sum2)]
	})

	# Cấp 3: Đơn có Phiếu Giảm Giá 10% hoặc 20%
	var disc := 10 if (day_num % 2 == 1) else 20
	var items3 := {"milk": 1, "rice": 1, "bread": 1} if disc == 20 else {"cheese": 1, "water": 1}
	var raw3 := _calc_items_total(items3)
	var disc_amt := int((raw3 * disc) / 100.0)
	var final3 := raw3 - disc_amt
	var paid3 := int(ceil(float(final3 + 5000) / 10000.0)) * 10000
	quests.append({
		"id": "d%d_q3" % day_num,
		"day": day_num,
		"level": (day_num - 1) * 5 + 3,
		"zone": "checkout",
		"type": "shopping_checkout",
		"title": "Ngày %d • Cấp %d: Phiếu Giảm Giá %d%%" % [day_num, (day_num - 1) * 5 + 3, disc],
		"npc": customer_names[rng.randi() % customer_names.size()] + " (Khách hàng)",
		"description": "Khách cầm PHIẾU GIẢM GIÁ %d%%! Lấy đủ hàng rồi tự tính tổng sau giảm tại Quầy Thanh Toán." % disc,
		"items": items3,
		"discount_percent": disc,
		"customer_paid": paid3,
		"reward_xp": 95 + day_num * 5,
		"reward_money": 40000 + day_num * 5000,
		"hint": "Tạm tính = %s. Giảm %d%% = %s => Phải trả = %s." % [format_vnd(raw3), disc, format_vnd(disc_amt), format_vnd(final3)]
	})

	# Cấp 4: Đóng túi táo đỏ hoặc đóng thùng nước cam
	var is_apple := (day_num % 2 == 1)
	var p_id := "apple" if is_apple else "juice"
	var p_icon := "bag" if is_apple else "box"
	var c_label := "Túi" if is_apple else "Thùng"
	var n_cont := 3 if is_apple else 2
	var per_cont := 2 if is_apple else 3
	var total_it := n_cont * per_cont
	var w_g := 250 if is_apple else 0
	var pack_total_price := total_it * int(get_product(p_id).get("price", 12000))
	var paid4 := int(ceil(float(pack_total_price + 10000) / 50000.0)) * 50000
	quests.append({
		"id": "d%d_q4" % day_num,
		"day": day_num,
		"level": (day_num - 1) * 5 + 4,
		"zone": "weighing",
		"type": "weighing",
		"title": "Ngày %d • Cấp %d: Đóng %s %s" % [day_num, (day_num - 1) * 5 + 4, c_label.to_lower(), get_product(p_id).get("name", p_id)],
		"npc": customer_names[rng.randi() % customer_names.size()] + " (Khách hàng)",
		"description": "Lấy đủ %d %s trên kệ, xếp ĐỀU vào %d %s rồi mang ra Quầy Thanh Toán!" % [total_it, get_product(p_id).get("name", p_id), n_cont, c_label.to_lower()],
		"items": {p_id: total_it},
		"pack_icon": p_icon,
		"pack_item": p_id,
		"num_containers": n_cont,
		"items_per_container": per_cont,
		"unit_weight_g": w_g,
		"container_label": c_label,
		"customer_paid": paid4,
		"question": "Xếp ĐỀU %d %s vào %d %s để giao cho khách!" % [total_it, get_product(p_id).get("name", p_id), n_cont, c_label.to_lower()],
		"hint": "%d ÷ %d = %d mỗi %s. Khi tính tiền: %s." % [total_it, n_cont, per_cont, c_label.to_lower(), format_vnd(pack_total_price)],
		"solution": "Bước 1: %d ÷ %d = %d mỗi %s.\nBước 2: Thanh toán = %s." % [total_it, n_cont, per_cont, c_label.to_lower(), format_vnd(pack_total_price)],
		"reward_xp": 110 + day_num * 5,
		"reward_money": 50000 + day_num * 5000
	})

	# Cấp 5: Kiểm kho cuối ngày
	var inv_p := get_product(prod_ids[rng.randi() % prod_ids.size()])
	var start_n := rng.randi_range(25, 55)
	var sold_n := rng.randi_range(10, start_n - 5)
	var add_n := rng.randi_range(10, 30)
	var ans_n := start_n - sold_n + add_n
	quests.append({
		"id": "d%d_q5" % day_num,
		"day": day_num,
		"level": (day_num - 1) * 5 + 5,
		"zone": "inventory",
		"type": "inventory",
		"title": "Ngày %d • Cấp %d: Kiểm kho %s" % [day_num, (day_num - 1) * 5 + 5, inv_p.get("name", "hàng")],
		"npc": "Quản lý Hùng",
		"description": "Đến Bàn Kiểm Kho để kiểm tra số lượng %s cuối ngày %d!" % [inv_p.get("name", "hàng"), day_num],
		"question": "Trong kho có %d %s %s. Đã bán %d, nhập thêm %d. Hỏi hiện còn bao nhiêu?" % [start_n, inv_p.get("unit", "món"), inv_p.get("name", ""), sold_n, add_n],
		"answer": ans_n,
		"unit_label": str(inv_p.get("unit", "món")),
		"hint": "Lấy %d - %d + %d." % [start_n, sold_n, add_n],
		"solution": "Bước 1: %d - %d = %d.\nBước 2: %d + %d = %d." % [start_n, sold_n, start_n - sold_n, start_n - sold_n, add_n, ans_n],
		"reward_xp": 130 + day_num * 5,
		"reward_money": 65000 + day_num * 5000
	})
	return quests

func _pick_random_items(rng: RandomNumberGenerator, ids: Array, num_types: int, min_q: int, max_q: int) -> Dictionary:
	var pool := ids.duplicate()
	var res: Dictionary = {}
	for i in range(mini(num_types, pool.size())):
		var idx := rng.randi() % pool.size()
		var pid: String = pool[idx]
		pool.remove_at(idx)
		res[pid] = rng.randi_range(min_q, max_q)
	return res

func _calc_items_total(items: Dictionary) -> int:
	var s := 0
	for pid in items.keys():
		var p := get_product(pid)
		s += int(p.get("price", 0)) * int(items[pid])
	return s

func get_quests_for_difficulty(_difficulty: String) -> Array:
	# Đã thống nhất 1 lộ trình Tiểu học gồm 10 cấp (2 Ngày × 5 cấp)
	return get_quests_for_day(GameManager.current_day)

func get_quest_by_id(quest_id: String) -> Dictionary:
	for diff in quests_data.keys():
		for q in quests_data[diff]:
			if q["id"] == quest_id:
				return q
	for d in _generated_days.keys():
		for q in _generated_days[d]:
			if q["id"] == quest_id:
				return q
	return {}

func format_vnd(amount: int) -> String:
	var is_neg := amount < 0
	var s := str(abs(amount))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "." + out
		out = s[i] + out
		count += 1
	return ("-" if is_neg else "") + out + "đ"
