import XCTest
@testable import PronunciationCore

final class PronunciationResultTests: XCTestCase {

    // MARK: - Helper

    private func makeResult(
        similarity: Double = 0.8,
        confidence: Double = 0.8,
        combinedScore: Double? = nil
    ) -> PronunciationResult {
        PronunciationResult(
            similarity: similarity,
            confidence: confidence,
            combinedScore: combinedScore ?? similarity,
            targetWord: "Hello",
            recognizedWord: "Hello"
        )
    }

    // MARK: - Grade Tests (pure function)

    func test_gradeFromSimilarity_excellent() {
        XCTAssertEqual(Grade.from(similarity: 1.0), .excellent)
        XCTAssertEqual(Grade.from(similarity: 0.95), .excellent)
        XCTAssertEqual(Grade.from(similarity: 0.9), .excellent)
    }

    func test_gradeFromSimilarity_good() {
        XCTAssertEqual(Grade.from(similarity: 0.89), .good)
        XCTAssertEqual(Grade.from(similarity: 0.7), .good)
    }

    func test_gradeFromSimilarity_fair() {
        XCTAssertEqual(Grade.from(similarity: 0.69), .fair)
        XCTAssertEqual(Grade.from(similarity: 0.5), .fair)
    }

    func test_gradeFromSimilarity_needsPractice() {
        XCTAssertEqual(Grade.from(similarity: 0.49), .needsPractice)
        XCTAssertEqual(Grade.from(similarity: 0.0), .needsPractice)
    }

    // MARK: - PronunciationResult computed properties

    func test_similarityPercent() {
        let result = makeResult(similarity: 0.85)
        XCTAssertEqual(result.similarityPercent, 85)
    }

    func test_confidencePercent() {
        let result = makeResult(confidence: 0.72)
        XCTAssertEqual(result.confidencePercent, 72)
    }

    func test_combinedScorePercent() {
        let result = makeResult(combinedScore: 0.88)
        XCTAssertEqual(result.combinedScorePercent, 88)
    }

    func test_isCorrect_usesCombiendScore() {
        let correct = makeResult(similarity: 0.5, confidence: 0.5, combinedScore: 0.75)
        XCTAssertTrue(correct.isCorrect)

        let incorrect = makeResult(similarity: 0.9, confidence: 0.9, combinedScore: 0.5)
        XCTAssertFalse(incorrect.isCorrect)
    }

    func test_grade_derivesFromCombinedScore() {
        let result = makeResult(combinedScore: 0.95)
        XCTAssertEqual(result.grade, .excellent)
    }

    func test_feedback_notEmpty() {
        for score in stride(from: 0.0, through: 1.0, by: 0.25) {
            let result = makeResult(combinedScore: score)
            XCTAssertFalse(result.feedback.isEmpty)
        }
    }

    func test_weakestSegment_returnsLowest() {
        let result = PronunciationResult(
            similarity: 0.8,
            confidence: 0.7,
            combinedScore: 0.76,
            targetWord: "Hello World",
            recognizedWord: "Hello World",
            segmentDetails: [
                .init(word: "Hello", confidence: 0.9),
                .init(word: "World", confidence: 0.4),
            ]
        )
        XCTAssertEqual(result.weakestSegment?.word, "World")
    }

    // MARK: - Feedback pure functions

    func test_feedback_lowConfidence_showsHint() {
        let feedback = Feedback.generate(
            grade: .fair,
            confidence: 0.3,
            segmentDetails: []
        )
        XCTAssertTrue(feedback.contains("또렷하게"))
    }

    func test_feedback_excellent_noConfidenceHint() {
        let feedback = Feedback.generate(
            grade: .excellent,
            confidence: 0.3,
            segmentDetails: []
        )
        XCTAssertFalse(feedback.contains("또렷하게"))
    }

    func test_feedback_weakSegment_showsHint() {
        let feedback = Feedback.generate(
            grade: .fair,
            confidence: 0.7,
            segmentDetails: [
                .init(word: "Hello", confidence: 0.9),
                .init(word: "World", confidence: 0.3),
            ]
        )
        XCTAssertTrue(feedback.contains("World"))
    }
}
