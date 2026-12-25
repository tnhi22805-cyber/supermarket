# Supermarket Adventure – Siêu Thị Phiêu Lưu (Godot 4)

Trò chơi giáo dục 2D góc nhìn từ trên xuống (Top-down) dành cho học sinh **Tiểu học** và **THCS**, xây dựng bằng **Godot 4** & **GDScript**.

## Cấu trúc thư mục
- `project.godot` — Cấu hình dự án, Autoload, phím điều khiển (`WASD` / mũi tên, `E` tương tác).
- `Data/`
  - `products.json` — Danh sách 8 sản phẩm mẫu (Sữa tươi, Bánh mì, Nước suối, Táo đỏ, Nước cam, Vở học sinh, Balo, Gạo thơm).
  - `quests.json` — 5 cấp độ nhiệm vụ cho **Tiểu học** (`primary`) và 5 cấp độ cho **THCS** (`middle`).
- `Scripts/` — `DataManager.gd`, `SoundManager.gd`, `CartManager.gd`, `GameManager.gd`, `Player.gd`, `Interactable.gd`, `NPC.gd`, `Shelf.gd`, `ZoneStation.gd`, `SupermarketMap.gd`, `Supermarket.gd`, `MainMenu.gd`.
- `UI/` — `UIThemeHelper.gd`, `HUD.gd`, `DialogueBox.gd`, `CartPopup.gd`, `CheckoutUI.gd`, `DiscountUI.gd`, `WeighingUI.gd`, `InventoryUI.gd`, `QuestResultUI.gd`.
- `Scenes/` — `MainMenu.tscn`, `Supermarket.tscn`.

## Đáp ứng kiểm thử (TC01 – TC10)
- **TC01**: Lấy đúng sản phẩm → thêm vào giỏ hàng + âm thanh & thông báo.
- **TC02**: Lấy sai sản phẩm → cảnh báo rõ ràng.
- **TC03**: Lấy vượt số lượng yêu cầu → chặn không cho vượt.
- **TC04**: Khách đưa thiếu tiền → thông báo chưa đủ điều kiện.
- **TC05**: Thanh toán đủ tiền & đúng tổng → hoàn tất giao dịch.
- **TC06**: Tính tiền thừa bằng các nút mệnh giá VND (1.000đ → 100.000đ).
- **TC07**: Trả lời sai → hiện gợi ý; sai 2 lần → hiện lời giải từng bước.
- **TC08**: Hoàn thành nhiệm vụ → chấm 1–3 sao, cộng XP & tiền thưởng, nâng cấp độ.
- **TC09 / TC10**: Lưu & tải tiến trình JSON tại `user://savegame.json`.
