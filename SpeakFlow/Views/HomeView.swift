import SwiftUI

struct HomeView: View {
    @Binding var selectedLevel: SpeakingLevel
    @ObservedObject var speechService: SpeechService
    let onStartPractice: (SpeakingPrompt) -> Void

    private var recommendedPrompt: SpeakingPrompt {
        SampleCurriculum.prompts.first(where: { $0.level == selectedLevel })
            ?? SampleCurriculum.prompts[0]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    heroCard
                    levelSelectorCard
                    dailyPromptCard
                    quickTipsCard
                }
                .padding()
            }
            .navigationTitle("SpeakFlow")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Luyện nói tiếng Anh 100% Offline", systemImage: "waveform.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white.opacity(0.95))
                Spacer()
                Text("iOS")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.white.opacity(0.22))
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }

            Text("Mở app là nói ngay")
                .font(.title2.bold())
                .foregroundColor(.white)

            Text("Tập phản xạ giao tiếp công sở, đời sống, IT và Thu mua theo lộ trình TOEIC 350–990.")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.9))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color("AccentColor"), Color.orange],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var levelSelectorCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Trình độ mục tiêu")
                .font(.headline)

            Picker("Trình độ", selection: $selectedLevel) {
                ForEach(SpeakingLevel.allCases) { level in
                    Text(level.rawValue).tag(level)
                }
            }
            .pickerStyle(.menu)
            .tint(Color("AccentColor"))

            Text(selectedLevel.goalDescription)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var dailyPromptCard: some View {
        let prompt = recommendedPrompt

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Bài luyện gợi ý")
                    .font(.headline)
                Spacer()
                Text(prompt.category)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color("AccentColor").opacity(0.14))
                    .foregroundColor(Color("AccentColor"))
                    .clipShape(Capsule())
            }

            Text(prompt.english)
                .font(.body.weight(.semibold))

            Text(prompt.vietnamese)
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text("Ngữ cảnh: \(prompt.context)")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack(spacing: 12) {
                Button {
                    if speechService.isSpeaking {
                        speechService.stopSpeaking()
                    } else {
                        speechService.speak(prompt.english)
                    }
                } label: {
                    Label(
                        speechService.isSpeaking ? "Dừng nghe" : "Nghe mẫu",
                        systemImage: speechService.isSpeaking ? "stop.fill" : "speaker.wave.2.fill"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(Color("AccentColor"))

                Button {
                    onStartPractice(prompt)
                } label: {
                    Label("Thực hành ngay", systemImage: "mic.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color("AccentColor"))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var quickTipsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Mẹo luyện phản xạ nhanh")
                .font(.headline)
            Text("1. Nghe mẫu 1 lần để nắm ngữ điệu trọng âm.\n2. Nhấn micro và nói cả cụm tự nhiên, không ngắt từng từ.\n3. Kiểm tra lại các từ bị thiếu màu đỏ để luyện lại ngay.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
