extends Node
## Quản lý giỏ hàng của người chơi và kiểm tra TC01, TC02, TC03

signal cart_updated

var items: Dictionary = {} # product_id -> qty

func clear_cart() -> void:
	items.clear()
	cart_updated.emit()

func add_item_with_quest_check(product_id: String, amount: int = 1) -> Dictionary:
	var product := DataManager.get_product(product_id)
	if product.is_empty():
		return {"ok": false, "message": "Sản phẩm không tồn tại!"}

	var quest := GameManager.get_active_quest()
	# Nếu chưa nhận nhiệm vụ mua sắm thì vẫn cho lấy thử nhẹ nhàng hoặc nhắc nhận nhiệm vụ
	if quest.is_empty():
		return {"ok": false, "message": "Hãy gặp Quản lý hoặc NPC để nhận nhiệm vụ trước nhé!"}

	var q_type: String = str(quest.get("type", ""))
	if q_type != "shopping_checkout" and q_type != "weighing":
		return {"ok": false, "message": "Nhiệm vụ hiện tại không cần lấy hàng ở kệ. Hãy đi tới đúng khu vực nhé!"}

	var req_items: Dictionary = quest.get("items", {})
	# TC02: Lấy sai sản phẩm
	if not req_items.has(product_id):
		return {
			"ok": false,
			"message": "Nhầm rồi! Khách hàng không yêu cầu %s. Hãy xem lại danh sách nhiệm vụ." % product["name"]
		}

	var current_qty: int = int(items.get(product_id, 0))
	var max_qty: int = int(req_items[product_id])
	# TC03: Lấy quá số lượng yêu cầu
	if current_qty + amount > max_qty:
		return {
			"ok": false,
			"message": "Đã đủ số lượng %s (%d/%d %s)! Không thể lấy thêm." % [product["name"], current_qty, max_qty, product["unit"]]
		}

	# TC01: Lấy đúng sản phẩm
	items[product_id] = current_qty + amount
	cart_updated.emit()
	return {
		"ok": true,
		"message": "Đã thêm 1 %s (%s) vào giỏ! (%d/%d)" % [product["unit"], product["name"], items[product_id], max_qty]
	}

func remove_item(product_id: String, amount: int = 1) -> void:
	if not items.has(product_id):
		return
	var new_qty := int(items[product_id]) - amount
	if new_qty <= 0:
		items.erase(product_id)
	else:
		items[product_id] = new_qty
	cart_updated.emit()

func get_total_price() -> int:
	var total := 0
	for pid in items.keys():
		var p := DataManager.get_product(pid)
		if not p.is_empty():
			total += int(p["price"]) * int(items[pid])
	return total

func get_total_count() -> int:
	var count := 0
	for pid in items.keys():
		count += int(items[pid])
	return count

func is_quest_cart_complete(quest: Dictionary) -> bool:
	var req_items: Dictionary = quest.get("items", {})
	if req_items.is_empty():
		return false
	for pid in req_items.keys():
		if int(items.get(pid, 0)) != int(req_items[pid]):
			return false
	return true

func get_missing_summary(quest: Dictionary) -> String:
	var req_items: Dictionary = quest.get("items", {})
	var parts: Array[String] = []
	for pid in req_items.keys():
		var p := DataManager.get_product(pid)
		var pname: String = p.get("name", pid)
		var cur: int = int(items.get(pid, 0))
		var need: int = int(req_items[pid])
		if cur < need:
			parts.append("%s (%d/%d)" % [pname, cur, need])
	return ", ".join(parts)
