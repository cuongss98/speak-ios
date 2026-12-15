import AVFoundation
import SwiftUI

struct SettingsView: View {
    @ObservedObject var speechService: SpeechService

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Giọng đọc mẫu (Text-to-Speech)") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Tốc độ đọc")
                            Spacer()
                            Text(String(format: "%.2fx", speechService.speechRate / AVSpeechUtteranceDefaultSpeechRate))
                                .foregroundColor(.secondary)
                                .monospacedDigit()
                        }

                        Slider(
                            value: $speechService.speechRate,
                            in: AVSpeechUtteranceMinimumSpeechRate...AVSpeechUtteranceMaximumSpeechRate,
                            step: 0.03
                        )
                        .tint(Color("AccentColor"))

                        Button("Nghe thử giọng đọc") {
                            speechService.speak("Welcome to SpeakFlow. Let's practice English speaking every day.")
                        }
                        .tint(Color("AccentColor"))
                    }
                }

                Section("Nhận diện giọng nói") {
                    HStack {
                        Text("Nhận diện Offline trên máy")
                        Spacer()
                        Text(speechService.supportsOnDeviceRecognition ? "Có hỗ trợ" : "Phụ thuộc máy/hệ thống")
                            .foregroundColor(speechService.supportsOnDeviceRecognition ? .green : .secondary)
                    }
                    Text("SpeakFlow ưu tiên nhận diện on-device của Apple Speech khi iPhone đã tải gói ngôn ngữ en-US offline.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Section("Thông tin ứng dụng") {
                    HStack {
                        Text("Phiên bản")
                        Spacer()
                        Text("\(appVersion) (\(buildNumber))")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Bundle ID")
                        Spacer()
                        Text(Bundle.main.bundleIdentifier ?? "com.speakflow.ios")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Build Pipeline")
                        Spacer()
                        Text("XcodeGen + GitHub Actions")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Cài đặt")
        }
    }
}
