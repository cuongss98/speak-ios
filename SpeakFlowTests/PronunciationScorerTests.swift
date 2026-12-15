import XCTest
@testable import SpeakFlow

final class PronunciationScorerTests: XCTestCase {
    func testExactMatchScoresHigh() {
        let target = "Could I get an iced latte with less sugar, please?"
        let spoken = "Could I get an iced latte with less sugar please"

        let result = PronunciationScorer.evaluate(target: target, spoken: spoken, durationSeconds: 5.0)

        XCTAssertEqual(result.accuracyScore, 100)
        XCTAssertGreaterThanOrEqual(result.fluencyScore, 90)
        XCTAssertGreaterThanOrEqual(result.overallScore, 95)
        XCTAssertTrue(result.wordMatches.allSatisfy(\.matched))
    }

    func testContractionsAndPunctuationNormalization() {
        let target = "I'm ready, and today I'll work on API testing."
        let spoken = "I am ready and today I will work on API testing"

        let result = PronunciationScorer.evaluate(target: target, spoken: spoken, durationSeconds: 5.0)

        XCTAssertEqual(result.accuracyScore, 100)
        XCTAssertEqual(result.wordMatches.count, 11)
        XCTAssertTrue(result.wordMatches.allSatisfy(\.matched))
    }

    func testMissingWordsReduceAccuracy() {
        let target = "Let's align on the top three priorities"
        let spoken = "Let's align priorities"

        let result = PronunciationScorer.evaluate(target: target, spoken: spoken, durationSeconds: 3.0)

        XCTAssertLessThan(result.accuracyScore, 70)
        XCTAssertTrue(result.wordMatches.contains { !$0.matched && $0.word == "three" })
    }

    func testEmptySpokenReturnsZero() {
        let result = PronunciationScorer.evaluate(
            target: "Hi everyone, welcome to the team.",
            spoken: "   ",
            durationSeconds: 1.0
        )

        XCTAssertEqual(result.accuracyScore, 0)
        XCTAssertEqual(result.fluencyScore, 0)
        XCTAssertEqual(result.overallScore, 0)
        XCTAssertEqual(result.wordsPerMinute, 0)
        XCTAssertFalse(result.wordMatches.isEmpty)
        XCTAssertTrue(result.wordMatches.allSatisfy { !$0.matched })
    }

    func testVeryFastSpeechReducesFluency() {
        let target = "Yesterday I finished the login screen and today I will work on API testing"
        // 13 words in 2.5 seconds = 312 WPM -> should incur speed penalty on fluency
        let result = PronunciationScorer.evaluate(target: target, spoken: target, durationSeconds: 2.5)

        XCTAssertEqual(result.accuracyScore, 100)
        XCTAssertGreaterThan(result.wordsPerMinute, 165)
        XCTAssertLessThan(result.fluencyScore, 90)
    }
}
