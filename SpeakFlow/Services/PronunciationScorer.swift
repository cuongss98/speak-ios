import Foundation

enum PronunciationScorer {
    private static let contractionMap: [String: String] = [
        "i'm": "i am",
        "you're": "you are",
        "we're": "we are",
        "they're": "they are",
        "he's": "he is",
        "she's": "she is",
        "it's": "it is",
        "that's": "that is",
        "there's": "there is",
        "what's": "what is",
        "don't": "do not",
        "doesn't": "does not",
        "didn't": "did not",
        "can't": "cannot",
        "couldn't": "could not",
        "won't": "will not",
        "wouldn't": "would not",
        "shouldn't": "should not",
        "isn't": "is not",
        "aren't": "are not",
        "wasn't": "was not",
        "weren't": "were not",
        "haven't": "have not",
        "hasn't": "has not",
        "i've": "i have",
        "we've": "we have",
        "you've": "you have",
        "i'll": "i will",
        "you'll": "you will",
        "we'll": "we will",
        "they'll": "they will",
        "i'd": "i would",
        "you'd": "you would",
        "we'd": "we would",
        "let's": "let us"
    ]

    static func tokenize(_ text: String) -> [String] {
        let normalizedQuotes = text
            .lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "‘", with: "'")
            .replacingOccurrences(of: "-", with: " ")

        let rawWords = normalizedQuotes.components(separatedBy: .whitespacesAndNewlines)
        var tokens: [String] = []

        for raw in rawWords where !raw.isEmpty {
            let trimmedPunctuation = raw.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            guard !trimmedPunctuation.isEmpty else { continue }

            let expanded = contractionMap[trimmedPunctuation] ?? trimmedPunctuation
            for part in expanded.split(separator: " ") {
                let cleaned = String(part.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) })
                if !cleaned.isEmpty {
                    tokens.append(cleaned)
                }
            }
        }

        return tokens
    }

    static func evaluate(target: String, spoken: String, durationSeconds: Double) -> PronunciationResult {
        let targetTokens = tokenize(target)
        let spokenTokens = tokenize(spoken)

        guard !targetTokens.isEmpty else {
            return PronunciationResult(
                accuracyScore: 0,
                fluencyScore: 0,
                overallScore: 0,
                wordsPerMinute: 0,
                wordMatches: [],
                feedbackVi: "Không có câu mẫu để đánh giá."
            )
        }

        guard !spokenTokens.isEmpty else {
            let emptyMatches = targetTokens.enumerated().map { WordMatch(id: $0.offset, word: $0.element, matched: false) }
            return PronunciationResult(
                accuracyScore: 0,
                fluencyScore: 0,
                overallScore: 0,
                wordsPerMinute: 0,
                wordMatches: emptyMatches,
                feedbackVi: "Chưa nhận được giọng nói. Hãy nhấn micro và đọc rõ từng cụm từ."
            )
        }

        // Longest Common Subsequence (LCS) alignment keeps word order accuracy fair even with missed or extra words.
        let m = targetTokens.count
        let n = spokenTokens.count
        var dp = Array(repeating: Array(repeating: 0, count: n + 1), count: m + 1)

        for i in stride(from: m - 1, through: 0, by: -1) {
            for j in stride(from: n - 1, through: 0, by: -1) {
                if targetTokens[i] == spokenTokens[j] {
                    dp[i][j] = dp[i + 1][j + 1] + 1
                } else {
                    dp[i][j] = max(dp[i + 1][j], dp[i][j + 1])
                }
            }
        }

        var matchedIndices = Set<Int>()
        var i = 0
        var j = 0
        while i < m && j < n {
            if targetTokens[i] == spokenTokens[j] {
                matchedIndices.insert(i)
                i += 1
                j += 1
            } else if dp[i + 1][j] >= dp[i][j + 1] {
                i += 1
            } else {
                j += 1
            }
        }

        let matches = targetTokens.enumerated().map { index, word in
            WordMatch(id: index, word: word, matched: matchedIndices.contains(index))
        }

        let matchedCount = matchedIndices.count
        let accuracyScore = Int((Double(matchedCount) / Double(targetTokens.count) * 100.0).rounded())

        let safeDuration = max(durationSeconds, 0.8)
        let wpm = Int((Double(spokenTokens.count) / (safeDuration / 60.0)).rounded())

        let fluencyScore: Int
        if wpm == 0 {
            fluencyScore = 0
        } else if wpm < 95 {
            fluencyScore = max(40, Int((Double(wpm) / 95.0 * 100.0).rounded()))
        } else if wpm <= 165 {
            fluencyScore = 100
        } else {
            let penalty = Int((Double(wpm - 165) * 0.6).rounded())
            fluencyScore = max(45, 100 - penalty)
        }

        let overallScore = Int((Double(accuracyScore) * 0.75 + Double(fluencyScore) * 0.25).rounded())

        let missedWords = matches.filter { !$0.matched }.map(\.word)
        let feedbackVi: String
        if accuracyScore >= 90 && fluencyScore >= 85 {
            feedbackVi = "Rất tốt! Phát âm rõ từ khóa và tốc độ nói tự nhiên (\(wpm) từ/phút)."
        } else if accuracyScore >= 70 {
            let hint = missedWords.prefix(3).joined(separator: ", ")
            if hint.isEmpty {
                feedbackVi = "Khá ổn. Hãy giữ nhịp nói ổn định khoảng 110–150 từ/phút."
            } else {
                feedbackVi = "Khá tốt. Hãy chú ý nhấn rõ hơn các từ: \(hint)."
            }
        } else {
            feedbackVi = "Hãy nghe lại câu mẫu một lượt rồi đọc chậm, rõ từng cụm trước khi tăng tốc."
        }

        return PronunciationResult(
            accuracyScore: accuracyScore,
            fluencyScore: fluencyScore,
            overallScore: overallScore,
            wordsPerMinute: wpm,
            wordMatches: matches,
            feedbackVi: feedbackVi
        )
    }
}
