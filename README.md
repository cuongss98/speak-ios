# SpeakFlow iOS

Ứng dụng **SpeakFlow** bản iOS viết bằng **Swift / SwiftUI** (iOS 16.0+), sinh project Xcode tự động qua **XcodeGen**, build & test trên **GitHub Actions (`macos-latest`)**, và phát hành miễn phí qua **SideStore Source** (không cần tài khoản Apple Developer \$99/năm).

---

## Link Nguồn SideStore (Source URL)

Dán link dưới đây vào mục **Sources** trong ứng dụng **SideStore** trên iPhone:

```text
https://raw.githubusercontent.com/cuongss98/speak-ios/main/apps.json
```

---

## Cấu trúc dự án

```text
speak-ios/
├── .github/workflows/ios-build.yml    # GitHub Actions: Test + Build IPA + Release + Update apps.json
├── scripts/update_sidestore_source.py # Script tự động cập nhật size, sha256, version vào apps.json
├── apps.json                          # SideStore / AltStore Custom Source Manifest
├── project.yml                        # Cấu hình XcodeGen sinh SpeakFlow.xcodeproj
├── SpeakFlow/
│   ├── App/SpeakFlowApp.swift         # Entry point SwiftUI (@main)
│   ├── Models/SpeakingLesson.swift    # Trình độ TOEIC 350–990 & mẫu câu luyện nói
│   ├── Services/
│   │   ├── PronunciationScorer.swift  # Chấm điểm độ chính xác, WPM và phản hồi tiếng Việt
│   │   └── SpeechService.swift        # TTS (AVSpeechSynthesizer) & STT (SFSpeechRecognizer)
│   ├── Views/                         # 4 tab: Trang chủ, Luyện nói, Khóa học, Cài đặt
│   └── Resources/Assets.xcassets/     # AppIcon 1024x1024 & AccentColor (#F25C3B)
└── SpeakFlowTests/
    └── PronunciationScorerTests.swift # Unit test bộ chấm điểm phát âm
```

---

## Hướng dẫn cài đặt SideStore trên iPhone (từ Windows, 0đ)

> **Cần làm 1 lần đầu trên Windows**, sau đó iPhone tự cài/cập nhật/gia hạn SpeakFlow qua Wi-Fi mà **không cần cắm lại máy tính**.

### Bước 1: Chuẩn bị trên Windows & iPhone
1. Trên **Windows**, cài **iTunes bản Desktop** tải trực tiếp từ trang chủ Apple *(không dùng bản Microsoft Store)*.
2. Trên **iPhone** (iOS 16+): mở **Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển (Developer Mode)** → bật lên và khởi động lại máy theo hướng dẫn.
3. Trên **iPhone**, lên App Store tải sẵn **LocalDevVPN** (hoặc **StosVPN**).

### Bước 2: Cài SideStore & Pairing File từ Windows
1. Tải công cụ cài SideStore mới nhất cho Windows (**iloader** hoặc **AltServer** theo hướng dẫn tại `https://sidestore.io`).
2. Cắm iPhone vào máy tính bằng cáp USB, mở khóa màn hình và bấm **Tin cậy (Trust)**.
3. Mở **iloader** (hoặc AltServer), đăng nhập Apple ID thường miễn phí của anh, chọn cài **SideStore** lên iPhone (công cụ sẽ tự tạo luôn Pairing File cho máy).
4. Trên **iPhone**: vào **Cài đặt → Cài đặt chung → Quản lý VPN & Thiết bị**, chạm vào Apple ID của anh dưới mục *Ứng dụng nhà phát triển* và chọn **Tin cậy**.

### Bước 3: Bật VPN nội bộ & Hoàn tất SideStore
1. Mở **LocalDevVPN** (hoặc **StosVPN**), bật kết nối VPN (chỉ là VPN loopback nội bộ trên máy).
2. Mở **SideStore**, đăng nhập **đúng Apple ID** đã dùng ở Bước 2 (nếu được hỏi Pairing File, chọn file pairing vừa tạo trong app Tệp).
3. Vào tab **My Apps** bấm thử nút **7 Days** bên cạnh SideStore để xác nhận SideStore có thể tự gia hạn không cần PC.

### Bước 4: Thêm Source SpeakFlow & Cài app
1. Mở **SideStore** (đang bật LocalDevVPN/StosVPN) → chuyển sang tab **Sources** → bấm dấu **`+`** ở góc trên.
2. Dán link:
   `https://raw.githubusercontent.com/cuongss98/speak-ios/main/apps.json`
3. Bấm **Add Source** → mở **SpeakFlow** và bấm **Install**.
4. Khi có bản mới trên GitHub, chỉ cần mở SideStore → tab **My Apps** sẽ hiện nút **Update** để cập nhật trực tiếp trên iPhone.

---

## Quy trình phát hành bản mới (Tự động qua GitHub Actions)

1. Tăng `MARKETING_VERSION` (ví dụ `1.0.1`) và `CURRENT_PROJECT_VERSION` (ví dụ `2`) trong `project.yml`.
2. Commit và đẩy code lên `main`.
3. Tạo và push tag mới:
   ```bash
   git tag -a v1.0.1 -m "Release SpeakFlow iOS v1.0.1"
   git push origin v1.0.1
   ```
4. GitHub Actions tự động:
   - Chạy unit tests trên iPhone Simulator (`SpeakFlowTests`)
   - Build Release `SpeakFlow.ipa`
   - Tạo GitHub Release cho tag `v1.0.1` và đính kèm `SpeakFlow.ipa`
   - Tính `size` + `sha256` thật, tự động cập nhật `apps.json` trên nhánh `main` (với `[skip ci]`) để SideStore nhận ngay bản cập nhật.
