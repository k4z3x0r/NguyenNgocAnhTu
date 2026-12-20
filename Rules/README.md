# 🛡️ Rule-Sets Directory (`v3.2.7-apex`)

Bộ quy tắc định tuyến, bảo mật & chặn quảng cáo chuẩn hóa cho **8 nền tảng proxy iOS** (**Shadowrocket Main & Dedicated, Surge, Loon, LanceX, Stash, Egern & Quantumult X**) — được kiểm định tự động 100% qua CI (`validate.py` & sinkhole-safety checks, kiểm tra tên miền được bảo vệ và cảnh báo giao nhau giữa các nhóm tùy chọn).

> 🌐 **English Summary:** Curated, CI-verified iOS networking, ad-blocking, anti-tracking, and smart routing rule-sets (`1,175` active rules across `9` lists) compatible with Shadowrocket, Surge, Loon, Quantumult X, Egern, Stash, and LanceX.

## 📋 Danh Sách Rule-Sets (9 Files • 1,175 Active Rules)

| File | Policy khuyến nghị | Số rule | Mô tả chi tiết | Raw URL |
| :--- | :---: | :---: | :--- | :---: |
| `Ads.list` | `REJECT` | `374` | Chặn quảng cáo rác, pop-up & mạng quảng cáo Việt Nam/Quốc tế (đồng bộ chuẩn sạch từ `bigdargon/hostsVN`, không làm hỏng Facebook/Messenger). | [Raw](https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Ads.list) |
| `Tracking.list` | `REJECT` | `93` | Chặn theo dõi/telemetry (`sentry.io`, analytics ngầm) mà **không** chặn nhầm Firebase (`firebaseinstallations`/`firebaseio`), Deep Link (`app.link`/`branch.io`) hay Push Notification. | [Raw](https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Tracking.list) |
| `Gambling.list` | `REJECT` | `203` | Lá chắn chặn trang cá độ, cờ bạc & lừa đảo trực tuyến. | [Raw](https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Gambling.list) |
| `Banking_VN.list` | `DIRECT` | `80` | `DIRECT` 100% cho toàn bộ ngân hàng, ví điện tử & cổng thanh toán Việt Nam (tránh lỗi xác thực IP khi bật VPN/Proxy). | [Raw](https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Banking_VN.list) |
| `Direct.list` | `DIRECT` | `71` | `DIRECT` cho dịch vụ nội địa VN (VTV Go, VieON, TV360...), Apple CDN, GitHub/GitLab & luồng đăng nhập thiết yếu. | [Raw](https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Direct.list) |
| `Gaming_Direct.list` | `DIRECT` | `56` | `DIRECT` giảm ping cho Liên Quân, PUBG, Free Fire, Genshin, Valorant, Steam, PSN, Xbox, Riot, EA & Discord Voice. | [Raw](https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Gaming_Direct.list) |
| `AI_Proxy.list` | `PROXY` | `185` | Định tuyến Proxy cho dịch vụ AI (OpenAI/ChatGPT, Claude/MCP, Gemini, Antigravity, Grok, Cursor, Windsurf, Midjourney...). | [Raw](https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/AI_Proxy.list) |
| `Streaming_Proxy.list` | `PROXY` | `39` | Định tuyến Proxy cho nền tảng streaming quốc tế (Netflix, Disney+, HBO Max, Hulu, Peacock, Paramount+, BBC iPlayer, DAZN, ABEMA, TVING, Wavve). | [Raw](https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Streaming_Proxy.list) |
| `Proxy.list` | `PROXY` | `74` | Danh sách dịch vụ quốc tế tùy chọn (Telegram, Discord, Reddit, Developer Tools...) cho người dùng có node Proxy riêng. | [Raw](https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Proxy.list) |

## ⚡ Cách Nhúng Nhanh (Shadowrocket / Surge / Loon)

```ini
[Rule]
RULE-SET,https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Ads.list,REJECT
RULE-SET,https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Tracking.list,REJECT
RULE-SET,https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Gambling.list,REJECT
RULE-SET,https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Banking_VN.list,DIRECT
RULE-SET,https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/Gaming_Direct.list,DIRECT
RULE-SET,https://raw.githubusercontent.com/K4Z3X0R/NguyenNgocAnhTu/master/Rules/AI_Proxy.list,PROXY
```

---
Cập nhật: `2026-12-13` (`v3.2.7-apex`) bởi Nguyễn Ngọc Anh Tú ([@K4Z3X0R](https://github.com/K4Z3X0R)).

## Kiểm tra thứ tự và lỗi gửi ảnh

Với công cụ dùng quy tắc khớp đầu tiên, đặt `Banking_VN` và `Direct` trước `Streaming_Proxy` để giữ kết nối đăng nhập trực tiếp. Khi muốn ưu tiên trò chơi kết nối trực tiếp, đặt `Gaming_Direct` trước `Proxy`. Hai nhóm tùy chọn có một số miền chung.

Chạy `python .github/scripts/audit_routes.py` để kiểm tra các tên miền cụ thể, gồm nhóm gửi ảnh, với danh sách chặn thủ công và tự động. Kết quả không mô phỏng mọi tên miền con, IP, mô-đun viết lại hay cấu hình riêng.

Khi Locket báo gửi lỗi, dùng một ảnh thử không chứa thông tin cá nhân. So sánh cùng ảnh trên cùng mạng với cấu hình gốc và cấu hình đang dùng. Ghi phiên bản ứng dụng, tên miền, nhóm quy tắc đã khớp và mã lỗi nếu có. Không gửi URL có chữ ký, ảnh riêng hoặc khóa. Khôi phục bản cấu hình đã lưu sau khi thử.
