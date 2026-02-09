import XCTest
@testable import PronunciationCore

final class ScoreStateTests: XCTestCase {

    // MARK: - Helper

    private func makeResult(combinedScore: Double) -> PronunciationResult {
        PronunciationResult(
            similarity: combinedScore,
            confidence: combinedScore,
            combinedScore: combinedScore,
            targetWord: "X",
            recognizedWord: "Y"
        )
    }

    func test_initial() {
        let score = ScoreState.initial
        XCTAssertEqual(score.attempts, 0)
        XCTAssertEqual(score.correctCount, 0)
        XCTAssertEqual(score.accuracyPercent, 0)
    }

    func test_accuracyPercent_noAttempts() {
        let score = ScoreState(attempts: 0, correctCount: 0)
        XCTAssertEqual(score.accuracyPercent, 0)
    }

    func test_accuracyPercent_allCorrect() {
        let score = ScoreState(attempts: 5, correctCount: 5)
        XCTAssertEqual(score.accuracyPercent, 100)
    }

    func test_accuracyPercent_halfCorrect() {
        let score = ScoreState(attempts: 10, correctCount: 5)
        XCTAssertEqual(score.accuracyPercent, 50)
    }

    // MARK: - recording(result:) pure function

    func test_recording_correctResult() {
        let score = ScoreState.initial
        let result = makeResult(combinedScore: 0.9)

        let newScore = score.recording(result: result)

        XCTAssertEqual(newScore.attempts, 1)
        XCTAssertEqual(newScore.correctCount, 1)
    }

    func test_recording_incorrectResult() {
        let score = ScoreState.initial
        let result = makeResult(combinedScore: 0.3)

        let newScore = score.recording(result: result)

        XCTAssertEqual(newScore.attempts, 1)
        XCTAssertEqual(newScore.correctCount, 0)
    }

    func test_recording_doesNotMutateOriginal() {
        let score = ScoreState.initial
        let result = makeResult(combinedScore: 0.9)

        _ = score.recording(result: result)

        XCTAssertEqual(score.attempts, 0)
        XCTAssertEqual(score.correctCount, 0)
    }

    func test_recording_chainMultipleResults() {
        let results = [
            makeResult(combinedScore: 0.9),
            makeResult(combinedScore: 0.3),
            makeResult(combinedScore: 0.8),
        ]

        let finalScore = results.reduce(ScoreState.initial) { $0.recording(result: $1) }

        XCTAssertEqual(finalScore.attempts, 3)
        XCTAssertEqual(finalScore.correctCount, 2)
        XCTAssertEqual(finalScore.accuracyPercent, 66)
    }
}
