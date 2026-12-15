# SpeakFlow iOS

Ứng dụng **SpeakFlow** bản iOS viết bằng **Swift / SwiftUI** (hỗ trợ iOS 16.0+), sinh project Xcode tự động qua **XcodeGen** và build/test hoàn toàn tự động trên **GitHub Actions (`macos-latest`)**.

## Cấu trúc dự án

```text
speak-ios/
├── .github/workflows/ios-build.yml   # Workflow GitHub Actions test & đóng gói IPA
├── project.yml                       # Cấu hình XcodeGen sinh SpeakFlow.xcodeproj
├── SpeakFlow/
│   ├── App/SpeakFlowApp.swift        # Entry point SwiftUI (@main)
│   ├── Models/SpeakingLesson.swift   # Model trình độ TOEIC 350–990 & mẫu câu luyện nói
│   ├── Services/
│   │   ├── PronunciationScorer.swift # Chấm điểm độ chính xác, WPM và phản hồi tiếng Việt
│   │   └── SpeechService.swift       # TTS (AVSpeechSynthesizer) & STT (SFSpeechRecognizer)
│   ├── Views/
│   │   ├── ContentView.swift         # TabView 4 màn hình chính
│   │   ├── HomeView.swift            # Tổng quan & chọn trình độ TOEIC
│   │   ├── PracticeView.swift        # Luyện nghe mẫu, nói & chấm điểm phát âm
│   │   ├── CoursesView.swift         # Danh mục SpeakFlow Academy & 8 giáo trình offline
│   │   └── SettingsView.swift        # Tốc độ đọc TTS, trạng thái nhận diện offline & phiên bản
│   └── Resources/Assets.xcassets/    # AppIcon 1024x1024 & AccentColor (#F25C3B)
└── SpeakFlowTests/
    └── PronunciationScorerTests.swift # Unit test bộ chấm điểm phát âm
```

## Quy trình build & test trên GitHub Actions

Mỗi khi push lên nhánh `main`/`master`, tạo Pull Request, đẩy tag `v*` hoặc chạy thủ công (`workflow_dispatch`), workflow `.github/workflows/ios-build.yml` sẽ chạy trên runner `macos-latest`:

1. Cài đặt **XcodeGen** (`brew install xcodegen`) và sinh `SpeakFlow.xcodeproj` từ `project.yml`.
2. Tự động tìm iPhone Simulator mới nhất có sẵn và chạy unit test (`SpeakFlowTests`).
3. Biên dịch bản `Release` (`iphoneos`) không ký (`CODE_SIGNING_ALLOWED=NO`).
4. Đóng gói thành `build/SpeakFlow-unsigned.ipa` và upload lên **Actions Artifacts** (lưu 30 ngày).
5. Nếu push tag dạng `v*` (ví dụ `v1.0.0`), tự động đính kèm `SpeakFlow-unsigned.ipa` vào **GitHub Release**.

## Cách tải và cài lên iPhone

### 1. Chưa có tài khoản Apple Developer trả phí (Sideload)
1. Vào tab **Actions** trên repository GitHub -> chọn lần chạy mới nhất -> tải artifact `SpeakFlow-unsigned-ipa`.
2. Giải nén lấy file `SpeakFlow-unsigned.ipa`.
3. Trên Windows hoặc macOS, mở **Sideloadly** hoặc **AltServer** để ký bằng Apple ID cá nhân và cài trực tiếp qua cáp vào iPhone *(chứng chỉ miễn phí cần gia hạn mỗi 7 ngày)*.

### 2. Khi có tài khoản Apple Developer ($99/năm)
- Thêm chứng chỉ `.p12`, Provisioning Profile (`.mobileprovision`) và `DEVELOPMENT_TEAM` vào GitHub Secrets, sau đó cập nhật bước `xcodebuild` trong `.github/workflows/ios-build.yml` để export `.ipa` đã ký hoặc đẩy lên TestFlight.

## Phát triển trên máy Mac (tùy chọn)

```bash
brew install xcodegen
xcodegen generate
open SpeakFlow.xcodeproj
```
