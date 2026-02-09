import XCTest
@testable import PronunciationEvaluator
import PronunciationCore

final class EvaluatorTests: XCTestCase {

    // MARK: - evaluate(target:recognized:) text-only (pure function)

    func test_evaluate_textOnly_perfectMatch() {
        let result = Evaluator.evaluate(target: "Hello", recognized: "Hello")
        XCTAssertEqual(result.similarity, 1.0)
        XCTAssertEqual(result.combinedScore, 1.0)
        XCTAssertTrue(result.isCorrect)
        XCTAssertEqual(result.grade, .excellent)
    }

    func test_evaluate_textOnly_caseInsensitive() {
        let result = Evaluator.evaluate(target: "Hello", recognized: "hello")
        XCTAssertEqual(result.similarity, 1.0)
    }

    func test_evaluate_textOnly_ignoresPunctuation() {
        let result = Evaluator.evaluate(target: "How are you?", recognized: "How are you")
        XCTAssertEqual(result.similarity, 1.0)
    }

    func test_evaluate_textOnly_partialMatch() {
        let result = Evaluator.evaluate(target: "Beautiful", recognized: "Beautful")
        XCTAssertGreaterThan(result.similarity, 0.7)
    }

    func test_evaluate_textOnly_poorMatch() {
        let result = Evaluator.evaluate(target: "Entrepreneur", recognized: "Enter newer")
        XCTAssertLessThan(result.similarity, 0.7)
    }

    func test_evaluate_textOnly_deterministic() {
        let r1 = Evaluator.evaluate(target: "Hello", recognized: "World")
        let r2 = Evaluator.evaluate(target: "Hello", recognized: "World")
        XCTAssertEqual(r1.similarity, r2.similarity)
        XCTAssertEqual(r1.combinedScore, r2.combinedScore)
    }

    // MARK: - evaluate(target:recognition:) with RecognitionResult

    func test_evaluate_withRecognition_perfectMatch() {
        let recognition = RecognitionResult(
            text: "Hello",
            segments: [RecognitionSegment(text: "Hello", confidence: 0.95, duration: 0.5, timestamp: 0)],
            alternativeTexts: []
        )

        let result = Evaluator.evaluate(target: "Hello", recognition: recognition)

        XCTAssertEqual(result.similarity, 1.0)
        XCTAssertEqual(result.confidence, 0.95, accuracy: 0.01)
        XCTAssertGreaterThan(result.combinedScore, 0.9)
        XCTAssertEqual(result.segmentDetails.count, 1)
    }

    func test_evaluate_withRecognition_usesAlternatives() {
        // Primary transcription is wrong, but an alternative matches
        let recognition = RecognitionResult(
            text: "Halo",
            segments: [RecognitionSegment(text: "Halo", confidence: 0.7, duration: 0.5, timestamp: 0)],
            alternativeTexts: ["Hello", "Hallow"]
        )

        let result = Evaluator.evaluate(target: "Hello", recognition: recognition)

        // Should pick "Hello" from alternatives as best match
        XCTAssertEqual(result.recognizedWord, "Hello")
        XCTAssertEqual(result.similarity, 1.0)
    }

    func test_evaluate_withRecognition_multiSegmentConfidence() {
        let segments = [
            RecognitionSegment(text: "How", confidence: 0.9, duration: 0.3, timestamp: 0),
            RecognitionSegment(text: "are", confidence: 0.85, duration: 0.3, timestamp: 0.3),
            RecognitionSegment(text: "you", confidence: 0.8, duration: 0.3, timestamp: 0.6),
        ]
        let recognition = RecognitionResult(text: "How are you", segments: segments)

        let result = Evaluator.evaluate(target: "How are you", recognition: recognition)

        XCTAssertEqual(result.segmentDetails.count, 3)
        XCTAssertEqual(result.confidence, 0.85, accuracy: 0.01)
    }

    func test_evaluate_withRecognition_lowConfidence_lowersCombinedScore() {
        let recognition = RecognitionResult(
            text: "Hello",
            segments: [RecognitionSegment(text: "Hello", confidence: 0.2, duration: 0.5, timestamp: 0)]
        )

        let result = Evaluator.evaluate(target: "Hello", recognition: recognition)

        // Text is perfect (1.0) but confidence is low (0.2)
        // Combined = 0.6*1.0 + 0.4*0.2 = 0.68
        XCTAssertEqual(result.similarity, 1.0)
        XCTAssertLessThan(result.combinedScore, 0.75)
    }

    // MARK: - combineScores (pure function)

    func test_combineScores_bothPerfect() {
        let score = Evaluator.combineScores(similarity: 1.0, confidence: 1.0)
        XCTAssertEqual(score, 1.0)
    }

    func test_combineScores_bothZero() {
        let score = Evaluator.combineScores(similarity: 0, confidence: 0)
        XCTAssertEqual(score, 0)
    }

    func test_combineScores_weighted() {
        // similarity=1.0 * 0.6 + confidence=0.5 * 0.4 = 0.8
        let score = Evaluator.combineScores(similarity: 1.0, confidence: 0.5)
        XCTAssertEqual(score, 0.8, accuracy: 0.001)
    }

    func test_combineScores_clamped() {
        let score = Evaluator.combineScores(similarity: 1.5, confidence: 1.5)
        XCTAssertLessThanOrEqual(score, 1.0)
    }

    // MARK: - evaluateAndRecord with RecognitionResult

    func test_evaluateAndRecord_withRecognition() {
        let word = Word(english: "Hello", phonetic: "/heˈloʊ/", meaning: "안녕", category: .basic)
        let recognition = RecognitionResult(
            text: "Hello",
            segments: [RecognitionSegment(text: "Hello", confidence: 0.9, duration: 0.5, timestamp: 0)]
        )
        let fixedId = UUID()
        let fixedDate = Date(timeIntervalSince1970: 0)

        let entry = Evaluator.evaluateAndRecord(
            word: word,
            recognition: recognition,
            id: fixedId,
            timestamp: fixedDate
        )

        XCTAssertEqual(entry.id, fixedId)
        XCTAssertEqual(entry.word.english, "Hello")
        XCTAssertEqual(entry.result.similarity, 1.0)
        XCTAssertGreaterThan(entry.result.confidence, 0.8)
        XCTAssertEqual(entry.timestamp, fixedDate)
    }

    // MARK: - evaluateAll (pure function)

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
