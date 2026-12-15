import SwiftUI

struct PracticeView: View {
    @Binding var selectedPrompt: SpeakingPrompt
    @ObservedObject var speechService: SpeechService
    @State private var latestResult: PronunciationResult?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    promptSelector
                    targetSentenceCard
                    actionControls
                    transcriptCard
                    if let result = latestResult {
                        resultCard(result)
                    }
                }
                .padding()
            }
            .navigationTitle("Luyện nói")
            .background(Color(.systemGroupedBackground))
            .onReceive(speechService.$isListening) { listening in
                if !listening && !speechService.transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    evaluateNow()
                }
            }
        }
    }

    private var promptSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Chọn mẫu câu luyện tập")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(SampleCurriculum.prompts) { prompt in
                        let isSelected = prompt.id == selectedPrompt.id
                        Button {
                            selectedPrompt = prompt
                            latestResult = nil
                            speechService.transcript = ""
                            speechService.errorMessage = nil
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(prompt.category)
                                    .font(.caption.weight(.bold))
                                Text(prompt.level.shortTitle)
                                    .font(.caption2)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(isSelected ? Color("AccentColor") : Color(.secondarySystemGroupedBackground))
                            .foregroundColor(isSelected ? .white : .primary)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                }
            }
        }
    }

    private var targetSentenceCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(selectedPrompt.level.rawValue)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(Color("AccentColor"))
                Spacer()
                Text(selectedPrompt.category)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text(selectedPrompt.english)
                .font(.title3.weight(.semibold))
                .textSelection(.enabled)

            Text(selectedPrompt.vietnamese)
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text("Tình huống: \(selectedPrompt.context)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var actionControls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Button {
                    if speechService.isSpeaking {
                        speechService.stopSpeaking()
                    } else {
                        speechService.speak(selectedPrompt.english)
                    }
                } label: {
                    Label(
                        speechService.isSpeaking ? "Dừng nghe" : "Nghe mẫu",
                        systemImage: speechService.isSpeaking ? "stop.circle.fill" : "speaker.wave.2.fill"
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(.bordered)
                .tint(Color("AccentColor"))

                Button {
                    if !speechService.isListening {
                        latestResult = nil
                    }
                    speechService.toggleListening()
                } label: {
                    Label(
                        speechService.isListening ? "Dừng & Chấm" : "Bắt đầu nói",
                        systemImage: speechService.isListening ? "stop.fill" : "mic.fill"
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(speechService.isListening ? .red : Color("AccentColor"))
            }

            HStack {
                Circle()
                    .fill(speechService.isListening ? Color.red : Color.green)
                    .frame(width: 8, height: 8)
                Text(speechService.statusMessage)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
            }

            if let errorMessage = speechService.errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var transcriptCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Nội dung bạn vừa nói")
                    .font(.headline)
                Spacer()
                if !speechService.transcript.isEmpty && !speechService.isListening {
                    Button("Chấm lại") {
                        evaluateNow()
                    }
                    .font(.caption.weight(.semibold))
                    .tint(Color("AccentColor"))
                }
            }

            Text(speechService.transcript.isEmpty ? "Chưa có dữ liệu. Nhấn \"Bắt đầu nói\" và đọc câu mẫu phía trên." : speechService.transcript)
                .font(.body)
                .foregroundColor(speechService.transcript.isEmpty ? .secondary : .primary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func resultCard(_ result: PronunciationResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Kết quả đánh giá")
                .font(.headline)

            HStack(spacing: 12) {
                scoreBadge(title: "Tổng điểm", value: "\(result.overallScore)")
                scoreBadge(title: "Độ chính xác", value: "\(result.accuracyScore)%")
                scoreBadge(title: "Trôi chảy", value: "\(result.fluencyScore)%")
                scoreBadge(title: "Tốc độ", value: "\(result.wordsPerMinute) WPM")
            }

            Text(result.feedbackVi)
                .font(.subheadline)
                .foregroundColor(.primary)

            Divider()

            Text("Chi tiết từng từ")
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 6)], alignment: .leading, spacing: 6) {
                ForEach(result.wordMatches) { item in
                    Text(item.word)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .frame(maxWidth: .infinity)
                        .background(item.matched ? Color.green.opacity(0.16) : Color.red.opacity(0.16))
                        .foregroundColor(item.matched ? .green : .red)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func scoreBadge(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline.bold())
                .foregroundColor(Color("AccentColor"))
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color(.systemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func evaluateNow() {
        latestResult = PronunciationScorer.evaluate(
            target: selectedPrompt.english,
            spoken: speechService.transcript,
            durationSeconds: speechService.lastDurationSeconds
        )
    }
}
