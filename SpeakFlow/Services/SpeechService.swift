import AVFoundation
import Combine
import Foundation
import Speech

@MainActor
final class SpeechService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var isSpeaking: Bool = false
    @Published var isListening: Bool = false
    @Published var transcript: String = ""
    @Published var speechRate: Float = AVSpeechUtteranceDefaultSpeechRate
    @Published var statusMessage: String = "Sẵn sàng luyện nói"
    @Published var errorMessage: String?
    @Published var lastDurationSeconds: Double = 0

    private let synthesizer = AVSpeechSynthesizer()
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var hasAudioTap: Bool = false
    private var recordingStartDate: Date?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    var supportsOnDeviceRecognition: Bool {
        speechRecognizer?.supportsOnDeviceRecognition ?? false
    }

    func speak(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if isListening {
            stopListening()
        }

        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
        } catch {
            errorMessage = "Không thể cấu hình âm thanh phát: \(error.localizedDescription)"
            return
        }

        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = speechRate
        utterance.pitchMultiplier = 1.0

        errorMessage = nil
        isSpeaking = true
        statusMessage = "Đang phát câu mẫu..."
        synthesizer.speak(utterance)
    }

    func stopSpeaking() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
        statusMessage = "Đã dừng phát âm thanh"
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            self?.isSpeaking = false
            if self?.isListening == false {
                self?.statusMessage = "Sẵn sàng luyện nói"
            }
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            self?.isSpeaking = false
        }
    }

    func toggleListening() {
        if isListening {
            stopListening()
        } else {
            startListening()
        }
    }

    func startListening() {
        errorMessage = nil
        if synthesizer.isSpeaking {
            stopSpeaking()
        }

        requestPermissions { [weak self] granted, deniedReason in
            guard let self else { return }
            guard granted else {
                self.errorMessage = deniedReason ?? "Ứng dụng cần quyền Micro và Nhận diện giọng nói để hoạt động."
                self.statusMessage = "Chưa có quyền micro/nhận diện"
                return
            }
            self.beginAudioRecognition()
        }
    }

    func stopListening() {
        if let start = recordingStartDate {
            lastDurationSeconds = max(0.5, Date().timeIntervalSince(start))
        }
        recordingStartDate = nil

        if audioEngine.isRunning {
            audioEngine.stop()
        }
        if hasAudioTap {
            audioEngine.inputNode.removeTap(onBus: 0)
            hasAudioTap = false
        }

        recognitionRequest?.endAudio()
        recognitionRequest = nil

        recognitionTask?.finish()
        recognitionTask = nil

        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        isListening = false
        statusMessage = transcript.isEmpty ? "Chưa ghi nhận câu nói" : "Đã hoàn tất ghi âm"
    }

    private func beginAudioRecognition() {
        guard let recognizer = speechRecognizer else {
            errorMessage = "Thiết bị không hỗ trợ nhận diện tiếng Anh (en-US)."
            return
        }
        guard recognizer.isAvailable else {
            errorMessage = "Bộ nhận diện giọng nói hiện chưa sẵn sàng. Hãy thử lại sau."
            return
        }

        cleanupRecognitionPipeline()

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: [.duckOthers])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            errorMessage = "Không thể mở phiên thu âm: \(error.localizedDescription)"
            return
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition {
            request.requiresOnDeviceRecognition = true
        }
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            request.append(buffer)
        }
        hasAudioTap = true

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            cleanupRecognitionPipeline()
            errorMessage = "Không thể khởi động micro: \(error.localizedDescription)"
            return
        }

        transcript = ""
        lastDurationSeconds = 0
        recordingStartDate = Date()
        isListening = true
        statusMessage = recognizer.supportsOnDeviceRecognition
            ? "Đang nghe (Offline)..."
            : "Đang nghe..."

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor [weak self] in
                guard let self else { return }

                if let result {
                    self.transcript = result.bestTranscription.formattedString
                    if result.isFinal && self.isListening {
                        self.stopListening()
                    }
                }

                if let error {
                    if self.isListening {
                        self.errorMessage = error.localizedDescription
                        self.stopListening()
                    }
                }
            }
        }
    }

    private func cleanupRecognitionPipeline() {
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil

        if audioEngine.isRunning {
            audioEngine.stop()
        }
        if hasAudioTap {
            audioEngine.inputNode.removeTap(onBus: 0)
            hasAudioTap = false
        }
    }

    private func requestPermissions(completion: @escaping @MainActor @Sendable (Bool, String?) -> Void) {
        SFSpeechRecognizer.requestAuthorization { speechStatus in
            Task { @MainActor in
                guard speechStatus == .authorized else {
                    completion(false, "Hãy cấp quyền Speech Recognition trong Cài đặt iPhone cho SpeakFlow.")
                    return
                }

                if #available(iOS 17.0, *) {
                    AVAudioApplication.requestRecordPermission { micGranted in
                        Task { @MainActor in
                            completion(
                                micGranted,
                                micGranted ? nil : "Hãy cấp quyền Micro trong Cài đặt iPhone cho SpeakFlow."
                            )
                        }
                    }
                } else {
                    AVAudioSession.sharedInstance().requestRecordPermission { micGranted in
                        Task { @MainActor in
                            completion(
                                micGranted,
                                micGranted ? nil : "Hãy cấp quyền Micro trong Cài đặt iPhone cho SpeakFlow."
                            )
                        }
                    }
                }
            }
        }
    }
}
