import XCTest
@testable import PronunciationEvaluator
import PronunciationCore

final class EvaluatorTests: XCTestCase {

    // MARK: - evaluate (pure function)

    func test_evaluate_perfectMatch() {
        let result = Evaluator.evaluate(target: "Hello", recognized: "Hello")
        XCTAssertEqual(result.similarity, 1.0)
        XCTAssertTrue(result.isCorrect)
        XCTAssertEqual(result.grade, .excellent)
    }

    func test_evaluate_caseInsensitive() {
        let result = Evaluator.evaluate(target: "Hello", recognized: "hello")
        XCTAssertEqual(result.similarity, 1.0)
    }

    func test_evaluate_ignoresPunctuation() {
        let result = Evaluator.evaluate(target: "How are you?", recognized: "How are you")
        XCTAssertEqual(result.similarity, 1.0)
    }

    func test_evaluate_partialMatch() {
        let result = Evaluator.evaluate(target: "Beautiful", recognized: "Beautful")
        XCTAssertGreaterThan(result.similarity, 0.7)
        XCTAssertTrue(result.isCorrect)
    }

    func test_evaluate_poorMatch() {
        let result = Evaluator.evaluate(target: "Entrepreneur", recognized: "Enter newer")
        XCTAssertLessThan(result.similarity, 0.7)
        XCTAssertFalse(result.isCorrect)
    }

    func test_evaluate_storesTargetAndRecognized() {
        let result = Evaluator.evaluate(target: "Apple", recognized: "Appel")
        XCTAssertEqual(result.targetWord, "Apple")
        XCTAssertEqual(result.recognizedWord, "Appel")
    }

    func test_evaluate_pureFunction_deterministic() {
        let r1 = Evaluator.evaluate(target: "Hello", recognized: "World")
        let r2 = Evaluator.evaluate(target: "Hello", recognized: "World")
        XCTAssertEqual(r1.similarity, r2.similarity)
    }

    // MARK: - evaluateAndRecord (pure function)

    func test_evaluateAndRecord_returnsHistoryEntry() {
        let word = Word(english: "Hello", phonetic: "/heˈloʊ/", meaning: "안녕", category: .basic)
        let fixedId = UUID()
        let fixedDate = Date(timeIntervalSince1970: 0)

        let entry = Evaluator.evaluateAndRecord(
            word: word,
            recognized: "Hello",
            id: fixedId,
            timestamp: fixedDate
        )

        XCTAssertEqual(entry.id, fixedId)
        XCTAssertEqual(entry.word.english, "Hello")
        XCTAssertEqual(entry.result.similarity, 1.0)
        XCTAssertEqual(entry.timestamp, fixedDate)
    }

    // MARK: - evaluateAll (pure function using map)

    func test_evaluateAll_multipleTargets() {
        let targets = ["Hello", "Apple", "World"]
        let recognized = ["Hello", "Appel", "Word"]

        let results = Evaluator.evaluateAll(targets: targets, recognized: recognized)

        XCTAssertEqual(results.count, 3)
        XCTAssertEqual(results[0].similarity, 1.0)
        XCTAssertLessThan(results[1].similarity, 1.0)
        XCTAssertGreaterThan(results[1].similarity, 0.5)
    }

    func test_evaluateAll_emptyInput() {
        let results = Evaluator.evaluateAll(targets: [], recognized: [])
        XCTAssertTrue(results.isEmpty)
    }
}
