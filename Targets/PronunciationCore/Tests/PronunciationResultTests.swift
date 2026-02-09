import XCTest
@testable import PronunciationCore

final class PronunciationResultTests: XCTestCase {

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

    // MARK: - PronunciationResult computed properties (pure)

    func test_similarityPercent() {
        let result = PronunciationResult(similarity: 0.85, targetWord: "Hello", recognizedWord: "Hello")
        XCTAssertEqual(result.similarityPercent, 85)
    }

    func test_isCorrect_true() {
        let result = PronunciationResult(similarity: 0.75, targetWord: "Hello", recognizedWord: "Hello")
        XCTAssertTrue(result.isCorrect)
    }

    func test_isCorrect_false() {
        let result = PronunciationResult(similarity: 0.5, targetWord: "Hello", recognizedWord: "Halo")
        XCTAssertFalse(result.isCorrect)
    }

    func test_isCorrect_boundary() {
        let result = PronunciationResult(similarity: 0.7, targetWord: "Hello", recognizedWord: "Hello")
        XCTAssertTrue(result.isCorrect)
    }

    func test_grade_derivesFromSimilarity() {
        let result = PronunciationResult(similarity: 0.95, targetWord: "Test", recognizedWord: "Test")
        XCTAssertEqual(result.grade, .excellent)
    }

    func test_feedback_notEmpty() {
        for similarity in stride(from: 0.0, through: 1.0, by: 0.25) {
            let result = PronunciationResult(similarity: similarity, targetWord: "x", recognizedWord: "y")
            XCTAssertFalse(result.feedback.isEmpty)
        }
    }
}
